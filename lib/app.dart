import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/network/api_client.dart';
import 'core/services/media_service.dart';
import 'core/services/permission_service.dart';
import 'core/services/reminder_service.dart';
import 'core/services/storage_service.dart';
import 'core/services/streak_service.dart';
import 'core/services/usage_service.dart';
import 'core/services/widget_service.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/day.dart';
import 'features/profile/bloc/profile_bloc.dart';
import 'features/profile/services/profile_service.dart';
import 'features/splash/view/splash.dart';
import 'features/tasks/bloc/tasks_bloc.dart';
import 'features/tasks/services/tasks_service.dart';
import 'features/tasks/services/widget_plan.dart';
import 'router/app_router.dart';

class BecomingApp extends StatelessWidget {
  const BecomingApp({
    super.key,
    required this.storage,
    required this.media,
    required this.reminders,
    required this.usage,
    required this.widget,
    required this.api,
    this.splash = false,
  });

  final StorageService storage;
  final MediaService media;
  final ReminderService reminders;
  final UsageService usage;
  final WidgetService widget;
  final ApiClient api;

  /// Starts with the splash screen. Off in tests.
  final bool splash;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(value: media),
      RepositoryProvider.value(value: reminders),
      RepositoryProvider.value(value: usage),
      RepositoryProvider.value(value: widget),
      RepositoryProvider.value(value: api),
      RepositoryProvider(create: (_) => const PermissionService()),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ProfileBloc(ProfileService(storage))),
        BlocProvider(
          create: (_) =>
              TasksBloc(TasksService(storage, media), const StreakService()),
        ),
      ],
      child: _AppView(splash: splash),
    ),
  );
}

class _AppView extends StatefulWidget {
  const _AppView({required this.splash});

  final bool splash;

  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> with WidgetsBindingObserver {
  late final GoRouter _router;
  late final UsageService _usage = context.read();
  late final WidgetService _widget = context.read();
  String? _screen;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final profile = context.read<ProfileBloc>().state.profile;
    final tasks = context.read<TasksBloc>().state;
    final today = tasks.today;
    final hasTask = tasks.tasks.isNotEmpty;
    _router = createRouter(
      start: !profile.onboarded
          // Closed halfway through the first steps: go on where it stopped.
          ? (hasTask ? AppRoutes.reminders : AppRoutes.welcome)
          : profile.lastOpenDay == dayKey(today)
          ? AppRoutes.home
          : AppRoutes.welcomeBack,
    );
    _router.routerDelegate.addListener(_onScreen);
    _syncReminders();
    _syncWidget();
    _widget.onOpen = _openToday;
  }

  @override
  void dispose() {
    _widget.onOpen = null;
    WidgetsBinding.instance.removeObserver(this);
    _router.routerDelegate.removeListener(_onScreen);
    _router.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    // The app may have been open since yesterday.
    context.read<TasksBloc>().add(const TasksDayChecked());
  }

  void _onScreen() {
    final matches = _router.routerDelegate.currentConfiguration;
    if (matches.isEmpty) return;
    // The pattern of the route on top, so without the id of a task.
    final route = matches.last.route.path;
    if (route == _screen) return;
    _screen = route;
    _usage.screen(route);
  }

  void _syncReminders() => unawaited(
    context.read<ReminderService>().sync(
      context.read<ProfileBloc>().state.profile,
      litToday: context.read<TasksBloc>().state.streak.litToday,
    ),
  );

  void _syncWidget() =>
      unawaited(_widget.save(widgetPlan(context.read<TasksBloc>().state)));

  /// The widget was tapped. A clip that isn't saved yet stays open, and so do
  /// the first steps.
  void _openToday() {
    final busy =
        _screen == AppRoutes.editor || (_screen?.endsWith('/record') ?? false);
    if (busy || !context.read<ProfileBloc>().state.profile.onboarded) return;
    _router.go(AppRoutes.home);
  }

  void _onCompletion(BuildContext context, TasksState state) {
    final completion = state.completion;
    // A tick on Today counts once the sheet after it is closed.
    if (completion == null || completion.waits) return;
    final belt = completion.newBelt;
    _usage.taskDone(
      dayNumber: completion.dayNumber,
      filmed: state.entry(completion.taskId, completion.day)?.isFilmed ?? false,
    );
    if (belt != null) _usage.beltEarned(belt.name);
    if (completion.hitSixty) _usage.sixtyDays();
    if (!completion.needsScreen) return;
    _router.go(completion.celebrate ? AppRoutes.done : afterDone(completion));
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<ProfileBloc, ProfileState>(
        listenWhen: (a, b) =>
            a.profile.reminders != b.profile.reminders ||
            a.profile.remindersOn != b.profile.remindersOn ||
            a.profile.name != b.profile.name,
        listener: (_, _) => _syncReminders(),
      ),
      BlocListener<ProfileBloc, ProfileState>(
        listenWhen: (a, b) => a.profile.shareUsage != b.profile.shareUsage,
        listener: (_, state) =>
            unawaited(_usage.setSharing(on: state.profile.shareUsage)),
      ),
      BlocListener<TasksBloc, TasksState>(
        listenWhen: (a, b) => b.tasks.length > a.tasks.length,
        listener: (_, _) => _usage.taskAdded(),
      ),
      BlocListener<TasksBloc, TasksState>(
        listenWhen: (a, b) =>
            a.streak.litToday != b.streak.litToday || a.today != b.today,
        listener: (_, _) => _syncReminders(),
      ),
      BlocListener<TasksBloc, TasksState>(
        listenWhen: (a, b) =>
            a.tasks != b.tasks || a.entries != b.entries || a.today != b.today,
        listener: (_, _) => _syncWidget(),
      ),
      BlocListener<TasksBloc, TasksState>(
        listenWhen: (a, b) =>
            b.completion != null && a.completion?.id != b.completion?.id,
        listener: _onCompletion,
      ),
    ],
    child: BlocSelector<ProfileBloc, ProfileState, bool>(
      selector: (state) => state.profile.darkMode,
      builder: (context, dark) => MaterialApp.router(
        title: 'Becoming',
        debugShowCheckedModeBanner: false,
        theme: appTheme(dark: false),
        darkTheme: appTheme(dark: true),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        routerConfig: _router,
        builder: (_, child) => widget.splash ? Splash(child: child!) : child!,
      ),
    ),
  );
}

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models/task.dart';
import '../features/debug/view/avatars_screen.dart';
import '../features/debug/view/pieces_screen.dart';
import '../features/editor/view/editor_screen.dart';
import '../features/home/view/all_done_screen.dart';
import '../features/home/view/done_screen.dart';
import '../features/home/view/home_screen.dart';
import '../features/me/view/me_screen.dart';
import '../features/me/view/privacy_screen.dart';
import '../features/onboarding/view/goals_screen.dart';
import '../features/onboarding/view/name_screen.dart';
import '../features/onboarding/view/new_task_screen.dart';
import '../features/onboarding/view/quote_screens.dart';
import '../features/onboarding/view/reminders_screen.dart';
import '../features/onboarding/view/welcome_back_screen.dart';
import '../features/onboarding/view/welcome_screen.dart';
import '../features/recaps/view/recap_player_screen.dart';
import '../features/recaps/view/recaps_screen.dart';
import '../features/recorder/view/record_screen.dart';
import '../features/streak/view/missed_screens.dart';
import '../features/streak/view/progress_screen.dart';
import '../features/streak/view/sixty_screen.dart';
import '../features/streak/view/streak_screen.dart';
import '../features/tasks/bloc/tasks_bloc.dart';
import '../features/tasks/view/belts_screen.dart';
import '../features/tasks/view/day_screen.dart';
import '../features/tasks/view/edit_task_screen.dart';
import '../features/tasks/view/new_belt_screen.dart';
import '../features/tasks/view/task_screen.dart';

/// Every address in the app. Use these instead of writing paths by hand.
abstract final class AppRoutes {
  // First time
  static const welcome = '/welcome';
  static const firstQuote = '/quote/1';
  static const secondQuote = '/quote/2';
  static const name = '/name';
  static const newTask = '/new-task';
  static const goals = '/new-task/goals';
  static const reminders = '/reminders';
  static const welcomeBack = '/welcome-back';

  // Every day
  static const home = '/';
  static const done = '/done';
  static const allDone = '/all-done';
  static const editor = '/editor';

  // Streak
  static const progress = '/progress';
  static const streak = '/streak';
  static const sixty = '/streak/sixty';
  static const missed = '/streak/missed';
  static const startAgain = '/streak/start-again';

  // The rest
  static const newBelt = '/new-belt';
  static const recaps = '/recaps';
  static const recapAll = '/recaps/all';
  static const me = '/me';
  static const privacy = '/me/privacy';

  /// Only in debug builds.
  static const avatars = '/debug/avatars';
  static const pieces = '/debug/pieces';

  static String task(String id) => '/task/$id';
  static String editTask(String id) => '/task/$id/edit';
  static String record(String id) => '/task/$id/record';
  static String day(String id, String day) => '/task/$id/day/$day';
  static String beltsOf(String id) => '/task/$id/belts';
  static String recap(String id) => '/recaps/task/$id';
}

/// Where to go once the "done" screen is closed: the biggest news first.
String afterDone(Completion c) => c.newBelt != null
    ? AppRoutes.newBelt
    : c.hitSixty
    ? AppRoutes.sixty
    : AppRoutes.home;

/// All navigation in one file.
GoRouter createRouter({required String start}) => GoRouter(
  initialLocation: start,
  routes: [
    _screen(AppRoutes.welcome, (_) => const WelcomeScreen()),
    _screen(AppRoutes.firstQuote, (_) => const FirstQuoteScreen()),
    _screen(AppRoutes.secondQuote, (_) => const SecondQuoteScreen()),
    _screen(AppRoutes.name, (_) => const NameScreen()),
    _screen(AppRoutes.newTask, (_) => const NewTaskScreen()),
    _screen(
      AppRoutes.goals,
      (s) => GoalsScreen(task: s.extra! as Task),
      // The new task is only in memory, so without it start from the form.
      needs: (s) => s.extra is Task ? null : AppRoutes.newTask,
    ),
    _screen(AppRoutes.reminders, (_) => const RemindersScreen()),
    _screen(AppRoutes.welcomeBack, (_) => const WelcomeBackScreen()),

    _screen(AppRoutes.home, (_) => const HomeScreen()),
    _screen(AppRoutes.done, (_) => const DoneScreen()),
    _screen(AppRoutes.allDone, (_) => const AllDoneScreen()),
    _screen(
      AppRoutes.editor,
      (s) => EditorScreen(args: s.extra! as EditorArgs),
      needs: (s) => s.extra is EditorArgs ? null : AppRoutes.home,
    ),

    _screen(AppRoutes.progress, (_) => const ProgressScreen()),
    _screen(AppRoutes.streak, (_) => const StreakScreen()),
    _screen(AppRoutes.sixty, (_) => const SixtyScreen()),
    _screen(AppRoutes.missed, (_) => const MissedScreen()),
    _screen(AppRoutes.startAgain, (_) => const StartAgainScreen()),

    _screen('/task/:id', (s) => TaskScreen(taskId: _id(s))),
    _screen('/task/:id/edit', (s) => EditTaskScreen(taskId: _id(s))),
    _screen('/task/:id/record', (s) => RecordScreen(taskId: _id(s))),
    _screen(
      '/task/:id/day/:day',
      (s) => DayScreen(taskId: _id(s), dayKey: s.pathParameters['day']!),
    ),
    _screen('/task/:id/belts', (s) => BeltsScreen(taskId: _id(s))),
    _screen(AppRoutes.newBelt, (_) => const NewBeltScreen()),

    _screen(AppRoutes.recaps, (_) => const RecapsScreen()),
    _screen(AppRoutes.recapAll, (_) => const RecapPlayerScreen()),
    _screen('/recaps/task/:id', (s) => RecapPlayerScreen(taskId: _id(s))),
    _screen(AppRoutes.me, (_) => const MeScreen()),
    _screen(AppRoutes.privacy, (_) => const PrivacyScreen()),
    if (kDebugMode) ...[
      _screen(AppRoutes.avatars, (_) => const AvatarsScreen()),
      _screen(AppRoutes.pieces, (_) => const PiecesScreen()),
    ],
  ],
  errorBuilder: (_, _) => const HomeScreen(),
);

String _id(GoRouterState s) => s.pathParameters['id']!;

GoRoute _screen(
  String path,
  Widget Function(GoRouterState state) build, {
  String? Function(GoRouterState state)? needs,
}) => GoRoute(
  path: path,
  redirect: needs == null ? null : (_, state) => needs(state),
  pageBuilder: (context, state) => CustomTransitionPage<void>(
    key: state.pageKey,
    child: build(state),
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (context, animation, _, child) {
      final ease = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: ease,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, .03),
            end: Offset.zero,
          ).animate(ease),
          child: child,
        ),
      );
    },
  ),
);

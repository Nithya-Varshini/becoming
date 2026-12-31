import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/coach_says.dart';
import '../../../core/widgets/dashed_circle.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../core/widgets/task_row.dart';
import '../../../core/widgets/user_picture.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../../tasks/bloc/tasks_bloc.dart';
import 'task_sheet.dart';
import 'today_scene.dart';

/// Today: the tasks that are still open. A tap ticks one, a sheet asks what
/// next, and then the task leaves the list.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// The ticked task, until it has left the list.
  String? _ticked;
  bool _leaving = false;

  /// The coach is jumping for joy.
  bool _cheer = false;

  /// Only after "Film it".
  GoRouter? _router;
  bool _cameraOpen = false;

  late final TasksBloc _bloc = context.read();
  Timer? _next;
  Timer? _calm;

  /// Follows the router while the camera, and then the editor, is open.
  void _onRoute() {
    final matches = _router!.routerDelegate.currentConfiguration;
    final here =
        matches.isNotEmpty && matches.last.route.path == AppRoutes.home;
    if (!here) _cameraOpen = true;
    if (!here || !_cameraOpen) return;
    // Back without a clip. The task stays done.
    _stopFollowing();
    _finish();
  }

  void _stopFollowing() {
    _router?.routerDelegate.removeListener(_onRoute);
    _router = null;
    _cameraOpen = false;
  }

  @override
  void dispose() {
    // Another tab was opened before the sheet came. Does nothing when the tick
    // is settled already.
    if (_ticked != null && !_bloc.isClosed) {
      _bloc.add(const TickSettled(goodNight: false));
    }
    _stopFollowing();
    _next?.cancel();
    _calm?.cancel();
    super.dispose();
  }

  void _tick(Task task) {
    if (_ticked != null && !_leaving) return;
    // The task before this one was still leaving.
    if (_leaving) _bloc.add(const TickSettled());
    HapticFeedback.mediumImpact();
    _next?.cancel();
    _calm?.cancel();
    _bloc.add(TaskTicked(task.id));
    setState(() {
      _ticked = task.id;
      _leaving = false;
      _cheer = true;
    });
    // Long enough to see the tick.
    _next = Timer(const Duration(milliseconds: 420), () => _ask(task));
  }

  Future<void> _ask(Task task) async {
    final choice = await showTaskSheet(context, _bloc.state, task);
    if (!mounted) return;
    switch (choice) {
      case AfterTick.film:
        _router = GoRouter.of(context)..routerDelegate.addListener(_onRoute);
        unawaited(context.push(AppRoutes.record(task.id)));
      case AfterTick.progress:
        // A new belt still comes first, see `_onCompletion` in app.dart.
        context.go(AppRoutes.progress);
        _bloc.add(const TickSettled(goodNight: false));
      case AfterTick.skip:
        _finish();
    }
  }

  /// The ticked task leaves the list. After the last one the night screen
  /// comes, see `_onCompletion` in app.dart.
  void _finish() {
    setState(() => _leaving = true);
    // The sheet closes first.
    _next = Timer(const Duration(milliseconds: 340), () {
      setState(() {
        _ticked = null;
        _leaving = false;
      });
      _bloc.add(const TickSettled());
    });
    _calm = Timer(const Duration(seconds: 3), () {
      setState(() => _cheer = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    final name = context.select((ProfileBloc b) => b.state.profile.name);
    final active = tasks.active;
    final left = active.length - tasks.doneToday;
    final resting = tasks.allDone && !_cheer;
    // The last ticked task has left the list too.
    final finished = tasks.allDone && _ticked == null;
    // One task, and nothing done before today.
    final firstDay =
        active.length == 1 && tasks.entries.every((e) => e.day == tasks.today);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: resting ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: context.colors.ground,
        body: PrecacheAvatars(
          [(Pose.happy, tasks.topBelt), (Pose.sleep, tasks.topBelt)],
          child: AbsorbPointer(
            // Between the tick and the sheet.
            absorbing: _ticked != null && !_leaving,
            child: DefaultTextStyle(
              style: AppText.body.copyWith(color: context.colors.text),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Top(
                      tasks: tasks,
                      says: _says(tasks, name, firstDay: firstDay),
                      cheer: _cheer,
                      resting: resting,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Space.large,
                        0,
                        Space.large,
                        Space.section,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Heading(
                            active.isEmpty
                                ? 'What will you do every day?'
                                : left == 0
                                ? 'All done for today'
                                : '$left ${left == 1 ? 'task' : 'tasks'} left today',
                            tasks.doneToday == 0
                                ? null
                                : '${tasks.doneToday} of ${active.length} done',
                          ),
                          const SizedBox(height: Space.large),
                          for (final t in active)
                            if (!tasks.isDone(t.id) || t.id == _ticked)
                              _Leaving(
                                key: ValueKey(t.id),
                                gone: _leaving && t.id == _ticked,
                                child: TaskRow(
                                  name: t.name,
                                  detail: dayOfPath(tasks, t),
                                  picture: t.icon,
                                  belt: Belt.forDays(tasks.doneDays(t.id)),
                                  done: tasks.isDone(t.id),
                                  onTap: () => _tick(t),
                                ),
                              ),
                          if (finished) ...[
                            _DoneToday(tasks),
                            const SizedBox(height: Space.small),
                          ] else if (active.isNotEmpty) ...[
                            const _NewTaskRow(),
                            const SizedBox(height: Space.large),
                          ],
                          if (firstDay) ...[
                            _FirstFlame(tasks),
                            const SizedBox(height: Space.small),
                          ],
                          if (finished || active.isEmpty)
                            _NewTaskCard(
                              title: finished
                                  ? 'Ready for something new?'
                                  : null,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _says(TasksState tasks, String name, {required bool firstDay}) {
    final streak = tasks.streak.count;
    if (tasks.active.isEmpty) return null;
    if (_cheer) {
      return streak == 1
          ? 'Day one. Your streak is lit!'
          : 'Nice! $streak days in a row';
    }
    if (tasks.allDone) return 'All done. Go rest, $name';
    if (tasks.streak.litToday) return 'Good going, $name';
    if (firstDay) return 'Hi $name. Do this one today?';
    return 'Ready when you are, $name';
  }
}

/// The coach in the hills, with the user's picture and the streak above.
class _Top extends StatelessWidget {
  const _Top({
    required this.tasks,
    required this.says,
    required this.cheer,
    required this.resting,
  });

  final TasksState tasks;
  final String? says;
  final bool cheer;
  final bool resting;

  @override
  Widget build(BuildContext context) {
    final next = tasks.nextUp;
    // Busy with the next task, in the belt of that task.
    final (pose, belt, room) = cheer
        ? (Pose.happy, tasks.topBelt, const Size(164, 155))
        : resting
        ? (Pose.sleep, tasks.topBelt, const Size(176, 148))
        : next == null
        ? (Pose.think, tasks.topBelt, const Size(176, 148))
        : (
            Pose.values.byName(next.icon),
            Belt.forDays(tasks.doneDays(next.id)),
            const Size(176, 148),
          );
    return TodayScene(
      night: resting,
      child: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Container(
              height: Sizes.topBar,
              padding: const EdgeInsets.symmetric(horizontal: Space.large),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Pressable(
                    label: 'You',
                    onTap: () => context.go(AppRoutes.me),
                    child: UserPicture(
                      Face.named(
                        context.select((ProfileBloc b) => b.state.profile.face),
                      ),
                      belt: tasks.topBelt,
                      size: Sizes.picture,
                    ),
                  ),
                  StreakChip(
                    tasks.streak,
                    onTap: () => context.push(AppRoutes.streak),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Space.tiny),
          if (says != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.large),
              child: SpeechBubble(says!, small: true),
            ),
          const SizedBox(height: Space.large),
          SizedBox(
            height: 148,
            child: OverflowBox(
              maxHeight: double.infinity,
              alignment: Alignment.bottomCenter,
              child: CoachAvatar(
                pose,
                key: ValueKey(pose),
                belt: belt,
                width: CoachAvatar.fit(pose, room),
                onDark: resting,
              ),
            ),
          ),
          const SizedBox(height: Space.tiny),
          // The page starts on top of the hills.
          ClipRect(
            child: SizedBox(
              height: Space.section,
              child: OverflowBox(
                maxHeight: Corners.sheet.topLeft.y,
                alignment: Alignment.topCenter,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.colors.ground,
                    borderRadius: Corners.sheet,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title, this.done);

  final String title;
  final String? done;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    spacing: Space.small,
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(title, style: AppText.section),
        ),
      ),
      if (done != null)
        Text(done!, style: AppText.detail.copyWith(color: context.colors.sub)),
    ],
  );
}

/// A row that closes when its task leaves the list.
class _Leaving extends StatelessWidget {
  const _Leaving({super.key, required this.gone, required this.child});

  final bool gone;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween<double>(end: gone ? 0 : 1),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 300),
    curve: Curves.ease,
    builder: (_, part, child) => part == 1
        ? child!
        : ClipRect(
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: part,
              child: Opacity(opacity: part, child: child),
            ),
          ),
    child: Padding(
      padding: const EdgeInsets.only(bottom: Space.small),
      child: child,
    ),
  );
}

/// The last row of the list. It looks different from a task.
class _NewTaskRow extends StatelessWidget {
  const _NewTaskRow();

  @override
  Widget build(BuildContext context) => Pressable(
    label: 'Create new task',
    onTap: () => context.push(AppRoutes.newTask),
    child: CustomPaint(
      painter: DashedEdge(context.colors.ring),
      child: Container(
        constraints: const BoxConstraints(minHeight: Sizes.row),
        padding: const EdgeInsets.fromLTRB(
          Space.medium,
          Space.small,
          Space.bigCard,
          Space.small,
        ),
        child: Row(
          spacing: Space.medium,
          children: [
            Container(
              width: Sizes.picture,
              height: Sizes.picture,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Belt.yellow.color,
                shape: BoxShape.circle,
              ),
              child: const AppIcon(AppIcons.plus, color: Palette.ink),
            ),
            Expanded(child: Text('Create new task', style: AppText.name)),
          ],
        ),
      ),
    ),
  );
}

/// The same button in the middle of the page, when no task is left.
class _NewTaskCard extends StatelessWidget {
  const _NewTaskCard({this.title});

  final String? title;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: DashedEdge(context.colors.ring),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.large,
        vertical: Space.huge,
      ),
      child: Column(
        children: [
          if (title != null) ...[
            Text(title!, textAlign: TextAlign.center, style: AppText.section),
            const SizedBox(height: Space.tiny),
          ],
          Text(
            'One small task you can do every day.',
            textAlign: TextAlign.center,
            style: AppText.detail.copyWith(color: context.colors.sub),
          ),
          const SizedBox(height: Space.section),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 216),
            child: IntrinsicWidth(
              child: PillButton(
                'Create new task',
                icon: AppIcons.plus,
                color: Belt.yellow.color,
                textColor: Palette.ink,
                onTap: () => context.push(AppRoutes.newTask),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// The avatars of the tasks that are done, each with a tick.
class _DoneToday extends StatelessWidget {
  const _DoneToday(this.tasks);

  final TasksState tasks;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Done today: ${tasks.active.map((t) => t.name).join(', ')}',
    child: Panel(
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: Space.medium,
        runSpacing: Space.medium,
        children: [
          for (final t in tasks.active)
            Stack(
              clipBehavior: Clip.none,
              children: [
                TaskPicture(t.icon, belt: Belt.forDays(tasks.doneDays(t.id))),
                Positioned(
                  right: -5,
                  bottom: -5,
                  child: Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Belt.yellow.color,
                      shape: BoxShape.circle,
                      border: Border.all(color: context.colors.tile, width: 2),
                    ),
                    child: const AppIcon(
                      AppIcons.check,
                      size: 13,
                      width: 3.5,
                      color: Palette.ink,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    ),
  );
}

/// Explains the streak on the first day.
class _FirstFlame extends StatelessWidget {
  const _FirstFlame(this.tasks);

  final TasksState tasks;

  @override
  Widget build(BuildContext context) {
    final lit = tasks.streak.litToday;
    return Panel(
      child: Row(
        spacing: Space.medium,
        children: [
          LivingFlame(FlameLook.of(tasks.streak), size: 32),
          Expanded(
            child: NameAndDetail(
              lit ? 'Your streak is lit' : 'Light your streak',
              lit
                  ? 'Come back tomorrow for day 2'
                  : 'Any one task turns it yellow',
            ),
          ),
        ],
      ),
    );
  }
}

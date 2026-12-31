import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/widgets/app_dock.dart';
import '../data/models/task.dart';
import '../features/debug/view/avatars_screen.dart';
import '../features/debug/view/pieces_screen.dart';
import '../features/editor/view/editor_screen.dart';
import '../features/home/view/all_done_screen.dart';
import '../features/home/view/done_screen.dart';
import '../features/home/view/home_screen.dart';
import '../features/me/view/me_screen.dart';
import '../features/me/view/privacy_screen.dart';
import '../features/onboarding/view/belts_intro_screen.dart';
import '../features/onboarding/view/goals_screen.dart';
import '../features/onboarding/view/name_screen.dart';
import '../features/onboarding/view/new_task_screen.dart';
import '../features/onboarding/view/path_screen.dart';
import '../features/onboarding/view/quote_screens.dart';
import '../features/onboarding/view/reminders_screen.dart';
import '../features/onboarding/view/welcome_back_screen.dart';
import '../features/onboarding/view/welcome_screen.dart';
import '../features/onboarding/view/widget_screen.dart';
import '../features/recaps/view/recap_player_screen.dart';
import '../features/recaps/view/recaps_screen.dart';
import '../features/recorder/view/record_screen.dart';
import '../features/streak/view/missed_screens.dart';
import '../features/streak/view/progress_screen.dart';
import '../features/streak/view/sixty_screen.dart';
import '../features/streak/view/streak_screen.dart';
import '../features/tasks/bloc/tasks_bloc.dart';
import '../features/tasks/view/day_screen.dart';
import '../features/tasks/view/edit_task_screen.dart';
import '../features/tasks/view/new_belt_screen.dart';
import '../features/tasks/view/past_days_screen.dart';
import '../features/tasks/view/task_screen.dart';

/// Every address in the app. Use these instead of writing paths by hand.
abstract final class AppRoutes {
  // First time
  static const welcome = '/welcome';
  static const firstQuote = '/quote/1';
  static const secondQuote = '/quote/2';
  static const name = '/name';
  static const newTask = '/new-task';
  static const beltsIntro = '/new-task/belts';
  static const path = '/new-task/path';
  static const goals = '/new-task/goals';
  static const reminders = '/reminders';
  static const widget = '/widget';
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
  static const me = '/me';
  static const privacy = '/me/privacy';

  /// Only in debug builds.
  static const avatars = '/debug/avatars';
  static const pieces = '/debug/pieces';

  static String task(String id) => '/task/$id';
  static String editTask(String id) => '/task/$id/edit';
  static String record(String id) => '/task/$id/record';
  static String day(String id, String day) => '/task/$id/day/$day';
  static String pastDays(String id) => '/task/$id/past';
  static String recap(String id, String part) => '/recaps/task/$id/$part';
}

/// Where to go once the "done" screen is closed: the biggest news first, and
/// the night screen after the last task of the day.
String afterDone(Completion c) =>
    c.newBelt != null ? AppRoutes.newBelt : afterBelt(c);

String afterBelt(Completion c) => c.hitSixty ? AppRoutes.sixty : afterSixty(c);

String afterSixty(Completion? c) =>
    c != null && c.allDone ? AppRoutes.allDone : AppRoutes.home;

/// All navigation in one file.
GoRouter createRouter({required String start}) => GoRouter(
  initialLocation: start,
  routes: [
    _screen(AppRoutes.welcome, (_) => const WelcomeScreen()),
    _screen(AppRoutes.firstQuote, (_) => const FirstQuoteScreen()),
    _screen(AppRoutes.secondQuote, (_) => const SecondQuoteScreen()),
    _screen(AppRoutes.name, (_) => const NameScreen()),
    _screen(AppRoutes.newTask, (_) => const NewTaskScreen()),
    _newTask(AppRoutes.beltsIntro, (task) => BeltsIntroScreen(task: task)),
    _newTask(AppRoutes.path, (task) => PathScreen(task: task)),
    _newTask(AppRoutes.goals, (task) => GoalsScreen(task: task)),
    _screen(AppRoutes.reminders, (_) => const RemindersScreen()),
    _screen(AppRoutes.widget, (_) => const WidgetScreen()),
    _screen(AppRoutes.welcomeBack, (_) => const WelcomeBackScreen()),

    // One bar for the four main pages. Only the page above it changes.
    ShellRoute(
      pageBuilder: (_, state, child) => _MovingPage(
        key: state.pageKey,
        move: _Move.fade,
        child: _MainPages(
          tab: DockTab.values.firstWhere(
            (t) => t.route == state.uri.path,
            orElse: () => DockTab.home,
          ),
          child: child,
        ),
      ),
      routes: [
        _tab(DockTab.home, const HomeScreen()),
        _tab(DockTab.progress, const ProgressScreen()),
        _tab(DockTab.recaps, const RecapsScreen()),
        _tab(DockTab.me, const MeScreen()),
      ],
    ),

    _screen(AppRoutes.done, (_) => const DoneScreen(), move: _Move.rise),
    _screen(AppRoutes.allDone, (_) => const AllDoneScreen(), move: _Move.rise),
    _screen(
      AppRoutes.editor,
      (s) => EditorScreen(args: s.extra! as EditorArgs),
      move: _Move.rise,
      needs: (s) => s.extra is EditorArgs ? null : AppRoutes.home,
    ),

    _screen(AppRoutes.streak, (_) => const StreakScreen()),
    _screen(AppRoutes.sixty, (_) => const SixtyScreen(), move: _Move.rise),
    _screen(AppRoutes.missed, (_) => const MissedScreen()),
    _screen(AppRoutes.startAgain, (_) => const StartAgainScreen()),

    _screen('/task/:id', (s) => TaskScreen(taskId: _id(s))),
    _screen(
      '/task/:id/edit',
      (s) => EditTaskScreen(taskId: _id(s)),
      move: _Move.rise,
    ),
    _screen(
      '/task/:id/record',
      (s) => RecordScreen(taskId: _id(s)),
      move: _Move.rise,
    ),
    _screen(
      '/task/:id/day/:day',
      (s) => DayScreen(taskId: _id(s), dayKey: s.pathParameters['day']!),
    ),
    _screen('/task/:id/past', (s) => PastDaysScreen(taskId: _id(s))),
    _screen(AppRoutes.newBelt, (_) => const NewBeltScreen(), move: _Move.rise),

    _screen(
      '/recaps/task/:id/:part',
      (s) => RecapPlayerScreen(taskId: _id(s), part: s.pathParameters['part']!),
      move: _Move.rise,
    ),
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
  _Move move = _Move.push,
}) => GoRoute(
  path: path,
  redirect: needs == null ? null : (_, state) => needs(state),
  pageBuilder: (_, state) =>
      _MovingPage(key: state.pageKey, move: move, child: build(state)),
);

/// A step of making a task. The new task is only in memory, so without it start
/// from the form.
GoRoute _newTask(String path, Widget Function(Task task) build) => _screen(
  path,
  (s) => build(s.extra! as Task),
  needs: (s) => s.extra is Task ? null : AppRoutes.newTask,
);

/// The back button leads to Today first, and only then out of the app.
GoRoute _tab(DockTab tab, Widget page) => GoRoute(
  path: tab.route,
  pageBuilder: (context, state) => _MovingPage(
    key: state.pageKey,
    move: _Move.fade,
    child: PopScope(
      canPop: tab == DockTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.home);
      },
      child: page,
    ),
  ),
);

/// The page of the open tab, above the bar.
class _MainPages extends StatelessWidget {
  const _MainPages({required this.tab, required this.child});

  final DockTab tab;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.colors.ground,
    bottomNavigationBar: AppDock(tab),
    body: child,
  );
}

/// How a page comes in.
enum _Move {
  /// From the right, while the page before it moves away a little.
  push(380, 360),

  /// From the bottom, for the camera and the big moments.
  rise(420, 380),

  /// Between the tabs.
  fade(240, 240);

  const _Move(this.open, this.close);

  /// Milliseconds.
  final int open;
  final int close;
}

class _MovingPage extends Page<void> {
  const _MovingPage({
    required LocalKey super.key,
    required this.move,
    required this.child,
  });

  final _Move move;
  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) => _MovingRoute(this);
}

class _MovingRoute extends PageRoute<void> {
  _MovingRoute(_MovingPage page) : super(settings: page);

  static const _pushCurve = Cubic(.25, .8, .25, 1);
  static const _riseCurve = Cubic(.2, .85, .25, 1);
  static const _dropCurve = Cubic(.4, 0, .7, .4);

  _MovingPage get _page => settings as _MovingPage;

  @override
  Duration get transitionDuration => Duration(milliseconds: _page.move.open);

  @override
  Duration get reverseTransitionDuration =>
      Duration(milliseconds: _page.move.close);

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  /// Only another page moves this one. Under a sheet it stays where it is.
  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) {
    if (nextRoute is! _MovingRoute) return false;
    _next = nextRoute._page.move;
    return _next != _Move.fade;
  }

  _Move _next = _Move.push;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => _page.child;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return _behind(secondaryAnimation, switch (_page.move) {
      _Move.push => _slide(
        animation,
        const Offset(1, 0),
        _pushCurve,
        _pushCurve.flipped,
        child,
      ),
      _Move.rise => _slide(
        animation,
        const Offset(0, 1),
        _riseCurve,
        _dropCurve.flipped,
        child,
      ),
      _Move.fade => FadeTransition(
        opacity: animation.drive(CurveTween(curve: Curves.easeOut)),
        child: child,
      ),
    });
  }

  static Widget _slide(
    Animation<double> animation,
    Offset from,
    Curve curve,
    Curve back,
    Widget child,
  ) => AnimatedBuilder(
    animation: animation,
    builder: (_, child) => FractionalTranslation(
      translation: Offset.lerp(
        from,
        Offset.zero,
        (animation.status == AnimationStatus.reverse ? back : curve).transform(
          animation.value,
        ),
      )!,
      child: child,
    ),
    child: child,
  );

  /// The page underneath gets darker, and moves left when the new one comes
  /// from the right.
  Widget _behind(Animation<double> animation, Widget child) => AnimatedBuilder(
    animation: animation,
    builder: (_, child) {
      final pushed = _next == _Move.push;
      final back = animation.status == AnimationStatus.reverse;
      final t = pushed
          ? (back ? _pushCurve.flipped : _pushCurve).transform(animation.value)
          : animation.value;
      return FractionalTranslation(
        translation: Offset(pushed ? -.26 * t : 0, 0),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            color: Color.fromRGBO(0, 0, 0, (pushed ? .3 : .4) * t),
          ),
          child: child,
        ),
      );
    },
    child: child,
  );
}

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/moment_page.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../core/widgets/task_row.dart';
import '../../../router/app_router.dart';
import '../../tasks/bloc/tasks_bloc.dart';
import '../bloc/recap_bloc.dart';
import '../services/recap_service.dart';
import 'recap_shot.dart';

/// A recap: the clips of a task on the whole screen, melting into each other.
class RecapPlayerScreen extends StatefulWidget {
  const RecapPlayerScreen({
    super.key,
    required this.taskId,
    required this.part,
  });

  final String taskId;

  /// See [Recap.part].
  final String part;

  @override
  State<RecapPlayerScreen> createState() => _RecapPlayerScreenState();
}

class _RecapPlayerScreenState extends State<RecapPlayerScreen> {
  /// Found once, so the clips stay the same while they play.
  late final Recap? _recap = () {
    final tasks = context.read<TasksBloc>().state;
    final task = tasks.task(widget.taskId);
    return task == null
        ? null
        : const RecapService().find(task, widget.part, tasks.entries);
  }();

  void _leave() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.recaps);

  @override
  Widget build(BuildContext context) {
    final recap = _recap;
    if (recap == null) {
      return AppPage(
        top: TopBar('', close: true, onBack: _leave),
        children: const [
          Spacer(),
          Center(child: CoachAvatar(Pose.think, belt: Belt.yellow, width: 208)),
          CenteredTitle('No clips yet', 'Film a day to start your recap.'),
          Spacer(),
        ],
      );
    }
    return BlocProvider(
      create: (_) => RecapBloc(clips: recap.clips.length),
      child: BlocSelector<RecapBloc, RecapState, bool>(
        selector: (state) => state.ended,
        builder: (context, ended) => AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 340),
          child: ended
              ? _End(recap, onLeave: _leave)
              : _Player(recap, onLeave: _leave),
        ),
      ),
    );
  }
}

class _Player extends StatefulWidget {
  const _Player(this.recap, {required this.onLeave});

  final Recap recap;
  final VoidCallback onLeave;

  @override
  State<_Player> createState() => _PlayerState();
}

class _PlayerState extends State<_Player>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _fade = AnimationController(
    vsync: this,
    duration: recapFade,
    value: 1,
  )..addStatusListener((_) => setState(() {}));
  final _progress = ValueNotifier<double>(0);

  /// The clip that is melting away.
  int? _before;
  int _now = 0;
  DateTime _touched = DateTime.now();
  bool _hidden = false;

  RecapBloc get _bloc => context.read<RecapBloc>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _fade.dispose();
    _progress.dispose();
    super.dispose();
  }

  /// No sound from a clip while the app is in the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      setState(() => _hidden = state != AppLifecycleState.resumed);

  void _onClip(int to) {
    _progress.value = 0;
    if (to == _now) return;
    _before = _now;
    _now = to;
    if (MediaQuery.disableAnimationsOf(context)) {
      _fade.value = 1;
    } else {
      _fade.forward(from: 0);
    }
  }

  void _onUp(TapUpDetails touch) {
    _bloc.add(const RecapHeld(held: false));
    // A long touch only stopped the clip.
    if (DateTime.now().difference(_touched).inMilliseconds > 260) return;
    final width = MediaQuery.sizeOf(context).width;
    _bloc.add(RecapSkipped(forward: touch.globalPosition.dx > width * .31));
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      backgroundColor: Palette.track,
      body: DefaultTextStyle(
        style: AppText.body.copyWith(color: Palette.milk),
        child: BlocConsumer<RecapBloc, RecapState>(
          listenWhen: (a, b) => a.round != b.round,
          listener: (_, state) => _onClip(state.index),
          builder: (context, state) => Stack(
            fit: StackFit.expand,
            children: [
              ..._shots(state),
              Semantics(
                label:
                    'Clip ${state.index + 1} of ${state.count}. Tap for the next one',
                onTap: () => _bloc.add(const RecapSkipped(forward: true)),
                onScrollRight: () =>
                    _bloc.add(const RecapSkipped(forward: false)),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTapDown: (_) {
                    _touched = DateTime.now();
                    _bloc.add(const RecapHeld(held: true));
                  },
                  onTapUp: _onUp,
                  onTapCancel: () => _bloc.add(const RecapHeld(held: false)),
                ),
              ),
              SafeArea(
                bottom: false,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: _Top(
                    widget.recap,
                    state: state,
                    progress: _progress,
                    onLeave: widget.onLeave,
                  ),
                ),
              ),
              Positioned(
                left: Space.large,
                right: Space.large,
                bottom: Space.under(context),
                child: IgnorePointer(
                  child: _Words(widget.recap, index: state.index),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  /// The clip before, this one and the next one. This one is on top, and the
  /// one it comes from stays behind it, so nothing dark is ever seen.
  List<Widget> _shots(RecapState state) {
    final clips = widget.recap.clips;
    final now = _now;
    final fading = _fade.isAnimating;
    final before = _before;
    final around = {
      if (now > 0) now - 1,
      if (now + 1 < clips.length) now + 1,
      ?before,
    }..remove(now);
    final order = [
      ...around.where((i) => i != before),
      if (before != null && before != now) before,
      now,
    ];
    return [
      for (final i in order)
        FadeTransition(
          key: ValueKey(i),
          opacity: i == now
              ? _fade
              : AlwaysStoppedAnimation(i == before && fading ? 1 : 0),
          child: RecapShot(
            entry: clips[i].entry,
            round: i == now ? state.round : null,
            playing:
                !state.held &&
                !_hidden &&
                (i == now || (i == before && fading)),
            zoomIn: i.isEven,
            isLast: i == clips.length - 1,
            progress: _progress,
            onEnding: () => _bloc.add(RecapClipEnded(i)),
          ),
        ),
    ];
  }
}

/// The bars, whose recap it is, and the close button.
class _Top extends StatelessWidget {
  const _Top(
    this.recap, {
    required this.state,
    required this.progress,
    required this.onLeave,
  });

  final Recap recap;
  final RecapState state;
  final ValueNotifier<double> progress;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final belt = Belt.forDays(
      context.read<TasksBloc>().state.doneDays(recap.task.id),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.large,
        Space.small,
        Space.large,
        0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.medium,
        children: [
          ExcludeSemantics(
            child: SizedBox(
              height: 4,
              child: ValueListenableBuilder(
                valueListenable: progress,
                builder: (_, value, _) => CustomPaint(
                  size: Size.infinite,
                  painter: _Bars(state.count, state.index, value),
                ),
              ),
            ),
          ),
          Row(
            spacing: Space.small,
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: Sizes.touch),
                    padding: const EdgeInsets.only(
                      left: Space.tiny,
                      right: Space.large,
                    ),
                    decoration: const BoxDecoration(
                      color: Palette.overCamera,
                      borderRadius: Corners.round,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: Space.small,
                      children: [
                        TaskPicture(
                          recap.task.icon,
                          belt: belt,
                          size: 40,
                          inside: 34,
                        ),
                        Flexible(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                recap.task.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.detail.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                recap.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.label.copyWith(
                                  color: Palette.mist,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              RoundButton(
                AppIcons.close,
                label: 'Close',
                color: Palette.overCamera,
                iconColor: Palette.milk,
                onTap: onLeave,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One thin bar for each clip. One long bar when there are too many to see.
class _Bars extends CustomPainter {
  const _Bars(this.count, this.index, this.value);

  final int count;
  final int index;
  final double value;

  static const _most = 40;

  @override
  void paint(Canvas canvas, Size size) {
    final many = count > _most;
    final bars = many ? 1 : count;
    final gap = many
        ? 0.0
        : count > 20
        ? 2.0
        : 4.0;
    final width = (size.width - gap * (bars - 1)) / bars;
    final back = Paint()..color = Palette.track.withValues(alpha: .35);
    final front = Paint()..color = AppColors.light.tile;
    for (var i = 0; i < bars; i++) {
      final full = many
          ? (index + value) / count
          : i < index
          ? 1.0
          : i == index
          ? value
          : 0.0;
      RRect bar(double w) => RRect.fromLTRBR(
        i * (width + gap),
        0,
        i * (width + gap) + w,
        size.height,
        Radius.circular(size.height / 2),
      );
      canvas.drawRRect(bar(width), back);
      if (full > 0) canvas.drawRRect(bar(width * full), front);
    }
  }

  @override
  bool shouldRepaint(_Bars old) =>
      old.index != index || old.value != value || old.count != count;
}

/// The day, its date and its note.
class _Words extends StatelessWidget {
  const _Words(this.recap, {required this.index});

  final Recap recap;
  final int index;

  @override
  Widget build(BuildContext context) {
    final clip = recap.clips[index];
    final note = clip.entry.note;
    final slow = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : recapFade;
    Widget dark(
      Widget child, {
      double x = Space.medium,
      double y = Space.tiny,
    }) => Container(
      padding: EdgeInsets.symmetric(horizontal: x, vertical: y),
      decoration: BoxDecoration(
        color: Palette.track.withValues(alpha: .72),
        borderRadius: Corners.card,
      ),
      child: child,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Space.small,
      children: [
        if (index == 0)
          RiseIn(
            child: dark(
              Text(recap.title, style: AppText.title),
              x: Space.bigCard,
              y: Space.medium,
            ),
          ),
        AnimatedContainer(
          duration: slow,
          padding: const EdgeInsets.symmetric(
            horizontal: Space.bigCard,
            vertical: Space.small,
          ),
          decoration: BoxDecoration(
            color: clip.belt.color,
            borderRadius: Corners.round,
          ),
          child: AnimatedDefaultTextStyle(
            duration: slow,
            style: AppText.title.copyWith(
              color: clip.belt.isDark ? Palette.milk : Palette.ink,
            ),
            child: Text('Day ${withComma(clip.dayNumber)}'),
          ),
        ),
        if (note.isNotEmpty)
          dark(
            Text(
              '“$note”',
              style: AppText.body.copyWith(fontWeight: FontWeight.w500),
            ),
            x: Space.large,
            y: Space.small,
          ),
        dark(Text(longDate(clip.entry.day), style: AppText.detail)),
      ],
    );
  }
}

class _End extends StatelessWidget {
  const _End(this.recap, {required this.onLeave});

  final Recap recap;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final last = recap.clips.last;
    final belt = last.belt;
    final front = belt.isDark ? Palette.milk : Palette.ink;
    final back = belt.isDark ? Palette.ink : Palette.milk;
    return AppPage(
      color: belt.color,
      textColor: front,
      top: SizedBox(
        height: Sizes.topBar,
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: Space.tiny),
            child: RoundButton(
              AppIcons.close,
              label: 'Close',
              iconColor: front,
              onTap: onLeave,
            ),
          ),
        ),
      ),
      buttons: [
        PillButton(
          'Watch again',
          color: front,
          textColor: back,
          onTap: () => context.read<RecapBloc>().add(const RecapRestarted()),
        ),
      ],
      gap: 0,
      children: [
        const Spacer(),
        Center(child: CoachAvatar(Pose.party, belt: belt, width: 280)),
        const SizedBox(height: Space.section),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('Day ${withComma(last.dayNumber)}', style: AppText.big),
        ),
        const SizedBox(height: Space.tiny),
        Text(
          '${recap.task.name}, ${clipsText(recap)}',
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(fontWeight: FontWeight.w500),
        ),
        const Spacer(),
      ],
    );
  }
}

/// "49 clips"
String clipsText(Recap recap) => '${withComma(recap.clips.length)} clips';

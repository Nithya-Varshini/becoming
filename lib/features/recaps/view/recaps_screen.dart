import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/clip_view.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/link_card.dart';
import '../../../core/widgets/moment_page.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/progress_line.dart';
import '../../../core/widgets/screen.dart';
import '../../../core/widgets/task_row.dart';
import '../../../router/app_router.dart';
import '../../tasks/bloc/tasks_bloc.dart';
import '../services/recap_service.dart';
import 'recap_player_screen.dart';

/// The last seven days of each task, the older recaps, and what opens next.
class RecapsScreen extends StatelessWidget {
  const RecapsScreen({super.key});

  static const _service = RecapService();

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    final recent = [
      for (final t in tasks.tasks) ?_service.recentOf(t, tasks.entries),
    ];
    final past = _service.past(tasks.tasks, tasks.entries);
    final closed = [
      for (final t in tasks.active) ?_service.closed(t, tasks.entries),
    ];
    final none = recent.isEmpty && past.isEmpty;
    void play(Recap r) => context.push(AppRoutes.recap(r.task.id, r.part));
    Belt beltOf(Recap r) => Belt.forDays(tasks.doneDays(r.task.id));

    return AppPage(
      top: TitleBar(
        'Recaps',
        trailing: StreakChip(
          tasks.streak,
          onTap: () => context.push(AppRoutes.streak),
        ),
      ),
      gap: Space.section,
      children: [
        if (none) ..._nothingYet(closed),
        if (recent.isNotEmpty)
          Section(
            'Recent',
            gap: Space.medium,
            children: [
              SizedBox(
                height: _RecentCard.height,
                child: OverflowBox(
                  // To both edges of the screen while it scrolls.
                  maxWidth: MediaQuery.sizeOf(context).width,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const _SnapPhysics(
                      _RecentCard.width + Space.medium,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.large,
                    ),
                    itemCount: recent.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: Space.medium),
                    itemBuilder: (_, i) => _RecentCard(
                      recent[i],
                      belt: beltOf(recent[i]),
                      onTap: () => play(recent[i]),
                    ),
                  ),
                ),
              ),
            ],
          ),
        if (past.isNotEmpty)
          Section(
            'Past',
            children: [
              for (final r in past)
                _PastRow(r, belt: beltOf(r), onTap: () => play(r)),
            ],
          ),
        if (!none && closed.isNotEmpty)
          Section(
            'Not open yet',
            children: [for (final c in closed.take(2)) _ClosedRow(c)],
          ),
      ],
    );
  }

  /// Before the first recap: what it needs, and how far the best task is.
  List<Widget> _nothingYet(List<ClosedRecap> closed) {
    int score(ClosedRecap c) =>
        c.daysDone.clamp(0, RecapService.week) +
        c.filmed.clamp(0, RecapService.fewest);
    final best = closed.isEmpty
        ? null
        : closed.reduce((a, b) => score(b) > score(a) ? b : a);
    final days = (best?.daysDone ?? 0).clamp(0, RecapService.week);
    final filmed = (best?.filmed ?? 0).clamp(0, RecapService.fewest);
    return [
      const Center(
        child: CoachAvatar(Pose.dance, belt: Belt.yellow, width: 208),
      ),
      const CenteredTitle(
        'Your first recap opens after day 7',
        'Do a task for 7 days and film at least 2 of them. Your coach turns them into a video.',
      ),
      Panel(
        child: Column(
          spacing: Space.section,
          children: [
            _Goal('Days done', days, RecapService.week, 'days'),
            _Goal('Filmed', filmed, RecapService.fewest, 'clips'),
          ],
        ),
      ),
    ];
  }
}

/// Stops with a card at the left side of the page.
class _SnapPhysics extends ScrollPhysics {
  const _SnapPhysics(this.step, {super.parent});

  final double step;

  @override
  _SnapPhysics applyTo(ScrollPhysics? ancestor) =>
      _SnapPhysics(step, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if (position.outOfRange) {
      return super.createBallisticSimulation(position, velocity);
    }
    final now = position.pixels / step;
    final to =
        (velocity.abs() < toleranceFor(position).velocity
            ? now.roundToDouble()
            : velocity > 0
            ? now.ceilToDouble()
            : now.floorToDouble()) *
        step;
    final target = to.clamp(position.minScrollExtent, position.maxScrollExtent);
    if ((target - position.pixels).abs() < toleranceFor(position).distance) {
      return null;
    }
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: toleranceFor(position),
    );
  }
}

class _RecentCard extends StatelessWidget {
  const _RecentCard(this.recap, {required this.belt, required this.onTap});

  static const double width = 216;
  static const double height = 304;

  final Recap recap;
  final Belt belt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    label: 'Watch ${recap.task.name}, ${recap.title}',
    onTap: onTap,
    child: ClipRRect(
      borderRadius: Corners.card,
      child: SizedBox(
        width: width,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipThumb(recap.clips.last.entry.thumb, radius: 0),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(
                  Space.large,
                  Space.medium,
                  Space.large,
                  Space.large,
                ),
                color: Palette.track.withValues(alpha: .78),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recap.task.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.name.copyWith(color: Palette.milk),
                    ),
                    Text(
                      '${recap.title}, ${clipsText(recap)}',
                      style: AppText.label.copyWith(
                        color: Palette.mist,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: Space.medium,
              top: Space.medium,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: Palette.milk,
                  shape: BoxShape.circle,
                ),
                child: TaskPicture(
                  recap.task.icon,
                  belt: belt,
                  size: 40,
                  inside: 34,
                ),
              ),
            ),
            Positioned(
              right: Space.medium,
              top: Space.medium,
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Palette.milk,
                  shape: BoxShape.circle,
                ),
                child: const PlayMark(size: 18, color: Palette.ink),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _PastRow extends StatelessWidget {
  const _PastRow(this.recap, {required this.belt, required this.onTap});

  final Recap recap;
  final Belt belt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      child: _Row(
        color: c.tile,
        picture: TaskPicture(recap.task.icon, belt: belt),
        text: NameAndDetail(
          recap.task.name,
          '${recap.title}, ${clipsText(recap)}',
        ),
        end: Container(
          width: Sizes.touch,
          height: Sizes.touch,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: c.dock, shape: BoxShape.circle),
          child: const AppIcon(AppIcons.play),
        ),
      ),
    );
  }
}

class _ClosedRow extends StatelessWidget {
  const _ClosedRow(this.closed);

  final ClosedRecap closed;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Dashes(context.colors.line),
    child: _Row(
      picture: Opacity(
        opacity: .6,
        child: Container(
          width: Sizes.picture,
          height: Sizes.picture,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.colors.dock,
            shape: BoxShape.circle,
          ),
          child: SmallAvatar(
            closed.task.icon,
            belt: Belt.forDays(closed.daysDone),
            size: Sizes.pictureInside,
          ),
        ),
      ),
      text: Opacity(
        opacity: .8,
        child: NameAndDetail(closed.task.name, closed.why),
      ),
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({required this.picture, required this.text, this.end, this.color});

  final Widget picture;
  final Widget text;
  final Widget? end;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: Sizes.row),
    padding: const EdgeInsets.symmetric(
      horizontal: Space.large,
      vertical: Space.medium,
    ),
    decoration: BoxDecoration(color: color, borderRadius: Corners.card),
    child: Row(
      spacing: Space.medium,
      children: [
        picture,
        Expanded(child: text),
        ?end,
      ],
    ),
  );
}

/// The dashed edge of a recap that isn't open yet.
class _Dashes extends CustomPainter {
  const _Dashes(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = Path()
      ..addRRect(Corners.card.toRRect(Offset.zero & size).deflate(1));
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final metric in edge.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += 10) {
        canvas.drawPath(metric.extractPath(at, at + 6), line);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => old.color != color;
}

class _Goal extends StatelessWidget {
  const _Goal(this.label, this.now, this.goal, this.unit);

  final String label;
  final int now;
  final int goal;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final text = '$now of $goal $unit';
    return Column(
      spacing: Space.small,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: AppText.name)),
            Text(
              text,
              style: AppText.detail.copyWith(color: context.colors.sub),
            ),
          ],
        ),
        ProgressLine(
          // Always a bit to see.
          (now / goal).clamp(.04, 1),
          color: Belt.yellow.color,
          label: '$label, $text',
        ),
      ],
    );
  }
}

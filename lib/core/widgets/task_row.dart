import 'package:material_ui/material_ui.dart';

import '../belts.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import 'app_icon.dart';
import 'coach_avatar.dart';
import 'pressable.dart';

/// The avatar of a task in a circle, in the colour of the task's belt.
class TaskPicture extends StatelessWidget {
  const TaskPicture(
    this.picture, {
    super.key,
    required this.belt,
    this.size = Sizes.picture,
    this.inside = Sizes.pictureInside,
  });

  final String picture;
  final Belt belt;
  final double size;

  /// The size of the avatar in the circle.
  final double inside;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: belt.color, shape: BoxShape.circle),
    child: SmallAvatar(picture, belt: belt, size: inside),
  );
}

/// A task on Today. The whole row is one button, and it only ticks the task.
class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.name,
    required this.detail,
    required this.picture,
    required this.belt,
    required this.done,
    required this.onTap,
  });

  final String name;

  /// "Day 12/100"
  final String detail;
  final String picture;
  final Belt belt;
  final bool done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      label: '$name, $detail. ${done ? 'Done' : 'Mark as done'}',
      selected: done,
      child: Container(
        constraints: const BoxConstraints(minHeight: Sizes.row),
        padding: const EdgeInsets.fromLTRB(
          Space.medium,
          Space.small,
          Space.bigCard,
          Space.small,
        ),
        decoration: BoxDecoration(color: c.tile, borderRadius: Corners.card),
        child: Row(
          spacing: Space.medium,
          children: [
            TaskPicture(picture, belt: belt),
            Expanded(child: NameAndDetail(name, detail)),
            TickMark(done: done),
          ],
        ),
      ),
    );
  }
}

/// A name with a smaller line below it.
class NameAndDetail extends StatelessWidget {
  const NameAndDetail(this.name, this.detail, {super.key});

  final String name;
  final String detail;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.name.copyWith(color: context.colors.text),
      ),
      Text(detail, style: AppText.detail.copyWith(color: context.colors.sub)),
    ],
  );
}

/// The round tick. What it stands in is the button.
class TickMark extends StatelessWidget {
  const TickMark({super.key, required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 200),
    width: Sizes.tick,
    height: Sizes.tick,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: done ? Belt.yellow.color : Belt.yellow.color.withValues(alpha: 0),
      border: Border.all(
        color: done ? Belt.yellow.color : context.colors.ring,
        width: 2,
      ),
    ),
    child: AnimatedScale(
      scale: done ? 1 : 0,
      duration: Duration(milliseconds: done ? 450 : 0),
      curve: const Cubic(.3, 1.6, .5, 1),
      child: const AppIcon(
        AppIcons.check,
        size: 20,
        width: 3,
        color: Palette.ink,
      ),
    ),
  );
}

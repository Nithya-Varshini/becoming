import 'package:material_ui/material_ui.dart';

import '../../data/models/task.dart';
import '../belts.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import 'coach_avatar.dart';
import 'pressable.dart';

/// The eight avatars a task can have.
class AvatarGrid extends StatelessWidget {
  const AvatarGrid({
    super.key,
    required this.selected,
    required this.onPicked,
    this.belt = Belt.white,
  });

  final String selected;
  final ValueChanged<String> onPicked;
  final Belt belt;

  static const _columns = 4;

  @override
  Widget build(BuildContext context) => Column(
    spacing: Space.medium,
    children: [
      for (var row = 0; row < taskIcons.length; row += _columns)
        Row(
          spacing: Space.medium,
          children: [
            for (final icon in taskIcons.skip(row).take(_columns))
              Expanded(child: Center(child: _avatar(context, icon))),
          ],
        ),
    ],
  );

  Widget _avatar(BuildContext context, String icon) => Pressable(
    onTap: () => onPicked(icon),
    label: 'Picture: $icon',
    selected: icon == selected,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 80),
      child: AspectRatio(
        aspectRatio: 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: icon == selected ? Belt.yellow.color : context.colors.dock,
          ),
          child: SmallAvatar(icon, belt: belt, size: 64),
        ),
      ),
    ),
  );
}

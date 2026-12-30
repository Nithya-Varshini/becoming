import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';

/// All avatars, to check them on a phone. Only in debug builds.
class AvatarsScreen extends StatefulWidget {
  const AvatarsScreen({super.key});

  @override
  State<AvatarsScreen> createState() => _AvatarsScreenState();
}

class _AvatarsScreenState extends State<AvatarsScreen> {
  Belt _belt = Belt.white;
  bool _dark = false;

  @override
  Widget build(BuildContext context) => Screen(
    children: [
      TopBar(
        'Avatars',
        onBack: () => context.pop(),
        trailing: [
          Switch(value: _dark, onChanged: (v) => setState(() => _dark = v)),
        ],
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final belt in Belt.values)
            Pressable(
              onTap: () => setState(() => _belt = belt),
              label: belt.label,
              selected: belt == _belt,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: belt.color,
                  border: Border.all(
                    color: belt == _belt ? Palette.blue : context.colors.line,
                    width: 3,
                  ),
                ),
              ),
            ),
        ],
      ),
      Rows(
        children: [
          for (final pose in Pose.values)
            _AvatarCard(pose: pose, belt: _belt, dark: _dark),
        ],
      ),
    ],
  );
}

class _AvatarCard extends StatefulWidget {
  const _AvatarCard({required this.pose, required this.belt, required this.dark});

  final Pose pose;
  final Belt belt;
  final bool dark;

  @override
  State<_AvatarCard> createState() => _AvatarCardState();
}

class _AvatarCardState extends State<_AvatarCard> {
  int _shown = 0;

  @override
  Widget build(BuildContext context) => Panel(
    // A new key makes it appear again.
    onTap: () => setState(() => _shown++),
    color: widget.dark ? Palette.night : Belt.yellow.color,
    textColor: widget.dark ? Palette.milk : Palette.ink,
    padding: const EdgeInsets.fromLTRB(8, 20, 8, 12),
    child: Column(
      children: [
        SizedBox(
          height: 150,
          child: Center(
            child: CoachAvatar(
              widget.pose,
              key: ValueKey(_shown),
              belt: widget.belt,
              width: 140 * AvatarSpec.of(widget.pose).ratio.clamp(0.0, 1.0),
              onDark: widget.dark,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(widget.pose.id, style: body(15, weight: FontWeight.w500)),
      ],
    ),
  );
}

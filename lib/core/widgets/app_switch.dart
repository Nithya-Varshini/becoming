import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';

/// On or off. What it stands in is the button.
class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 52,
      height: 32,
      padding: const EdgeInsets.all(Space.tiny),
      alignment: on ? Alignment.centerRight : Alignment.centerLeft,
      decoration: BoxDecoration(
        color: on ? c.on : c.ring,
        borderRadius: Corners.round,
      ),
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: on ? c.onText : AppColors.light.tile,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// One of a few choices is taken: a ring with a dot in it.
class ChoiceMark extends StatelessWidget {
  const ChoiceMark({super.key, required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: Sizes.icon,
      height: Sizes.icon,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: c.ring, width: 2),
      ),
      child: AnimatedScale(
        scale: on ? 1 : 0,
        duration: const Duration(milliseconds: 180),
        child: Container(
          width: Space.medium,
          height: Space.medium,
          decoration: BoxDecoration(color: c.text, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

/// One of a few choices under each other. The chosen one has a dark edge.
class ChoiceBox extends StatelessWidget {
  const ChoiceBox({super.key, required this.on, required this.child});

  final bool on;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      constraints: const BoxConstraints(minHeight: Sizes.row),
      padding: const EdgeInsets.symmetric(
        horizontal: Space.large,
        vertical: Space.small,
      ),
      decoration: BoxDecoration(
        color: c.tile,
        borderRadius: Corners.card,
        border: Border.all(color: on ? c.text : c.tile, width: 2),
      ),
      child: Row(
        spacing: Space.medium,
        children: [
          Expanded(child: child),
          ChoiceMark(on: on),
        ],
      ),
    );
  }
}

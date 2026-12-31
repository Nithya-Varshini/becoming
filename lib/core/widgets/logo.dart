import 'package:material_ui/material_ui.dart';

import '../belts.dart';
import '../theme/app_sizes.dart';

/// The coach looking over the edge, on yellow.
class Logo extends StatelessWidget {
  const Logo({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * .225),
    child: ColoredBox(
      color: Belt.yellow.color,
      child: Image.asset(
        'assets/avatars/logo.webp',
        width: size,
        height: size,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      ),
    ),
  );
}

/// The logo with the name next to it.
class LogoAndName extends StatelessWidget {
  const LogoAndName({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: Space.medium,
    children: [
      const Logo(),
      Text(
        'Becoming',
        style: AppText.section.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}

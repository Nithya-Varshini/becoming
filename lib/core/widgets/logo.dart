import 'package:material_ui/material_ui.dart';

import '../theme/app_sizes.dart';

/// The face of the coach, on yellow. Drawn in tool/logo.svg.
class Logo extends StatelessWidget {
  const Logo({super.key, this.size = 40});

  /// Also in tool/res/values/becoming_colors.xml.
  static const ground = Color(0xFFF2C84B);
  static const picture = AssetImage('assets/avatars/logo.png');

  /// The round corners, as a part of the size.
  static const corner = .225;

  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * corner),
    child: ColoredBox(
      color: ground,
      child: Image(
        image: picture,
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

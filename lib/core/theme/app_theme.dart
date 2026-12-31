import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_sizes.dart';

const _font = AppText.font;

ThemeData appTheme({required bool dark}) {
  final c = dark ? AppColors.dark : AppColors.light;
  final base = ThemeData(
    brightness: dark ? Brightness.dark : Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF62B0B8),
      brightness: dark ? Brightness.dark : Brightness.light,
    ),
    fontFamily: _font,
    scaffoldBackgroundColor: c.ground,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    extensions: [c],
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: c.text, displayColor: c.text),
  );
}

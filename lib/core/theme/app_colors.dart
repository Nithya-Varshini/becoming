import 'package:material_ui/material_ui.dart';

/// Colours that never change with dark or light mode.
abstract final class Palette {
  static const ink = Color(0xFF12191A);
  static const milk = Color(0xFFF6EFE2);
  static const sand = Color(0xFFE4DAC8);
  static const track = Color(0xFF0A1416);
  static const chip = Color(0xFF1B3034);
  static const night = Color(0xFF24454C);
  static const slate = Color(0xFF33474A);
  static const greyFlame = Color(0xFF6B8486);
  static const greyFlameCore = Color(0xFF3E5659);
  static const muted = Color(0xFFA9BCBC);
  static const mist = Color(0xFFC6D2D1);
  static const blue = Color(0xFF3D8BE8);
  static const flameCore = Color(0xFFFFF1BE);
}

/// Colours that follow dark or light mode.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.ground,
    required this.text,
    required this.sub,
    required this.tile,
    required this.line,
    required this.dock,
    required this.on,
    required this.onText,
    required this.soft,
  });

  static const dark = AppColors(
    ground: Color(0xFF0E1F22),
    text: Palette.milk,
    sub: Color(0xFFA9BCBC),
    tile: Color(0xFF1B3034),
    line: Color(0xFF2C464A),
    dock: Color(0xFF2A4347),
    on: Palette.milk,
    onText: Palette.ink,
    soft: Color(0xFF2A4347),
  );

  static const light = AppColors(
    ground: Color(0xFFE9E5DB),
    text: Palette.ink,
    sub: Color(0xFF535E5E),
    tile: Color(0xFFFFFFFF),
    line: Color(0xFFD9D3C6),
    dock: Palette.ink,
    on: Palette.ink,
    onText: Palette.milk,
    soft: Color(0xFFE4DAC8),
  );

  final Color ground;
  final Color text;
  final Color sub;
  final Color tile;
  final Color line;
  final Color dock;

  /// The main button, and the text on it.
  final Color on;
  final Color onText;

  /// A quiet button.
  final Color soft;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      ground: mix(ground, other.ground),
      text: mix(text, other.text),
      sub: mix(sub, other.sub),
      tile: mix(tile, other.tile),
      line: mix(line, other.line),
      dock: mix(dock, other.dock),
      on: mix(on, other.on),
      onText: mix(onText, other.onText),
      soft: mix(soft, other.soft),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

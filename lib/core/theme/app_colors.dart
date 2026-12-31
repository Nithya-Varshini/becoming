import 'package:material_ui/material_ui.dart';

/// Colours that never change with dark or light mode.
abstract final class Palette {
  static const ink = Color(0xFF12191A);
  static const milk = Color(0xFFF6EFE2);
  static const track = Color(0xFF0A1416);
  static const night = Color(0xFF24454C);

  /// The sky over the hills at night.
  static const nightSky = Color(0xFF3A6F8F);
  static const slate = Color(0xFF33474A);
  static const greyFlame = Color(0xFF6B8486);
  static const greyFlameCore = Color(0xFF3E5659);
  static const muted = Color(0xFFA9BCBC);
  static const mist = Color(0xFFC6D2D1);
  static const blue = Color(0xFF3D8BE8);

  /// The button that starts filming.
  static const record = Color(0xFFE4574B);

  /// Behind buttons and words on top of the camera picture.
  static const overCamera = Color(0x990A1416);
  static const flameCore = Color(0xFFFFF1BE);

  /// Behind a sheet.
  static const shade = Color(0x8C0A1416);

  /// The edge of a white bar on a light card.
  static const whiteEdge = Color(0xFF7D8A8A);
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
    required this.ring,
    required this.track,
  });

  static const dark = AppColors(
    ground: Color(0xFF0B191C),
    text: Palette.milk,
    sub: Color(0xFFB4C5C5),
    tile: Color(0xFF24444A),
    line: Color(0xFF3F6268),
    dock: Color(0xFF33565C),
    on: Palette.milk,
    onText: Palette.ink,
    ring: Color(0xFF8AA3A5),
    track: Color(0xFF0A1416),
  );

  static const light = AppColors(
    ground: Color(0xFFF6F1E7),
    text: Palette.ink,
    sub: Color(0xFF535E5E),
    tile: Color(0xFFFFFFFF),
    line: Color(0xFFE8E1D2),
    dock: Color(0xFFECE5D6),
    on: Palette.ink,
    onText: Palette.milk,
    ring: Color(0xFF8A9695),
    track: Color(0xFFE4DCCB),
  );

  final Color ground;
  final Color text;
  final Color sub;
  final Color tile;
  final Color line;

  /// A light button.
  final Color dock;

  /// The main button, and the text on it.
  final Color on;
  final Color onText;

  /// Empty circles.
  final Color ring;

  /// The empty part of a bar.
  final Color track;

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
      ring: mix(ring, other.ring),
      track: mix(track, other.track),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

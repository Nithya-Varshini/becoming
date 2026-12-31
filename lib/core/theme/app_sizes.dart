import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Every space, size, corner and text style in the app. Screens use these
/// names and never type the numbers.
abstract final class Space {
  /// A title and its line.
  static const double tiny = 4;

  /// Rows in a list.
  static const double small = 8;

  /// A picture and its text.
  static const double medium = 12;

  /// The sides of the screen, inside cards, and cards that belong together.
  static const double large = 16;

  /// Inside the big coloured cards.
  static const double bigCard = 20;

  /// Sections.
  static const double section = 24;

  /// Under the last button.
  static const double bottom = 32;
  static const double huge = 48;

  /// Under the last button, or the phone's own bar if that is larger.
  static double under(BuildContext context) =>
      math.max(bottom, MediaQuery.viewPaddingOf(context).bottom);
}

abstract final class Corners {
  static const double cardRadius = 24;
  static const card = BorderRadius.all(Radius.circular(cardRadius));

  /// Fields, and pictures inside a card.
  static const inner = BorderRadius.all(Radius.circular(16));
  static const sheet = BorderRadius.vertical(top: Radius.circular(32));

  /// Buttons.
  static const round = BorderRadius.all(Radius.circular(999));
}

abstract final class Sizes {
  /// The smallest thing that can be tapped.
  static const double touch = 48;
  static const double button = 56;
  static const double smallButton = 48;
  static const double row = 72;
  static const double topBar = 56;
  static const double bottomBar = 80;

  /// The yellow pill behind the open tab.
  static const tabPill = Size(64, 32);

  /// A picture in a row, and the avatar inside its circle.
  static const double picture = 48;
  static const double pictureInside = 40;
  static const double tick = 32;
  static const double icon = 24;

  /// Bars that show how far something is.
  static const double progress = 8;
  static const sheetHandle = Size(40, 4);

  /// The box the coach stands in, next to a speech bubble.
  static const double coachBox = 104;

  /// The widest a speech bubble above the coach gets.
  static const double bubble = 326;
}

/// The six text styles. The colour comes from what is around the text.
abstract final class AppText {
  static const font = 'SchibstedGrotesk';

  /// Big moments, like "Day 12, done".
  static final big = _style(48, 52, FontWeight.w700, -.04);

  /// The one title of a screen.
  static final title = _style(32, 40, FontWeight.w700, -.03);
  static final section = _style(20, 28, FontWeight.w600, -.02);

  /// Names and buttons.
  static final name = _style(17, 24, FontWeight.w600);
  static final body = _style(17, 24, FontWeight.w400);
  static final detail = _style(15, 20, FontWeight.w400);
  static final label = _style(13, 16, FontWeight.w500);

  static TextStyle _style(
    double size,
    double line,
    FontWeight weight, [
    double spacing = 0,
  ]) => TextStyle(
    fontFamily: font,
    fontSize: size,
    height: line / size,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: weight,
    letterSpacing: size * spacing,
  );
}

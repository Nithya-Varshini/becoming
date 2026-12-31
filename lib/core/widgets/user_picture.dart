import 'package:material_ui/material_ui.dart';

import '../belts.dart';
import '../theme/app_colors.dart';

/// The six pictures the user can choose from.
enum Face {
  thumbs(Color(0xFFF7CD52)),
  happy(Color(0xFF62B0B8)),
  wink(Color(0xFFF0934A)),
  love(Color(0xFFF6EFE2)),
  think(Color(0xFF8CC9CF)),
  excited(Color(0xFFFFE08A));

  const Face(this.color);

  /// The face with this name, or the first one.
  static Face named(String name) =>
      values.firstWhere((f) => f.name == name, orElse: () => thumbs);

  /// Behind the face.
  final Color color;

  String get asset => 'assets/avatars/face_$name.webp';
}

/// The user's picture. The ring around it is their highest belt.
class UserPicture extends StatelessWidget {
  const UserPicture(
    this.face, {
    super.key,
    required this.belt,
    required this.size,
    this.ring = 2,
  });

  final Face face;
  final Belt belt;
  final double size;
  final double ring;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    // A thin dark line, so that every belt can be seen on every page.
    padding: const EdgeInsets.all(1),
    decoration: const BoxDecoration(color: Palette.ink, shape: BoxShape.circle),
    child: Container(
      padding: EdgeInsets.all(ring),
      decoration: BoxDecoration(color: belt.color, shape: BoxShape.circle),
      child: ClipOval(
        child: ColoredBox(
          color: face.color,
          child: Image.asset(
            face.asset,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
          ),
        ),
      ),
    ),
  );
}

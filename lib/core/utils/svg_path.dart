import 'dart:ui';

final _cache = <String, Path>{};

/// Turns the text of an SVG path into a Flutter [Path]. It knows the commands
/// that the app's icons use: M, L, H, V, C, S, A and Z.
Path svgPath(String data) => _cache.putIfAbsent(data, () => _parse(data));

final _tokens = RegExp(r'[MmLlHhVvCcSsAaZz]|[+-]?(?:\d+\.?\d*|\.\d+)');
final _isCommand = RegExp(r'^[A-Za-z]$');

Path _parse(String data) {
  final parts = _tokens.allMatches(data).map((m) => m[0]!).toList();
  final path = Path();
  var i = 0;
  var command = '';
  var x = 0.0, y = 0.0, startX = 0.0, startY = 0.0;
  // How far the last curve's second handle was from its end, for S.
  var handleX = 0.0, handleY = 0.0;

  double number() => double.parse(parts[i++]);

  while (i < parts.length) {
    if (_isCommand.hasMatch(parts[i])) {
      command = parts[i++];
      if (command == 'Z' || command == 'z') {
        path.close();
        x = startX;
        y = startY;
        continue;
      }
    }
    final relative = command == command.toLowerCase();
    final dx = relative ? x : 0.0;
    final dy = relative ? y : 0.0;

    switch (command.toUpperCase()) {
      case 'M':
        x = number() + dx;
        y = number() + dy;
        path.moveTo(x, y);
        startX = x;
        startY = y;
        // More numbers after a move are lines.
        command = relative ? 'l' : 'L';
      case 'L':
        x = number() + dx;
        y = number() + dy;
        path.lineTo(x, y);
      case 'H':
        x = number() + dx;
        path.lineTo(x, y);
      case 'V':
        y = number() + dy;
        path.lineTo(x, y);
      case 'C':
        final x1 = number() + dx, y1 = number() + dy;
        final x2 = number() + dx, y2 = number() + dy;
        x = number() + dx;
        y = number() + dy;
        path.cubicTo(x1, y1, x2, y2, x, y);
        handleX = x - x2;
        handleY = y - y2;
      case 'S':
        // Goes on smoothly from the curve before it.
        final x1 = x + handleX, y1 = y + handleY;
        final x2 = number() + dx, y2 = number() + dy;
        x = number() + dx;
        y = number() + dy;
        path.cubicTo(x1, y1, x2, y2, x, y);
        handleX = x - x2;
        handleY = y - y2;
      case 'A':
        final rx = number(), ry = number();
        final rotation = number();
        final large = number() != 0, sweep = number() != 0;
        x = number() + dx;
        y = number() + dy;
        path.arcToPoint(
          Offset(x, y),
          radius: Radius.elliptical(rx, ry),
          rotation: rotation,
          largeArc: large,
          clockwise: sweep,
        );
      default:
        throw FormatException('Unknown path command "$command"', data);
    }
  }
  return path;
}

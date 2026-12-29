import 'package:becoming/core/belts.dart';
import 'package:becoming/core/utils/svg_path.dart';
import 'package:becoming/core/widgets/app_icon.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('belts change on the right days', () {
    expect(Belt.forDays(0), Belt.white);
    expect(Belt.forDays(6), Belt.white);
    expect(Belt.forDays(7), Belt.yellow);
    expect(Belt.forDays(99), Belt.orange);
    expect(Belt.forDays(100), Belt.teal);
    expect(Belt.forDays(1000), Belt.black);
    expect(Belt.progress(12), closeTo(5 / 23, .001));
  });

  test('every task picture can be drawn', () {
    for (final path in taskIconPaths.values) {
      final box = svgPath(path).getBounds();
      expect(box.width, greaterThan(10));
      expect(box.right, lessThanOrEqualTo(48));
    }
  });
}

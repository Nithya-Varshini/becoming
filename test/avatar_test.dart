import 'dart:io';

import 'package:becoming/core/avatar/avatar_moves.dart';
import 'package:becoming/core/avatar/avatar_spec.dart';
import 'package:becoming/core/belts.dart';
import 'package:becoming/core/widgets/coach_avatar.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(AvatarSpec.load);

  test('every avatar has its pictures and known movements', () {
    for (final pose in Pose.values) {
      final spec = AvatarSpec.of(pose);
      expect(avatarMoves, contains(spec.bodyMove));
      for (final belt in Belt.values) {
        for (final part in spec.partsWith(belt)) {
          expect(File(part.asset).existsSync(), isTrue, reason: part.file);
          expect(avatarMoves, contains(part.move));
        }
      }
    }
  });

  test('movements follow their moments and loop', () {
    final hop = avatarMoves['hop']!;
    expect(hop.frameAt(1.15 * .5).y, closeTo(-.08, .0001));
    expect(hop.frameAt(1.15 * 3.5).y, closeTo(-.08, .0001));

    // Every second loop runs backwards, so there is no jump.
    final headband = avatarMoves['tl']!;
    expect(headband.frameAt(1.499).turn, closeTo(5, .01));
    expect(headband.frameAt(1.501).turn, closeTo(5, .01));
    expect(headband.frameAt(3).turn, closeTo(-3, .01));

    final eyelids = avatarMoves['lid']!;
    expect(eyelids.opacityAt(1), 0);
    expect(eyelids.opacityAt(4.4 * .95), 1);

    final line = avatarMoves['line']!;
    expect(line.opacityAt(1.3 * .5), 1);
    expect(line.opacityAt(1.3 * .6), .15);
  });

  Future<void> show(WidgetTester tester, {bool calm = false}) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(disableAnimations: calm),
          child: const SingleChildScrollView(
            child: Column(
              children: [
                CoachAvatar(Pose.wave, belt: Belt.teal, width: 200),
                SizedBox(height: 3000),
              ],
            ),
          ),
        ),
      ),
    );
    // Pictures only load outside the test's own clock.
    await tester.runAsync(
      () => CoachAvatar.precache(
        tester.element(find.byType(CoachAvatar)),
        Pose.wave,
        Belt.teal,
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('an avatar stops when it is scrolled away', (tester) async {
    await show(tester);
    expect(tester.hasRunningAnimations, isTrue);

    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    position.jumpTo(2000);
    await tester.pump();
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);

    position.jumpTo(0);
    await tester.pump();
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('an avatar is still when animations are off', (tester) async {
    await show(tester, calm: true);
    expect(tester.hasRunningAnimations, isFalse);
  });
}

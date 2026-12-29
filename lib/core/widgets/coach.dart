import 'package:material_ui/material_ui.dart';

import '../belts.dart';

enum Mood { ready, happy, calm, wink, surprised, thinking, sleeping }

/// The coach, wearing a belt.
class Coach extends StatelessWidget {
  const Coach(this.mood, {super.key, required this.belt, required this.width});

  final Mood mood;
  final Belt belt;
  final double width;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/coach/${mood.name}_${belt.name}.webp',
    width: width,
    height: width * 527 / 500,
    fit: BoxFit.contain,
    gaplessPlayback: true,
    excludeFromSemantics: true,
  );
}

/// The coach's face in a circle.
class CoachHead extends StatelessWidget {
  const CoachHead({super.key, this.size = 46});

  final double size;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: Container(
      width: size,
      height: size,
      color: Belt.yellow.color,
      child: OverflowBox(
        alignment: Alignment.topLeft,
        maxWidth: size * 1.2,
        maxHeight: size * 1.2,
        child: Padding(
          padding: EdgeInsets.only(top: size * .2),
          child: Image.asset(
            'assets/coach/head.webp',
            width: size * 1.18,
            excludeFromSemantics: true,
          ),
        ),
      ),
    ),
  );
}

/// The other pictures: tired, peek, sign and sign_yellow.
class CoachPicture extends StatelessWidget {
  const CoachPicture(this.name, {super.key, required this.width, required this.ratio});

  const CoachPicture.tired({super.key, required this.width})
    : name = 'tired',
      ratio = 488 / 408;

  const CoachPicture.peek({super.key, required this.width})
    : name = 'peek',
      ratio = 760 / 405;

  final String name;
  final double width;
  final double ratio;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/coach/$name.webp',
    width: width,
    height: width / ratio,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
}

/// The moving coach. People who turned animations off see a still picture.
class CoachFilm extends StatelessWidget {
  const CoachFilm(this.name, {super.key, required this.size, required this.still});

  final String name;
  final double size;
  final Widget still;

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? SizedBox.square(dimension: size, child: Center(child: still))
      : Image.asset(
          'assets/anim/$name.webp',
          width: size,
          height: size,
          gaplessPlayback: true,
          excludeFromSemantics: true,
        );
}

/// The coach jumping with a sign that says [text].
class CoachSign extends StatelessWidget {
  const CoachSign(this.text, {super.key, required this.width});

  final String text;
  final double width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: width * 591 / 644,
    child: Stack(
      children: [
        CoachPicture('sign_yellow', width: width, ratio: 644 / 591),
        Align(
          alignment: const Alignment(.72, -.72),
          child: Transform.rotate(
            angle: .13,
            child: SizedBox(
              width: width * .36,
              height: width * .24,
              child: FittedBox(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'SchibstedGrotesk',
                    fontWeight: FontWeight.w600,
                    fontSize: 26,
                    height: 1.1,
                    letterSpacing: -.5,
                    color: Color(0xFF12191A),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

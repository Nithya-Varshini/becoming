import 'package:material_ui/material_ui.dart';

/// Shows how far the user is in the six first steps.
class StepDots extends StatelessWidget {
  const StepDots(this.step, {super.key, this.color});

  final int step;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? DefaultTextStyle.of(context).style.color!;
    return Semantics(
      label: 'Step ${step + 1} of 6',
      child: Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < 6; i++)
              Container(
                width: i == step ? 26 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 3.5),
                decoration: BoxDecoration(
                  color: c.withValues(alpha: i == step ? 1 : .35),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The large question or quote at the top of a first step.
class BigTitle extends StatelessWidget {
  const BigTitle(this.text, {super.key, this.size = 45});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(10, 26, 10, 0),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'SchibstedGrotesk',
          fontSize: size,
          fontWeight: FontWeight.w600,
          height: 1.12,
          letterSpacing: size * -.045,
        ),
      ),
    ),
  );
}

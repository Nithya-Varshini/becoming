import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../belts.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';

/// The way to the next belt, with the words under it.
class BeltProgress extends StatelessWidget {
  const BeltProgress(this.days, {super.key});

  final int days;

  @override
  Widget build(BuildContext context) {
    final sub = AppText.detail.copyWith(color: context.colors.sub);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.small,
      children: [
        ProgressLine.belt(days),
        Row(
          spacing: Space.small,
          children: [
            Expanded(
              child: Text('${Belt.forDays(days).label} belt', style: sub),
            ),
            Text(Belt.toNext(days), style: sub),
          ],
        ),
      ],
    );
  }
}

/// A thin bar that fills up.
class ProgressLine extends StatelessWidget {
  const ProgressLine(
    this.value, {
    super.key,
    required this.color,
    required this.label,
    this.edge,
  });

  /// The way from this belt to the next one.
  factory ProgressLine.belt(int days, {Key? key}) {
    final belt = Belt.forDays(days);
    final part = Belt.progress(days);
    return ProgressLine(
      // Always a bit to see, and never full before the next belt.
      belt.next == null ? 1 : math.max(.05, part * .93),
      key: key,
      color: belt.color,
      label: '${belt.label} belt, ${Belt.toNext(days)}',
      edge: belt == Belt.white
          ? Palette.whiteEdge
          : belt == Belt.black
          ? const Color(0xFF6F898B)
          : null,
    );
  }

  /// From 0 to 1.
  final double value;
  final Color color;

  /// Read aloud by screen readers.
  final String label;

  /// A thin edge, for colours that look like the card behind them.
  final Color? edge;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: Container(
      height: Sizes.progress,
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: context.colors.track,
        borderRadius: Corners.round,
      ),
      child: TweenAnimationBuilder(
        tween: Tween<double>(end: value.clamp(0, 1)),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 700),
        curve: const Cubic(.2, .8, .2, 1),
        builder: (_, part, _) => FractionallySizedBox(
          widthFactor: part,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: Corners.round,
              border: edge == null ? null : Border.all(color: edge!),
            ),
          ),
        ),
      ),
    ),
  );
}

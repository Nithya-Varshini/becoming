import 'package:material_ui/material_ui.dart';

import '../theme/app_sizes.dart';

/// The one title of a page. Its lines are about equally long, so a single word
/// never stands alone on the last one.
class PageTitle extends StatelessWidget {
  const PageTitle(
    this.text, {
    super.key,
    this.center = false,
    this.style,
    this.isHeader = true,
  });

  final String text;
  final bool center;
  final TextStyle? style;
  final bool isHeader;

  @override
  Widget build(BuildContext context) {
    final look = DefaultTextStyle.of(context).style
        .merge(style ?? AppText.title);
    final width = MediaQuery.sizeOf(context).width - 2 * Space.large;
    return Semantics(
      header: isHeader,
      child: Align(
        alignment: center ? Alignment.center : Alignment.centerLeft,
        heightFactor: 1,
        child: SizedBox(
          width: _balanced(context, look, width),
          child: Text(
            text,
            style: look,
            textAlign: center ? TextAlign.center : TextAlign.start,
          ),
        ),
      ),
    );
  }

  /// The smallest width that doesn't need one more line.
  double _balanced(BuildContext context, TextStyle look, double width) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: look),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: width);
    final lines = painter.computeLineMetrics().length;
    var low = lines == 1 ? width : width / 2;
    var high = width;
    while (high - low > 2) {
      final middle = (low + high) / 2;
      painter.layout(maxWidth: middle);
      final fits =
          painter.computeLineMetrics().length <= lines &&
          painter.minIntrinsicWidth <= middle;
      fits ? high = middle : low = middle;
    }
    painter.dispose();
    return high.ceilToDouble();
  }
}

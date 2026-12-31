import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../utils/day.dart';
import 'app_icon.dart';
import 'pressable.dart';

/// One month as a calendar, with arrows to the months around it.
class MonthCard extends StatelessWidget {
  const MonthCard({
    super.key,
    required this.month,
    required this.title,
    required this.titleStyle,
    required this.onBefore,
    required this.onAfter,
    required this.cell,
    this.gap = 0,
    this.below,
  });

  /// Any day of the month.
  final DateTime month;
  final String title;
  final TextStyle titleStyle;

  /// Null when there is nothing more on that side.
  final VoidCallback? onBefore;
  final VoidCallback? onAfter;
  final Widget Function(DateTime day) cell;

  /// Between the days.
  final double gap;
  final Widget? below;

  /// The height of a day.
  static const double day = 48;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final offset = DateTime(month.year, month.month).weekday - 1;
    final weeks = ((offset + days) / 7).ceil();
    Widget arrow(String icon, String label, VoidCallback? onTap) => RoundButton(
      icon,
      label: label,
      iconColor: onTap == null ? c.line : c.text,
      onTap: onTap,
    );
    return Container(
      padding: const EdgeInsets.all(Space.small),
      decoration: BoxDecoration(color: c.tile, borderRadius: Corners.card),
      child: Column(
        children: [
          Row(
            children: [
              arrow(AppIcons.back, 'Month before', onBefore),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: titleStyle,
                ),
              ),
              arrow(AppIcons.next, 'Month after', onAfter),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: gap == 0 ? 0 : Space.small,
              vertical: Space.tiny,
            ),
            child: Column(
              spacing: gap,
              children: [
                ExcludeSemantics(
                  child: Row(
                    children: [
                      for (final d in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                        Expanded(
                          child: Text(
                            d,
                            textAlign: TextAlign.center,
                            style: AppText.label.copyWith(color: c.sub),
                          ),
                        ),
                    ],
                  ),
                ),
                for (var w = 0; w < weeks; w++)
                  Row(
                    spacing: gap,
                    children: [
                      for (var d = 1; d <= 7; d++)
                        Expanded(
                          child: SizedBox(
                            height: day,
                            child: switch (w * 7 + d - offset) {
                              final n when n < 1 || n > days => null,
                              final n => cell(
                                DateTime(month.year, month.month, n),
                              ),
                            },
                          ),
                        ),
                    ],
                  ),
                ?below,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "December", with the year when it isn't this one.
String monthTitle(DateTime month, DateTime today) => month.year == today.year
    ? monthNames[month.month - 1]
    : '${monthNames[month.month - 1]} ${month.year}';

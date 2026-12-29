import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/day.dart';
import '../../../data/models/entry.dart';
import '../../../data/models/task.dart';

const _weeks = 19;
const _labels = 24.0;

/// The last 19 weeks. Each finished day has the colour of the belt worn then.
class DayGrid extends StatelessWidget {
  const DayGrid({
    super.key,
    required this.task,
    required this.entries,
    required this.today,
  });

  final Task task;
  final List<Entry> entries;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: '${entries.length} days done since ${longDate(task.startDay)}',
      child: AspectRatio(
        aspectRatio: 332 / 146,
        child: CustomPaint(
          size: Size.infinite,
          painter: _GridPainter(
            entries: {
              for (final (i, e) in entries.indexed)
                e.day: (belt: Belt.forDays(i + 1), filmed: e.isFilmed),
            },
            start: task.startDay,
            today: today,
            line: c.sub.withValues(alpha: .55),
            text: c.text,
            label: body(13, color: c.sub),
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter({
    required this.entries,
    required this.start,
    required this.today,
    required this.line,
    required this.text,
    required this.label,
  });

  final Map<DateTime, ({Belt belt, bool filmed})> entries;
  final DateTime start;
  final DateTime today;
  final Color line;
  final Color text;
  final TextStyle label;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width / _weeks;
    final cell = step - 3.5;
    final rowStep = (size.height - _labels) / 7;
    final side = cell < rowStep - 2 ? cell : rowStep - 2;
    // Columns are weeks from Monday to Sunday. The last one holds today.
    final monday = addDays(today, 1 - today.weekday);
    final first = addDays(monday, -7 * (_weeks - 1));
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final fill = Paint();
    var lastLabel = -4;

    for (var w = 0; w < _weeks; w++) {
      final weekStart = addDays(first, w * 7);
      final startsMonth = weekStart.day <= 7;
      if (startsMonth && w - lastLabel >= 3 && w < _weeks - 1) {
        final painter = TextPainter(
          text: TextSpan(text: monthShort(weekStart), style: label),
          textDirection: TextDirection.ltr,
        )..layout();
        painter.paint(canvas, Offset(w * step, 0));
        painter.dispose();
        lastLabel = w;
      }
      for (var d = 0; d < 7; d++) {
        final day = addDays(weekStart, d);
        if (day.isBefore(start) || day.isAfter(today)) continue;
        final box = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * step, _labels + d * rowStep, side, side),
          Radius.circular(side * .3),
        );
        final entry = entries[day];
        if (entry == null) {
          final isToday = day == today;
          canvas.drawRRect(
            box.deflate(isToday ? 1 : .75),
            stroke
              ..color = isToday ? text : line
              ..strokeWidth = isToday ? 2.2 : 1.5,
          );
          continue;
        }
        canvas.drawRRect(box, fill..color = entry.belt.color);
        if (entry.belt == Belt.black) {
          canvas.drawRRect(box.deflate(.75), stroke..color = line);
        }
        if (entry.filmed) {
          canvas.drawCircle(
            box.center,
            side * .19,
            fill..color = entry.belt.isDark ? Palette.milk : Palette.ink,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) =>
      old.entries.length != entries.length ||
      old.today != today ||
      old.text != text ||
      old.entries != entries;
}

class DayGridLegend extends StatelessWidget {
  const DayGridLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget item(String text, {bool filled = true, bool dot = false}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: filled ? Belt.teal.color : null,
            borderRadius: BorderRadius.circular(4),
            border: filled ? null : Border.all(color: c.sub, width: 1.5),
          ),
          child: dot
              ? Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: Palette.ink,
                    shape: BoxShape.circle,
                  ),
                )
              : null,
        ),
        const SizedBox(width: 7),
        Text(text, style: body(15, color: c.sub)),
      ],
    );
    return Wrap(
      spacing: 18,
      runSpacing: 6,
      children: [
        item('Filmed', dot: true),
        item('Done'),
        item('Missed', filled: false),
      ],
    );
  }
}

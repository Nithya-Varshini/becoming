import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/month_card.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/sheet.dart';

/// Asks when the task should come back. Null when nothing was chosen.
Future<DateTime?> showPauseSheet(
  BuildContext context, {
  required String name,
  required DateTime today,
}) => showAppSheet<DateTime>(
  context,
  builder: (_) => [_PauseUntil(name: name, today: today)],
);

class _PauseUntil extends StatefulWidget {
  const _PauseUntil({required this.name, required this.today});

  final String name;
  final DateTime today;

  @override
  State<_PauseUntil> createState() => _PauseUntilState();
}

class _PauseUntilState extends State<_PauseUntil> {
  static const _quick = [
    ('3 days', 3),
    ('1 week', 7),
    ('2 weeks', 14),
    ('1 month', 30),
  ];

  late DateTime _until = addDays(widget.today, 7);
  late DateTime _month = DateTime(_until.year, _until.month);

  void _pick(DateTime day) => setState(() {
    _until = day;
    _month = DateTime(day.year, day.month);
  });

  void _move(int by) =>
      setState(() => _month = DateTime(_month.year, _month.month + by));

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final today = widget.today;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.section,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.small,
          children: [
            Semantics(
              header: true,
              child: Text('Pause until when?', style: AppText.title),
            ),
            Text(
              '${widget.name} leaves your list and comes back on this day. Your day number waits for you.',
              style: AppText.detail.copyWith(color: c.sub),
            ),
          ],
        ),
        Row(
          spacing: Space.small,
          children: [
            for (final (label, days) in _quick)
              Expanded(
                child: _Quick(
                  label,
                  on: _until == addDays(today, days),
                  onTap: () => _pick(addDays(today, days)),
                ),
              ),
          ],
        ),
        MonthCard(
          month: _month,
          title: '${monthNames[_month.month - 1]} ${_month.year}',
          titleStyle: AppText.name,
          onBefore: _month.isAfter(DateTime(today.year, today.month))
              ? () => _move(-1)
              : null,
          onAfter: () => _move(1),
          cell: _day,
        ),
        SheetButtons([
          PillButton(
            'Pause until ${dayAndMonth(_until)}',
            onTap: () => Navigator.of(context).pop(_until),
          ),
          PillButton.text('Cancel', onTap: () => Navigator.of(context).pop()),
        ]),
      ],
    );
  }

  /// Only days after today can be chosen.
  Widget _day(DateTime day) {
    final c = context.colors;
    final on = day == _until;
    final canPick = day.isAfter(widget.today);
    return Pressable(
      label: longDate(day),
      selected: on,
      onTap: canPick ? () => setState(() => _until = day) : null,
      child: Center(
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? Belt.yellow.color : null,
            shape: BoxShape.circle,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${day.day}',
              style: AppText.detail.copyWith(
                color: on
                    ? Palette.ink
                    : canPick
                    ? c.text
                    : c.ring,
                fontWeight: on ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Quick extends StatelessWidget {
  const _Quick(this.label, {required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      selected: on,
      child: Container(
        height: Sizes.touch,
        padding: const EdgeInsets.symmetric(horizontal: Space.small),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? c.on : c.dock,
          borderRadius: Corners.round,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: AppText.detail.copyWith(
              color: on ? c.onText : c.text,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

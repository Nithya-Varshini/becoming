import 'package:material_ui/material_ui.dart';

import '../belts.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../utils/day.dart';
import 'app_icon.dart';
import 'app_switch.dart';
import 'belt_drawing.dart';
import 'pressable.dart';
import 'task_row.dart';

/// 100, 365 or 1,000 days, or the user's own number.
class PathChoice extends StatefulWidget {
  const PathChoice({super.key, required this.days, required this.onChanged});

  static const ready = [100, 365, 1000];

  final int days;
  final ValueChanged<int> onChanged;

  @override
  State<PathChoice> createState() => _PathChoiceState();
}

class _PathChoiceState extends State<PathChoice> {
  static const _step = 10;
  static const _most = 10000;

  late bool _custom = !PathChoice.ready.contains(widget.days);

  /// Kept while another choice is looked at.
  late int _own = _custom ? widget.days : 50;

  void _pick({required bool custom, required int days}) {
    setState(() => _custom = custom);
    widget.onChanged(days);
  }

  /// To the next ten.
  void _change(int by) {
    final tens = by > 0
        ? (_own ~/ _step + 1) * _step
        : ((_own - 1) ~/ _step) * _step;
    setState(() => _own = tens.clamp(_step, _most));
    widget.onChanged(_own);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.section,
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.small,
        children: [
          for (final days in PathChoice.ready)
            _row(
              title: '${withComma(days)} days',
              text: days == Belt.black.day
                  ? 'All six belts'
                  : 'Up to your ${Belt.forDays(days).label.toLowerCase()} belt',
              picture: BeltDrawing(
                Belt.forDays(days),
                width: BeltDrawing.short,
              ),
              on: !_custom && widget.days == days,
              onTap: () => _pick(custom: false, days: days),
            ),
          _row(
            title: 'Custom',
            text: 'You choose the number',
            picture: const SizedBox(
              width: BeltDrawing.short,
              child: Center(child: AppIcon(AppIcons.pencil)),
            ),
            on: _custom,
            onTap: () => _pick(custom: true, days: _own),
          ),
        ],
      ),
      if (_custom) _ownNumber(context),
    ],
  );

  Widget _row({
    required String title,
    required String text,
    required Widget picture,
    required bool on,
    required VoidCallback onTap,
  }) => Pressable(
    onTap: onTap,
    label: '$title. $text',
    selected: on,
    child: ChoiceBox(
      on: on,
      child: Row(
        spacing: Space.medium,
        children: [
          picture,
          Expanded(child: NameAndDetail(title, text)),
        ],
      ),
    ),
  );

  Widget _ownNumber(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(Space.large),
      decoration: BoxDecoration(color: c.tile, borderRadius: Corners.card),
      child: Row(
        spacing: Space.small,
        children: [
          RoundButton(
            AppIcons.minus,
            label: 'Fewer days',
            color: c.dock,
            onTap: () => _change(-1),
          ),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('${withComma(_own)} days', style: AppText.title),
            ),
          ),
          RoundButton(
            AppIcons.plus,
            label: 'More days',
            color: c.dock,
            onTap: () => _change(1),
          ),
        ],
      ),
    );
  }
}

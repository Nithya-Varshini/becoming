import 'package:material_ui/material_ui.dart';

import '../../../core/services/streak_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/flame.dart';
import '../../tasks/bloc/tasks_bloc.dart';

/// A flame for each of the last seven days.
class WeekFlames extends StatelessWidget {
  const WeekFlames(this.tasks, {super.key});

  final TasksState tasks;

  @override
  Widget build(BuildContext context) {
    final streak = tasks.streak;
    final done = {for (final e in tasks.entries) e.day};
    return Row(
      children: [
        for (var ago = 6; ago >= 0; ago--)
          Expanded(
            child: _Day(
              addDays(tasks.today, -ago),
              look: !done.contains(addDays(tasks.today, -ago))
                  ? FlameLook.grey
                  : streak.count - ago >= Streak.blueFrom
                  ? FlameLook.blue
                  : FlameLook.yellow,
              isToday: ago == 0,
            ),
          ),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day(this.day, {required this.look, required this.isToday});

  final DateTime day;
  final FlameLook look;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label:
          '${weekdayShort(day)}, ${look == FlameLook.grey ? 'not done' : 'done'}',
      excludeSemantics: true,
      child: Column(
        spacing: Space.small,
        children: [
          Flame(look, size: 28),
          Text(
            weekdayShort(day),
            maxLines: 1,
            softWrap: false,
            style: AppText.label.copyWith(
              color: isToday ? c.text : c.sub,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

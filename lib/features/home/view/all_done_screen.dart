import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/coach.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../router/app_router.dart';
import '../../tasks/bloc/tasks_bloc.dart';

class AllDoneScreen extends StatelessWidget {
  const AllDoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    final active = tasks.active;
    final filmed = active
        .where((t) => tasks.entry(t.id, tasks.today)?.isFilmed ?? false)
        .length;
    final first = active.isEmpty ? null : active.first;
    void leave() => context.go(AppRoutes.home);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) leave();
      },
      child: Screen(
        color: AppColors.dark.ground,
        textColor: Palette.milk,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(width: 12),
              Expanded(
                child: Text('All done.\nSleep well.', style: heading(44)),
              ),
              StreakChip(
                tasks.streak,
                onTap: () => context.push(AppRoutes.streak),
              ),
              const SizedBox(width: 4),
            ],
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 330,
            child: Panel(
              color: Palette.night,
              radius: 38,
              padding: EdgeInsets.zero,
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: CustomPaint(painter: _NightSky()),
                  ),
                  Align(
                    alignment: const Alignment(0, .85),
                    child: Coach(
                      Mood.sleeping,
                      belt: tasks.topBelt,
                      width: 232,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Panel(
            color: Palette.chip,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${tasks.doneToday} of ${active.length} today',
                        style: heading(22),
                      ),
                      Text(
                        filmed == 0
                            ? 'None of them filmed'
                            : '$filmed of them filmed',
                        style: body(15, color: Palette.muted),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    alignment: WrapAlignment.end,
                    children: [
                      for (final t in active.take(8))
                        _Tick(Belt.forDays(tasks.doneDays(t.id))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (first != null)
            Panel(
              color: Palette.chip,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'First thing tomorrow',
                    style: body(15, color: Palette.muted),
                  ),
                  Text(first.name, style: heading(22)),
                  if (first.cue.isNotEmpty)
                    Text(first.cue, style: body(15, color: Palette.muted)),
                ],
              ),
            ),
          const Spacer(),
          PillButton(
            'Good night',
            color: Palette.milk,
            textColor: Palette.ink,
            onTap: leave,
          ),
        ],
      ),
    );
  }
}

class _Tick extends StatelessWidget {
  const _Tick(this.belt);

  final Belt belt;

  @override
  Widget build(BuildContext context) => Container(
    width: 31,
    height: 31,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: belt.color, shape: BoxShape.circle),
    child: AppIcon(
      AppIcons.check,
      size: 19,
      width: 2.8,
      color: belt.isDark ? Palette.milk : Palette.ink,
    ),
  );
}

class _NightSky extends CustomPainter {
  const _NightSky();

  static const _stars = [
    Offset(.12, .16),
    Offset(.27, .08),
    Offset(.53, .1),
    Offset(.9, .4),
    Offset(.08, .43),
    Offset(.4, .2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final star = Paint()..color = Palette.milk;
    for (final (i, s) in _stars.indexed) {
      canvas.drawCircle(
        Offset(s.dx * size.width, s.dy * size.height),
        i.isEven ? 3 : 2,
        star,
      );
    }
    final center = Offset(size.width * .8, size.height * .17);
    final moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: center, radius: 30)),
      Path()..addOval(
        Rect.fromCircle(center: center + const Offset(15, -9), radius: 27),
      ),
    );
    canvas.drawPath(moon, Paint()..color = Belt.yellow.color);
  }

  @override
  bool shouldRepaint(_NightSky old) => false;
}

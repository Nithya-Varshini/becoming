import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/coach.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../../tasks/bloc/tasks_bloc.dart';
import 'step_dots.dart';

class NewTaskScreen extends StatefulWidget {
  const NewTaskScreen({super.key});

  @override
  State<NewTaskScreen> createState() => _NewTaskScreenState();
}

class _NewTaskScreenState extends State<NewTaskScreen> {
  static const _paths = [100, 365, 1000];

  final _name = TextEditingController();
  final _custom = TextEditingController();
  String _icon = taskIcons.first;

  /// Null means the user types their own number.
  int? _path = 1000;

  @override
  void dispose() {
    _name.dispose();
    _custom.dispose();
    super.dispose();
  }

  int? get _days {
    final days = _path ?? int.tryParse(_custom.text.trim());
    return days != null && days > 0 && days <= 10000 ? days : null;
  }

  void _next(int days) {
    FocusScope.of(context).unfocus();
    final today = context.read<TasksBloc>().state.today;
    context.push(
      AppRoutes.goals,
      extra: Task(
        id: '${DateTime.now().millisecondsSinceEpoch}',
        name: _name.text.trim(),
        icon: _icon,
        pathDays: days,
        startDay: today,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final onboarded = context.read<ProfileBloc>().state.profile.onboarded;
    final today = context.read<TasksBloc>().state.today;
    final days = _days;
    final ready = days != null && _name.text.trim().isNotEmpty;
    final belt = Belt.forDays(days ?? 1);

    return Screen(
      color: AppColors.dark.ground,
      textColor: Palette.milk,
      children: [
        TopBar(
          'New task',
          close: onboarded,
          onBack: context.canPop() ? () => context.pop() : null,
          buttonColor: Palette.chip,
          iconColor: Palette.milk,
        ),
        Panel(
          color: Palette.milk,
          textColor: Palette.ink,
          radius: 38,
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('What will you do every day?', style: heading(40)),
              const SizedBox(height: 18),
              LineField(
                controller: _name,
                hint: 'Drink 2 litres',
                size: 23,
                color: Palette.ink,
                hintColor: const Color(0xFF6B7272),
                lineColor: Palette.ink,
                lineWidth: 2,
                maxLength: 28,
                action: TextInputAction.done,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 20),
              IconRow(
                selected: _icon,
                onPicked: (icon) => setState(() => _icon = icon),
              ),
            ],
          ),
        ),
        Panel(
          color: Palette.chip,
          radius: 38,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 14),
                child: Text('For how long?', style: heading(20)),
              ),
              Rows(
                children: [
                  for (final p in _paths)
                    _Path(
                      title: '${withComma(p)} days',
                      text: '${Belt.forDays(p).label} belt',
                      on: _path == p,
                      onTap: () => setState(() => _path = p),
                    ),
                  _Path(
                    title: 'Custom',
                    text: 'You choose',
                    on: _path == null,
                    onTap: () => setState(() => _path = null),
                  ),
                ],
              ),
              if (_path == null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
                  child: TextField(
                    controller: _custom,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    cursorColor: Palette.milk,
                    style: body(21, color: Palette.milk, weight: FontWeight.w600),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'How many days?',
                      hintStyle: body(21, color: Palette.muted),
                    ),
                  ),
                ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Coach(Mood.thinking, belt: belt, width: 108),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (days != null)
                          Text(
                            'Every day until\n${longDate(addDays(today, days - 1))}',
                            textAlign: TextAlign.center,
                            style: body(15),
                          ),
                        const SizedBox(height: 10),
                        PillButton(
                          'Next',
                          height: 58,
                          color: Palette.milk,
                          textColor: Palette.ink,
                          onTap: ready ? () => _next(days) : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Spacer(),
        if (!onboarded) const StepDots(3),
      ],
    );
  }
}

/// The six pictures a task can have.
class IconRow extends StatelessWidget {
  const IconRow({
    super.key,
    required this.selected,
    required this.onPicked,
    this.color = Palette.sand,
  });

  final String selected;
  final ValueChanged<String> onPicked;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      for (final icon in taskIcons)
        Flexible(
          child: Pressable(
            onTap: () => onPicked(icon),
            label: 'Picture: $icon',
            selected: icon == selected,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              constraints: const BoxConstraints(maxWidth: 48),
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: icon == selected ? Palette.ink : color,
              ),
              child: AppIcon.task(
                icon,
                size: 28,
                color: icon == selected ? Palette.milk : Palette.ink,
              ),
            ),
          ),
        ),
    ],
  );
}

class _Path extends StatelessWidget {
  const _Path({
    required this.title,
    required this.text,
    required this.on,
    required this.onTap,
  });

  final String title;
  final String text;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    selected: on,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      height: 86,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: on ? Palette.milk : AppColors.dark.dock,
        borderRadius: BorderRadius.circular(28),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: on ? Palette.ink : Palette.milk),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: heading(25)),
              const SizedBox(height: 2),
              Text(text, style: body(15)),
            ],
          ),
        ),
      ),
    ),
  );
}

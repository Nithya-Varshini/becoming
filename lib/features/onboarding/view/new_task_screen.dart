import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../../tasks/bloc/tasks_bloc.dart';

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

  /// "Ends on day 100, with your teal belt"
  String get _ends {
    final days = _days;
    if (days == null) return 'Pick any number of days';
    return days < Belt.black.day
        ? 'Ends on day $days, with your ${Belt.forDays(days).label.toLowerCase()} belt'
        : 'All six belts, to day ${withComma(days)}';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final days = _days;
    final ready = days != null && _name.text.trim().isNotEmpty;

    return PrecacheAvatars(
      const [(Pose.study, Belt.white)],
      child: Screen(
        children: [
          TopBar(
            'New task',
            close: true,
            onBack: context.canPop() ? () => context.pop() : null,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: _picture(context),
          ),
          Expanded(
            child: Panel(
              radius: 38,
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text('For how long?', style: heading(20)),
                  ),
                  const SizedBox(height: 12),
                  Rows(
                    children: [
                      for (final p in _paths)
                        _Path(
                          title: '${withComma(p)} days',
                          text: '${Belt.forDays(p).label} belt',
                          on: _path == p,
                          color: Belt.forDays(p).color,
                          textColor: Belt.forDays(p).isDark
                              ? Palette.milk
                              : Palette.ink,
                          onTap: () => setState(() => _path = p),
                        ),
                      _Path(
                        title: 'Custom',
                        text: 'You choose',
                        on: _path == null,
                        color: Palette.milk,
                        textColor: Palette.ink,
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
                        cursorColor: c.text,
                        style: body(21, color: c.text, weight: FontWeight.w600),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'How many days?',
                          hintStyle: body(21, color: c.sub),
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(_ends, style: body(16, color: c.sub)),
                  ),
                  const SizedBox(height: 12),
                  PillButton(
                    'Next',
                    height: 58,
                    color: c.on,
                    textColor: c.onText,
                    onTap: ready ? () => _next(days) : null,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The name of the task and its picture.
  Widget _picture(BuildContext context) => Panel(
    color: Palette.milk,
    textColor: Palette.ink,
    radius: 38,
    padding: EdgeInsets.zero,
    child: Stack(
      children: [
        Positioned(
          right: 14,
          top: 20,
          child: CoachAvatar(
            Pose.think,
            belt: context.select((TasksBloc b) => b.state.topBelt),
            width: 140,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Large text gets smaller here, so it stays beside the coach.
                    Padding(
                      padding: const EdgeInsets.only(right: 136),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'What will\nyou do\nevery day?',
                          style: heading(37).copyWith(letterSpacing: 37 * -.04),
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    LineField(
                      controller: _name,
                      hint: 'Drink 2 litres',
                      size: 22,
                      pad: 12,
                      color: Palette.ink,
                      hintColor: const Color(0xFF5B6464),
                      lineColor: Palette.ink,
                      lineWidth: 2,
                      maxLength: 28,
                      action: TextInputAction.done,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 25),
                    Text(
                      'Pick its picture',
                      style: body(15, weight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 11),
              IconRow(
                selected: _icon,
                inset: 22,
                onPicked: (icon) => setState(() => _icon = icon),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// The eight pictures a task can have. It scrolls sideways.
class IconRow extends StatelessWidget {
  const IconRow({
    super.key,
    required this.selected,
    required this.onPicked,
    this.color = Palette.sand,
    this.selectedColor,
    this.inset = 0,
  });

  final String selected;
  final ValueChanged<String> onPicked;
  final Color color;

  /// Yellow when it isn't given.
  final Color? selectedColor;

  /// Space before the first picture and after the last one.
  final double inset;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: EdgeInsets.symmetric(horizontal: inset),
    child: Row(
      children: [
        for (final (i, icon) in taskIcons.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Pressable(
            onTap: () => onPicked(icon),
            label: 'Picture: $icon',
            selected: icon == selected,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 68,
              height: 68,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: icon == selected
                    ? selectedColor ?? Belt.yellow.color
                    : color,
              ),
              child: SmallAvatar(icon, belt: Belt.white, size: 54),
            ),
          ),
        ],
      ],
    ),
  );
}

class _Path extends StatelessWidget {
  const _Path({
    required this.title,
    required this.text,
    required this.on,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  final String title;
  final String text;
  final bool on;

  /// Used when this is the chosen one.
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    selected: on,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: on ? color : context.colors.dock,
        borderRadius: BorderRadius.circular(28),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: on ? textColor : context.colors.text),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: heading(24)),
              const SizedBox(height: 1),
              Text(text, style: body(15)),
            ],
          ),
        ),
      ),
    ),
  );
}

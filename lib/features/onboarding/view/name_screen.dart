import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/coach.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../router/app_router.dart';
import '../../profile/bloc/profile_bloc.dart';
import 'step_dots.dart';

class NameScreen extends StatefulWidget {
  const NameScreen({super.key});

  @override
  State<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends State<NameScreen> {
  late final _name = TextEditingController(
    text: context.read<ProfileBloc>().state.profile.name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _next() {
    FocusScope.of(context).unfocus();
    context.read<ProfileBloc>().add(ProfileNamed(_name.text));
    context.push(AppRoutes.newTask);
  }

  @override
  Widget build(BuildContext context) {
    final name = _name.text.trim();
    final known = name.isNotEmpty;
    return Screen(
      color: Belt.yellow.color,
      textColor: Palette.ink,
      children: [
        const BigTitle('What should we call you?'),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
          child: LineField(
            controller: _name,
            hint: 'Your name',
            size: 34,
            weight: FontWeight.w600,
            color: Palette.ink,
            hintColor: const Color(0xFF6E5C1F),
            lineColor: Palette.ink,
            lineWidth: 3,
            maxLength: 16,
            action: TextInputAction.done,
            onChanged: (_) => setState(() {}),
          ),
        ),
        const Spacer(),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
            decoration: BoxDecoration(
              color: Palette.milk,
              borderRadius: BorderRadius.circular(26),
            ),
            child: Text(
              known ? 'Nice to meet you, $name' : 'I’m your coach. And you?',
              textAlign: TextAlign.center,
              style: body(19, weight: FontWeight.w600, color: Palette.ink),
            ),
          ),
        ),
        Center(
          child: Coach(
            known ? Mood.happy : Mood.wink,
            belt: Belt.white,
            width: 240,
          ),
        ),
        const StepDots(2),
        PillButton(
          'Next',
          color: Palette.ink,
          textColor: Palette.milk,
          onTap: known ? _next : null,
        ),
      ],
    );
  }
}

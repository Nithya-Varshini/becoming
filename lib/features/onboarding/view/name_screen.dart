import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/coach_avatar.dart';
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
    return PrecacheAvatars(
      const [(Pose.love, Belt.white), (Pose.think, Belt.white)],
      child: Screen(
        color: Belt.yellow.color,
        textColor: Palette.ink,
        children: [
          const BigTitle('What should\nwe call you?'),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 22, 10, 0),
            child: LineField(
              controller: _name,
              hint: 'Your name',
              size: 34,
              weight: FontWeight.w600,
              color: Palette.ink,
              hintColor: const Color(0xFF5B6464),
              lineColor: Palette.ink,
              lineWidth: 3,
              maxLength: 16,
              action: TextInputAction.done,
              onChanged: (_) => setState(() {}),
            ),
          ),
          const Spacer(),
          // One height for both, so the feet stay where they are.
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 372),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: Palette.milk,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Text(
                    known
                        ? 'Nice to meet you, $name'
                        : 'Hi, I’m your coach. And you?',
                    textAlign: TextAlign.center,
                    style: body(
                      19,
                      weight: FontWeight.w600,
                      color: Palette.ink,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                CoachAvatar(
                  known ? Pose.love : Pose.wink,
                  belt: Belt.white,
                  width: known ? 256 : 290,
                ),
              ],
            ),
          ),
          const Spacer(),
          const StepDots(2),
          PillButton(
            'Next',
            color: Palette.ink,
            textColor: Palette.milk,
            offColor: const Color(0xFFE0B53A),
            offTextColor: const Color(0xFF4B3E12),
            onTap: known ? _next : null,
          ),
        ],
      ),
    );
  }
}

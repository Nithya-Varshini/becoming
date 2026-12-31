import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/coach_says.dart';
import '../../../core/widgets/page_title.dart';
import '../../../core/widgets/pressable.dart';
import '../../../router/app_router.dart';
import '../../profile/bloc/profile_bloc.dart';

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
      const [(Pose.love, Belt.white), (Pose.mCheer, Belt.white)],
      child: AppPage(
        top: StepBar(progress: 1 / 7, onBack: () => context.pop()),
        above: Space.large,
        gap: Space.section,
        buttons: [PillButton('Next', onTap: known ? _next : null)],
        children: [
          const PageTitle('What should we call you?'),
          AppField(
            controller: _name,
            name: 'Your name',
            hint: 'Your name',
            maxLength: 16,
            onChanged: (_) => setState(() {}),
          ),
          const Spacer(),
          Column(
            spacing: Space.large,
            children: [
              SpeechBubble(
                known
                    ? 'Nice to meet you, $name'
                    : 'Hi, I’m your coach. And you?',
              ),
              // One height for both, so the feet stay where they are.
              SizedBox(
                height: 264,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: CoachAvatar(
                    known ? Pose.love : Pose.wink,
                    belt: Belt.white,
                    width: known ? 240 : 272,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

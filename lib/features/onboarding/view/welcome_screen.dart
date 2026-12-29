import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/coach.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../router/app_router.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Screen(
      color: Belt.teal.color,
      textColor: Palette.ink,
      gap: 0,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
          child: Text('Becoming', style: heading(26)),
        ),
        const Spacer(),
        // The coach comes up from behind the card, so the film ends at its edge.
        SizedBox(
          height: width * .926,
          child: OverflowBox(
            maxWidth: width,
            maxHeight: width,
            alignment: Alignment.topCenter,
            child: CoachFilm(
              'welcome',
              size: width,
              still: const Coach(Mood.happy, belt: Belt.white, width: 250),
            ),
          ),
        ),
        Panel(
          color: Palette.milk,
          textColor: Palette.ink,
          radius: 38,
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Show up daily. A new you in 1,000 days.', style: heading(36)),
              const SizedBox(height: 12),
              Text(
                'Tick your task, film the proof, earn your belts.',
                style: body(17, color: AppColors.light.sub),
              ),
              const SizedBox(height: 24),
              PillButton(
                'Get started',
                color: Palette.ink,
                textColor: Palette.milk,
                onTap: () => context.push(AppRoutes.firstQuote),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

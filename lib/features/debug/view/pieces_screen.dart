import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/services/streak_service.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/bottom_bar.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/coach_says.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/logo.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/progress_line.dart';
import '../../../core/widgets/screen.dart';
import '../../../core/widgets/sheet.dart';
import '../../../core/widgets/task_row.dart';
import '../../../core/widgets/user_picture.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';

/// All shared pieces, to check them on a phone in light and dark. Only in
/// debug builds. The names and numbers are samples.
class PiecesScreen extends StatefulWidget {
  const PiecesScreen({super.key, this.dark = false});

  final bool dark;

  @override
  State<PiecesScreen> createState() => _PiecesScreenState();
}

class _PiecesScreenState extends State<PiecesScreen> {
  late bool _dark = widget.dark;
  BarTab _tab = BarTab.today;
  Face _face = Face.thumbs;
  Belt _belt = Belt.brown;
  final _done = <String>{};

  static const _samples = [
    ('Drink 2 litres', 'Day 12/100', 'drink', 12),
    ('Run every day', 'Day 37/365', 'jog', 37),
    ('Learn to draw', 'Day 124/1,000', 'study', 124),
    ('Sleep by 11', 'Day 402/1,000', 'sleep', 402),
  ];

  @override
  Widget build(BuildContext context) => Theme(
    data: appTheme(dark: _dark),
    child: Builder(
      builder: (context) => AppPage(
        top: TopBar(
          'Shared pieces',
          onBack: () => context.pop(),
          trailing: [
            PillButton.text(
              _dark ? 'Dark' : 'Light',
              onTap: () => setState(() => _dark = !_dark),
            ),
          ],
        ),
        gap: Space.section,
        bar: BottomBar(
          _tab,
          face: _face,
          belt: _belt,
          onTab: (tab) => setState(() => _tab = tab),
        ),
        children: [
          _part('Logo', [
            const LogoAndName(),
            const Center(child: Logo(size: 96)),
          ]),
          _part('Text', [
            Text('Day 12, done', style: AppText.big),
            Text('For how many days?', style: AppText.title),
            Text('5 tasks left today', style: AppText.section),
            Text('Drink 2 litres', style: AppText.name),
            Text('One small task a day.', style: AppText.body),
            Text('18 days to orange', style: AppText.detail),
            Text('days done', style: AppText.label),
          ]),
          _part('Top bars', [
            const TitleBar(
              'Progress',
              trailing: StreakChip(Streak(count: 22, best: 56, litToday: true)),
            ),
            TopBar(
              'Edit task',
              close: true,
              onBack: () {},
              trailing: [
                RoundButton(AppIcons.pencil, label: 'Edit', onTap: () {}),
              ],
            ),
            StepBar(progress: 4 / 7, onBack: () {}),
            StepBar(progress: 5 / 7, onBack: () {}, onSkip: () {}),
          ]),
          _part('Streak', [
            const Wrap(
              spacing: Space.small,
              runSpacing: Space.small,
              children: [
                StreakChip(Streak(count: 21)),
                StreakChip(Streak(count: 22, litToday: true)),
                StreakChip(Streak(count: 60, litToday: true)),
              ],
            ),
          ]),
          _part('Buttons', [
            PillButton('Next', onTap: () {}),
            const PillButton('Next, not yet', onTap: null),
            PillButton.light('Add a task', icon: AppIcons.plus, onTap: () {}),
            ButtonPair(
              PillButton.light('Done', icon: AppIcons.check, onTap: () {}),
              PillButton('Film it', icon: AppIcons.camera, onTap: () {}),
            ),
            PillButton.text('Not now', onTap: () {}),
          ]),
          _part('Task rows', [
            for (final (name, detail, picture, days) in _samples)
              TaskRow(
                name: name,
                detail: detail,
                picture: picture,
                belt: Belt.forDays(days),
                done: _done.contains(name),
                onTap: () => setState(
                  () => _done.contains(name)
                      ? _done.remove(name)
                      : _done.add(name),
                ),
              ),
          ]),
          _part('Card and bars', [
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Space.large,
                children: [
                  for (final days in [1, 12, 37, 124, 402, 1000])
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: Space.small,
                      children: [
                        ProgressLine.belt(days),
                        Text(Belt.toNext(days), style: AppText.detail),
                      ],
                    ),
                ],
              ),
            ),
          ]),
          _part('The coach', [
            CoachSays(
              'Write one small thing you’ll do every day, then pick an avatar for it. You can use the same avatar for many tasks.',
              // Plays again when light and dark change.
              key: ValueKey(_dark),
              pose: Pose.mCheer,
              width: 100,
            ),
            const Center(child: SpeechBubble('Nice to meet you, Asha')),
            const Center(
              child: SpeechBubble('Ready when you are, Asha', small: true),
            ),
            Center(child: CoachAvatar(Pose.love, belt: _belt, width: 240)),
            PillButton.light(
              'All avatars',
              onTap: () => context.push(AppRoutes.avatars),
            ),
          ]),
          _part('Your picture', [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                UserPicture(_face, belt: _belt, size: 96, ring: 3),
                UserPicture(_face, belt: _belt, size: 48),
                UserPicture(_face, belt: _belt, size: 28),
              ],
            ),
            Wrap(
              spacing: Space.small,
              runSpacing: Space.small,
              children: [
                for (final (i, face) in Face.values.indexed)
                  Pressable(
                    label: 'Picture ${i + 1}, ${Belt.values[i].label} belt',
                    onTap: () => setState(() {
                      _face = face;
                      _belt = Belt.values[i];
                    }),
                    child: UserPicture(face, belt: Belt.values[i], size: 48),
                  ),
              ],
            ),
          ]),
          _part('Task pictures', [
            Wrap(
              spacing: Space.small,
              runSpacing: Space.small,
              children: [
                for (final icon in taskIcons) TaskPicture(icon, belt: _belt),
              ],
            ),
          ]),
          _part('Sheets', [
            PillButton.light('Open a sheet', onTap: () => _sheet(context)),
            PillButton.light(
              'Ask something',
              onTap: () => confirm(
                context,
                title: 'Undo today?',
                message: 'Today’s clip will be deleted.',
                action: 'Undo and delete',
              ),
            ),
          ]),
        ],
      ),
    ),
  );

  void _sheet(BuildContext context) => showAppSheet<void>(
    context,
    builder: (sheet) => [
      const Center(
        child: CoachAvatar(Pose.drink, belt: Belt.yellow, width: 148),
      ),
      const SheetTitle('Drink 2 litres', 'Day 12/100 done'),
      ProgressLine.belt(12),
      SheetButtons([
        PillButton(
          'Film it',
          icon: AppIcons.camera,
          onTap: () => Navigator.of(sheet).pop(),
        ),
        PillButton.light(
          'See progress',
          onTap: () => Navigator.of(sheet).pop(),
        ),
        PillButton.text('Skip', onTap: () => Navigator.of(sheet).pop()),
      ]),
    ],
  );

  Widget _part(String title, List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.small,
    children: [
      Text(title, style: AppText.section),
      ...children,
    ],
  );
}

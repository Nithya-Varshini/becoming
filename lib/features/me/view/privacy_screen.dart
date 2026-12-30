import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/screen.dart';

/// The privacy policy. Google Play wants it inside the app as well as on the
/// web, so keep it the same as `docs/privacy.html`.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static const sections = [
    (
      'The short version',
      'Everything you put into Becoming stays on your phone. There is no account and no server. We do not collect, share or sell your data, and the app has no ads and no analytics.',
    ),
    (
      'What the app keeps on your phone',
      'Your name, your tasks and goals, the days you finished, your notes, your clips and your reminder times. The app keeps them only so it can show them to you.',
    ),
    (
      'What the app asks to use',
      'Camera and microphone: to film your clips, only while the filming screen is open.\n'
          'Notifications: to send the reminders you turn on.\n'
          'Photos and videos: to open a video you choose, and to save a clip to your album when you ask.\n'
          'You can turn these off in your phone’s settings.',
    ),
    (
      'Sharing',
      'We never receive your data, so we cannot share it. A clip you save to your album is outside the app. Other apps you use, such as a photo backup, may then copy it.',
    ),
    (
      'Keeping and deleting',
      'Your data stays until you delete it. Delete a task to remove its days and clips. Delete the app, or clear its storage in your phone’s settings, to remove everything. Clips you saved to your album stay there. We have no copy, so we cannot bring anything back.',
    ),
    (
      'Safety',
      'Your data is in the app’s private storage, which other apps cannot open, and the app turns off Android’s cloud backup for it. Lock your phone to keep it safe.',
    ),
    ('Children', 'Becoming is not made for children under 13.'),
    (
      'Changes and questions',
      'If this policy changes, the new version will be here and on our web page, with a new date. To ask a question, write to the developer’s email address on Becoming’s Google Play page.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Screen(
      children: [
        TopBar('Privacy policy', onBack: () => context.pop()),
        for (final (title, text) in sections)
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: heading(20)),
                const SizedBox(height: 8),
                Text(text, style: body(16, color: c.sub)),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Text(
            'From 30 December 2026',
            textAlign: TextAlign.center,
            style: body(15, color: c.sub),
          ),
        ),
      ],
    );
  }
}

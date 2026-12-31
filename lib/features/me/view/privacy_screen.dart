import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/screen.dart';

/// The privacy policy. Google Play wants it inside the app as well as on the
/// web, so keep it the same as `docs/privacy.html`.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static const sections = [
    (
      'The short version',
      'Your name, tasks, notes, clips and photos stay on your phone. There is no account and there are no ads. The app sends crash reports and simple usage numbers, so we can fix and improve it. You can turn that off under You.',
    ),
    (
      'What the app keeps on your phone',
      'Your name, your tasks and goals, the days you finished, your notes, your clips and photos, and your reminder times. The app keeps them only so it can show them to you.',
    ),
    (
      'What the app sends',
      'Crash reports: what went wrong in the app, your phone’s model and its Android version.\n'
          'Usage: which kinds of screens you open, and events such as a task added, a day done, filmed or not, its day number, or a belt earned.\n'
          'With these go a random number for this copy of the app, your language, your country or region, and the app’s version. We do not use your advertising ID.\n'
          'Google Firebase (Crashlytics and Analytics) receives and stores this for us. Your name, the words you write, your clips and your photos are never sent.\n'
          'To stop, turn off “Share usage and crashes” under You.',
    ),
    (
      'What the app asks to use',
      'Camera and microphone: to film your clips and take your photos, only while the camera page is open.\n'
          'Notifications: to send the reminders you turn on.\n'
          'Photos and videos: to open a video you choose, and to save a clip or photo to your album when you ask.\n'
          'You can turn these off in your phone’s settings.',
    ),
    (
      'Sharing',
      'We do not sell your data or use it for ads. Google handles the crash reports and usage numbers for us, and may store them outside your country. A clip you save to your album is outside the app. Other apps you use, such as a photo backup, may then copy it.',
    ),
    (
      'Keeping and deleting',
      'Your data stays until you delete it. Delete a task to remove its days and clips. Delete the app, or clear its storage in your phone’s settings, to remove everything. Clips you saved to your album stay there. We have no copy of them, so we cannot bring anything back.\n'
          'Google deletes crash reports after 90 days, and details of usage after 14 months at most.',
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
    final sub = context.colors.sub;
    return AppPage(
      top: TopBar('Privacy policy', onBack: () => context.pop()),
      gap: Space.small,
      children: [
        for (final (title, text) in sections)
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Space.small,
              children: [
                Text(title, style: AppText.section),
                Text(text, style: AppText.body.copyWith(color: sub)),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: Space.small),
          child: Text(
            'From 30 December 2026',
            textAlign: TextAlign.center,
            style: AppText.detail.copyWith(color: sub),
          ),
        ),
      ],
    );
  }
}

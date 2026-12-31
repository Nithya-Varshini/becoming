import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/avatar/avatar_spec.dart';
import 'core/network/api_client.dart';
import 'core/services/media_service.dart';
import 'core/services/reminder_service.dart';
import 'core/services/storage_service.dart';
import 'core/services/usage_service.dart';
import 'core/services/widget_service.dart';
import 'features/profile/services/profile_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  await AvatarSpec.load();
  final storage = await StorageService.open();
  final usage = await UsageService.open(
    share: ProfileService(storage).load().shareUsage,
  );
  final media = await MediaService.open();
  final reminders = ReminderService();
  try {
    await reminders.init();
  } catch (e) {
    // The app works without reminders.
    debugPrint('Reminders are off: $e');
  }

  runApp(
    BecomingApp(
      storage: storage,
      media: media,
      reminders: reminders,
      usage: usage,
      widget: WidgetService(),
      api: ApiClient(),
      splash: true,
    ),
  );
}

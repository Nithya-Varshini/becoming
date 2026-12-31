// Run once after unpacking: dart tool/setup.dart
//
// It lets your own Flutter make the Android folder, so it always fits your
// version, and then adds what this app needs: permissions, reminders, the
// name and the icon. Running it again changes nothing twice.
import 'dart:io';

const _marker = 'becoming-setup';

Future<void> main() async {
  if (!File('pubspec.yaml').existsSync()) {
    _stop('Run this inside the "becoming" folder.');
  }

  // Keep our own files, whatever "flutter create" writes.
  final own = {
    for (final path in ['pubspec.yaml', 'lib/main.dart', 'README.md', 'analysis_options.yaml', 'test/widget_test.dart'])
      path: File(path).readAsStringSync(),
  };
  await _flutter([
    'create',
    '--platforms=android',
    '--org=com.becoming',
    '--project-name=becoming',
    '.',
  ]);
  own.forEach((path, text) => File(path).writeAsStringSync(text));

  _manifest();
  _noBackup();
  _gradle();
  _signing();
  _firebase();
  _widget();
  _copy('tool/res', 'android/app/src/main/res');
  _copy('tool/kotlin', 'android/app/src/main/kotlin/com/becoming/becoming');
  stdout.writeln('Added the app icon and the home screen widget');
  await _flutter(['pub', 'get']);

  stdout.writeln('\nReady. Connect an Android phone and start: flutter run');
}

Future<void> _flutter(List<String> arguments) async {
  stdout.writeln('> flutter ${arguments.join(' ')}');
  final process = await Process.start(
    'flutter',
    arguments,
    runInShell: true,
    mode: ProcessStartMode.inheritStdio,
  );
  if (await process.exitCode != 0) {
    _stop('"flutter ${arguments.first}" did not work. Read the message above.');
  }
}

void _manifest() {
  final file = File('android/app/src/main/AndroidManifest.xml');
  var text = file.readAsStringSync();
  if (text.contains(_marker)) return;

  const permissions = '''
    <!-- $_marker -->
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-permission android:name="android.permission.RECORD_AUDIO" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission
        android:name="android.permission.WRITE_EXTERNAL_STORAGE"
        android:maxSdkVersion="29"
        tools:replace="android:maxSdkVersion" />
    <uses-feature android:name="android.hardware.camera" android:required="false" />
''';
  const receivers = '''
        <!-- Daily reminders -->
        <receiver
            android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"
            android:exported="false" />
        <receiver
            android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver"
            android:exported="false">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED" />
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED" />
                <action android:name="android.intent.action.QUICKBOOT_POWERON" />
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON" />
            </intent-filter>
        </receiver>
''';

  // "tools:replace" settles a clash with the camera plugin's own limit.
  text = text.replaceFirst(
    '<manifest ',
    '<manifest xmlns:tools="http://schemas.android.com/tools" ',
  );
  text = text.replaceFirst('<application', '$permissions\n    <application');
  text = text.replaceFirst('</application>', '$receivers    </application>');
  text = text.replaceFirst(
    RegExp('android:label="[^"]*"'),
    'android:label="Becoming"',
  );
  file.writeAsStringSync(text);
  stdout.writeln('Added the permissions and reminders');
}

/// Days and clips stay on the phone, as the app and its privacy policy say, so
/// Android must not copy them to Google Drive.
void _noBackup() {
  final file = File('android/app/src/main/AndroidManifest.xml');
  final text = file.readAsStringSync();
  if (text.contains('android:allowBackup')) return;
  file.writeAsStringSync(
    text.replaceFirst(
      '<application',
      '<application\n        android:allowBackup="false"',
    ),
  );
  stdout.writeln('Turned off cloud backup');
}

void _gradle() {
  final kotlin = File('android/app/build.gradle.kts');
  final groovy = File('android/app/build.gradle');
  final isKotlin = kotlin.existsSync();
  final file = isKotlin ? kotlin : groovy;
  if (!file.existsSync()) _stop('The Android build file is missing.');
  final text = file.readAsStringSync();
  if (text.contains(_marker)) return;

  // The reminders package needs Android SDK 37 and desugaring.
  final extra = isKotlin
      ? '''

// $_marker
android {
    compileSdk = 37
    compileOptions {
        isCoreLibraryDesugaringEnabled = true
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
'''
      : '''

// $_marker
android {
    compileSdk 37
    compileOptions {
        coreLibraryDesugaringEnabled true
    }
}

dependencies {
    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'
}
''';
  file.writeAsStringSync('$text$extra');
  stdout.writeln('Prepared the Android build');
}

/// Signs release builds with the upload key named in android/key.properties.
/// Without that file they keep the debug key, which Google Play refuses.
void _signing() {
  const marker = 'becoming-signing';
  final file = File('android/app/build.gradle.kts');
  if (!file.existsSync()) {
    stdout.writeln('Release signing needs build.gradle.kts, so it was skipped');
    return;
  }
  final text = file.readAsStringSync();
  if (text.contains(marker)) return;
  file.writeAsStringSync('''$text
// $marker
val uploadKeyFile = rootProject.file("key.properties")
if (uploadKeyFile.exists()) {
    val uploadKey = uploadKeyFile.readLines()
        .filter { "=" in it }
        .associate { it.substringBefore("=").trim() to it.substringAfter("=").trim() }
    android {
        signingConfigs {
            create("upload") {
                storeFile = file(uploadKey.getValue("storeFile"))
                storePassword = uploadKey.getValue("storePassword")
                keyAlias = uploadKey.getValue("keyAlias")
                keyPassword = uploadKey.getValue("keyPassword")
            }
        }
        buildTypes {
            getByName("release") {
                signingConfig = signingConfigs.getByName("upload")
            }
        }
    }
}
''');
  stdout.writeln('Prepared release signing');
}

/// Crash reports and simple usage numbers. Nothing is sent until the app has
/// read the user's choice, and never the advertising id.
void _firebase() {
  // Kept out of git. The app's page in the Firebase console has it.
  final config = File('tool/google-services.json');
  if (!config.existsSync()) {
    _stop(
      'Download google-services.json from the Firebase project '
      'becoming-habit-0a7f and put it in the tool folder.',
    );
  }
  // Written, not copied: a running Gradle can block replacing the file.
  File(
    'android/app/google-services.json',
  ).writeAsBytesSync(config.readAsBytesSync());

  _patch('android/settings.gradle.kts', 'com.google.gms.google-services', (
    text,
  ) {
    const kotlin = 'id("org.jetbrains.kotlin.android")';
    final line = text.split('\n').firstWhere(
      (l) => l.contains(kotlin),
      orElse: () => _stop('The Kotlin plugin is missing in settings.gradle.kts.'),
    );
    return text.replaceFirst(
      line,
      '${line.trimRight()}\n'
      '    id("com.google.gms.google-services") version "4.6.0" apply false\n'
      '    id("com.google.firebase.crashlytics") version "3.0.8" apply false',
    );
  });
  _patch(
    'android/app/build.gradle.kts',
    'com.google.gms.google-services',
    (text) => text.replaceFirst(
      'id("com.android.application")',
      'id("com.android.application")\n'
          '    id("com.google.gms.google-services")\n'
          '    id("com.google.firebase.crashlytics")',
    ),
  );
  _patch(
    'android/app/src/main/AndroidManifest.xml',
    'firebase_analytics_collection_enabled',
    (text) {
      const off = [
        'firebase_analytics_collection_enabled',
        'firebase_crashlytics_collection_enabled',
        'google_analytics_adid_collection_enabled',
        'google_analytics_ssaid_collection_enabled',
        'google_analytics_default_allow_ad_personalization_signals',
      ];
      const removed = [
        'com.google.android.gms.permission.AD_ID',
        'android.permission.ACCESS_ADSERVICES_AD_ID',
        'android.permission.ACCESS_ADSERVICES_ATTRIBUTION',
      ];
      final settings = [
        for (final name in off)
          '        <meta-data android:name="$name" android:value="false" />\n',
      ].join();
      final permissions = [
        for (final name in removed)
          '    <uses-permission android:name="$name" tools:node="remove" />\n',
      ].join();
      return text
          .replaceFirst('    <application', '$permissions\n    <application')
          .replaceFirst('    </application>', '$settings    </application>');
    },
  );
  stdout.writeln('Prepared Firebase');
}

/// The two sizes of the home screen widget, from tool/kotlin.
void _widget() {
  String receiver(String name, String info) => '''
        <receiver
            android:name=".$name"
            android:exported="false"
            android:label="Becoming">
            <intent-filter>
                <action android:name="android.appwidget.action.APPWIDGET_UPDATE" />
                <action android:name="android.intent.action.TIME_SET" />
                <action android:name="android.intent.action.TIMEZONE_CHANGED" />
            </intent-filter>
            <meta-data
                android:name="android.appwidget.provider"
                android:resource="@xml/$info" />
        </receiver>
''';
  _patch(
    'android/app/src/main/AndroidManifest.xml',
    'StreakWidget',
    (text) => text.replaceFirst(
      '    </application>',
      '        <!-- Home screen widget -->\n'
      '${receiver('StreakWidget', 'streak_widget_wide')}'
      '${receiver('SmallStreakWidget', 'streak_widget_small')}'
      '    </application>',
    ),
  );
}

/// Changes a file once: not when it already has [done] in it.
void _patch(String path, String done, String Function(String text) change) {
  final file = File(path);
  final text = file.readAsStringSync();
  if (!text.contains(done)) file.writeAsStringSync(change(text));
}

void _copy(String from, String to) {
  for (final item in Directory(from).listSync(recursive: true).whereType<File>()) {
    final path = item.path.replaceAll(r'\', '/').replaceFirst('$from/', '');
    final target = File('$to/$path');
    target.parent.createSync(recursive: true);
    item.copySync(target.path);
  }
}

Never _stop(String message) {
  stderr.writeln('\n$message');
  exit(1);
}

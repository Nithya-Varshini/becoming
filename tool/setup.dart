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
  _resources(Directory('tool/res'), 'android/app/src/main/res');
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

void _resources(Directory from, String to) {
  for (final item in from.listSync(recursive: true).whereType<File>()) {
    final path = item.path.replaceAll(r'\', '/').replaceFirst('tool/res/', '');
    final target = File('$to/$path');
    target.parent.createSync(recursive: true);
    item.copySync(target.path);
  }
  stdout.writeln('Added the app icon');
}

Never _stop(String message) {
  stderr.writeln('\n$message');
  exit(1);
}

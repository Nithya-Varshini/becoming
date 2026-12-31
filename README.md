# Becoming

Do one small task every day, film it, and earn your belts. Android, with tasks, notes and clips kept on the phone.

## Start it

You need Flutter 3.50 or newer (`flutter --version`, then `flutter upgrade` if it is older) and an Android phone or emulator.

```
cd becoming
dart tool/setup.dart
flutter run
```

Before `setup.dart`, download `google-services.json` from the Firebase project `becoming-habit-0a7f` into `tool/`. It is not in git.

`setup.dart` is needed once. It makes the `android` folder with your own Flutter version and adds the permissions, reminders, app icon and home screen widget.

Use a real phone to test filming. An emulator's camera is only a drawing.

## Check it

```
flutter analyze
flutter test
```

## Where things are

```
lib/
  main.dart, app.dart
  router/app_router.dart       every route, in this one file
  core/
    belts.dart                 belts and their days
    network/                   Dio, ready for an API
    services/                  storage, video, permissions, reminders, streak rules
    theme/, widgets/, utils/
  data/models/                 task, day, profile, filter
  features/
    <name>/bloc/               <name>_bloc.dart, <name>_event.dart, <name>_state.dart
    <name>/services/
    <name>/view/
tool/setup.dart                makes the Android folder
tool/kotlin/                   the home screen widget
```

## The rules

- **Streak:** a day counts when any one task is done. One missed day takes one off. Two in a row set it to 0. See `core/services/streak_service.dart`.
- **Day number:** "Day 12" is the twelfth day the task was really done, so belts are always earned.
- **Clips:** five seconds at most. See `RecorderBloc.maxLength` and `features/editor/bloc/trim_rules.dart`.
- **Album videos:** can count for today or yesterday.

## Crashes and usage

Release builds send crashes and simple events to the Firebase project `becoming-habit-0a7f`, unless the user turns it off under You. Everything goes through `UsageService`. To try it in a debug build:

```
flutter run --dart-define=USAGE=true
```

## Add a server later

```
flutter run --dart-define=API_URL=https://your-server.com
```

Call `ApiClient` from the feature services (`tasks_service.dart`, `profile_service.dart`). The blocs and screens stay as they are.

## Not in this version

Sign-in (there is no server), and editing or sharing a recap as one video.

The font is Schibsted Grotesk, under the SIL Open Font License (`assets/fonts/OFL.txt`).

## Release

`store/CHECKLIST.md` has every step to Google Play, and `store/listing.md` the text. Releases are built and signed on your own computer.

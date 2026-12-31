# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Becoming is an Android-only Flutter app (Flutter 3.50+): do one small task every day, film it, earn belts. Tasks, notes and clips stay on the phone; release builds send only crashes and simple events to Firebase. There is no sign-in or server, and recaps can't be edited or shared as one video.

## Commands

```
dart tool/setup.dart     # once: generates android/ and patches it
flutter run              # add --dart-define=API_URL=https://... to point at a server
flutter analyze
flutter test
flutter test test/streak_service_test.dart
flutter test --plain-name "two missed days in a row start it again"
```

Filming needs a real phone to test; an emulator's camera is only a drawing.

## The Android folder is generated

`tool/setup.dart` runs `flutter create --platforms=android`, then adds the manifest permissions and reminder receivers, the Gradle settings (compileSdk 37, desugaring), the resources in `tool/res/` and the Kotlin files in `tool/kotlin/`. So make native changes in `setup.dart`, `tool/res/` or `tool/kotlin/`, and copy them to `android/`.

- The manifest and Gradle patches are skipped when the `becoming-setup` marker is already there, so an edit to them does not reach an existing `android/` folder.
- `flutter create` would overwrite some project files. `setup.dart` restores only those listed in its `own` map; add to the list if another one needs protecting.

## Architecture

Flow: view → bloc → feature service → core service (`StorageService`, `MediaService`). `main.dart` opens the core services and `app.dart` provides them.

- `ProfileBloc` and `TasksBloc` are app-wide. `RecorderBloc`, `EditorBloc` and `RecapBloc` are created by their own screen. Not every feature has a bloc or service; `home`, `me`, `onboarding` and `streak` are views over the two app-wide blocs.
- `TasksState` holds all tasks and all entries (one finished day of one task). Streak, day numbers and belts are computed from the entries, never stored.
- Blocs emit the new state first and write to disk afterwards.
- Celebrations are driven by `TasksState.completion`: `_onCompletion` in `app.dart` opens the "done" screen, and `afterDone()` in `app_router.dart` chooses what follows. Screens add `TaskCompleted` and leave that navigation to this listener. A tap on Today adds `TaskTicked` instead: its news (a new belt, 60 days, the night screen) waits until `TickSettled`, or comes along when the same day is filmed. `celebrate: false` suppresses the screen, except for a new belt or the 60-day streak.
- `UsageService` is the only code that talks to Firebase. Never pass it anything the user wrote or filmed, or an id. A new kind of data also needs a change to `privacy_screen.dart`, `docs/privacy.html` and the Data safety answers in `store/CHECKLIST.md`.
- The home screen widget is drawn by `tool/kotlin/WidgetPainter.kt`, also when the app is closed. `widgetPlan()` (`features/tasks/services/widget_plan.dart`) works out what it shows on the coming days and `app.dart` saves it after each change, so streak rules stay in Dart. `widget_picture.dart` is the same drawing for the page that asks to add it; change both together. It starts at 3 x 2, because app icons stand in places that are higher than wide and this comes out as a square. It can be resized, and is drawn for whatever size it gets. A mood shows either an avatar or a cut-out from `assets/widget/`, and the flame keeps its own colours on every background.
- The splash screen has two halves: Android shows the logo on a colour (`tool/res/`: `splash_logo.png`, `becoming_sky`, `values-v31/styles.xml`), then `features/splash/view/splash.dart` goes on from the same picture. Change both together. Only `main.dart` turns it on, so tests start without it.
- The logo is `tool/logo.svg`. After a change, save it as `tool/logo.png` (1152 wide, without a background) and run `flutter test tool/app_icon.dart`, which makes the app icon, the splash picture and `assets/avatars/logo.png`.
- Recaps (`features/recaps/services/recap_service.dart`) are computed: the last seven days, and the first 7, 30, 100 and 365. Each needs at least two filmed days.
- `app.dart` also re-syncs reminders when the profile or today's flame changes, and re-checks the date when the app resumes.
- The four main pages share one `AppDock` through the `ShellRoute` in `app_router.dart`, so pages don't add the bar themselves. Each route says how its page moves (`_Move`: push, rise or fade).
- All routes are in `router/app_router.dart`; use `AppRoutes` rather than path strings. Routes that need `extra` redirect away when it is missing.

## Storage

Hive boxes of JSON strings, with hand-written `toJson`/`fromJson` and no code generation. A new model field needs a default in `fromJson`, or data already on phones fails to load.

`Entry.clip` and `Entry.thumb` are file names inside the app's clips folder, not paths; resolve them with `MediaService.file()`. `TasksService` deletes replaced and orphaned files.

## Domain rules

- A day is a local date at midnight. Use `core/utils/day.dart` (`dayOf`, `addDays`, `dayKey`) instead of `Duration` arithmetic on dates.
- Streak (`core/services/streak_service.dart`): a day counts when any task is done; one missed day takes one off; two in a row reset to 0; today is never missed while it isn't over; days on which every task was paused are left out (`Task.restedOn`).
- "Day 12" is the twelfth day the task was actually done, so belts (`core/belts.dart`) are earned per task.
- A pause (`Task.pauses`) has a first day and a day to come back, so a task returns by itself. Ask `TasksState.isPaused` and never compare dates in a screen.
- Only today and yesterday can be filled in (enforced in `TasksBloc`).
- A day can hold a video or a photo (`Entry.kind`). Clips are five seconds at most. The limit is set twice: `RecorderBloc.maxLength` and `features/editor/bloc/trim_rules.dart`.
- `ClipFilter` matrices have no offset column, so the on-screen preview and the rendered video match.

## Conventions

- Import `package:material_ui/material_ui.dart`, not `package:flutter/material.dart`.
- Build screens from `core/widgets/`: `AppPage` for a page, `MomentPage` for a big moment, `showAppSheet` for a sheet, and `Panel`, `Section`, `TopBar`, `PillButton`, `Pressable`. Text styles come from `AppText`, spaces, sizes and corners from `Space`, `Sizes` and `Corners` (`core/theme/app_sizes.dart`), and colours from `context.colors` (follows dark/light) or `Palette` (fixed).
- The coach is `CoachAvatar(pose, belt, width)`, put together from `assets/avatars/parts/` as `avatars.json` says. Lists use `SmallAvatar`. Give text in tests the app's font with `loadApp()` from `test/support.dart`.
- `ApiClient` is wired up but unused. To add a server, call it from the feature services so blocs and screens stay unchanged.

## Design

Every screen is on Version 3. What was decided for it:

@design-v3/CONTEXT.md

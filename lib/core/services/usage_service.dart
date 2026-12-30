import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// The only place that sends anything to Firebase: crashes and simple events.
///
/// Never send what the user wrote or filmed: no names, tasks, goals, notes,
/// ids or files. The privacy policy promises this.
class UsageService {
  UsageService._(this._analytics, this._crashes);

  /// Sends nothing, for tests and when Firebase can't start.
  UsageService.off() : _analytics = null, _crashes = null;

  /// Debug builds stay quiet, unless started with `--dart-define=USAGE=true`.
  static const _wanted = kReleaseMode || bool.fromEnvironment('USAGE');

  final FirebaseAnalytics? _analytics;
  final FirebaseCrashlytics? _crashes;
  bool _sharing = false;

  static Future<UsageService> open({required bool share}) async {
    if (!_wanted) return UsageService.off();
    try {
      await Firebase.initializeApp();
      final usage = UsageService._(
        FirebaseAnalytics.instance,
        FirebaseCrashlytics.instance,
      );
      await usage.setSharing(on: share);
      usage._catchErrors();
      return usage;
    } catch (e) {
      // The app works without Firebase.
      debugPrint('Usage reports are off: $e');
      return UsageService.off();
    }
  }

  Future<void> setSharing({required bool on}) async {
    _sharing = on;
    await _analytics?.setAnalyticsCollectionEnabled(on);
    await _crashes?.setCrashlyticsCollectionEnabled(on);
    if (!on) {
      await _analytics?.resetAnalyticsData();
      await _crashes?.deleteUnsentReports();
    }
  }

  /// [screen] is the pattern of a route, such as /task/:id, without real ids.
  void screen(String screen) => _send(
    (a) => a.logScreenView(screenName: screen, screenClass: 'Becoming'),
  );

  void taskAdded() => _event('task_added');

  void taskDone({required int dayNumber, required bool filmed}) =>
      _event('task_done', {'day_number': dayNumber, 'filmed': filmed ? 1 : 0});

  void beltEarned(String belt) => _event('belt_earned', {'belt': belt});

  void sixtyDays() => _event('streak_60');

  void _event(String name, [Map<String, Object>? parameters]) =>
      _send((a) => a.logEvent(name: name, parameters: parameters));

  void _send(Future<void> Function(FirebaseAnalytics analytics) send) {
    final analytics = _analytics;
    if (analytics == null || !_sharing) return;
    unawaited(
      send(analytics).catchError((Object e) => debugPrint('Not sent: $e')),
    );
  }

  void _catchErrors() {
    final show = FlutterError.onError;
    FlutterError.onError = (details) {
      show?.call(details);
      if (!details.silent) _report(details.exception, details.stack);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      _report(error, stack);
      return true;
    };
  }

  void _report(Object error, StackTrace? stack) {
    if (!_sharing) return;
    unawaited(
      _crashes?.recordError(safeText(error), stack, fatal: true) ??
          Future<void>.value(),
    );
  }

  /// What went wrong, without the data it went wrong on. A [FormatException]
  /// quotes the text it could not read, which can be a task or a note.
  @visibleForTesting
  static String safeText(Object error) => error is FormatException
      ? 'FormatException: ${error.message}'
      : '${error.runtimeType}: ${'$error'.split('\n').first}';
}

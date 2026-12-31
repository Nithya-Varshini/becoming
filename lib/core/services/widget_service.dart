import 'dart:convert';

import 'package:flutter/services.dart';

/// The widget on the home screen. It is drawn by Android, from what is saved
/// here: see tool/kotlin/StreakWidget.kt.
class WidgetService {
  WidgetService() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'open') onOpen?.call();
    });
  }

  static const _channel = MethodChannel('becoming/widget');

  /// The widget was tapped while the app was already open.
  VoidCallback? onOpen;

  Future<void> save(Map<String, dynamic> plan) =>
      _call('save', jsonEncode(plan));

  /// Not every home screen lets an app add its widget.
  Future<bool> canPin() async => await _call('canPin') ?? false;

  /// Android asks the user, and puts the widget on the home screen.
  Future<bool> pin() async => await _call('pin') ?? false;

  Future<bool?> _call(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<bool>(method, arguments);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}

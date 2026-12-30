import 'dart:io';

import 'package:becoming/features/me/view/privacy_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the web page says the same as the app', () {
    final page = File('docs/privacy.html').readAsStringSync();
    for (final (title, text) in PrivacyScreen.sections) {
      expect(page, contains('<h2>$title</h2>'));
      for (final line in text.split('\n')) {
        expect(page, contains('<p>$line</p>'));
      }
    }
  });
}

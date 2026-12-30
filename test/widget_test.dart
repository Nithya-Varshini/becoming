import 'dart:io';

import 'package:becoming/core/belts.dart';
import 'package:becoming/data/models/task.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('belts change on the right days', () {
    expect(Belt.forDays(0), Belt.white);
    expect(Belt.forDays(6), Belt.white);
    expect(Belt.forDays(7), Belt.yellow);
    expect(Belt.forDays(99), Belt.orange);
    expect(Belt.forDays(100), Belt.teal);
    expect(Belt.forDays(1000), Belt.black);
    expect(Belt.progress(12), closeTo(5 / 23, .001));
  });

  test('the days to the next belt read well', () {
    expect(Belt.toNext(12), '18 days to orange');
    expect(Belt.toNext(29), '1 day to orange');
    expect(Belt.toNext(1000), 'Your last belt');
  });

  test('tasks saved by the first version keep a fitting picture', () {
    Task saved(String icon) => Task.fromJson({
      'id': '1',
      'name': 'Drink 2 litres',
      'icon': icon,
      'pathDays': 100,
      'startDay': '2026-12-01',
    });

    const old = {
      'drop': 'drink',
      'shoe': 'jog',
      'book': 'study',
      'pencil': 'study',
      'moon': 'sleep',
      'note': 'dance',
    };
    for (final MapEntry(key: before, value: now) in old.entries) {
      expect(saved(before).icon, now);
    }
    for (final icon in taskIcons) {
      expect(saved(icon).icon, icon);
      final belt = icon == 'eat' ? 'white' : 'black';
      expect(
        File('assets/avatars/small/${icon}_$belt.webp').existsSync(),
        isTrue,
      );
    }
    expect(saved('something else').icon, 'drink');
  });
}

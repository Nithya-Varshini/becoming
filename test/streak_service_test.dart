import 'package:becoming/core/services/streak_service.dart';
import 'package:becoming/core/utils/day.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = StreakService();
  final today = DateTime(2026, 12, 29);

  /// Reads a pattern like '1101', where the last sign is today.
  Streak streakOf(String pattern) => service.calculate([
    for (var i = 0; i < pattern.length; i++)
      if (pattern[i] == '1') addDays(today, i - pattern.length + 1),
  ], today);

  test('nothing done yet', () {
    expect(streakOf('0').count, 0);
    expect(streakOf('0').litToday, false);
  });

  test('every day adds one, and today lights the flame', () {
    expect(streakOf('111').count, 3);
    expect(streakOf('111').litToday, true);
  });

  test('today is not a missed day while it is not over', () {
    final s = streakOf('110');
    expect(s.count, 2);
    expect(s.litToday, false);
    expect(s.missedInARow, 0);
  });

  test('one missed day takes one off', () {
    final s = streakOf('1111100');
    expect(s.count, 4);
    expect(s.missedOne, true);
    expect(streakOf('1111101').count, 5);
  });

  test('two missed days in a row start it again', () {
    final s = streakOf('11111000');
    expect(s.count, 0);
    expect(s.startedOver, true);
    expect(s.best, 5);
    expect(streakOf('11111001').count, 1);
  });

  test('single misses never add up to a reset', () {
    expect(streakOf('11110110111').count, 7);
  });

  test('blue starts at 60, and only after a task today', () {
    expect(streakOf('1' * 59).isBlue, false);
    expect(streakOf('1' * 60).isBlue, true);
    expect(streakOf('${'1' * 60}0').isBlue, false);
  });

  test('two tasks on one day count once', () {
    expect(service.calculate([today, today], today).count, 1);
  });
}

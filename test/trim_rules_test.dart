import 'package:becoming/features/editor/bloc/trim_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Duration s(double seconds) =>
      Duration(milliseconds: (seconds * 1000).round());

  test('a filmed clip is kept whole', () {
    final rules = TrimRules(s(5.3));
    expect(rules.first, (start: Duration.zero, end: s(5.3)));
  });

  test('a long album video starts with its first five seconds', () {
    expect(TrimRules(s(30)).first, (start: Duration.zero, end: s(5)));
  });

  test('the selection never gets longer than five seconds', () {
    final rules = TrimRules(s(30));
    expect(rules.moveEnd((start: s(2), end: s(6)), s(20)).end, s(7));
    expect(rules.moveStart((start: s(10), end: s(14)), s(1)).start, s(9));
  });

  test('the selection never gets shorter than one second', () {
    final rules = TrimRules(s(30));
    expect(rules.moveEnd((start: s(2), end: s(6)), s(1)).end, s(3));
    expect(rules.moveStart((start: s(2), end: s(6)), s(9)).start, s(5));
  });

  test('moving the selection keeps its length and stays inside', () {
    final rules = TrimRules(s(30));
    expect(rules.moveAll((start: s(2), end: s(5)), s(40)), (
      start: s(27),
      end: s(30),
    ));
  });
}

import 'package:becoming/core/services/usage_service.dart';
import 'package:becoming/data/models/profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a crash report never quotes what the user wrote', () {
    const error = FormatException(
      'Unexpected character',
      '{"note":"secret"}',
      2,
    );
    expect(
      UsageService.safeText(error),
      'FormatException: Unexpected character',
    );
    expect(
      UsageService.safeText(StateError('No task\nnote: secret')),
      isNot(contains('secret')),
    );
  });

  test('the choice to share is kept', () {
    final saved = const Profile().toJson()..remove('shareUsage');
    expect(Profile.fromJson(saved).shareUsage, isTrue);

    final off = const Profile().copyWith(shareUsage: false);
    expect(Profile.fromJson(off.toJson()).shareUsage, isFalse);
  });
}

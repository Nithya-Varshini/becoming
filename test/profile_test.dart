import 'dart:io';

import 'package:becoming/core/widgets/user_picture.dart';
import 'package:becoming/data/models/profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every picture of the user is there', () {
    for (final face in Face.values) {
      expect(File(face.asset).existsSync(), isTrue, reason: face.asset);
    }
  });

  test('new users start in light mode, others keep their choice', () {
    expect(const Profile().darkMode, isFalse);
    for (final dark in [true, false]) {
      final saved = const Profile().copyWith(darkMode: dark).toJson();
      expect(Profile.fromJson(saved).darkMode, dark);
    }
  });
}

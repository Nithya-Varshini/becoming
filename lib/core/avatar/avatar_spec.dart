import 'dart:convert';

import 'package:flutter/services.dart';

import '../belts.dart';

/// The 26 things the coach can be doing. The small ones start with "m".
enum Pose {
  thumbs,
  wink,
  drink,
  jog,
  study,
  sleep,
  sad,
  happy,
  excited,
  build,
  think,
  party,
  love,
  eat,
  angry,
  cook,
  shock,
  dance,
  wave,
  mHello('m_hello'),
  mPeek('m_peek'),
  mTired('m_tired'),
  mCheer('m_cheer'),
  mHide('m_hide'),
  mShy('m_shy'),
  mRoll('m_roll');

  const Pose([this._file]);

  final String? _file;

  /// The name in avatars.json and in the picture files.
  String get id => _file ?? name;
}

/// One picture of an avatar. [box] is a fraction of the whole avatar.
class AvatarPart {
  AvatarPart.fromJson(Map<String, dynamic> j)
    : file = j['file'] as String,
      box = Rect.fromLTWH(_num(j['x']), _num(j['y']), _num(j['w']), _num(j['h'])),
      pivot = switch (j['pivot']) {
        [final num x, final num y] => Offset(x.toDouble(), y.toDouble()),
        _ => null,
      },
      mirrored = j['mirrored'] as bool? ?? false,
      move = j['move'] as String? ?? 'still',
      index = j['index'] as int? ?? 0;

  final String file;
  final Rect box;

  /// The point it turns around, as a fraction of the whole avatar.
  final Offset? pivot;
  final bool mirrored;
  final String move;
  final int index;

  String get asset => 'assets/avatars/parts/$file';
}

/// How one avatar is put together, read from avatars.json.
class AvatarSpec {
  AvatarSpec.fromJson(Map<String, dynamic> j)
    : ratio = _num(j['width']) / _num(j['height']),
      bodyMove = j['bodyMove'] as String,
      phase = _num(j['phase']),
      foot = Offset(_num(_map(j['foot'])['centreX']), _num(_map(j['foot'])['y'])),
      footWidth = _num(_map(j['foot'])['width']),
      shadow = j['shadow'] as bool,
      headband = _part(j['headband']),
      base = _part(j['base'])!,
      belts = {
        for (final e in _map(j['belts'] ?? const <String, dynamic>{}).entries)
          Belt.values.byName(e.key): _part(e.value)!,
      },
      eyelids = _part(j['eyelids']),
      arm = _part(j['arm']),
      extras = [for (final e in j['extras'] as List) _part(e)!];

  /// Width divided by height.
  final double ratio;
  final String bodyMove;

  /// Seconds that keep avatars from moving in step.
  final double phase;
  final Offset foot;
  final double footWidth;
  final bool shadow;
  final AvatarPart? headband;

  /// The body. It already wears the yellow belt.
  final AvatarPart base;
  final Map<Belt, AvatarPart> belts;
  final AvatarPart? eyelids;
  final AvatarPart? arm;
  final List<AvatarPart> extras;

  /// Every picture needed to show it with this belt.
  Iterable<AvatarPart> partsWith(Belt belt) =>
      [headband, base, belts[belt], eyelids, arm, ...extras].nonNulls;

  static Map<Pose, AvatarSpec> _all = const {};

  static AvatarSpec of(Pose pose) => _all[pose]!;

  /// Reads all avatars. Called once, before the app starts.
  static Future<void> load() async {
    final json = _map(
      jsonDecode(await rootBundle.loadString('assets/avatars/avatars.json')),
    );
    _all = {
      for (final pose in Pose.values) pose: AvatarSpec.fromJson(_map(json[pose.id])),
    };
  }
}

double _num(Object? v) => (v! as num).toDouble();

Map<String, dynamic> _map(Object? v) => v! as Map<String, dynamic>;

AvatarPart? _part(Object? v) => v == null ? null : AvatarPart.fromJson(_map(v));

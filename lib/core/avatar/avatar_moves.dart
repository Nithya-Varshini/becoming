import 'package:flutter/widgets.dart';

/// Where a part is at one moment. [x] and [y] are fractions of the part's own
/// size, [turn] is in degrees.
typedef Frame = ({double x, double y, double turn, double sx, double sy});

const Frame restFrame = (x: 0, y: 0, turn: 0, sx: 1, sy: 1);

Frame _f({double x = 0, double y = 0, double turn = 0, double sx = 1, double? sy}) =>
    (x: x, y: y, turn: turn, sx: sx, sy: sy ?? sx);

/// One looping movement, with the timing from the design's motion.css.
class Move {
  Move(
    this.seconds, {
    this.frames = const {},
    this.fades = const {},
    this.curve = Curves.easeInOut,
    this.alternate = false,
    this.origin = Alignment.center,
  });

  /// How long one loop takes.
  final double seconds;

  /// Position by moment in the loop, from 0 to 1.
  final Map<double, Frame> frames;

  /// Opacity by moment in the loop, from 0 to 1.
  final Map<double, double> fades;

  /// Applied between each two moments, not to the loop as a whole.
  final Curve curve;

  /// Every second loop runs backwards.
  final bool alternate;

  /// The point it turns and grows around, unless the part has its own pivot.
  final Alignment origin;

  Frame frameAt(double time) =>
      _between(frames, _moment(time), _mixFrames) ?? restFrame;

  double opacityAt(double time) =>
      _between(fades, _moment(time), (a, b, t) => a + (b - a) * t) ?? 1;

  double _moment(double time) {
    final loops = time / seconds;
    final part = loops - loops.floor();
    return alternate && loops.floor().isOdd ? 1 - part : part;
  }

  T? _between<T>(
    Map<double, T> track,
    double moment,
    T Function(T a, T b, double t) mix,
  ) {
    MapEntry<double, T>? from;
    for (final to in track.entries) {
      if (moment <= to.key) {
        if (from == null || moment == to.key) return to.value;
        final t = (moment - from.key) / (to.key - from.key);
        return mix(from.value, to.value, curve.transform(t));
      }
      from = to;
    }
    return from?.value;
  }

  static Frame _mixFrames(Frame a, Frame b, double t) => (
    x: a.x + (b.x - a.x) * t,
    y: a.y + (b.y - a.y) * t,
    turn: a.turn + (b.turn - a.turn) * t,
    sx: a.sx + (b.sx - a.sx) * t,
    sy: a.sy + (b.sy - a.sy) * t,
  );
}

Move _arm(double side) {
  final rest = _f();
  final up = _f(turn: 9 * side);
  final down = _f(turn: -7 * side);
  return Move(
    2.6,
    frames: {
      0: rest,
      .08: up,
      .16: down,
      .24: up,
      .32: down,
      .40: up,
      .48: down,
      .58: rest,
      1: rest,
    },
  );
}

Move _shadow(double seconds, {bool alternate = false}) => Move(
  seconds,
  frames: {0: _f(), .5: _f(sx: .8), 1: _f()},
  fades: {0: 1, .5: .1 / .16, 1: 1},
  alternate: alternate,
);

/// All movements, by the names used in avatars.json.
final Map<String, Move> avatarMoves = {
  // The whole body
  'breathe': Move(
    2.8,
    frames: {0: _f(), .5: _f(sx: .992, sy: 1.02), 1: _f()},
  ),
  'snore': Move(
    3.6,
    frames: {0: _f(), .5: _f(sx: 1.012, sy: 1.035), 1: _f()},
  ),
  'sob': Move(
    2.2,
    frames: {0: _f(), .5: _f(sx: 1.012, sy: .98), 1: _f()},
  ),
  'tilt': Move(
    3.4,
    frames: {0: _f(turn: -1.4), .5: _f(turn: 1.8), 1: _f(turn: -1.4)},
  ),
  'sway': Move(
    .96,
    frames: {
      0: _f(turn: -4),
      .5: _f(y: -.025, sx: .99, sy: 1.02),
      1: _f(turn: 4),
    },
    alternate: true,
  ),
  'jog': Move(
    .52,
    frames: {
      0: _f(turn: -1.6, sx: 1.01, sy: .985),
      1: _f(y: -.05, turn: 1.6),
    },
    alternate: true,
  ),
  'hop': Move(
    1.15,
    frames: {
      0: _f(sx: 1.03, sy: .955),
      .18: _f(y: -.01, sx: .985, sy: 1.025),
      .5: _f(y: -.08),
      .82: _f(y: -.01, sx: .99, sy: 1.02),
      1: _f(sx: 1.03, sy: .955),
    },
    curve: const Cubic(.4, 0, .6, 1),
  ),
  'bounce': Move(
    .8,
    frames: {
      0: _f(sx: 1.014, sy: .978),
      1: _f(y: -.015, sx: .99, sy: 1.02),
    },
    alternate: true,
  ),
  'shake': Move(
    2.4,
    frames: {
      0: _f(),
      .56: _f(),
      .60: _f(x: -.009),
      .64: _f(x: .009),
      .68: _f(x: -.009),
      .72: _f(x: .009),
      .76: _f(x: -.009),
      .80: _f(x: .009),
      .84: _f(x: -.009),
      .88: _f(x: .009),
      1: _f(),
    },
    curve: Curves.linear,
  ),
  'rock': Move(
    1.7,
    frames: {0: _f(turn: -9), 1: _f(turn: 10)},
    alternate: true,
  ),
  'peek': Move(
    4.6,
    frames: {
      0: _f(x: .26),
      .16: _f(x: .26),
      .34: _f(),
      .82: _f(),
      1: _f(x: .26),
    },
  ),

  // Parts of the body
  'lid': Move(
    4.4,
    fades: {0: 0, .929: 0, .93: 1, .969: 1, .97: 0, 1: 0},
    curve: Curves.linear,
  ),
  'tl': Move(
    1.5,
    frames: {0: _f(turn: -3), 1: _f(turn: 5)},
    alternate: true,
  ),
  'arm': _arm(1),
  'armr': _arm(-1),

  // The shadow, under a body that leaves the ground
  'shadow_hop': _shadow(1.15),
  'shadow_jog': _shadow(.52, alternate: true),

  // Things around the body
  'star': Move(
    1.8,
    frames: {0: _f(), .5: _f(turn: 18, sx: .55), 1: _f()},
    fades: {0: 1, .5: .55, 1: 1},
  ),
  'heart': Move(
    2.6,
    frames: {
      0: _f(y: .45, sx: .4),
      .25: _f(),
      .7: _f(y: -.28),
      1: _f(y: -.6, sx: .9),
    },
    fades: {0: 0, .25: 1, .7: 1, 1: 0},
    curve: Curves.easeIn,
  ),
  'zed': Move(
    3.6,
    frames: {
      0: _f(x: -.3, y: .5, sx: .4),
      .3: _f(),
      .7: _f(),
      1: _f(x: .25, y: -.55, sx: 1.1),
    },
    fades: {0: 0, .3: 1, .7: 1, 1: 0},
  ),
  'drop': Move(
    1.1,
    frames: {0: _f(y: -.45), 1: _f(y: .45)},
    fades: {0: 0, .25: 1, .7: 1, 1: 0},
    curve: Curves.linear,
  ),
  'cloud': Move(
    4,
    frames: {0: _f(x: -.03), 1: _f(x: .03)},
    alternate: true,
  ),
  'note': Move(
    1.92,
    frames: {0: _f(y: .08, turn: -10), 1: _f(y: -.14, turn: 10)},
    alternate: true,
  ),
  'bang': Move(
    2.4,
    frames: {
      0: _f(),
      .5: _f(),
      .58: _f(turn: -6, sx: 1.28),
      .66: _f(sx: .94),
      .74: _f(turn: 4, sx: 1.1),
      1: _f(),
    },
    origin: Alignment.bottomCenter,
  ),
  'ask': Move(
    2.4,
    frames: {0: _f(turn: -12), 1: _f(y: -.04, turn: 10)},
    alternate: true,
    origin: Alignment.bottomCenter,
  ),
  'bulb': Move(
    2.4,
    frames: {
      0: _f(),
      .6: _f(),
      .7: _f(turn: -5, sx: 1.16),
      .8: _f(turn: 4, sx: 1.04),
      1: _f(),
    },
  ),
  'puff': Move(
    2.4,
    frames: {
      0: _f(y: .125, sx: .5),
      .46: _f(y: .125, sx: .5),
      .62: _f(),
      .8: _f(),
      1: _f(y: -.253, sx: 1.15),
    },
    fades: {0: 0, .46: 0, .62: 1, .8: 1, 1: 0},
    curve: Curves.easeOut,
  ),
  'dash': Move(
    .52,
    frames: {0: _f(x: -.26), 1: _f(x: .22)},
    fades: {0: 0, .4: 1, 1: 0},
    curve: Curves.linear,
  ),
  'sweat': Move(
    1.04,
    frames: {0: _f(x: .35, y: .25, sx: .6), 1: _f(x: -.2, y: -.1)},
    fades: {0: 0, .35: 1, 1: 0},
    curve: Curves.easeOut,
  ),
  'line': Move(
    1.3,
    fades: {0: 1, .55: .15, 1: 1},
    // Jumps from one to the other.
    curve: const Threshold(1),
  ),
  'fall': Move(
    3,
    frames: {0: _f(y: -.09), 1: _f(y: .12)},
    fades: {0: 0, .15: 1, .8: 1, 1: 0},
    curve: Curves.linear,
  ),
  'egg': Move(
    1.7,
    frames: {
      0: _f(y: .42),
      .5: _f(y: -.26, turn: -14),
      1: _f(y: .42),
    },
    curve: const Cubic(.35, 0, .65, 1),
  ),
  'still': Move(1),
};

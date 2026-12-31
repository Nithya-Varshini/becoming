import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../avatar/avatar_moves.dart';
import '../avatar/avatar_spec.dart';
import '../belts.dart';
import '../theme/app_colors.dart';

/// The coach, built from parts that each move a little.
class CoachAvatar extends StatefulWidget {
  const CoachAvatar(
    this.pose, {
    super.key,
    required this.belt,
    required this.width,
    this.still = false,
    this.popIn = true,
    this.shadow = true,
    this.onDark = false,
    this.beltBefore,
  });

  final Pose pose;
  final Belt belt;

  /// The height follows from the pose.
  final double width;

  /// Never moves, for example in a list.
  final bool still;

  /// Grows from the feet when it first appears.
  final bool popIn;
  final bool shadow;

  /// Makes the Zs light, so they can be seen on a dark background.
  final bool onDark;

  /// Worn at first. Then the new belt is drawn over it.
  final Belt? beltBefore;

  /// Loads the pictures of an avatar on the next screen, so it isn't late.
  static Future<void> precache(BuildContext context, Pose pose, Belt belt) =>
      Future.wait([
        for (final part in AvatarSpec.of(pose).partsWith(belt))
          precacheImage(
            AssetImage(part.asset),
            context,
            onError: (e, _) => debugPrint('${part.file} is missing: $e'),
          ),
      ]);

  /// The largest width at which this pose fits in [room].
  static double fit(Pose pose, Size room) =>
      math.min(room.width, room.height * AvatarSpec.of(pose).ratio);

  @override
  State<CoachAvatar> createState() => _CoachAvatarState();
}

/// A still picture of an avatar, for lists and anything below 70 points.
class SmallAvatar extends StatelessWidget {
  const SmallAvatar(
    this.picture, {
    super.key,
    required this.belt,
    required this.size,
  });

  /// One of the task pictures.
  final String picture;
  final Belt belt;
  final double size;

  @override
  Widget build(BuildContext context) {
    // This one has a single look.
    final worn = picture == 'eat' ? Belt.white : belt;
    return Image.asset(
      'assets/avatars/small/${picture}_${worn.name}.webp',
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
  }
}

/// Loads the avatars of the next screen while this one is open.
class PrecacheAvatars extends StatefulWidget {
  const PrecacheAvatars(this.avatars, {super.key, required this.child});

  final List<(Pose, Belt)> avatars;
  final Widget child;

  @override
  State<PrecacheAvatars> createState() => _PrecacheAvatarsState();
}

class _PrecacheAvatarsState extends State<PrecacheAvatars> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    for (final (pose, belt) in widget.avatars) {
      unawaited(CoachAvatar.precache(context, pose, belt));
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _CoachAvatarState extends State<CoachAvatar>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  /// Seconds this avatar has been moving.
  final _time = ValueNotifier<double>(0);
  double _timeBefore = 0;

  /// All pictures are loaded.
  bool _ready = false;
  bool _calm = false;
  bool _onScreen = true;
  bool _checking = false;
  List<ScrollableState> _scrollables = const [];
  List<ScrollPosition> _positions = const [];

  bool get _moving => !widget.still && !_calm;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(
      (elapsed) => _time.value =
          _timeBefore + elapsed.inMicroseconds / Duration.microsecondsPerSecond,
    );
    // After the first frame, because loading needs the inherited widgets.
    scheduleMicrotask(_load);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _calm = MediaQuery.disableAnimationsOf(context);
    _watchScrolling();
    _startOrStop();
  }

  @override
  void didUpdateWidget(CoachAvatar old) {
    super.didUpdateWidget(old);
    if (old.pose != widget.pose) {
      _ready = false;
      _ticker.stop();
      _timeBefore = _time.value = 0;
      unawaited(_load());
    }
    _startOrStop();
  }

  @override
  void dispose() {
    for (final p in _positions) {
      p.removeListener(_scrolled);
    }
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    final pose = widget.pose;
    await Future.wait([
      for (final belt in {widget.belt, ?widget.beltBefore})
        CoachAvatar.precache(context, pose, belt),
    ]);
    if (!mounted || pose != widget.pose) return;
    setState(() => _ready = true);
    _checkOnScreen();
    _startOrStop();
  }

  void _startOrStop() {
    final run = _ready && _moving && _onScreen;
    if (run && !_ticker.isActive) {
      unawaited(_ticker.start());
    } else if (!run && _ticker.isActive) {
      _ticker.stop();
      _timeBefore = _time.value;
    }
  }

  /// A hidden page stops its tickers by itself. Scrolling away doesn't, so
  /// follow every scroll view around this avatar.
  void _watchScrolling() {
    for (final p in _positions) {
      p.removeListener(_scrolled);
    }
    final found = <ScrollableState>[];
    var next = Scrollable.maybeOf(context);
    while (next != null) {
      found.add(next);
      next = Scrollable.maybeOf(next.context);
    }
    _scrollables = found;
    _positions = [for (final s in found) s.position..addListener(_scrolled)];
  }

  void _scrolled() {
    if (_checking) return;
    _checking = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checking = false;
      if (!mounted) return;
      _checkOnScreen();
      _startOrStop();
    });
  }

  void _checkOnScreen() {
    final me = _globalBox(context);
    if (me == null) return;
    // Stars and hops go a little outside the box.
    final around = me.inflate(me.height * .15);
    _onScreen = _scrollables.every(
      (s) => _globalBox(s.context)?.overlaps(around) ?? true,
    );
  }

  static Rect? _globalBox(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
  }

  @override
  Widget build(BuildContext context) {
    final spec = AvatarSpec.of(widget.pose);
    final layers = _layersOf(spec);
    return ExcludeSemantics(
      child: SizedBox(
        width: widget.width,
        height: widget.width / spec.ratio,
        child: RepaintBoundary(
          child: Flow.unwrapped(
            clipBehavior: Clip.none,
            delegate: _AvatarDelegate(
              time: _time,
              layers: layers,
              bodyMove: avatarMoves[spec.bodyMove]!,
              visible: _ready,
              moving: _moving,
              popIn: widget.popIn,
            ),
            children: [for (final layer in layers) layer.child],
          ),
        ),
      ),
    );
  }

  List<_Layer> _layersOf(AvatarSpec spec) {
    final belt = spec.belts[widget.belt];
    final before = spec.belts[widget.beltBefore];
    final swaps = _ready && _moving && widget.beltBefore != null;
    return [
      if (spec.shadow && widget.shadow)
        _Layer(
          box: Rect.fromCenter(
            center: spec.foot,
            width: spec.footWidth * 1.12,
            height: .055,
          ),
          move: avatarMoves['shadow_${spec.bodyMove}'],
          opacity: .16,
          child: const DecoratedBox(
            decoration: ShapeDecoration(
              color: Palette.ink,
              shape: OvalBorder(),
            ),
          ),
        ),
      if (spec.headband case final part?)
        _picture(part, move: 'tl', from: spec.phase, inBody: true),
      _picture(spec.base, inBody: true),
      if (swaps && before != null)
        // The yellow belt is part of the coach, so the old one goes away.
        _picture(before, inBody: true, wipe: belt == null ? _Wipe.out : null),
      if (belt != null)
        _picture(belt, inBody: true, wipe: swaps ? _Wipe.into : null),
      if (spec.eyelids case final part?)
        _picture(
          part,
          move: 'lid',
          from: spec.phase,
          inBody: true,
          restOpacity: 0,
        ),
      if (spec.arm case final part?)
        _picture(part, move: part.mirrored ? 'armr' : 'arm', inBody: true),
      for (final part in spec.extras)
        _picture(
          part,
          move: part.move,
          from: part.index * .8 + spec.phase * .3,
          light: widget.onDark && part.move == 'zed',
        ),
    ];
  }

  _Layer _picture(
    AvatarPart part, {
    String? move,
    double from = 0,
    bool inBody = false,
    double restOpacity = 1,
    bool light = false,
    _Wipe? wipe,
  }) {
    Widget image = Image.asset(
      part.asset,
      key: ValueKey(part.file),
      fit: BoxFit.fill,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      excludeFromSemantics: true,
    );
    if (wipe != null) image = _WipeBelt(wipe, child: image);
    return _Layer(
      box: part.box,
      pivot: part.pivot,
      move: move == null ? null : avatarMoves[move]!,
      from: from,
      inBody: inBody,
      restOpacity: restOpacity,
      child: light ? ColorFiltered(colorFilter: _invert, child: image) : image,
    );
  }
}

enum _Wipe { into, out }

/// Shows or hides a belt from the left to the right.
class _WipeBelt extends StatelessWidget {
  const _WipeBelt(this.wipe, {required this.child});

  final _Wipe wipe;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween<double>(begin: 0, end: 1),
    duration: const Duration(milliseconds: 2200),
    // Waits a moment first.
    curve: const Interval(.32, 1, curve: Cubic(.5, 0, .3, 1)),
    builder: (_, t, child) =>
        ClipRect(clipper: _WipeClipper(wipe, t), child: child),
    child: child,
  );
}

class _WipeClipper extends CustomClipper<Rect> {
  const _WipeClipper(this.wipe, this.t);

  final _Wipe wipe;
  final double t;

  @override
  Rect getClip(Size size) => switch (wipe) {
    _Wipe.into => Rect.fromLTRB(0, 0, size.width * t, size.height),
    _Wipe.out => Rect.fromLTRB(size.width * t, 0, size.width, size.height),
  };

  @override
  bool shouldReclip(_WipeClipper old) => old.t != t || old.wipe != wipe;
}

/// The same as `invert(.92)` in the design.
const _invert = ColorFilter.matrix([
  -.84, 0, 0, 0, 234.6, //
  0, -.84, 0, 0, 234.6, //
  0, 0, -.84, 0, 234.6, //
  0, 0, 0, 1, 0, //
]);

class _Layer {
  const _Layer({
    required this.box,
    required this.child,
    this.pivot,
    this.move,
    this.from = 0,
    this.inBody = false,
    this.opacity = 1,
    this.restOpacity = 1,
  });

  final Rect box;
  final Widget child;
  final Offset? pivot;
  final Move? move;

  /// Seconds into the loop where it starts.
  final double from;

  /// Moves along with the body.
  final bool inBody;
  final double opacity;

  /// The opacity when nothing moves.
  final double restOpacity;
}

/// Draws the parts. Only this runs on every frame, nothing is built again.
class _AvatarDelegate extends FlowDelegate {
  _AvatarDelegate({
    required this.time,
    required this.layers,
    required this.bodyMove,
    required this.visible,
    required this.moving,
    required this.popIn,
  }) : super(repaint: time);

  final ValueNotifier<double> time;
  final List<_Layer> layers;
  final Move bodyMove;
  final bool visible;
  final bool moving;
  final bool popIn;

  static const _feet = Offset(.5, .96);
  static const _popSeconds = .5;
  static const _popCurve = Cubic(.3, 1.6, .5, 1);

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) {
    final whole = constraints.biggest;
    final box = layers[i].box;
    return BoxConstraints.tight(
      Size(box.width * whole.width, box.height * whole.height),
    );
  }

  @override
  void paintChildren(FlowPaintingContext context) {
    if (!visible) return;
    final size = context.size;
    final t = time.value;
    final feet = _feet.scale(size.width, size.height);

    var whole = Matrix4.identity();
    if (moving && popIn && t < _popSeconds) {
      final scale = .72 + .28 * _popCurve.transform(t / _popSeconds);
      whole = _matrix((x: 0, y: 0, turn: 0, sx: scale, sy: scale), size, feet);
    }
    final body = moving
        ? whole.multiplied(_matrix(bodyMove.frameAt(t), size, feet))
        : whole;

    for (final (i, layer) in layers.indexed) {
      final box = Rect.fromLTWH(
        layer.box.left * size.width,
        layer.box.top * size.height,
        layer.box.width * size.width,
        layer.box.height * size.height,
      );
      final move = moving ? layer.move : null;
      final place = Matrix4.translationValues(box.left, box.top, 0);
      if (move != null) {
        final origin =
            layer.pivot?.scale(size.width, size.height) ??
            move.origin.withinRect(box);
        place.multiply(
          _matrix(move.frameAt(t + layer.from), box.size, origin - box.topLeft),
        );
      }
      context.paintChild(
        i,
        transform: (layer.inBody ? body : whole).multiplied(place),
        opacity:
            layer.opacity *
            (move?.opacityAt(t + layer.from) ?? layer.restOpacity),
      );
    }
  }

  /// Grows, turns and then moves a part of this [size] around [origin].
  static Matrix4 _matrix(Frame f, Size size, Offset origin) {
    final angle = f.turn * math.pi / 180;
    final a = math.cos(angle) * f.sx;
    final b = math.sin(angle) * f.sx;
    final c = -math.sin(angle) * f.sy;
    final d = math.cos(angle) * f.sy;
    final x = origin.dx + f.x * size.width - a * origin.dx - c * origin.dy;
    final y = origin.dy + f.y * size.height - b * origin.dx - d * origin.dy;
    return Matrix4(a, b, 0, 0, c, d, 0, 0, 0, 0, 1, 0, x, y, 0, 1);
  }

  @override
  bool shouldRelayout(_AvatarDelegate old) => old.layers != layers;

  @override
  bool shouldRepaint(_AvatarDelegate old) =>
      old.layers != layers ||
      old.visible != visible ||
      old.moving != moving ||
      old.popIn != popIn;
}

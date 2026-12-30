import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Moves [child] in an endless loop. Still when animations are turned off.
class Loop extends StatefulWidget {
  const Loop({
    super.key,
    required this.duration,
    required this.matrix,
    required this.child,
    this.alignment = Alignment.center,
  });

  final Duration duration;

  /// The transform at a moment in the loop, from 0 to 1.
  final Matrix4 Function(double t) matrix;

  /// The point that stays in place.
  final Alignment alignment;
  final Widget child;

  @override
  State<Loop> createState() => _LoopState();
}

class _LoopState extends State<Loop> with SingleTickerProviderStateMixin {
  late final AnimationController _move;

  @override
  void initState() {
    super.initState();
    _move = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _move
        ..stop()
        ..value = 0;
    } else if (!_move.isAnimating) {
      unawaited(_move.repeat());
    }
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _move,
      builder: (_, child) => Transform(
        alignment: widget.alignment,
        transform: widget.matrix(_move.value),
        child: child,
      ),
      child: widget.child,
    ),
  );
}

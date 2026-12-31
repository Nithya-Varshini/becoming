import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';

/// The film strip with a handle on each side. Drag a handle to make the clip
/// shorter or longer, or drag the middle to move the whole selection.
class TrimBar extends StatefulWidget {
  const TrimBar({
    super.key,
    required this.strip,
    required this.length,
    required this.start,
    required this.end,
    required this.position,
    required this.onStart,
    required this.onEnd,
    required this.onMove,
  });

  final List<Uint8List> strip;
  final Duration length;
  final Duration start;
  final Duration end;
  final ValueNotifier<Duration> position;
  final ValueChanged<Duration> onStart;
  final ValueChanged<Duration> onEnd;
  final ValueChanged<Duration> onMove;

  @override
  State<TrimBar> createState() => _TrimBarState();
}

enum _Grip { start, end, middle }

class _TrimBarState extends State<TrimBar> {
  static const _handle = 22.0;
  static const _height = Sizes.button;

  _Grip? _grip;
  double _from = 0;
  double _moved = 0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final track = box.maxWidth - _handle * 2;
      final total = widget.length.inMilliseconds;
      if (total == 0) return const SizedBox(height: _height);

      double x(Duration d) => track * d.inMilliseconds / total;
      Duration time(double x) =>
          Duration(milliseconds: (x / track * total).round());

      final left = x(widget.start);
      final right = x(widget.end);

      void begin(DragStartDetails d) {
        final at = d.localPosition.dx - _handle;
        // The nearest handle wins, also when a finger lands a little beside it.
        final toStart = (at - (left - _handle / 2)).abs();
        final toEnd = (at - (right + _handle / 2)).abs();
        if (toStart < 30 && toStart <= toEnd) {
          _grip = _Grip.start;
        } else if (toEnd < 30) {
          _grip = _Grip.end;
        } else if (at > left && at < right) {
          _grip = _Grip.middle;
        } else {
          _grip = null;
        }
        _from = _grip == _Grip.end ? right : left;
        _moved = 0;
      }

      void drag(DragUpdateDetails d) {
        _moved += d.delta.dx;
        final to = time((_from + _moved).clamp(0.0, track));
        switch (_grip) {
          case _Grip.start:
            widget.onStart(to);
          case _Grip.end:
            widget.onEnd(to);
          case _Grip.middle:
            widget.onMove(to);
          case null:
            break;
        }
      }

      return Semantics(
        label: 'Trim the clip',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: begin,
          onHorizontalDragUpdate: drag,
          onHorizontalDragEnd: (_) => _grip = null,
          child: SizedBox(
            height: _height,
            child: Stack(
              children: [
                Positioned(
                  left: _handle,
                  right: _handle,
                  top: 5,
                  bottom: 5,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Row(
                      children: [
                        for (final picture in widget.strip)
                          Expanded(
                            child: Image.memory(
                              picture,
                              fit: BoxFit.cover,
                              height: double.infinity,
                              gaplessPlayback: true,
                              excludeFromSemantics: true,
                            ),
                          ),
                        if (widget.strip.isEmpty)
                          const Expanded(
                            child: ColoredBox(color: Palette.slate),
                          ),
                      ],
                    ),
                  ),
                ),
                _shade(_handle, left),
                _shade(_handle + right, track - right),
                Positioned(
                  left: left,
                  width: right - left + _handle * 2,
                  top: 0,
                  bottom: 0,
                  child: const _Frame(handle: _handle),
                ),
                ValueListenableBuilder<Duration>(
                  valueListenable: widget.position,
                  builder: (context, at, child) => Positioned(
                    left: _handle + x(at).clamp(left, right) - 1.5,
                    top: 5,
                    bottom: 5,
                    width: 3,
                    child: child!,
                  ),
                  child: const IgnorePointer(
                    child: ColoredBox(color: Palette.milk),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _shade(double left, double width) => Positioned(
    left: left,
    width: width < 0 ? 0 : width,
    top: 5,
    bottom: 5,
    child: ColoredBox(color: context.colors.ground.withValues(alpha: .6)),
  );
}

class _Frame extends StatelessWidget {
  const _Frame({required this.handle});

  final double handle;

  @override
  Widget build(BuildContext context) {
    final color = Belt.yellow.color;
    Widget grip(bool isLeft) => Container(
      width: handle,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.horizontal(
          left: Radius.circular(isLeft ? 14 : 0),
          right: Radius.circular(isLeft ? 0 : 14),
        ),
      ),
      child: Container(
        width: 3,
        height: 22,
        decoration: BoxDecoration(
          color: Palette.ink,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        grip(true),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(color: color, width: 5),
              ),
            ),
          ),
        ),
        grip(false),
      ],
    );
  }
}

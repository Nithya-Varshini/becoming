import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import 'app_icon.dart';

/// Anything that can be tapped. It shrinks a little while pressed.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.label,
    this.selected,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// Read aloud by screen readers instead of the child.
  final String? label;
  final bool? selected;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool down) {
    if (widget.onTap != null) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: widget.onTap != null,
    selected: widget.selected,
    label: widget.label,
    excludeSemantics: widget.label != null,
    onTap: widget.label != null ? widget.onTap : null,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      child: AnimatedScale(
        scale: _down ? .95 : 1,
        duration: const Duration(milliseconds: 180),
        curve: const Cubic(.3, 1.4, .5, 1),
        child: widget.child,
      ),
    ),
  );
}

enum _Look { main, light, plain }

/// The app's round-ended button. The plain one is dark, and there is only one
/// of those on a screen.
class PillButton extends StatelessWidget {
  const PillButton(
    this.text, {
    super.key,
    required this.onTap,
    this.color,
    this.textColor,
    this.icon,
    this.height = Sizes.button,
    this.border,
    this.offColor,
    this.offTextColor,
  }) : _look = _Look.main;

  /// A second choice.
  const PillButton.light(
    this.text, {
    super.key,
    required this.onTap,
    this.icon,
    this.height = Sizes.button,
  }) : _look = _Look.light,
       color = null,
       textColor = null,
       border = null,
       offColor = null,
       offTextColor = null;

  /// Only text, for the least important choice.
  const PillButton.text(
    this.text, {
    super.key,
    required this.onTap,
    this.textColor,
  }) : _look = _Look.plain,
       icon = null,
       height = Sizes.smallButton,
       color = null,
       border = null,
       offColor = null,
       offTextColor = null;

  final String text;
  final VoidCallback? onTap;
  final _Look _look;

  /// Only for a button on a coloured page. Follows dark and light mode when it
  /// isn't given.
  final Color? color;
  final Color? textColor;
  final String? icon;
  final double height;
  final Color? border;

  /// How it looks while it can't be pressed. Faded when these aren't given.
  final Color? offColor;
  final Color? offTextColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final off = onTap == null;
    final (back, front) = switch (_look) {
      _Look.main when off && color == null => (c.dock, c.sub),
      _Look.main => (color ?? c.on, textColor ?? c.onText),
      _Look.light => (c.dock, off ? c.sub : c.text),
      _Look.plain => (Colors.transparent, textColor ?? (off ? c.sub : c.text)),
    };
    final text = off ? offTextColor ?? front : front;
    return Pressable(
      onTap: onTap,
      child: Opacity(
        opacity: off && color != null && offColor == null ? .45 : 1,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: Space.large),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: off ? offColor ?? back : back,
            borderRadius: Corners.round,
            border: border == null
                ? null
                : Border.all(color: border!, width: 1.5),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  AppIcon(icon!, color: text),
                  const SizedBox(width: Space.small),
                ],
                Text(
                  this.text,
                  maxLines: 1,
                  style: AppText.name.copyWith(color: text),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Two buttons side by side, equally wide.
class ButtonPair extends StatelessWidget {
  const ButtonPair(this.left, this.right, {super.key});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: left),
      const SizedBox(width: Space.small),
      Expanded(child: right),
    ],
  );
}

class RoundButton extends StatelessWidget {
  const RoundButton(
    this.icon, {
    super.key,
    required this.onTap,
    required this.label,
    this.color = Colors.transparent,
    this.iconColor,
    this.size = Sizes.touch,
  });

  final String icon;
  final VoidCallback? onTap;
  final String label;
  final Color color;

  /// The same as the text around it when it isn't given.
  final Color? iconColor;
  final double size;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    label: label,
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: AppIcon(icon, color: iconColor),
    ),
  );
}

/// The round tick on a task.
class TickButton extends StatelessWidget {
  const TickButton({
    super.key,
    required this.on,
    required this.onTap,
    required this.label,
    required this.color,
    required this.tickColor,
    required this.lineColor,
    this.size = 44,
  });

  final bool on;
  final VoidCallback onTap;
  final String label;
  final Color color;
  final Color tickColor;
  final Color lineColor;
  final double size;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    label: label,
    selected: on,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? color : color.withValues(alpha: 0),
        border: Border.all(color: on ? color : lineColor, width: 2),
      ),
      child: on ? AppIcon(AppIcons.check, color: tickColor, width: 2.6) : null,
    ),
  );
}

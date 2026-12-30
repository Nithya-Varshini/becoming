import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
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
        scale: _down ? .96 : 1,
        duration: const Duration(milliseconds: 120),
        child: widget.child,
      ),
    ),
  );
}

/// The app's round-ended button.
class PillButton extends StatelessWidget {
  const PillButton(
    this.text, {
    super.key,
    required this.onTap,
    required this.color,
    required this.textColor,
    this.icon,
    this.height = 60,
    this.border,
    this.offColor,
    this.offTextColor,
  });

  final String text;
  final VoidCallback? onTap;
  final Color color;
  final Color textColor;
  final String? icon;
  final double height;
  final Color? border;

  /// How it looks while it can't be pressed. Faded when these aren't given.
  final Color? offColor;
  final Color? offTextColor;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: Opacity(
      opacity: onTap == null && offColor == null ? .45 : 1,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: onTap == null ? offColor ?? color : color,
          borderRadius: BorderRadius.circular(height / 2),
          border: border == null ? null : Border.all(color: border!, width: 1.5),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                AppIcon(icon!, size: 22, color: textColor, width: 2.1),
                const SizedBox(width: 9),
              ],
              Text(
                text,
                maxLines: 1,
                style: body(
                  17,
                  color: onTap == null ? offTextColor ?? textColor : textColor,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class RoundButton extends StatelessWidget {
  const RoundButton(
    this.icon, {
    super.key,
    required this.onTap,
    required this.label,
    required this.color,
    required this.iconColor,
    this.size = 50,
  });

  final String icon;
  final VoidCallback? onTap;
  final String label;
  final Color color;
  final Color iconColor;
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

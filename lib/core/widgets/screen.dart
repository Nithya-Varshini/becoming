import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../belts.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';
import 'pressable.dart';

/// A full page in one colour. It fills the phone, so a [Spacer] pushes the
/// button down, and it scrolls when the phone is small or the text is large.
class Screen extends StatelessWidget {
  const Screen({
    super.key,
    required this.children,
    this.color,
    this.textColor,
    this.gap = 8,
    this.bottom,
  });

  final List<Widget> children;
  final Color? color;
  final Color? textColor;
  final double gap;

  /// Stays at the bottom and never scrolls.
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final ground = color ?? context.colors.ground;
    final text = textColor ?? context.colors.text;
    final darkGround =
        ThemeData.estimateBrightnessForColor(ground) == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: darkGround ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: ground,
        body: SafeArea(
          child: DefaultTextStyle(
            style: body(16, color: text),
            child: Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: box.maxHeight),
                        child: IntrinsicHeight(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(10, 12, 10, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: _spaced(children),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                ?bottom,
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _spaced(List<Widget> items) => [
    for (final (i, w) in items.indexed) ...[
      if (i > 0 && w is! Spacer && items[i - 1] is! Spacer) SizedBox(height: gap),
      w,
    ],
  ];
}

/// A rounded card.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.color,
    this.textColor,
    this.padding = const EdgeInsets.all(20),
    this.radius = 34,
    this.onTap,
  });

  final Widget child;
  final Color? color;
  final Color? textColor;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color ?? context.colors.tile,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: textColor == null
          ? child
          : DefaultTextStyle.merge(
              style: TextStyle(color: textColor),
              child: child,
            ),
    );
    return onTap == null ? card : Pressable(onTap: onTap, child: card);
  }
}

/// Back or close, a title, and something on the right.
class TopBar extends StatelessWidget {
  const TopBar(
    this.title, {
    super.key,
    this.onBack,
    this.close = false,
    this.trailing = const [],
    this.buttonColor,
    this.iconColor,
  });

  final String title;
  final VoidCallback? onBack;
  final bool close;
  final List<Widget> trailing;
  final Color? buttonColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 50,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          if (onBack != null) ...[
            RoundButton(
              close ? AppIcons.close : AppIcons.back,
              onTap: onBack,
              label: close ? 'Close' : 'Back',
              color: buttonColor ?? context.colors.tile,
              iconColor: iconColor ?? context.colors.text,
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: heading(20),
            ),
          ),
          for (final w in trailing) ...[const SizedBox(width: 10), w],
        ],
      ),
    ),
  );
}

/// Two or three choices side by side.
class Segments extends StatelessWidget {
  const Segments({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: c.tile,
        borderRadius: BorderRadius.circular(29),
      ),
      child: Row(
        children: [
          for (final (i, label) in labels.indexed)
            Expanded(
              child: Pressable(
                onTap: () => onChanged(i),
                selected: i == selected,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == selected ? c.on : c.on.withValues(alpha: 0),
                    borderRadius: BorderRadius.circular(23),
                  ),
                  child: Text(
                    label,
                    style: body(
                      17,
                      weight: FontWeight.w600,
                      color: i == selected ? c.onText : c.text,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Children in rows of [columns] of equal width.
class Rows extends StatelessWidget {
  const Rows({super.key, required this.children, this.columns = 2, this.gap = 8});

  final List<Widget> children;
  final int columns;
  final double gap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var r = 0; r < children.length; r += columns) ...[
        if (r > 0) SizedBox(height: gap),
        Row(
          children: [
            for (var i = r; i < r + columns; i++) ...[
              if (i > r) SizedBox(width: gap),
              Expanded(
                child: i < children.length ? children[i] : const SizedBox(),
              ),
            ],
          ],
        ),
      ],
    ],
  );
}

/// A line of text to fill in, with only a line below it.
class LineField extends StatelessWidget {
  const LineField({
    super.key,
    required this.controller,
    required this.hint,
    this.label,
    this.size = 19,
    this.weight = FontWeight.w500,
    this.color,
    this.hintColor,
    this.lineColor,
    this.lineWidth = 1.5,
    this.pad = 11,
    this.maxLength,
    this.onChanged,
    this.autofocus = false,
    this.action = TextInputAction.next,
  });

  final TextEditingController controller;
  final String hint;
  final String? label;
  final double size;
  final FontWeight weight;
  final Color? color;
  final Color? hintColor;
  final Color? lineColor;
  final double lineWidth;

  /// Space above and below the text.
  final double pad;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final TextInputAction action;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Without this, text fields space their letters out.
    final spacing = size >= 30 ? size * -.03 : 0.0;
    final line = UnderlineInputBorder(
      borderSide: BorderSide(color: lineColor ?? c.sub.withValues(alpha: .5), width: lineWidth),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) Text(label!, style: body(15, color: c.sub)),
        TextField(
          controller: controller,
          autofocus: autofocus,
          onChanged: onChanged,
          textInputAction: action,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: [
            if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
          ],
          cursorColor: color ?? c.text,
          style: body(
            size,
            color: color ?? c.text,
            weight: weight,
          ).copyWith(letterSpacing: spacing),
          decoration: InputDecoration(
            isDense: true,
            hintText: hint,
            hintStyle: body(
              size,
              color: hintColor ?? c.sub,
              weight: weight,
            ).copyWith(letterSpacing: spacing),
            contentPadding: EdgeInsets.symmetric(vertical: pad),
            enabledBorder: line,
            focusedBorder: line.copyWith(
              borderSide: BorderSide(color: color ?? c.text, width: lineWidth + .5),
            ),
          ),
        ),
      ],
    );
  }
}

/// Asks before something that can't be undone.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async {
  final c = context.colors;
  return await showModalBottomSheet<bool>(
        context: context,
        backgroundColor: c.tile,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(38)),
        ),
        builder: (sheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: heading(28, color: c.text)),
                const SizedBox(height: 8),
                Text(message, style: body(17, color: c.sub)),
                const SizedBox(height: 22),
                PillButton(
                  action,
                  onTap: () => Navigator.of(sheet).pop(true),
                  color: c.on,
                  textColor: c.onText,
                ),
                const SizedBox(height: 8),
                PillButton(
                  'Cancel',
                  onTap: () => Navigator.of(sheet).pop(false),
                  color: c.soft,
                  textColor: c.text,
                ),
              ],
            ),
          ),
        ),
      ) ??
      false;
}

void showNote(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Belt.yellow.color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Text(text, style: body(16, color: Palette.ink, weight: FontWeight.w500)),
      ),
    );
}

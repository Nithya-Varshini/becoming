import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';
import 'pressable.dart';
import 'sheet.dart';

/// A Version 2 page. New screens use `AppPage`.
///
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
      value: darkGround
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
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
      if (i > 0 && w is! Spacer && items[i - 1] is! Spacer)
        SizedBox(height: gap),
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
    this.padding = const EdgeInsets.all(Space.large),
    this.radius = Corners.cardRadius,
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
    height: Sizes.topBar,
    child: Padding(
      padding: EdgeInsets.only(
        left: onBack == null ? Space.large : Space.tiny,
        right: trailing.isEmpty ? Space.large : Space.tiny,
      ),
      child: Row(
        children: [
          if (onBack != null) ...[
            RoundButton(
              close ? AppIcons.close : AppIcons.back,
              onTap: onBack,
              label: close ? 'Close' : 'Back',
              color: buttonColor ?? Colors.transparent,
              iconColor: iconColor,
            ),
            const SizedBox(width: Space.tiny),
          ],
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.section,
              ),
            ),
          ),
          for (final w in trailing) ...[const SizedBox(width: Space.small), w],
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
  const Rows({
    super.key,
    required this.children,
    this.columns = 2,
    this.gap = 8,
  });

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
      borderSide: BorderSide(
        color: lineColor ?? c.sub.withValues(alpha: .5),
        width: lineWidth,
      ),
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
              borderSide: BorderSide(
                color: color ?? c.text,
                width: lineWidth + .5,
              ),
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
}) async =>
    await showAppSheet<bool>(
      context,
      builder: (sheet) => [
        SheetTitle(title, message),
        SheetButtons([
          PillButton(action, onTap: () => Navigator.of(sheet).pop(true)),
          PillButton.text(
            'Cancel',
            onTap: () => Navigator.of(sheet).pop(false),
          ),
        ]),
      ],
    ) ??
    false;

/// A short message above the bar at the bottom.
void showNote(
  BuildContext context,
  String text, {
  String? action,
  VoidCallback? onAction,
}) {
  final c = context.colors;
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: c.on,
        margin: const EdgeInsets.fromLTRB(
          Space.large,
          0,
          Space.large,
          Space.small,
        ),
        padding: EdgeInsets.only(
          left: Space.section,
          right: action == null ? Space.section : Space.small,
        ),
        shape: const RoundedRectangleBorder(borderRadius: Corners.card),
        duration: action == null
            ? const Duration(seconds: 4)
            : const Duration(milliseconds: 4500),
        content: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Sizes.button),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: Space.medium),
                  child: Text(
                    text,
                    maxLines: action == null ? null : 2,
                    overflow: action == null ? null : TextOverflow.ellipsis,
                    style: AppText.detail.copyWith(color: c.onText),
                  ),
                ),
              ),
              if (action != null)
                PillButton.text(
                  action,
                  textColor: c.onText,
                  onTap: () {
                    messenger.hideCurrentSnackBar();
                    onAction?.call();
                  },
                ),
            ],
          ),
        ),
      ),
    );
}

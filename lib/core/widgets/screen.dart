import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import 'app_icon.dart';
import 'pressable.dart';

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

/// A short message above the bar at the bottom.
void showNote(BuildContext context, String text) {
  final c = context.colors;
  ScaffoldMessenger.of(context)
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
        padding: const EdgeInsets.symmetric(
          horizontal: Space.section,
          vertical: Space.large,
        ),
        shape: const RoundedRectangleBorder(borderRadius: Corners.card),
        content: Text(text, style: AppText.detail.copyWith(color: c.onText)),
      ),
    );
}

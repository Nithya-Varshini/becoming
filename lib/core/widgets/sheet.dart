import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';

/// Slides a sheet up while the page behind gets darker. The parts from
/// [builder] stand under each other, and scroll when they don't fit.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required List<Widget> Function(BuildContext sheet) builder,
  bool handle = true,
}) => showModalBottomSheet<T>(
  context: context,
  // Over the bar at the bottom too.
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: context.colors.ground,
  elevation: 0,
  barrierColor: Palette.shade,
  shape: const RoundedRectangleBorder(borderRadius: Corners.sheet),
  clipBehavior: Clip.antiAlias,
  sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : const AnimationStyle(
          duration: Duration(milliseconds: 340),
          reverseDuration: Duration(milliseconds: 340),
          curve: Cubic(.2, .85, .25, 1),
        ),
  builder: (sheet) => DefaultTextStyle(
    style: AppText.body.copyWith(color: sheet.colors.text),
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        Space.large,
        handle ? Space.medium : Space.section,
        Space.large,
        // Above the keyboard when there is something to type.
        Space.under(sheet) + MediaQuery.viewInsetsOf(sheet).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.section,
        children: [
          if (handle)
            Center(
              child: Container(
                width: Sizes.sheetHandle.width,
                height: Sizes.sheetHandle.height,
                decoration: BoxDecoration(
                  color: sheet.colors.ring,
                  borderRadius: Corners.round,
                ),
              ),
            ),
          ...builder(sheet),
        ],
      ),
    ),
  ),
);

/// The title of a sheet with a line below it.
class SheetTitle extends StatelessWidget {
  const SheetTitle(this.title, this.text, {super.key});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Space.small,
    children: [
      Semantics(header: true, child: Text(title, style: AppText.title)),
      Text(text, style: AppText.body.copyWith(color: context.colors.sub)),
    ],
  );
}

/// Buttons under each other.
class SheetButtons extends StatelessWidget {
  const SheetButtons(this.children, {super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.small,
    children: children,
  );
}

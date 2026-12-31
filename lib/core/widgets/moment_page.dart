import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import 'page_title.dart';

/// A big moment, such as a finished day or a new belt: the coach on a full
/// colour, and a sheet with what it means.
class MomentPage extends StatelessWidget {
  const MomentPage({
    super.key,
    required this.color,
    required this.textColor,
    required this.onLeave,
    this.trailing,
    this.behind,
    required this.above,
    this.aboveSheet = 0,
    this.sheetColor,
    this.sheetTop = Space.section,
    required this.children,
    required this.buttons,
  });

  final Color color;
  final Color textColor;

  /// For the phone's back button.
  final VoidCallback onLeave;

  /// At the top on the right, mostly the streak.
  final Widget? trailing;

  /// Fills everything above the sheet, and goes on a little behind it.
  final Widget? behind;

  /// Between the top and the sheet.
  final Widget above;

  /// The space between [above] and the sheet.
  final double aboveSheet;

  final Color? sheetColor;
  final double sheetTop;
  final List<Widget> children;

  /// Under each other, the most important one first.
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) onLeave();
    },
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: ThemeData.estimateBrightnessForColor(color) == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: color,
        body: DefaultTextStyle(
          style: AppText.body.copyWith(color: textColor),
          child: LayoutBuilder(
            builder: (context, box) => Column(
              children: [
                Expanded(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      if (behind != null)
                        Positioned.fill(bottom: -Space.bottom, child: behind!),
                      Positioned.fill(
                        child: SafeArea(
                          bottom: false,
                          child: Column(
                            children: [
                              if (trailing != null)
                                Container(
                                  height: Sizes.topBar,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: Space.large,
                                  ),
                                  alignment: Alignment.centerRight,
                                  child: trailing,
                                ),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(bottom: aboveSheet),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: above,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                RiseIn(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: box.maxHeight * .66),
                    child: _Sheet(
                      color: sheetColor ?? context.colors.ground,
                      textColor: sheetColor == null
                          ? context.colors.text
                          : textColor,
                      top: sheetTop,
                      buttons: buttons,
                      children: children,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.color,
    required this.textColor,
    required this.top,
    required this.buttons,
    required this.children,
  });

  final Color color;
  final Color textColor;
  final double top;
  final List<Widget> buttons;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: color, borderRadius: Corners.sheet),
    child: DefaultTextStyle.merge(
      style: TextStyle(color: textColor),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                Space.large,
                top,
                Space.large,
                Space.large,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Space.section,
                children: children,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              Space.large,
              Space.small,
              Space.large,
              Space.under(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.small,
              children: buttons,
            ),
          ),
        ],
      ),
    ),
  );
}

/// The coach, with a few big words and a line below it.
class MomentWords extends StatelessWidget {
  const MomentWords({
    super.key,
    required this.coach,
    required this.title,
    required this.text,
  });

  final Widget coach;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Space.large),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Smaller on a low screen, so it always fits.
        Flexible(
          child: FittedBox(fit: BoxFit.scaleDown, child: coach),
        ),
        const SizedBox(height: Space.section),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Semantics(
            header: true,
            child: Text(title, maxLines: 1, style: AppText.big),
          ),
        ),
        const SizedBox(height: Space.tiny),
        Text(
          text,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppText.body.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: Space.large),
      ],
    ),
  );
}

/// A title with a line below it, in the middle.
class CenteredTitle extends StatelessWidget {
  const CenteredTitle(this.title, this.text, {super.key, this.textColor});

  final String title;
  final String text;

  /// The softer text colour when it isn't given.
  final Color? textColor;

  @override
  Widget build(BuildContext context) => Column(
    spacing: Space.small,
    children: [
      PageTitle(title, center: true),
      PageTitle(
        text,
        center: true,
        isHeader: false,
        style: AppText.body.copyWith(color: textColor ?? context.colors.sub),
      ),
    ],
  );
}

/// Comes up a little when the page opens.
class RiseIn extends StatelessWidget {
  const RiseIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? child
      : TweenAnimationBuilder(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 450),
          curve: const Cubic(.2, .8, .2, 1),
          builder: (_, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, 26 * (1 - t)),
              child: child,
            ),
          ),
          child: child,
        );
}

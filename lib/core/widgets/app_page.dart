import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../belts.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import 'app_icon.dart';
import 'pressable.dart';
import 'progress_line.dart';

/// A page: a bar on top, parts that scroll, and buttons that stay at the
/// bottom. The parts fill the page, so a [Spacer] pushes the rest down.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    this.top,
    required this.children,
    this.buttons = const [],
    this.bar,
    this.gap = Space.large,
    this.above = Space.small,
    this.color,
    this.textColor,
  });

  /// [TopBar], [StepBar] or [TitleBar].
  final Widget? top;
  final List<Widget> children;

  /// Under each other, the most important one first.
  final List<Widget> buttons;

  /// The bar with the tabs.
  final Widget? bar;

  /// Between the parts.
  final double gap;

  /// Between the top bar and the first part.
  final double above;

  /// A full colour, for the big moments.
  final Color? color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final ground = color ?? context.colors.ground;
    final isDark =
        ThemeData.estimateBrightnessForColor(ground) == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: ground,
        // Here, so that short messages appear above it.
        bottomNavigationBar: bar == null
            ? null
            : SafeArea(top: false, child: bar!),
        body: DefaultTextStyle(
          style: AppText.body.copyWith(color: textColor ?? context.colors.text),
          child: Column(
            children: [
              SafeArea(bottom: false, child: top ?? const SizedBox()),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            Space.large,
                            above,
                            Space.large,
                            buttons.isEmpty ? Space.section : Space.large,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: _spaced(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (buttons.isNotEmpty)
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
      ),
    );
  }

  List<Widget> _spaced() => [
    for (final (i, part) in children.indexed) ...[
      if (i > 0 && part is! Spacer && children[i - 1] is! Spacer)
        SizedBox(height: gap),
      part,
    ],
  ];
}

/// The top of the four main pages: a large title and the streak.
class TitleBar extends StatelessWidget {
  const TitleBar(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: Sizes.topBar),
    padding: const EdgeInsets.symmetric(horizontal: Space.large),
    child: Row(
      spacing: Space.large,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.title,
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// The top of the first steps: back, and how far along you are.
class StepBar extends StatelessWidget {
  const StepBar({
    super.key,
    required this.progress,
    required this.onBack,
    this.onSkip,
  });

  /// From 0 to 1.
  final double progress;
  final VoidCallback onBack;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: Sizes.topBar,
    child: Row(
      children: [
        const SizedBox(width: Space.tiny),
        RoundButton(AppIcons.back, label: 'Back', onTap: onBack),
        const SizedBox(width: Space.medium),
        Expanded(
          child: ProgressLine(
            progress,
            color: Belt.yellow.color,
            label: 'Set-up progress',
          ),
        ),
        if (onSkip != null)
          Pressable(
            onTap: onSkip,
            child: Container(
              height: Sizes.touch,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: Space.large),
              child: Text(
                'Skip',
                style: AppText.name.copyWith(color: context.colors.sub),
              ),
            ),
          )
        else
          // As wide as the back button, so the line is in the middle.
          const SizedBox(width: Space.tiny + Sizes.touch + Space.medium),
      ],
    ),
  );
}

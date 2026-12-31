import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../home/view/today_scene.dart';

/// The coach in front of the hills, and a sheet that covers the lower half.
class ScenePage extends StatelessWidget {
  const ScenePage({
    super.key,
    this.top,
    required this.coach,
    required this.lower,
    required this.children,
    required this.button,
    this.behind = Space.bottom,
  });

  final Widget? top;
  final Widget coach;

  /// How far the feet are below the edge of the sheet. Less than 0 is above it.
  final double lower;

  /// How far the hills go on behind the sheet.
  final double behind;
  final List<Widget> children;
  final Widget button;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.dark,
    child: Scaffold(
      backgroundColor: context.colors.ground,
      body: LayoutBuilder(
        builder: (context, box) => Column(
          children: [
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    bottom: -behind,
                    child: const TodayScene(night: false, child: SizedBox()),
                  ),
                  if (top != null)
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      child: SafeArea(bottom: false, child: top!),
                    ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: MediaQuery.paddingOf(context).top,
                    bottom: -lower,
                    // Smaller on a low screen, so it always fits.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.bottomCenter,
                      child: coach,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              constraints: BoxConstraints(
                minHeight: box.maxHeight * .48,
                maxHeight: box.maxHeight * .7,
              ),
              decoration: BoxDecoration(
                color: context.colors.ground,
                borderRadius: Corners.sheet,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        Space.large,
                        Space.bottom,
                        Space.large,
                        Space.large,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    child: button,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

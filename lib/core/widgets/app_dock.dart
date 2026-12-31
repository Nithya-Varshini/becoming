import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../router/app_router.dart';
import '../belts.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import 'app_icon.dart';
import 'pressable.dart';

enum DockTab {
  home(AppIcons.home, 'Today', AppRoutes.home),
  progress(AppIcons.belt, 'Progress', AppRoutes.progress),
  recaps(AppIcons.film, 'Recaps', AppRoutes.recaps),
  me(AppIcons.person, 'You', AppRoutes.me);

  const DockTab(this.icon, this.label, this.route);

  final String icon;
  final String label;
  final String route;
}

/// The bar at the bottom of the four main pages. The open tab is yellow.
class AppDock extends StatelessWidget {
  const AppDock(this.current, {super.key});

  final DockTab current;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    Widget pair(List<DockTab> tabs) => Container(
      height: Sizes.dock,
      padding: const EdgeInsets.symmetric(horizontal: Space.small),
      decoration: BoxDecoration(
        color: dark ? c.dock : Palette.ink,
        borderRadius: Corners.round,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.tiny,
        children: [
          for (final tab in tabs)
            MergeSemantics(
              child: Semantics(
                selected: tab == current,
                child: RoundButton(
                  tab.icon,
                  label: tab.label,
                  color: tab == current
                      ? Belt.yellow.color
                      : Colors.transparent,
                  iconColor: tab == current ? Palette.ink : Palette.muted,
                  onTap: tab == current ? () {} : () => context.go(tab.route),
                ),
              ),
            ),
        ],
      ),
    );

    // The back button leads to Today first, and only then out of the app.
    return PopScope(
      canPop: current == DockTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.home);
      },
      child: Padding(
        padding: const EdgeInsets.only(top: Space.tiny, bottom: Space.medium),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: Space.small,
          children: [
            pair(const [DockTab.home, DockTab.progress]),
            RoundButton(
              AppIcons.plus,
              label: 'New task',
              size: Sizes.dock,
              color: Belt.yellow.color,
              iconColor: Palette.ink,
              onTap: () => context.push(AppRoutes.newTask),
            ),
            pair(const [DockTab.recaps, DockTab.me]),
          ],
        ),
      ),
    );
  }
}

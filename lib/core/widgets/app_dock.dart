import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../router/app_router.dart';
import '../belts.dart';
import '../theme/app_colors.dart';
import 'app_icon.dart';
import 'pressable.dart';

enum DockTab {
  home(AppIcons.home, 'Today', AppRoutes.home),
  belts(AppIcons.belt, 'Belts', AppRoutes.belts),
  recaps(AppIcons.film, 'Recaps', AppRoutes.recaps),
  me(AppIcons.person, 'You', AppRoutes.me);

  const DockTab(this.icon, this.label, this.route);

  final String icon;
  final String label;
  final String route;
}

/// The bar at the bottom of the four main pages, until [BottomBar] replaces it.
class AppDock extends StatelessWidget {
  const AppDock(this.current, {super.key});

  final DockTab current;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    Widget pair(List<DockTab> tabs) => Container(
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: dark ? c.dock : Palette.ink,
        borderRadius: BorderRadius.circular(31),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final tab in tabs)
            RoundButton(
              tab.icon,
              label: tab.label,
              color: Colors.transparent,
              iconColor: tab == current ? Palette.milk : Palette.muted,
              onTap: tab == current ? () {} : () => context.go(tab.route),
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
        padding: const EdgeInsets.only(top: 4, bottom: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            pair(const [DockTab.home, DockTab.belts]),
            const SizedBox(width: 6),
            RoundButton(
              AppIcons.plus,
              label: 'New task',
              size: 66,
              color: Belt.yellow.color,
              iconColor: Palette.ink,
              onTap: () => context.push(AppRoutes.newTask),
            ),
            const SizedBox(width: 6),
            pair(const [DockTab.recaps, DockTab.me]),
          ],
        ),
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../belts.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import 'app_icon.dart';
import 'user_picture.dart';

enum BarTab {
  today('Today', AppIcons.home),
  progress('Progress', AppIcons.belt),
  recaps('Recaps', AppIcons.clips),
  you('You');

  const BarTab(this.label, [this.icon]);

  final String label;

  /// You has the user's picture instead.
  final String? icon;
}

/// The four tabs at the bottom of the main pages.
class BottomBar extends StatelessWidget {
  const BottomBar(
    this.current, {
    super.key,
    required this.face,
    required this.belt,
    required this.onTab,
  });

  final BarTab current;
  final Face face;

  /// The user's highest belt.
  final Belt belt;
  final ValueChanged<BarTab> onTab;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: Sizes.bottomBar),
      padding: EdgeInsets.fromLTRB(
        Space.small,
        Space.small,
        Space.small,
        math.max(Space.large, MediaQuery.viewPaddingOf(context).bottom),
      ),
      decoration: BoxDecoration(
        color: c.bar,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          for (final tab in BarTab.values)
            Expanded(
              child: _Tab(
                tab,
                open: tab == current,
                picture: tab == BarTab.you
                    ? UserPicture(face, belt: belt, size: 28)
                    : null,
                onTap: () => onTab(tab),
              ),
            ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab(this.tab, {required this.open, required this.onTap, this.picture});

  final BarTab tab;
  final bool open;
  final VoidCallback onTap;
  final Widget? picture;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: open,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: open ? null : onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: Space.tiny,
          children: [
            Container(
              width: Sizes.tabPill.width,
              height: Sizes.tabPill.height,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: open ? Belt.yellow.color : null,
                borderRadius: Corners.round,
              ),
              child:
                  picture ??
                  AppIcon(tab.icon!, color: open ? Palette.ink : c.sub),
            ),
            Text(
              tab.label,
              maxLines: 1,
              style: AppText.label.copyWith(
                color: open ? c.text : c.sub,
                fontWeight: open ? FontWeight.w600 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

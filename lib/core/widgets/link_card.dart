import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import 'app_icon.dart';
import 'pressable.dart';

/// Rows under each other in one card, with a thin line between them.
class LinkCard extends StatelessWidget {
  const LinkCard({super.key, required this.children, this.lines = true});

  final List<Widget> children;
  final bool lines;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.only(left: Space.large, right: Space.small),
      decoration: BoxDecoration(color: c.tile, borderRadius: Corners.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, row) in children.indexed) ...[
            if (lines && i > 0) Divider(height: 1, thickness: 1, color: c.line),
            row,
          ],
        ],
      ),
    );
  }
}

/// One row of a [LinkCard]. With an arrow when it opens another page.
class LinkRow extends StatelessWidget {
  const LinkRow(
    this.title, {
    super.key,
    this.picture,
    this.detail,
    this.end,
    this.isOn,
    required this.onTap,
  });

  final String title;
  final Widget? picture;

  /// On the right, before the arrow.
  final String? detail;

  /// Instead of the arrow, such as a switch.
  final Widget? end;

  /// For a switch.
  final bool? isOn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sub = context.colors.sub;
    return MergeSemantics(
      child: Semantics(
        toggled: isOn,
        child: Pressable(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Sizes.button),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.tiny),
              child: Row(
                children: [
                  if (picture != null) ...[
                    picture!,
                    const SizedBox(width: Space.medium),
                  ],
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(width: Space.medium),
                  if (detail != null)
                    Text(detail!, style: AppText.detail.copyWith(color: sub)),
                  if (end == null) ...[
                    const SizedBox(width: Space.tiny),
                    AppIcon(AppIcons.next, color: sub),
                  ] else
                    Padding(
                      padding: const EdgeInsets.only(right: Space.small),
                      child: end,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A title above the parts that belong to it.
class Section extends StatelessWidget {
  const Section(
    this.title, {
    super.key,
    required this.children,
    this.gap = Space.small,
  });

  final String title;
  final List<Widget> children;

  /// Between the children.
  final double gap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: gap,
    children: [
      Padding(
        padding: EdgeInsets.only(bottom: Space.medium - gap),
        child: Semantics(
          header: true,
          child: Text(title, style: AppText.section),
        ),
      ),
      ...children,
    ],
  );
}

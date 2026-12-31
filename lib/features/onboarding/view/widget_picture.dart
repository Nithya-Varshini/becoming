import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/flame.dart';
import '../../tasks/services/widget_plan.dart';

/// What the widget looks like on the home screen, small (170 x 170) or wide
/// (342 x 162). The real one is drawn by tool/kotlin/WidgetPainter.kt.
class WidgetPicture extends StatelessWidget {
  const WidgetPicture.small(
    this.mood, {
    super.key,
    required this.count,
    required this.belt,
  }) : title = null,
       line = null;

  const WidgetPicture.wide(
    this.mood, {
    super.key,
    required this.count,
    required this.belt,
    required String this.title,
    required String this.line,
  });

  static const smallSize = Size(170, 170);
  static const wideSize = Size(342, 162);

  final WidgetMood mood;
  final int count;
  final Belt belt;
  final String? title;
  final String? line;

  @override
  Widget build(BuildContext context) {
    final wide = title != null;
    final size = wide ? wideSize : smallSize;
    final lit = const {
      WidgetMood.nice,
      WidgetMood.rest,
      WidgetMood.onFire,
    }.contains(mood);
    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: Container(
          width: size.width,
          height: size.height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: mood.ground,
            borderRadius: const BorderRadius.all(Radius.circular(28)),
          ),
          child: DefaultTextStyle(
            style: AppText.detail.copyWith(color: mood.text),
            child: Stack(
              children: [
                Positioned(
                  right: wide ? 14 : 10,
                  bottom: wide ? 12 : 10,
                  child: CoachAvatar(
                    mood.pose,
                    belt: belt,
                    width: wide ? mood.wide : mood.small,
                    still: true,
                    shadow: false,
                    onDark: mood.isDark,
                  ),
                ),
                Positioned(
                  left: wide ? Space.bigCard : Space.large,
                  top: Space.large,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        spacing: Space.small,
                        children: [
                          Flame(
                            !lit
                                ? FlameLook.grey
                                : mood == WidgetMood.onFire
                                ? FlameLook.blue
                                : FlameLook.yellow,
                            size: 24,
                            color: mood == WidgetMood.nice ? Palette.ink : null,
                          ),
                          Text('$count', style: AppText.title),
                          if (wide)
                            const Text(
                              'days in a row',
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                        ],
                      ),
                      if (wide) ...[
                        const SizedBox(height: Space.small),
                        Text(title!, style: AppText.name),
                        Text(line!),
                      ] else
                        Text(
                          mood.word,
                          style: AppText.label.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                if (wide)
                  Positioned(
                    left: Space.bigCard,
                    bottom: Space.large,
                    child: Row(
                      spacing: Space.tiny,
                      children: [
                        for (var i = 0; i < 7; i++)
                          Container(
                            width: Space.large,
                            height: Space.large,
                            decoration: BoxDecoration(
                              color: mood.dot,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

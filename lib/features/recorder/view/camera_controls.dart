import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/pressable.dart';
import '../../../data/models/entry.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../bloc/recorder_bloc.dart';

/// On a button that isn't chosen, over the dark panel.
final _soft = Palette.milk.withValues(alpha: .16);

/// The panel under the camera picture.
class CameraControls extends StatelessWidget {
  const CameraControls({
    super.key,
    required this.state,
    required this.kind,
    required this.onKind,
    required this.onTimer,
    required this.onShutter,
    required this.onSee,
    required this.skipLabel,
    required this.onSkip,
  });

  final RecorderState state;
  final ClipKind kind;
  final ValueChanged<ClipKind> onKind;
  final VoidCallback onTimer;
  final VoidCallback onShutter;
  final VoidCallback onSee;
  final String skipLabel;
  final VoidCallback onSkip;

  bool get _isReady => state.status == RecorderStatus.ready;

  bool get _isTaken => state.status == RecorderStatus.taken && !state.fromAlbum;

  @override
  Widget build(BuildContext context) {
    final hasCamera =
        state.showsCamera || state.status == RecorderStatus.opening;
    return ColoredBox(
      color: Palette.track.withValues(alpha: .72),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          Space.large,
          Space.section,
          Space.large,
          math.max(Space.section, MediaQuery.viewPaddingOf(context).bottom),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: Space.large,
          children: [
            if (hasCamera) ...[
              _buttons(context),
              SizedBox(
                height: Sizes.button,
                child: Center(child: _below()),
              ),
            ],
            SizedBox(
              height: Sizes.touch,
              child: state.isBusy || _isTaken
                  ? null
                  : PillButton.text(
                      skipLabel,
                      textColor: Palette.milk,
                      onTap: onSkip,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buttons(BuildContext context) {
    final seconds = context.select((ProfileBloc b) => b.state.profile.timer);
    final front = seconds > 0 ? Palette.ink : Palette.milk;
    return Row(
      children: [
        Expanded(
          child: Center(
            child: _WhenFree(
              isFree: !state.isBusy,
              child: Pressable(
                onTap: _isReady ? onTimer : null,
                label: seconds > 0 ? 'Timer, $seconds seconds' : 'Timer, off',
                child: Container(
                  height: Sizes.touch,
                  padding: const EdgeInsets.only(
                    left: Space.medium,
                    right: Space.large,
                  ),
                  decoration: BoxDecoration(
                    color: seconds > 0 ? Belt.yellow.color : _soft,
                    borderRadius: Corners.round,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: Space.small,
                    children: [
                      AppIcon(AppIcons.timer, color: front),
                      Text(
                        _label(seconds),
                        style: AppText.detail.copyWith(
                          color: front,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        _Shutter(
          status: state.status,
          kind: kind,
          onTap: switch (state.status) {
            RecorderStatus.ready ||
            RecorderStatus.counting ||
            RecorderStatus.filming => onShutter,
            RecorderStatus.taken when !state.fromAlbum => onShutter,
            _ => null,
          },
        ),
        Expanded(
          child: Center(
            child: _WhenFree(
              isFree: !state.isBusy,
              child: RoundButton(
                AppIcons.flip,
                label: 'Switch camera',
                color: _soft,
                iconColor: Palette.milk,
                onTap: _isReady
                    ? () => context.read<RecorderBloc>().add(
                        const RecorderCameraFlipped(),
                      )
                    : null,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget? _below() => switch (state.status) {
    RecorderStatus.counting => Text('Get ready', style: AppText.name),
    RecorderStatus.filming => Text(
      'Filming',
      style: AppText.name.copyWith(color: Belt.yellow.color),
    ),
    RecorderStatus.saving => null,
    RecorderStatus.taken =>
      state.fromAlbum
          ? null
          : IntrinsicWidth(
              child: PillButton(
                state.kind == ClipKind.photo
                    ? 'See your photo'
                    : 'See your clip',
                color: Palette.milk,
                textColor: Palette.ink,
                onTap: onSee,
              ),
            ),
    _ => _KindChoice(kind: kind, onKind: onKind),
  };
}

String _label(int seconds) => seconds == 0 ? 'Off' : '$seconds s';

class _WhenFree extends StatelessWidget {
  const _WhenFree({required this.isFree, required this.child});

  final bool isFree;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !isFree,
    child: AnimatedOpacity(
      opacity: isFree ? 1 : 0,
      duration: const Duration(milliseconds: 180),
      child: child,
    ),
  );
}

/// Photo or video.
class _KindChoice extends StatelessWidget {
  const _KindChoice({required this.kind, required this.onKind});

  final ClipKind kind;
  final ValueChanged<ClipKind> onKind;

  @override
  Widget build(BuildContext context) => _Choices(
    color: _soft,
    children: [
      for (final (value, label) in const [
        (ClipKind.photo, 'Photo'),
        (ClipKind.video, 'Video'),
      ])
        _Choice(
          label,
          width: 96,
          on: value == kind,
          onColor: Palette.milk,
          onTap: () => onKind(value),
        ),
    ],
  );
}

/// How long to wait before it starts. The choice is remembered.
class TimerChoice extends StatelessWidget {
  const TimerChoice({super.key, required this.onPicked});

  static const _seconds = [0, 3, 5, 10];

  final VoidCallback onPicked;

  @override
  Widget build(BuildContext context) {
    final now = context.select((ProfileBloc b) => b.state.profile.timer);
    return _Choices(
      color: Palette.track.withValues(alpha: .85),
      children: [
        for (final seconds in _seconds)
          _Choice(
            _label(seconds),
            width: 56,
            on: seconds == now,
            onColor: Belt.yellow.color,
            onTap: () {
              context.read<ProfileBloc>().add(ProfileTimerChanged(seconds));
              onPicked();
            },
          ),
      ],
    );
  }
}

class _Choices extends StatelessWidget {
  const _Choices({required this.color, required this.children});

  final Color color;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(Space.tiny),
    decoration: BoxDecoration(color: color, borderRadius: Corners.round),
    child: Row(mainAxisSize: MainAxisSize.min, children: children),
  );
}

class _Choice extends StatelessWidget {
  const _Choice(
    this.label, {
    required this.width,
    required this.on,
    required this.onColor,
    required this.onTap,
  });

  final String label;

  /// Wider when the text needs it.
  final double width;
  final bool on;
  final Color onColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    selected: on,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: Sizes.touch,
      constraints: BoxConstraints(minWidth: width),
      padding: const EdgeInsets.symmetric(horizontal: Space.medium),
      decoration: BoxDecoration(
        color: on ? onColor : onColor.withValues(alpha: 0),
        borderRadius: Corners.round,
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          label,
          style: AppText.name.copyWith(color: on ? Palette.ink : Palette.milk),
        ),
      ),
    ),
  );
}

class _Shutter extends StatelessWidget {
  const _Shutter({
    required this.status,
    required this.kind,
    required this.onTap,
  });

  final RecorderStatus status;
  final ClipKind kind;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final filming = status == RecorderStatus.filming;
    final taken = status == RecorderStatus.taken;
    final color = kind == ClipKind.photo
        ? AppColors.light.tile
        : Palette.record;
    return Pressable(
      onTap: onTap,
      label: switch (status) {
        RecorderStatus.filming => 'Stop filming',
        RecorderStatus.taken => 'Try again',
        RecorderStatus.counting => 'Stop the timer',
        _ => kind == ClipKind.photo ? 'Take a photo' : 'Start filming',
      },
      child: SizedBox.square(
        dimension: 88,
        child: Stack(
          alignment: Alignment.center,
          children: [
            TweenAnimationBuilder<double>(
              key: ValueKey((filming, taken)),
              tween: Tween(begin: taken ? 1 : 0, end: filming || taken ? 1 : 0),
              duration: filming ? RecorderBloc.maxLength : Duration.zero,
              builder: (context, value, _) => SizedBox.square(
                dimension: 80,
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: 5.5,
                  strokeCap: StrokeCap.round,
                  color: Belt.yellow.color,
                  backgroundColor: Palette.milk,
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: filming ? 32 : 64,
              height: filming ? 32 : 64,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(filming ? 8 : 32),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

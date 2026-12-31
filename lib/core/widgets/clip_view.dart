import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../belts.dart';
import '../services/media_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import 'app_icon.dart';
import 'pressable.dart';

/// The picture of a saved clip.
class ClipThumb extends StatelessWidget {
  const ClipThumb(this.name, {super.key, this.radius = 20});

  final String? name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final name = this.name;
    const empty = ColoredBox(
      color: Palette.slate,
      child: Center(child: AppIcon(AppIcons.film, color: Palette.muted)),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: name == null
          ? empty
          : Image.file(
              context.read<MediaService>().file(name),
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => empty,
            ),
    );
  }
}

/// A saved photo, as large as its place.
class PhotoView extends StatelessWidget {
  const PhotoView(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) => Image.file(
    context.read<MediaService>().file(name),
    fit: BoxFit.cover,
    width: double.infinity,
    height: double.infinity,
    semanticLabel: 'Your photo',
    errorBuilder: (_, _, _) => const ClipThumb(null, radius: 0),
  );
}

/// Plays one saved clip. Tap to play or stop it.
class ClipPlayer extends StatefulWidget {
  const ClipPlayer({super.key, required this.clip, this.thumb});

  final String clip;
  final String? thumb;

  @override
  State<ClipPlayer> createState() => _ClipPlayerState();
}

class _ClipPlayerState extends State<ClipPlayer> {
  late final _video = VideoPlayerController.file(
    context.read<MediaService>().file(widget.clip),
  );
  bool _ready = false;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _video.removeListener(_onVideo);
    _video.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      await _video.initialize();
    } catch (_) {
      // Only the small picture is shown.
      return;
    }
    if (!mounted) return;
    _video.addListener(_onVideo);
    setState(() => _ready = true);
  }

  void _onVideo() {
    if (_playing && _video.value.isCompleted) setState(() => _playing = false);
  }

  Future<void> _toggle() async {
    if (!_ready) return;
    setState(() => _playing = !_playing);
    if (!_playing) return _video.pause();
    if (_video.value.isCompleted) await _video.seekTo(Duration.zero);
    await _video.play();
  }

  @override
  Widget build(BuildContext context) => Pressable(
    label: _playing ? 'Stop the clip' : 'Play the clip',
    onTap: _toggle,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ClipThumb(widget.thumb, radius: 0),
        if (_ready)
          FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: _video.value.size.width,
              height: _video.value.size.height,
              child: VideoPlayer(_video),
            ),
          ),
        if (!_playing)
          Center(
            child: Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Palette.milk,
                shape: BoxShape.circle,
              ),
              child: const PlayMark(size: 27, color: Palette.ink),
            ),
          )
        else
          Positioned(
            left: Space.section,
            right: Space.section,
            bottom: Space.medium,
            height: Sizes.progress,
            child: _Progress(_video),
          ),
      ],
    ),
  );
}

class _Progress extends StatelessWidget {
  const _Progress(this.video);

  final VideoPlayerController video;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: Corners.round,
    child: ColoredBox(
      color: Palette.overCamera,
      child: ValueListenableBuilder(
        valueListenable: video,
        builder: (_, now, _) => FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: now.duration == Duration.zero
              ? 0
              : (now.position.inMilliseconds / now.duration.inMilliseconds)
                    .clamp(0, 1),
          child: ColoredBox(color: Belt.yellow.color),
        ),
      ),
    ),
  );
}

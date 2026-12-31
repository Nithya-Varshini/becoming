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

/// Plays one saved clip. Tap to play or pause.
class ClipPlayer extends StatefulWidget {
  const ClipPlayer({
    super.key,
    required this.clip,
    this.thumb,
    this.autoplay = false,
    this.showButton = true,
    this.playing,
    this.onDone,
  });

  final String clip;
  final String? thumb;
  final bool autoplay;
  final bool showButton;

  /// When given, the parent decides if the clip plays, and taps do nothing.
  final bool? playing;
  final VoidCallback? onDone;

  @override
  State<ClipPlayer> createState() => _ClipPlayerState();
}

class _ClipPlayerState extends State<ClipPlayer> {
  late final _video = VideoPlayerController.file(
    context.read<MediaService>().file(widget.clip),
  );
  late bool _playing = widget.playing ?? widget.autoplay;
  bool _ready = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(ClipPlayer old) {
    super.didUpdateWidget(old);
    final playing = widget.playing;
    if (playing != null && playing != _playing) _set(playing);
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
      if (!mounted) return;
      _video.addListener(_onVideo);
      setState(() => _ready = true);
      if (_playing) await _video.play();
    } catch (_) {
      // A broken clip must not stop a recap.
      if (mounted) _done();
    }
  }

  void _onVideo() {
    if (mounted && _video.value.isCompleted) _done();
  }

  void _done() {
    if (_finished) return;
    _finished = true;
    if (widget.playing == null) setState(() => _playing = false);
    widget.onDone?.call();
  }

  void _set(bool playing) {
    setState(() => _playing = playing);
    if (!_ready) return;
    if (!playing) {
      unawaited(_video.pause());
    } else {
      if (_finished) unawaited(_video.seekTo(Duration.zero));
      _finished = false;
      unawaited(_video.play());
    }
  }

  @override
  Widget build(BuildContext context) {
    final view = Stack(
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
        if (widget.showButton && !_playing)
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
          ),
        if (widget.showButton && _playing)
          Positioned(
            left: Space.section,
            right: Space.section,
            bottom: Space.medium,
            height: Sizes.progress,
            child: ClipRRect(
              borderRadius: Corners.round,
              child: ColoredBox(
                color: Palette.overCamera,
                child: ValueListenableBuilder(
                  valueListenable: _video,
                  builder: (_, video, _) => FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: video.duration == Duration.zero
                        ? 0
                        : (video.position.inMilliseconds /
                                  video.duration.inMilliseconds)
                              .clamp(0, 1),
                    child: ColoredBox(color: Belt.yellow.color),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    return widget.playing != null
        ? view
        : Pressable(
            label: _playing ? 'Pause the clip' : 'Play the clip',
            onTap: () => _set(!_playing),
            child: view,
          );
  }
}

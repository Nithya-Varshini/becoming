import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../../core/services/media_service.dart';
import '../../../core/widgets/clip_view.dart';
import '../../../data/models/entry.dart';

/// How long one clip melts into the next.
const recapFade = Duration(milliseconds: 900);

/// How long a photo stays.
const recapPhoto = Duration(seconds: 5);

/// One clip of a recap on the whole screen. It is made before it is needed, so
/// its first picture is ready when it comes in.
class RecapShot extends StatefulWidget {
  const RecapShot({
    super.key,
    required this.entry,
    required this.round,
    required this.playing,
    required this.zoomIn,
    required this.isLast,
    required this.progress,
    required this.onEnding,
  });

  final Entry entry;

  /// Not null while this clip is on. A new number starts it again.
  final int? round;
  final bool playing;

  /// The clips slowly zoom in and out by turns.
  final bool zoomIn;
  final bool isLast;

  /// From 0 to 1, for the bar on top. Only set while this clip is on.
  final ValueNotifier<double> progress;

  /// Early enough for the next clip to melt in. The last one plays to its end.
  final VoidCallback onEnding;

  @override
  State<RecapShot> createState() => _RecapShotState();
}

class _RecapShotState extends State<RecapShot>
    with SingleTickerProviderStateMixin {
  late final _time = AnimationController(vsync: this, duration: recapPhoto)
    ..addListener(_onTime);
  VideoPlayerController? _video;
  bool _ready = false;
  bool _told = false;
  bool _calm = false;

  @override
  void initState() {
    super.initState();
    if (widget.entry.isPhoto) {
      _ready = true;
    } else {
      unawaited(_load());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _calm = MediaQuery.disableAnimationsOf(context);
    if (!_time.isAnimating && _time.value == 0) _start();
  }

  @override
  void didUpdateWidget(RecapShot old) {
    super.didUpdateWidget(old);
    if (widget.round != null && widget.round != old.round) {
      _start();
    } else if (widget.playing != old.playing) {
      _run();
    }
  }

  @override
  void dispose() {
    _time.dispose();
    _video?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final video = VideoPlayerController.file(
      context.read<MediaService>().file(widget.entry.clip!),
    );
    _video = video;
    try {
      await video.initialize();
      if (video.value.duration > Duration.zero) {
        _time.duration = video.value.duration;
      }
    } catch (_) {
      // A broken clip must not stop a recap. Its small picture is shown.
      _video = null;
      unawaited(video.dispose());
    }
    if (!mounted) return;
    setState(() => _ready = true);
    _start();
  }

  /// From the beginning, if it is on now.
  void _start() {
    if (!_ready || widget.round == null) return;
    // Nobody needs to hear about the way back to the start.
    _told = true;
    _time.value = 0;
    _told = false;
    unawaited(_video?.seekTo(Duration.zero));
    _run();
  }

  void _run() {
    if (!_ready) return;
    if (widget.playing) {
      _time.forward();
      unawaited(_video?.play());
    } else {
      _time.stop();
      unawaited(_video?.pause());
    }
  }

  void _onTime() {
    if (widget.round == null || _told) return;
    widget.progress.value = _time.value;
    final length = _time.duration!;
    // A very short clip is on for at least half of its time.
    final early = widget.isLast || _calm
        ? Duration.zero
        : recapFade < length ~/ 2
        ? recapFade
        : length ~/ 2;
    if (length * _time.value < length - early) return;
    _told = true;
    // Not while the frame is being drawn.
    scheduleMicrotask(() {
      if (mounted) widget.onEnding();
    });
  }

  @override
  Widget build(BuildContext context) {
    final video = _video;
    final picture = Stack(
      fit: StackFit.expand,
      children: [
        // Until the video is there.
        ClipThumb(widget.entry.thumb, radius: 0),
        if (widget.entry.isPhoto)
          PhotoView(widget.entry.clip!)
        else if (_ready && video != null)
          FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: video.value.size.width,
              height: video.value.size.height,
              child: VideoPlayer(video),
            ),
          ),
      ],
    );
    if (_calm) return picture;
    return AnimatedBuilder(
      animation: _time,
      builder: (_, child) {
        final t = widget.zoomIn ? _time.value : 1 - _time.value;
        return Transform.translate(
          offset: widget.zoomIn ? Offset(0, -8 * t) : Offset(-8 * t, 0),
          child: Transform.scale(scale: 1 + .12 * t, child: child),
        );
      },
      child: picture,
    );
  }
}

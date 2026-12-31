import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/services/media_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/moment_page.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../data/models/clip_filter.dart';
import '../../../data/models/entry.dart';
import '../../../router/app_router.dart';
import '../../tasks/bloc/tasks_bloc.dart';
import '../bloc/editor_bloc.dart';
import '../services/editor_service.dart';
import 'trim_bar.dart';

/// What the editor needs to know when it opens.
class EditorArgs {
  const EditorArgs({
    required this.taskId,
    required this.path,
    required this.fromAlbum,
    this.kind = ClipKind.video,
  });

  final String taskId;
  final String path;
  final bool fromAlbum;
  final ClipKind kind;
}

class EditorScreen extends StatelessWidget {
  const EditorScreen({super.key, required this.args});

  final EditorArgs args;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => EditorBloc(
      EditorService(context.read<MediaService>()),
      taskId: args.taskId,
      path: args.path,
      kind: args.kind,
      day: context.read<TasksBloc>().state.today,
    ),
    child: _EditorView(args: args),
  );
}

class _EditorView extends StatefulWidget {
  const _EditorView({required this.args});

  final EditorArgs args;

  @override
  State<_EditorView> createState() => _EditorViewState();
}

class _EditorViewState extends State<_EditorView> {
  /// Null for a photo.
  late final _video = _isPhoto
      ? null
      : VideoPlayerController.file(File(widget.args.path));
  final _note = TextEditingController();
  final _position = ValueNotifier(Duration.zero);
  bool _playing = false;
  bool _seeking = false;

  bool get _isPhoto => widget.args.kind == ClipKind.photo;

  EditorBloc get _bloc => context.read<EditorBloc>();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final video = _video;
    if (video == null) return;
    try {
      await video.initialize();
      if (!mounted) return;
      if (video.value.duration == Duration.zero) {
        throw StateError('Empty video');
      }
      _bloc.add(EditorVideoLoaded(video.value.duration));
      video.addListener(_onVideo);
    } catch (_) {
      if (mounted) _bloc.add(const EditorVideoFailed());
    }
  }

  @override
  void dispose() {
    _video?.removeListener(_onVideo);
    _video?.dispose();
    _note.dispose();
    _position.dispose();
    super.dispose();
  }

  /// Plays only the chosen part, again and again.
  void _onVideo() {
    final video = _video;
    if (!mounted || video == null) return;
    final at = video.value.position;
    _position.value = at;
    final state = _bloc.state;
    final past = at >= state.end || video.value.isCompleted;
    if (_playing && past && !_seeking) unawaited(_restart(state.start));
  }

  Future<void> _restart(Duration from) async {
    _seeking = true;
    try {
      await _video?.seekTo(from);
      if (mounted && _playing) await _video?.play();
    } finally {
      _seeking = false;
    }
  }

  void _toggle() {
    setState(() => _playing = !_playing);
    if (_playing) {
      unawaited(_restart(_bloc.state.start));
    } else {
      unawaited(_video?.pause());
    }
  }

  void _onState(BuildContext context, EditorState state) {
    if (state.status == EditorStatus.saving) {
      setState(() => _playing = false);
      unawaited(_video?.pause());
    }
    final saved = state.saved;
    if (state.status == EditorStatus.saved && saved != null) {
      HapticFeedback.mediumImpact();
      context.read<TasksBloc>().add(
        TaskCompleted(
          widget.args.taskId,
          day: state.day,
          clip: saved.clip,
          thumb: saved.thumb,
          kind: widget.args.kind,
          note: _note.text.trim(),
        ),
      );
    }
    if (state.status == EditorStatus.failed) {
      showNote(
        context,
        _isPhoto
            ? 'The photo couldn’t be saved. Please try again.'
            : 'The clip couldn’t be saved. Please try again.',
      );
    }
  }

  void _again() =>
      context.pushReplacement(AppRoutes.record(widget.args.taskId));

  @override
  Widget build(BuildContext context) => BlocConsumer<EditorBloc, EditorState>(
    listenWhen: (a, b) => a.status != b.status,
    listener: _onState,
    builder: (context, state) => PopScope(
      canPop: state.status != EditorStatus.saving,
      child: state.status == EditorStatus.broken ? _broken() : _editor(state),
    ),
  );

  Widget _broken() => AppPage(
    top: TopBar('', close: true, onBack: () => context.pop()),
    buttons: [PillButton('Choose again', onTap: _again)],
    children: const [
      Spacer(),
      Center(child: CoachAvatar(Pose.sad, belt: Belt.yellow, width: 208)),
      CenteredTitle('This video can’t be opened', 'Please try another one.'),
      Spacer(),
    ],
  );

  Widget _editor(EditorState state) {
    final tasks = context.watch<TasksBloc>().state;
    final task = tasks.task(widget.args.taskId);
    final saving =
        state.status == EditorStatus.saving ||
        state.status == EditorStatus.saved;
    final canPickDay =
        widget.args.fromAlbum &&
        task != null &&
        !task.startDay.isAfter(tasks.yesterday);
    final chips = AppText.detail.copyWith(fontWeight: FontWeight.w600);

    return AppPage(
      top: TopBar(
        _isPhoto ? 'Your photo' : 'Your clip',
        close: true,
        onBack: saving ? null : () => context.pop(),
      ),
      buttons: [
        if (saving)
          _Saving(progress: state.progress, isPhoto: _isPhoto)
        else
          ButtonPair(
            PillButton.light(
              widget.args.fromAlbum
                  ? 'Change'
                  : _isPhoto
                  ? 'Take again'
                  : 'Film again',
              onTap: _again,
            ),
            PillButton(
              'Keep it',
              onTap: state.canEdit
                  ? () => _bloc.add(const EditorSaved())
                  : null,
            ),
          ),
      ],
      children: [
        _preview(tasks, state),
        if (!_isPhoto)
          _Part(
            'Trim',
            style: chips,
            child: IgnorePointer(
              ignoring: saving,
              child: SizedBox(
                height: Sizes.button,
                child: TrimBar(
                  strip: state.strip,
                  length: state.length,
                  start: state.start,
                  end: state.end,
                  position: _position,
                  onStart: (t) {
                    _bloc.add(EditorStartMoved(t));
                    unawaited(_video?.seekTo(t));
                  },
                  onEnd: (t) => _bloc.add(EditorEndMoved(t)),
                  onMove: (t) {
                    _bloc.add(EditorRangeMoved(t));
                    unawaited(_video?.seekTo(t));
                  },
                ),
              ),
            ),
          ),
        _Part(
          'Filter',
          style: chips,
          child: SizedBox(
            height: Sizes.touch,
            child: OverflowBox(
              // To both edges of the screen while it scrolls.
              maxWidth: MediaQuery.sizeOf(context).width,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: Space.large),
                itemCount: ClipFilter.values.length,
                separatorBuilder: (_, _) => const SizedBox(width: Space.small),
                itemBuilder: (context, i) {
                  final filter = ClipFilter.values[i];
                  return _Choice(
                    filter.label,
                    on: filter == state.filter,
                    onTap: () => _bloc.add(EditorFilterPicked(filter)),
                  );
                },
              ),
            ),
          ),
        ),
        if (canPickDay)
          Row(
            spacing: Space.small,
            children: [
              for (final (label, day) in [
                ('Today', tasks.today),
                ('Yesterday', tasks.yesterday),
              ])
                Expanded(
                  child: _Choice(
                    label,
                    on: state.day == day,
                    onTap: () => _bloc.add(EditorDayPicked(day)),
                  ),
                ),
            ],
          ),
        AppField(
          controller: _note,
          name: 'Add a note',
          hint: 'Add a note',
          maxLength: 80,
        ),
      ],
    );
  }

  Widget _preview(TasksState tasks, EditorState state) {
    final id = widget.args.taskId;
    final belt = Belt.forDays(tasks.doneDays(id));
    final video = _video;
    // Yesterday comes before today when both are done.
    final entry = tasks.entry(id, state.day);
    final day = entry != null
        ? tasks.numberOf(entry)
        : tasks.entriesOf(id).where((e) => e.day.isBefore(state.day)).length +
              1;
    return Pressable(
      label: _isPhoto
          ? 'Your photo'
          : _playing
          ? 'Stop the clip'
          : 'Play the clip',
      onTap: state.canEdit && !_isPhoto ? _toggle : null,
      child: ClipRRect(
        borderRadius: Corners.card,
        child: SizedBox(
          height: 332,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: context.colors.dock),
              if (_isPhoto)
                _filtered(
                  state.filter,
                  Image.file(
                    File(widget.args.path),
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                )
              else if (state.status != EditorStatus.loading &&
                  video != null &&
                  video.value.isInitialized)
                _filtered(
                  state.filter,
                  FittedBox(
                    fit: BoxFit.cover,
                    clipBehavior: Clip.hardEdge,
                    child: SizedBox(
                      width: video.value.size.width,
                      height: video.value.size.height,
                      child: VideoPlayer(video),
                    ),
                  ),
                ),
              Positioned(
                left: Space.medium,
                top: Space.medium,
                child: _DayMark('Day ${withComma(day)}', belt: belt),
              ),
              if (!_playing) ...[
                Positioned(
                  right: Space.medium,
                  bottom: Space.medium,
                  child: CoachAvatar(Pose.mShy, belt: belt, width: 84),
                ),
                if (!_isPhoto && state.canEdit) const Center(child: _Play()),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _filtered(ClipFilter filter, Widget child) {
    final matrix = filter.matrix;
    return matrix == null
        ? child
        : ColorFiltered(colorFilter: ColorFilter.matrix(matrix), child: child);
  }
}

class _Play extends StatelessWidget {
  const _Play();

  @override
  Widget build(BuildContext context) => Container(
    width: 64,
    height: 64,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      color: Palette.milk,
      shape: BoxShape.circle,
    ),
    child: const PlayMark(size: 27, color: Palette.ink),
  );
}

/// "Day 12" on the picture, in the colour of the belt.
class _DayMark extends StatelessWidget {
  const _DayMark(this.text, {required this.belt});

  final String text;
  final Belt belt;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: Space.medium,
      vertical: Space.tiny,
    ),
    decoration: BoxDecoration(color: belt.color, borderRadius: Corners.round),
    child: Text(
      text,
      style: AppText.name.copyWith(
        color: belt.isDark ? Palette.milk : Palette.ink,
      ),
    ),
  );
}

class _Part extends StatelessWidget {
  const _Part(this.label, {required this.style, required this.child});

  final String label;
  final TextStyle style;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.small,
    children: [
      Text(label, style: style),
      child,
    ],
  );
}

class _Choice extends StatelessWidget {
  const _Choice(this.label, {required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      selected: on,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: Sizes.touch,
        padding: const EdgeInsets.symmetric(horizontal: Space.bigCard),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? c.on : c.dock,
          borderRadius: Corners.round,
        ),
        child: Text(
          label,
          style: AppText.detail.copyWith(
            color: on ? c.onText : c.text,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _Saving extends StatelessWidget {
  const _Saving({required this.progress, required this.isPhoto});

  final double progress;
  final bool isPhoto;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: 'Saving',
      child: ClipRRect(
        borderRadius: Corners.round,
        child: SizedBox(
          height: Sizes.button,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(child: ColoredBox(color: c.dock)),
              Positioned.fill(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: progress,
                    heightFactor: 1,
                    child: ColoredBox(color: Belt.yellow.color),
                  ),
                ),
              ),
              Text(
                isPhoto ? 'Saving your photo' : 'Saving your clip',
                style: AppText.name.copyWith(
                  color: progress > .55 ? Palette.ink : c.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

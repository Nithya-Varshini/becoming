import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../../core/belts.dart';
import '../../../core/services/media_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../data/models/clip_filter.dart';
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
  });

  final String taskId;
  final String path;
  final bool fromAlbum;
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
  late final _video = VideoPlayerController.file(File(widget.args.path));
  final _note = TextEditingController();
  final _position = ValueNotifier(Duration.zero);
  bool _playing = true;
  bool _seeking = false;

  EditorBloc get _bloc => context.read<EditorBloc>();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      await _video.initialize();
      if (!mounted) return;
      if (_video.value.duration == Duration.zero) throw StateError('Empty video');
      _bloc.add(EditorVideoLoaded(_video.value.duration));
      _video.addListener(_onVideo);
      await _video.play();
    } catch (_) {
      if (mounted) _bloc.add(const EditorVideoFailed());
    }
  }

  @override
  void dispose() {
    _video.removeListener(_onVideo);
    _video.dispose();
    _note.dispose();
    _position.dispose();
    super.dispose();
  }

  /// Plays only the chosen part, again and again.
  void _onVideo() {
    if (!mounted) return;
    final at = _video.value.position;
    _position.value = at;
    final state = _bloc.state;
    final past = at >= state.end || _video.value.isCompleted;
    if (_playing && past && !_seeking) unawaited(_restart(state.start));
  }

  Future<void> _restart(Duration from) async {
    _seeking = true;
    try {
      await _video.seekTo(from);
      if (mounted && _playing) await _video.play();
    } finally {
      _seeking = false;
    }
  }

  void _toggle() {
    setState(() => _playing = !_playing);
    if (_playing) {
      unawaited(_restart(_bloc.state.start));
    } else {
      unawaited(_video.pause());
    }
  }

  void _onState(BuildContext context, EditorState state) {
    if (state.status == EditorStatus.saving) {
      setState(() => _playing = false);
      unawaited(_video.pause());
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
          note: _note.text.trim(),
        ),
      );
    }
    if (state.status == EditorStatus.failed) {
      showNote(context, 'The clip couldn’t be saved. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) => Theme(
    // Video is always edited on a dark page.
    data: appTheme(dark: true),
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: BlocConsumer<EditorBloc, EditorState>(
        listenWhen: (a, b) => a.status != b.status,
        listener: _onState,
        builder: (context, state) => PopScope(
          canPop: state.status != EditorStatus.saving,
          child: Scaffold(
            backgroundColor: Palette.track,
            body: SafeArea(
              child: DefaultTextStyle(
                style: body(16, color: Palette.milk),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 12, 10, 14),
                  child: state.status == EditorStatus.broken
                      ? _broken(context)
                      : _editor(context, state),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _broken(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TopBar('', close: true, onBack: () => context.pop()),
      const Spacer(),
      Text(
        'This video can’t be opened',
        textAlign: TextAlign.center,
        style: heading(30),
      ),
      const SizedBox(height: 8),
      Text(
        'Please try another one.',
        textAlign: TextAlign.center,
        style: body(17, color: Palette.muted),
      ),
      const Spacer(),
      PillButton(
        'Choose again',
        color: Palette.milk,
        textColor: Palette.ink,
        onTap: () => context.pushReplacement(AppRoutes.record(widget.args.taskId)),
      ),
    ],
  );

  Widget _editor(BuildContext context, EditorState state) {
    final tasks = context.watch<TasksBloc>().state;
    final task = tasks.task(widget.args.taskId);
    final saving =
        state.status == EditorStatus.saving || state.status == EditorStatus.saved;
    // While the keyboard is open there is only room for the note.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final canPickDay =
        !typing &&
        widget.args.fromAlbum &&
        task != null &&
        !task.startDay.isAfter(tasks.yesterday);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TopBar(
          'Keep this one?',
          close: true,
          onBack: saving ? null : () => context.pop(),
        ),
        const SizedBox(height: 12),
        Expanded(child: _preview(state)),
        const SizedBox(height: 12),
        IgnorePointer(
          ignoring: saving,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!typing) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: TrimBar(
                    strip: state.strip,
                    length: state.length,
                    start: state.start,
                    end: state.end,
                    position: _position,
                    onStart: (t) {
                      _bloc.add(EditorStartMoved(t));
                      unawaited(_video.seekTo(t));
                    },
                    onEnd: (t) => _bloc.add(EditorEndMoved(t)),
                    onMove: (t) {
                      _bloc.add(EditorRangeMoved(t));
                      unawaited(_video.seekTo(t));
                    },
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 46,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: ClipFilter.values.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final filter = ClipFilter.values[i];
                      final on = filter == state.filter;
                      return _Choice(
                        filter.label,
                        on: on,
                        onTap: () => _bloc.add(EditorFilterPicked(filter)),
                      );
                    },
                  ),
                ),
              ],
              if (canPickDay) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _Choice(
                        'Today',
                        on: state.day == tasks.today,
                        onTap: () => _bloc.add(EditorDayPicked(tasks.today)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _Choice(
                        'Yesterday',
                        on: state.day == tasks.yesterday,
                        onTap: () => _bloc.add(EditorDayPicked(tasks.yesterday)),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              Panel(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                radius: 30,
                child: Row(
                  children: [
                    const AppIcon(AppIcons.pencil, size: 22, color: Palette.muted),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _note,
                        maxLength: 80,
                        textCapitalization: TextCapitalization.sentences,
                        cursorColor: Palette.milk,
                        style: body(17, color: Palette.milk),
                        decoration: InputDecoration(
                          counterText: '',
                          border: InputBorder.none,
                          hintText: 'Add a note for later',
                          hintStyle: body(17, color: Palette.muted),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (saving)
          _Saving(progress: state.progress)
        else
          Row(
            children: [
              Expanded(
                child: PillButton(
                  widget.args.fromAlbum ? 'Change' : 'Film again',
                  color: const Color(0xFF2A4347),
                  textColor: Palette.milk,
                  onTap: () => context.pushReplacement(
                    AppRoutes.record(widget.args.taskId),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PillButton(
                  'Keep it',
                  icon: AppIcons.check,
                  color: Palette.milk,
                  textColor: Palette.ink,
                  onTap: state.canEdit
                      ? () => _bloc.add(const EditorSaved())
                      : null,
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _preview(EditorState state) => ClipRRect(
    borderRadius: BorderRadius.circular(38),
    child: Pressable(
      label: _playing ? 'Pause' : 'Play',
      onTap: state.canEdit ? _toggle : null,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Palette.chip),
          if (state.status != EditorStatus.loading && _video.value.isInitialized)
            _filtered(
              state.filter,
              FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: _video.value.size.width,
                  height: _video.value.size.height,
                  child: VideoPlayer(_video),
                ),
              ),
            ),
          if (!_playing && state.canEdit)
            Center(
              child: Container(
                width: 76,
                height: 76,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Palette.milk,
                  shape: BoxShape.circle,
                ),
                child: const PlayMark(size: 32, color: Palette.ink),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _filtered(ClipFilter filter, Widget child) {
    final matrix = filter.matrix;
    return matrix == null
        ? child
        : ColorFiltered(colorFilter: ColorFilter.matrix(matrix), child: child);
  }
}

class _Choice extends StatelessWidget {
  const _Choice(this.label, {required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    selected: on,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: on ? Palette.milk : Palette.chip,
        borderRadius: BorderRadius.circular(23),
      ),
      child: Text(
        label,
        style: body(
          16,
          weight: FontWeight.w600,
          color: on ? Palette.ink : Palette.milk,
        ),
      ),
    ),
  );
}

class _Saving extends StatelessWidget {
  const _Saving({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Saving',
    child: ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: SizedBox(
        height: 60,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned.fill(child: ColoredBox(color: Palette.chip)),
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
              'Saving your clip',
              style: body(
                17,
                weight: FontWeight.w600,
                color: progress > .55 ? Palette.ink : Palette.milk,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

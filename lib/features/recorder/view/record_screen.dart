import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/services/media_service.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/moment_page.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/task_row.dart';
import '../../../data/models/entry.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../../editor/view/editor_screen.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../../tasks/bloc/tasks_bloc.dart';
import '../bloc/recorder_bloc.dart';
import '../services/recorder_service.dart';
import 'camera_controls.dart';

class RecordScreen extends StatelessWidget {
  const RecordScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => RecorderBloc(
      RecorderService(),
      context.read<PermissionService>(),
      context.read<MediaService>(),
    )..add(const RecorderOpened()),
    child: _RecordView(taskId: taskId),
  );
}

class _RecordView extends StatefulWidget {
  const _RecordView({required this.taskId});

  final String taskId;

  @override
  State<_RecordView> createState() => _RecordViewState();
}

class _RecordViewState extends State<_RecordView> with WidgetsBindingObserver {
  ClipKind _kind = ClipKind.video;
  bool _pickingTime = false;
  bool _showFirst = false;

  RecorderBloc get _bloc => context.read<RecorderBloc>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) _bloc.add(const RecorderHidden());
    if (state == AppLifecycleState.resumed) _bloc.add(const RecorderShown());
  }

  void _onState(BuildContext context, RecorderState state) {
    switch (state.status) {
      case RecorderStatus.counting:
        HapticFeedback.selectionClick();
      case RecorderStatus.filming:
        HapticFeedback.mediumImpact();
      case RecorderStatus.taken:
        state.fromAlbum ? _check(state) : HapticFeedback.mediumImpact();
      default:
        break;
    }
  }

  void _check(RecorderState state) => context.pushReplacement(
    AppRoutes.editor,
    extra: EditorArgs(
      taskId: widget.taskId,
      path: state.path!,
      kind: state.kind,
      fromAlbum: state.fromAlbum,
    ),
  );

  void _shoot() {
    setState(() => _pickingTime = false);
    _bloc.add(
      RecorderShutterPressed(
        timer: context.read<ProfileBloc>().state.profile.timer,
        kind: _kind,
      ),
    );
  }

  /// The day is done already when the camera was opened after a tick.
  void _withoutFilming({required bool isDone}) => isDone
      ? context.pop()
      : context.read<TasksBloc>().add(TaskCompleted(widget.taskId));

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    final task = tasks.task(widget.taskId);
    final first = tasks
        .entriesOf(widget.taskId)
        .where((e) => e.thumb != null)
        .firstOrNull;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Palette.track,
        body: DefaultTextStyle(
          style: AppText.body.copyWith(color: Palette.milk),
          child: BlocConsumer<RecorderBloc, RecorderState>(
            listenWhen: (a, b) =>
                a.status != b.status || a.countdown != b.countdown,
            listener: _onState,
            builder: (context, state) => Stack(
              fit: StackFit.expand,
              children: [
                _Finder(
                  state: state,
                  firstShot: _showFirst ? first?.thumb : null,
                ),
                if (state.status == RecorderStatus.counting)
                  _Counting(state.countdown),
                _Flash(
                  on:
                      state.status == RecorderStatus.saving &&
                      state.kind == ClipKind.photo,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SafeArea(
                      bottom: false,
                      child: _top(tasks, task, first, state),
                    ),
                    Expanded(child: _middle(tasks, state)),
                    CameraControls(
                      state: state,
                      kind: _kind,
                      onKind: (kind) => setState(() => _kind = kind),
                      onTimer: () =>
                          setState(() => _pickingTime = !_pickingTime),
                      onShutter: _shoot,
                      onSee: () => _check(state),
                      skipLabel: tasks.isDone(widget.taskId)
                          ? 'Skip'
                          : 'Finish without filming',
                      onSkip: () =>
                          _withoutFilming(isDone: tasks.isDone(widget.taskId)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _top(
    TasksState tasks,
    Task? task,
    Entry? first,
    RecorderState state,
  ) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: Space.large,
      vertical: Space.tiny,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RoundButton(
          AppIcons.close,
          label: 'Close',
          color: Palette.overCamera,
          iconColor: Palette.milk,
          onTap: () => context.pop(),
        ),
        Expanded(
          child: Center(
            child: task == null
                ? null
                : Container(
                    height: Sizes.touch,
                    padding: const EdgeInsets.only(
                      left: Space.small,
                      right: Space.bigCard,
                    ),
                    decoration: const BoxDecoration(
                      color: Palette.overCamera,
                      borderRadius: Corners.round,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: Space.small,
                      children: [
                        TaskPicture(
                          task.icon,
                          belt: Belt.forDays(tasks.doneDays(task.id)),
                          size: Sizes.tick,
                          inside: 28,
                        ),
                        Text(
                          dayOfPath(tasks, task),
                          style: AppText.name.copyWith(color: Palette.milk),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
        // As wide as the close button, so the day stays in the middle.
        SizedBox(
          width: Sizes.touch,
          child: state.isBusy
              ? null
              : Column(
                  spacing: Space.small,
                  children: [
                    RoundButton(
                      AppIcons.album,
                      label: 'Choose from album',
                      color: Palette.overCamera,
                      iconColor: Palette.milk,
                      onTap: () => _bloc.add(const RecorderAlbumOpened()),
                    ),
                    if (first != null && state.status == RecorderStatus.ready)
                      RoundButton(
                        AppIcons.ghost,
                        label: _showFirst
                            ? 'Hide your first shot'
                            : 'Show your first shot',
                        color: _showFirst
                            ? Belt.yellow.color
                            : Palette.overCamera,
                        iconColor: _showFirst ? Palette.ink : Palette.milk,
                        onTap: () => setState(() => _showFirst = !_showFirst),
                      ),
                  ],
                ),
        ),
      ],
    ),
  );

  /// The coach and the timer above the controls, or what is wrong.
  Widget _middle(TasksState tasks, RecorderState state) =>
      switch (state.status) {
        RecorderStatus.denied ||
        RecorderStatus.blocked ||
        RecorderStatus.failed => _NoCamera(state.status),
        RecorderStatus.ready => Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned(
              right: -Space.large,
              bottom: Space.large,
              child: ExcludeSemantics(
                child: CoachAvatar(Pose.mPeek, belt: Belt.white, width: 120),
              ),
            ),
            if (_pickingTime)
              Positioned(
                left: Space.large,
                bottom: Space.medium,
                child: TimerChoice(
                  onPicked: () => setState(() => _pickingTime = false),
                ),
              ),
          ],
        ),
        RecorderStatus.taken when !state.fromAlbum => Stack(
          children: [
            Positioned(
              right: Space.large,
              bottom: Space.large,
              child: CoachAvatar(
                Pose.mCheer,
                belt: Belt.forDays(tasks.doneDays(widget.taskId)),
                width: 160,
              ),
            ),
          ],
        ),
        _ => const SizedBox(),
      };
}

/// The picture of the camera, on the whole screen.
class _Finder extends StatelessWidget {
  const _Finder({required this.state, required this.firstShot});

  final RecorderState state;

  /// Shown through the picture, to stand in the same place again.
  final String? firstShot;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<RecorderBloc>().camera.controller;
    final thumb = firstShot;
    final path = state.path;

    if (!state.showsCamera) return const SizedBox();
    if (controller == null || !controller.value.isInitialized) {
      // The camera was let go after the photo was taken.
      return path != null && state.kind == ClipKind.photo
          ? Image.file(File(path), fit: BoxFit.cover)
          : const SizedBox();
    }
    final preview = controller.value.previewSize ?? const Size(720, 1280);
    return Stack(
      fit: StackFit.expand,
      children: [
        // Fills the screen without stretching. The phone is held upright, so
        // the camera's width and height change places.
        FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: preview.shortestSide,
            height: preview.longestSide,
            child: CameraPreview(controller, key: ValueKey(state.session)),
          ),
        ),
        if (thumb != null)
          IgnorePointer(
            child: Opacity(
              opacity: .35,
              child: Image.file(
                context.read<MediaService>().file(thumb),
                fit: BoxFit.cover,
              ),
            ),
          ),
      ],
    );
  }
}

class _Counting extends StatelessWidget {
  const _Counting(this.left);

  final int left;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Palette.overCamera.withValues(alpha: .45),
    child: Center(
      child: Text(
        '$left',
        textScaler: TextScaler.noScaling,
        style: AppText.big.copyWith(
          color: Palette.milk,
          fontSize: 160,
          height: 1,
        ),
      ),
    ),
  );
}

/// White for a moment, when the photo is taken.
class _Flash extends StatelessWidget {
  const _Flash({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedOpacity(
      opacity: on ? 1 : 0,
      duration: const Duration(milliseconds: 180),
      child: ColoredBox(color: AppColors.light.tile),
    ),
  );
}

/// What to do when there is no camera to look through.
class _NoCamera extends StatelessWidget {
  const _NoCamera(this.status);

  final RecorderStatus status;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RecorderBloc>();
    final (title, text, button, event) = switch (status) {
      RecorderStatus.denied => (
        'Let me see you',
        'Allow the camera to film your day. Clips stay on your phone.',
        'Allow camera',
        const RecorderOpened(),
      ),
      RecorderStatus.blocked => (
        'The camera is off',
        'Turn it on for Becoming in your phone’s settings.',
        'Open settings',
        const RecorderSettingsOpened(),
      ),
      _ => (
        'The camera didn’t start',
        'Close other apps that use it and try again.',
        'Try again',
        const RecorderOpened(),
      ),
    };
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Space.large),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: Space.section,
          children: [
            const CoachAvatar(
              Pose.sad,
              belt: Belt.yellow,
              width: 152,
              onDark: true,
            ),
            CenteredTitle(title, text, textColor: Palette.muted),
            PillButton(
              button,
              onTap: () => bloc.add(event),
              color: Palette.milk,
              textColor: Palette.ink,
            ),
          ],
        ),
      ),
    );
  }
}

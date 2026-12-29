import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/services/media_service.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/coach.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../router/app_router.dart';
import '../../editor/view/editor_screen.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../../tasks/bloc/tasks_bloc.dart';
import '../bloc/recorder_bloc.dart';
import '../services/recorder_service.dart';

const _ground = Color(0xFF0A1416);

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
  bool _showFirst = false;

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
    final bloc = context.read<RecorderBloc>();
    if (state == AppLifecycleState.inactive) bloc.add(const RecorderHidden());
    if (state == AppLifecycleState.resumed) bloc.add(const RecorderShown());
  }

  void _onState(BuildContext context, RecorderState state) {
    if (state.status == RecorderStatus.counting) HapticFeedback.selectionClick();
    if (state.status == RecorderStatus.filming) HapticFeedback.mediumImpact();
    final path = state.path;
    if (state.status == RecorderStatus.taken && path != null) {
      context.pushReplacement(
        AppRoutes.editor,
        extra: EditorArgs(
          taskId: widget.taskId,
          path: path,
          fromAlbum: state.fromAlbum,
        ),
      );
    }
  }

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
        backgroundColor: _ground,
        body: SafeArea(
          child: DefaultTextStyle(
            style: body(16, color: Palette.milk),
            child: BlocConsumer<RecorderBloc, RecorderState>(
              listenWhen: (a, b) =>
                  a.status != b.status || a.countdown != b.countdown,
              listener: _onState,
              builder: (context, state) => Padding(
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 14),
                child: Column(
                  children: [
                    TopBar(
                      task?.name ?? '',
                      close: true,
                      onBack: () => context.pop(),
                      buttonColor: Palette.chip,
                      iconColor: Palette.milk,
                      trailing: [
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Text(
                            'Day ${tasks.dayNumber(widget.taskId)}',
                            style: body(
                              17,
                              color: Belt.yellow.color,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(38),
                        child: _Finder(
                          state: state,
                          firstShot: first?.thumb,
                          showFirst: _showFirst,
                          onToggleFirst: () =>
                              setState(() => _showFirst = !_showFirst),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _Controls(state: state),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 50,
                      child: Center(
                        child: state.isBusy
                            ? Text(
                                switch (state.status) {
                                  RecorderStatus.counting => 'Get ready',
                                  RecorderStatus.saving => 'Saving',
                                  _ => 'Filming',
                                },
                                style: body(
                                  17,
                                  color: Belt.yellow.color,
                                  weight: FontWeight.w600,
                                ),
                              )
                            : PillButton(
                                'Finish without a clip',
                                height: 50,
                                color: Colors.transparent,
                                textColor: Palette.muted,
                                onTap: () => context.read<TasksBloc>().add(
                                  TaskCompleted(widget.taskId),
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The camera picture, or what to do when there is none.
class _Finder extends StatelessWidget {
  const _Finder({
    required this.state,
    required this.firstShot,
    required this.showFirst,
    required this.onToggleFirst,
  });

  final RecorderState state;
  final String? firstShot;
  final bool showFirst;
  final VoidCallback onToggleFirst;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RecorderBloc>();
    final controller = bloc.camera.controller;
    final thumb = firstShot;

    if (!state.showsCamera) return _message(bloc);
    if (controller == null || !controller.value.isInitialized) {
      return const ColoredBox(color: Palette.chip, child: SizedBox.expand());
    }
    final preview = controller.value.previewSize ?? const Size(720, 1280);

    return Stack(
      fit: StackFit.expand,
      children: [
        // Fills the frame without stretching. The phone is held upright, so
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
        if (showFirst && thumb != null)
          IgnorePointer(
            child: Opacity(
              opacity: .35,
              child: Image.file(
                context.read<MediaService>().file(thumb),
                fit: BoxFit.cover,
              ),
            ),
          ),
        if (thumb != null && !state.isBusy)
          Positioned(
            left: 16,
            top: 16,
            child: Pressable(
              onTap: onToggleFirst,
              selected: showFirst,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: showFirst ? Belt.yellow.color : Palette.ink,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Text(
                  'Your first shot',
                  style: body(
                    15,
                    weight: FontWeight.w500,
                    color: showFirst ? Palette.ink : Palette.milk,
                  ),
                ),
              ),
            ),
          ),
        if (state.status == RecorderStatus.counting)
          Center(
            child: TweenAnimationBuilder<double>(
              key: ValueKey(state.countdown),
              tween: Tween(begin: 1.35, end: 1),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Container(
                width: 150,
                height: 150,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Belt.yellow.color,
                  shape: BoxShape.circle,
                ),
                child: Text('${state.countdown}', style: heading(86, color: Palette.ink)),
              ),
            ),
          ),
      ],
    );
  }

  Widget _message(RecorderBloc bloc) {
    final (title, text, button, event) = switch (state.status) {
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
      RecorderStatus.failed => (
        'The camera didn’t start',
        'Close other apps that use it and try again.',
        'Try again',
        const RecorderOpened(),
      ),
      _ => (null, null, null, null),
    };
    return ColoredBox(
      color: Palette.chip,
      child: title == null || text == null || button == null || event == null
          ? const SizedBox.expand()
          : Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Coach(Mood.thinking, belt: Belt.yellow, width: 170),
                    const SizedBox(height: 18),
                    Text(title, textAlign: TextAlign.center, style: heading(28)),
                    const SizedBox(height: 8),
                    Text(
                      text,
                      textAlign: TextAlign.center,
                      style: body(17, color: Palette.muted),
                    ),
                    const SizedBox(height: 20),
                    PillButton(
                      button,
                      onTap: () => bloc.add(event),
                      color: Palette.milk,
                      textColor: Palette.ink,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.state});

  final RecorderState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RecorderBloc>();
    final countdown = context.select(
      (ProfileBloc b) => b.state.profile.countdown,
    );
    final free = !state.isBusy;
    final ready = state.status == RecorderStatus.ready;

    return Row(
      children: [
        Expanded(
          child: Center(
            child: _Side(
              visible: free,
              child: RoundButton(
                AppIcons.album,
                label: 'Choose from album',
                size: 54,
                color: Palette.chip,
                iconColor: Palette.milk,
                onTap: () => bloc.add(const RecorderAlbumOpened()),
              ),
            ),
          ),
        ),
        _Shutter(
          filming: state.status == RecorderStatus.filming,
          onTap: ready || state.status == RecorderStatus.counting ||
                  state.status == RecorderStatus.filming
              ? () => bloc.add(RecorderShutterPressed(countdown: countdown))
              : null,
        ),
        Expanded(
          child: _Side(
            visible: free,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RoundButton(
                  AppIcons.timer,
                  label: countdown ? 'Countdown is on' : 'Countdown is off',
                  size: 54,
                  color: countdown ? Belt.yellow.color : Palette.chip,
                  iconColor: countdown ? Palette.ink : Palette.milk,
                  onTap: () => context.read<ProfileBloc>().add(
                    ProfileCountdownChanged(on: !countdown),
                  ),
                ),
                const SizedBox(width: 8),
                RoundButton(
                  AppIcons.flip,
                  label: 'Switch camera',
                  size: 54,
                  color: Palette.chip,
                  iconColor: Palette.milk,
                  onTap: ready
                      ? () => bloc.add(const RecorderCameraFlipped())
                      : null,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !visible,
    child: AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 180),
      child: child,
    ),
  );
}

class _Shutter extends StatelessWidget {
  const _Shutter({required this.filming, required this.onTap});

  final bool filming;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    label: filming ? 'Stop filming' : 'Start filming',
    child: SizedBox.square(
      dimension: 104,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<double>(
            key: ValueKey(filming),
            tween: Tween(begin: 0, end: filming ? 1 : 0),
            duration: filming ? RecorderBloc.maxLength : Duration.zero,
            builder: (context, value, _) => SizedBox.square(
              dimension: 94,
              child: CircularProgressIndicator(
                value: value,
                strokeWidth: 7,
                strokeCap: StrokeCap.round,
                color: Belt.yellow.color,
                backgroundColor: Palette.slate,
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: filming ? 38 : 74,
            height: filming ? 38 : 74,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Palette.milk,
              borderRadius: BorderRadius.circular(filming ? 10 : 37),
            ),
            child: filming
                ? null
                : const AppIcon(AppIcons.camera, size: 32, color: Palette.ink, width: 2),
          ),
        ],
      ),
    ),
  );
}

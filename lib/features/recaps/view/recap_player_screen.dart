import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/clip_view.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../router/app_router.dart';
import '../../tasks/bloc/tasks_bloc.dart';
import '../bloc/recap_bloc.dart';
import '../services/recap_service.dart';

/// All clips of a task, or of every task, one after the other with their notes.
class RecapPlayerScreen extends StatelessWidget {
  const RecapPlayerScreen({super.key, this.taskId});

  /// Null plays the clips of all tasks.
  final String? taskId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) {
      final tasks = context.read<TasksBloc>().state;
      return RecapBloc(
        const RecapService().clips(tasks.tasks, tasks.entries, taskId: taskId),
      );
    },
    child: const _Player(),
  );
}

class _Player extends StatelessWidget {
  const _Player();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RecapBloc>().state;
    final bloc = context.read<RecapBloc>();
    final clip = state.current;
    void leave() =>
        context.canPop() ? context.pop() : context.go(AppRoutes.recaps);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Palette.track,
        body: SafeArea(
          child: DefaultTextStyle(
            style: body(16, color: Palette.milk),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TopBar(
                    clip?.taskName ?? 'Recap',
                    close: true,
                    onBack: leave,
                    buttonColor: Palette.chip,
                    iconColor: Palette.milk,
                  ),
                  const SizedBox(height: 12),
                  if (clip == null)
                    Expanded(
                      child: Center(
                        child: Text('No clips yet', style: heading(28)),
                      ),
                    )
                  else ...[
                    Expanded(child: _view(context, state, clip)),
                    const SizedBox(height: 14),
                    _Progress(state: state, color: clip.belt.color),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        RoundButton(
                          AppIcons.back,
                          size: 60,
                          label: 'Clip before',
                          color: Palette.chip,
                          iconColor: state.index > 0 ? Palette.milk : Palette.greyFlame,
                          onTap: state.index > 0
                              ? () => bloc.add(const RecapSkipped(forward: false))
                              : null,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: PillButton(
                            state.ended
                                ? 'Watch again'
                                : state.playing
                                ? 'Pause'
                                : 'Play',
                            color: Palette.milk,
                            textColor: Palette.ink,
                            onTap: () => bloc.add(const RecapPlayToggled()),
                          ),
                        ),
                        const SizedBox(width: 8),
                        RoundButton(
                          AppIcons.next,
                          size: 60,
                          label: 'Next clip',
                          color: Palette.chip,
                          iconColor: state.index + 1 < state.clips.length
                              ? Palette.milk
                              : Palette.greyFlame,
                          onTap: state.index + 1 < state.clips.length
                              ? () => bloc.add(const RecapSkipped(forward: true))
                              : null,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _view(BuildContext context, RecapState state, RecapClip clip) {
    final bloc = context.read<RecapBloc>();
    final note = clip.entry.note;
    final index = state.index;
    return ClipRRect(
      borderRadius: BorderRadius.circular(38),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipPlayer(
            key: ValueKey(clip.entry.key),
            clip: clip.entry.clip!,
            thumb: clip.entry.thumb,
            playing: state.playing,
            showButton: false,
            onDone: () => bloc.add(RecapClipEnded(index)),
          ),
          Positioned(
            left: 14,
            top: 14,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              decoration: BoxDecoration(
                color: clip.belt.color,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                'Day ${clip.dayNumber}',
                style: heading(
                  52,
                  color: clip.belt.isDark ? Palette.milk : Palette.ink,
                ),
              ),
            ),
          ),
          if (note.isNotEmpty)
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                  decoration: BoxDecoration(
                    color: Palette.ink,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    '“$note”',
                    style: body(20, weight: FontWeight.w500, color: Palette.milk),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.state, required this.color});

  final RecapState state;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Clip ${state.index + 1} of ${state.clips.length}',
    child: ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 16,
        child: ColoredBox(
          color: AppColors.dark.dock,
          child: AnimatedFractionallySizedBox(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
            alignment: Alignment.centerLeft,
            widthFactor: (state.index + 1) / state.clips.length,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

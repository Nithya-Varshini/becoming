import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/belts.dart';
import '../../../core/services/streak_service.dart';
import '../../../core/utils/day.dart';
import '../../../data/models/entry.dart';
import '../../../data/models/task.dart';
import '../services/tasks_service.dart';

part 'tasks_event.dart';
part 'tasks_state.dart';

/// All tasks, their finished days and the streak.
class TasksBloc extends Bloc<TasksEvent, TasksState> {
  TasksBloc(this._service, this._streaks, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(
        _build(
          _service.loadTasks(),
          _service.loadEntries(),
          dayOf((clock ?? DateTime.now)()),
          _streaks,
        ),
      ) {
    on<TasksDayChecked>(_onDayChecked);
    on<TaskAdded>(_onAdded);
    on<TaskEdited>(_onEdited);
    on<TaskDeleted>(_onDeleted);
    on<TaskCompleted>(_onCompleted);
    on<TaskUndone>(_onUndone);
  }

  final TasksService _service;
  final StreakService _streaks;
  final DateTime Function() _clock;
  int _completions = 0;

  static TasksState _build(
    List<Task> tasks,
    List<Entry> entries,
    DateTime today,
    StreakService streaks, [
    Completion? completion,
  ]) => TasksState(
    tasks: tasks,
    entries: entries,
    today: today,
    streak: streaks.calculate(entries.map((e) => e.day), today),
    completion: completion,
  );

  TasksState _next({
    List<Task>? tasks,
    List<Entry>? entries,
    Completion? completion,
  }) => _build(
    tasks ?? state.tasks,
    entries ?? state.entries,
    dayOf(_clock()),
    _streaks,
    completion ?? state.completion,
  );

  void _onDayChecked(TasksDayChecked event, Emitter<TasksState> emit) =>
      emit(_next());

  Future<void> _onAdded(TaskAdded event, Emitter<TasksState> emit) async {
    emit(_next(tasks: [...state.tasks, event.task]));
    await _service.saveTask(event.task);
  }

  Future<void> _onEdited(TaskEdited event, Emitter<TasksState> emit) async {
    emit(
      _next(
        tasks: [
          for (final t in state.tasks)
            if (t.id == event.task.id) event.task else t,
        ],
      ),
    );
    await _service.saveTask(event.task);
  }

  Future<void> _onDeleted(TaskDeleted event, Emitter<TasksState> emit) async {
    final gone = state.entriesOf(event.taskId);
    emit(
      _next(
        tasks: [
          for (final t in state.tasks)
            if (t.id != event.taskId) t,
        ],
        entries: [
          for (final e in state.entries)
            if (e.taskId != event.taskId) e,
        ],
      ),
    );
    await _service.deleteTask(event.taskId, gone);
  }

  Future<void> _onCompleted(
    TaskCompleted event,
    Emitter<TasksState> emit,
  ) async {
    if (state.task(event.taskId) == null) return;
    final today = dayOf(_clock());
    final day = event.day ?? today;
    // Only today and yesterday can be filled in.
    if (day.isAfter(today) || day.isBefore(addDays(today, -1))) return;

    final old = state.entry(event.taskId, day);
    final entry = Entry(
      taskId: event.taskId,
      day: day,
      clip: event.clip ?? old?.clip,
      thumb: event.clip == null ? old?.thumb : event.thumb,
      note: event.note.isEmpty ? old?.note ?? '' : event.note,
    );
    final entries = [
      for (final e in state.entries)
        if (e.key != entry.key) e,
      entry,
    ];

    final before = state.streak.count;
    final wasAllDone = state.allDone;
    final after = _next(entries: entries);
    final days = after.doneDays(event.taskId);
    final belt = Belt.forDays(days);
    final isNew = old == null;

    emit(
      _next(
        entries: entries,
        completion: Completion(
          id: ++_completions,
          taskId: event.taskId,
          day: day,
          dayNumber: after.numberOf(entry),
          celebrate: event.celebrate,
          newBelt: isNew && days == belt.day && belt != Belt.white ? belt : null,
          hitSixty:
              before < Streak.blueFrom &&
              after.streak.count >= Streak.blueFrom,
          allDone: after.allDone && !wasAllDone,
        ),
      ),
    );
    await _service.saveEntry(entry, replaces: old);
  }

  Future<void> _onUndone(TaskUndone event, Emitter<TasksState> emit) async {
    final entry = state.entry(event.taskId, event.day);
    if (entry == null) return;
    emit(
      _next(
        entries: [
          for (final e in state.entries)
            if (e.key != entry.key) e,
        ],
      ),
    );
    await _service.deleteEntry(entry);
  }
}

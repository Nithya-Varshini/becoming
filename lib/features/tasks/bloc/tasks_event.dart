part of 'tasks_bloc.dart';

sealed class TasksEvent extends Equatable {
  const TasksEvent();

  @override
  List<Object?> get props => [];
}

/// The app came back to the front, so it may be a new day.
class TasksDayChecked extends TasksEvent {
  const TasksDayChecked();
}

class TaskAdded extends TasksEvent {
  const TaskAdded(this.task);

  final Task task;

  @override
  List<Object?> get props => [task];
}

class TaskEdited extends TasksEvent {
  const TaskEdited(this.task);

  final Task task;

  @override
  List<Object?> get props => [task];
}

class TaskDeleted extends TasksEvent {
  const TaskDeleted(this.taskId);

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}

class TaskCompleted extends TasksEvent {
  const TaskCompleted(
    this.taskId, {
    this.day,
    this.clip,
    this.thumb,
    this.note = '',
    this.celebrate = true,
  });

  final String taskId;

  /// Today when left out.
  final DateTime? day;
  final String? clip;
  final String? thumb;
  final String note;

  /// Show the "done" screen. The small ticks on Home only light the flame.
  final bool celebrate;

  @override
  List<Object?> get props => [taskId, day, clip, thumb, note, celebrate];
}

class TaskUndone extends TasksEvent {
  const TaskUndone(this.taskId, this.day);

  final String taskId;
  final DateTime day;

  @override
  List<Object?> get props => [taskId, day];
}

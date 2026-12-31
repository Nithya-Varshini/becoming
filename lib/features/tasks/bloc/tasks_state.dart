part of 'tasks_bloc.dart';

/// What just happened, for the screens that celebrate it.
class Completion extends Equatable {
  const Completion({
    required this.id,
    required this.taskId,
    required this.day,
    required this.dayNumber,
    required this.celebrate,
    this.newBelt,
    this.hitSixty = false,
    this.allDone = false,
    this.waits = false,
  });

  /// A new number each time, so that the same day can be celebrated again.
  final int id;
  final String taskId;
  final DateTime day;
  final int dayNumber;
  final bool celebrate;
  final Belt? newBelt;
  final bool hitSixty;

  /// This was the last open task of today.
  final bool allDone;

  /// Ticked on Today, and the sheet that asks what next is still open.
  final bool waits;

  bool get needsScreen => celebrate || newBelt != null || hitSixty || allDone;

  @override
  List<Object?> get props => [
    id,
    taskId,
    day,
    dayNumber,
    celebrate,
    newBelt,
    hitSixty,
    allDone,
    waits,
  ];
}

class TasksState extends Equatable {
  const TasksState({
    required this.tasks,
    required this.entries,
    required this.today,
    required this.streak,
    this.completion,
  });

  final List<Task> tasks;
  final List<Entry> entries;
  final DateTime today;
  final Streak streak;
  final Completion? completion;

  DateTime get yesterday => addDays(today, -1);

  /// Tasks that ask for something today.
  List<Task> get active => [
    for (final t in tasks)
      if (!isPaused(t)) t,
  ];

  bool isPaused(Task task) => task.isPausedOn(today);

  Task? task(String? id) {
    for (final t in tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  Entry? entry(String taskId, DateTime day) {
    for (final e in entries) {
      if (e.taskId == taskId && e.day == day) return e;
    }
    return null;
  }

  /// The finished days of a task, oldest first.
  List<Entry> entriesOf(String taskId) => [
    for (final e in entries)
      if (e.taskId == taskId) e,
  ]..sort((a, b) => a.day.compareTo(b.day));

  int doneDays(String taskId) =>
      entries.where((e) => e.taskId == taskId).length;

  bool isDone(String taskId, [DateTime? day]) =>
      entry(taskId, day ?? today) != null;

  /// "Day 12" is the twelfth day the task was really done. While today is
  /// still open, it is the day the user is about to finish.
  int dayNumber(String taskId) => doneDays(taskId) + (isDone(taskId) ? 0 : 1);

  /// Which day number a finished day was.
  int numberOf(Entry entry) =>
      entriesOf(entry.taskId).indexWhere((e) => e.day == entry.day) + 1;

  int get doneToday => active.where((t) => isDone(t.id)).length;

  bool get allDone => active.isNotEmpty && doneToday == active.length;

  /// The first task on Today that is still open.
  Task? get nextUp {
    for (final t in active) {
      if (!isDone(t.id)) return t;
    }
    return null;
  }

  /// The highest belt over all tasks.
  Belt get topBelt => tasks.fold(Belt.white, (best, t) {
    final b = Belt.forDays(doneDays(t.id));
    return b.index > best.index ? b : best;
  });

  @override
  List<Object?> get props => [tasks, entries, today, streak, completion];
}

/// "Day 12/100", or "Back on 14 Jan" while the task is paused.
String dayOrBack(TasksState tasks, Task task) {
  if (!tasks.isPaused(task)) return dayOfPath(tasks, task);
  final back = task.backOn(tasks.today);
  return back == null ? 'Paused' : 'Back on ${dayAndMonth(back)}';
}

/// "Day 12/100". Past the chosen number of days it is only "Day 101".
String dayOfPath(TasksState tasks, Task task) {
  final day = tasks.dayNumber(task.id);
  return day <= task.pathDays
      ? 'Day ${withComma(day)}/${withComma(task.pathDays)}'
      : 'Day ${withComma(day)}';
}

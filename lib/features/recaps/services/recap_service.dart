import '../../../core/belts.dart';
import '../../../data/models/entry.dart';
import '../../../data/models/task.dart';

/// One clip or photo in a recap, with what is shown on it.
class RecapClip {
  const RecapClip({
    required this.entry,
    required this.dayNumber,
    required this.belt,
  });

  final Entry entry;
  final int dayNumber;
  final Belt belt;
}

/// The filmed days of one task between two day numbers.
class Recap {
  const Recap({
    required this.task,
    required this.part,
    required this.title,
    required this.clips,
  });

  final Task task;

  /// [RecapService.recent], or the number of days, like "30".
  final String part;

  /// "Days 5 to 11" or "Your first 30 days"
  final String title;
  final List<RecapClip> clips;
}

/// A task without a recap of the last days, and what is missing.
class ClosedRecap {
  const ClosedRecap({
    required this.task,
    required this.daysDone,
    required this.filmed,
  });

  final Task task;
  final int daysDone;

  /// Filmed days in the last seven.
  final int filmed;

  String get why => daysDone < RecapService.week
      ? 'Opens after day ${RecapService.week}'
      : filmed == 1
      ? 'Film 1 more day to open'
      : 'Film ${RecapService.fewest} days to open';
}

/// Finds the recaps that are open: after seven days of a task, with at least
/// two of them filmed.
class RecapService {
  const RecapService();

  static const recent = 'recent';
  static const week = 7;
  static const fewest = 2;

  static const _past = {
    7: 'Your first 7 days',
    30: 'Your first 30 days',
    100: 'Your first 100 days',
    365: 'Your first year',
  };

  /// The last seven days of a task.
  Recap? recentOf(Task task, List<Entry> entries) {
    final own = _own(task, entries);
    if (own.length < week) return null;
    final from = own.length - week;
    return _recap(
      task,
      own,
      part: recent,
      title: 'Days ${from + 1} to ${own.length}',
      from: from,
      to: own.length,
    );
  }

  /// The first week, month, 100 days and year of a task, the longest first.
  List<Recap> pastOf(Task task, List<Entry> entries) {
    final own = _own(task, entries);
    return [
      for (final MapEntry(key: days, value: title)
          in _past.entries.toList().reversed)
        if (own.length >= days)
          ?_recap(task, own, part: '$days', title: title, from: 0, to: days),
    ];
  }

  /// The past recaps of all tasks, the one that was finished last first.
  List<Recap> past(List<Task> tasks, List<Entry> entries) {
    final found = [
      for (final task in tasks)
        for (final recap in pastOf(task, entries))
          (
            recap: recap,
            end: _own(task, entries)[int.parse(recap.part) - 1].day,
          ),
    ]..sort((a, b) => b.end.compareTo(a.end));
    return [for (final f in found) f.recap];
  }

  /// The newest recap of a task.
  Recap? newest(Task task, List<Entry> entries) =>
      recentOf(task, entries) ?? pastOf(task, entries).firstOrNull;

  Recap? find(Task task, String part, List<Entry> entries) => part == recent
      ? recentOf(task, entries)
      : pastOf(task, entries).where((r) => r.part == part).firstOrNull;

  /// What is missing, when the last days of a task have no recap.
  ClosedRecap? closed(Task task, List<Entry> entries) {
    if (recentOf(task, entries) != null) return null;
    final own = _own(task, entries);
    final last = own.length <= week ? own : own.sublist(own.length - week);
    return ClosedRecap(
      task: task,
      daysDone: own.length,
      filmed: last.where((e) => e.isFilmed).length,
    );
  }

  List<Entry> _own(Task task, List<Entry> entries) =>
      entries.where((e) => e.taskId == task.id).toList()
        ..sort((a, b) => a.day.compareTo(b.day));

  Recap? _recap(
    Task task,
    List<Entry> own, {
    required String part,
    required String title,
    required int from,
    required int to,
  }) {
    final clips = [
      for (var i = from; i < to; i++)
        if (own[i].isFilmed)
          RecapClip(entry: own[i], dayNumber: i + 1, belt: Belt.forDays(i + 1)),
    ];
    return clips.length < fewest
        ? null
        : Recap(task: task, part: part, title: title, clips: clips);
  }
}

import '../../../core/belts.dart';
import '../../../data/models/entry.dart';
import '../../../data/models/task.dart';

/// One clip in a recap, with what is shown on it.
class RecapClip {
  const RecapClip({
    required this.entry,
    required this.taskName,
    required this.dayNumber,
    required this.belt,
  });

  final Entry entry;
  final String taskName;
  final int dayNumber;
  final Belt belt;
}

/// Puts the clips in the order they were made.
class RecapService {
  const RecapService();

  List<RecapClip> clips(
    List<Task> tasks,
    List<Entry> entries, {
    String? taskId,
  }) {
    final result = <RecapClip>[];
    for (final task in tasks) {
      if (taskId != null && task.id != taskId) continue;
      final own = entries.where((e) => e.taskId == task.id).toList()
        ..sort((a, b) => a.day.compareTo(b.day));
      for (final (i, entry) in own.indexed) {
        if (!entry.isFilmed) continue;
        result.add(
          RecapClip(
            entry: entry,
            taskName: task.name,
            dayNumber: i + 1,
            belt: Belt.forDays(i + 1),
          ),
        );
      }
    }
    return result..sort((a, b) => a.entry.day.compareTo(b.entry.day));
  }
}

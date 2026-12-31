import '../../../core/services/media_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../data/models/entry.dart';
import '../../../data/models/task.dart';

/// Reads and writes tasks and their finished days.
class TasksService {
  const TasksService(this._storage, this._media);

  final StorageService _storage;
  final MediaService _media;

  List<Task> loadTasks() {
    final tasks = _storage.readTasks().map(Task.fromJson).toList();
    // Ids start with the time they were made, so this is the order of adding.
    tasks.sort((a, b) => a.id.compareTo(b.id));
    return tasks;
  }

  List<Entry> loadEntries() =>
      _storage.readEntries().map(Entry.fromJson).toList();

  Future<void> saveTask(Task task) =>
      _storage.writeTask(task.id, task.toJson());

  Future<void> deleteTask(String id, List<Entry> entries) async {
    await _storage.deleteTask(id);
    for (final e in entries) {
      await deleteEntry(e);
    }
  }

  /// Saves the day. A clip that the new one replaces is deleted.
  Future<void> saveEntry(Entry entry, {Entry? replaces}) async {
    await _storage.writeEntry(entry.key, entry.toJson());
    if (replaces != null) {
      if (replaces.clip != entry.clip) await _media.delete(replaces.clip);
      if (replaces.thumb != entry.thumb) await _media.delete(replaces.thumb);
    }
  }

  Future<void> deleteEntry(Entry entry) async {
    await _storage.deleteEntry(entry.key);
    await _media.delete(entry.clip);
    await _media.delete(entry.thumb);
  }
}

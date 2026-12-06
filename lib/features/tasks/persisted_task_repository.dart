import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'task_repository.dart';

class PersistedTaskRepository implements TaskRepository {
  PersistedTaskRepository(this._preferences);

  final SharedPreferencesAsync _preferences;
  static const _key = 'starter.tasks.v1';
  Future<void> _pending = Future<void>.value();

  @override
  Future<List<Task>> load() async {
    await _pending;
    return _read();
  }

  Future<List<Task>> _read() async {
    final saved = await _preferences.getString(_key);
    if (saved == null) return LocalTaskRepository().load();
    return (jsonDecode(saved) as List<dynamic>)
        .map((entry) {
          final row = entry as Map<String, dynamic>;
          return Task(
            id: row['id'] as int,
            title: row['title'] as String,
            completed: row['completed'] as bool,
          );
        })
        .toList(growable: false);
  }

  Future<List<Task>> _save(List<Task> tasks) async {
    await _preferences.setString(
      _key,
      jsonEncode([
        for (final task in tasks)
          {'id': task.id, 'title': task.title, 'completed': task.completed},
      ]),
    );
    return tasks;
  }

  Future<List<Task>> _update(List<Task> Function(List<Task>) change) {
    final result = _pending.then((_) async => _save(change(await _read())));
    _pending = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  @override
  Future<List<Task>> add(String title) => _update((tasks) {
    final nextId = tasks.fold(0, (id, task) => task.id > id ? task.id : id) + 1;
    return [...tasks, Task(id: nextId, title: title)];
  });

  @override
  Future<List<Task>> setCompleted(int id, bool completed) => _update(
    (tasks) => [
      for (final task in tasks)
        if (task.id == id)
          Task(id: id, title: task.title, completed: completed)
        else
          task,
    ],
  );

  @override
  Future<List<Task>> removeCompleted() =>
      _update((tasks) => tasks.where((task) => !task.completed).toList());
}

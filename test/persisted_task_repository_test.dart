import 'package:flutter_starter/features/tasks/persisted_task_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('tasks and completion survive a new repository instance', () async {
    final preferences = _MemoryPreferences();
    final repository = PersistedTaskRepository(preferences);
    final initial = await repository.load();
    final added = await repository.add('Review the release');
    final task = added.last;
    expect(added, hasLength(initial.length + 1));
    await repository.setCompleted(task.id, true);

    final reopened = PersistedTaskRepository(preferences);
    final saved = (await reopened.load()).last;
    expect(saved.title, 'Review the release');
    expect(saved.completed, isTrue);
    await reopened.removeCompleted();
    expect((await reopened.load()).any((item) => item.completed), isFalse);
  });

  test('concurrent writes keep both tasks and use distinct IDs', () async {
    final repository = PersistedTaskRepository(_MemoryPreferences());
    await Future.wait([repository.add('First'), repository.add('Second')]);
    final tasks = (await repository.load())
        .skipWhile((task) => task.title != 'First')
        .toList();
    expect(tasks.map((task) => task.title), ['First', 'Second']);
    expect(tasks.map((task) => task.id).toSet(), hasLength(2));
  });
}

class _MemoryPreferences implements SharedPreferencesAsync {
  final _values = <String, String>{};

  @override
  Future<String?> getString(String key) async => _values[key];

  @override
  Future<void> setString(String key, String value) async {
    _values[key] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

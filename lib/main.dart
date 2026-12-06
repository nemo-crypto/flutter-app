import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/starter_app.dart';
import 'features/tasks/persisted_task_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    StarterApp(
      taskRepository: PersistedTaskRepository(SharedPreferencesAsync()),
    ),
  );
}

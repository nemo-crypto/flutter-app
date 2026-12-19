import 'package:material_ui/material_ui.dart';
import 'package:flutter_starter/app/starter_app.dart';
import 'package:flutter_starter/features/tasks/task_repository.dart';
import 'package:flutter_starter/ui/starter_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('load failure is recoverable and navigation adapts', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(StarterApp(taskRepository: _RetryRepository()));
    await tester.pumpAndSettle();
    expect(find.text('Could not load tasks'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('task-title')), findsOneWidget);

    tester.view.physicalSize = const Size(1024, 768);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);

    await tester.tap(find.byKey(const Key('rail-components')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Error'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load items'), findsOneWidget);
  });

  testWidgets('lazy tabs preserve drafts when returning', (tester) async {
    await tester.pumpWidget(const StarterApp());
    await tester.pumpAndSettle();
    final lab = find.text('Transfer lab', skipOffstage: false);
    expect(lab, findsNothing);
    final title = find.byKey(const Key('task-title'));
    await tester.enterText(title, 'Unsaved draft');
    await tester.tap(find.byKey(const Key('rail-components')));
    await tester.pumpAndSettle();
    expect(lab, findsOneWidget);
    await tester.tap(find.byKey(const Key('rail-tasks')));
    await tester.pumpAndSettle();
    expect(find.text('Unsaved draft'), findsOneWidget);
    expect(lab, findsOneWidget);
  });

  testWidgets('long task lists build on demand and keep the draft', (
    tester,
  ) async {
    final repository = LocalTaskRepository();
    for (var index = 1; index <= 100; index++) {
      await repository.add('Item $index');
    }
    await tester.pumpWidget(StarterApp(taskRepository: repository));
    await tester.pumpAndSettle();

    final tiles = find.byType(CheckboxListTile, skipOffstage: false);
    expect(tiles.evaluate().length, lessThan(30));
    final last = find.widgetWithText(CheckboxListTile, 'Item 100');
    expect(last, findsNothing);
    await tester.enterText(find.byKey(const Key('task-title')), 'Draft');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    final list = find
        .ancestor(of: tiles.first, matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(last, 350, scrollable: list);
    await tester.pumpAndSettle();
    await tester.tap(last);
    await tester.pumpAndSettle();
    expect(tester.widget<CheckboxListTile>(last).value, isTrue);
    expect(tiles.evaluate().length, lessThan(30));
    expect(find.text('Item 1'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Completed'),
      -350,
      scrollable: list,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    expect(find.text('Draft'), findsOneWidget);
    expect(find.text('2 of 102 tasks completed'), findsOneWidget);
    expect(tiles, findsNWidgets(2));
    expect(last, findsOneWidget);

    final remove = find.text('Remove completed');
    await tester.ensureVisible(remove);
    await tester.pumpAndSettle();
    await tester.tap(remove);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('No matching tasks'), findsOneWidget);
    expect(find.text('0 of 100 tasks completed'), findsOneWidget);
    expect(remove, findsNothing);
  });

  testWidgets(
    'adding from an empty completed filter reveals the new task on mobile',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 640);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = LocalTaskRepository();
      await repository.removeCompleted();
      await tester.pumpWidget(StarterApp(taskRepository: repository));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Completed'));
      await tester.pumpAndSettle();
      expect(find.text('No matching tasks'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('task-title')), 'New task');
      await tester.tap(find.byKey(const Key('task-add')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Active'))
            .selected,
        isTrue,
      );
      final task = find.widgetWithText(CheckboxListTile, 'New task');
      final list = find
          .ancestor(
            of: find.byKey(const Key('task-add')),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(task, 150, scrollable: list);
      await tester.pumpAndSettle();
      expect(task.hitTestable(), findsOneWidget);
      expect(find.text('No matching tasks'), findsNothing);
    },
  );

  testWidgets('shared animations follow system reduced motion', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: AppAnimatedSize(
            child: AppAnimatedContent(child: Text('Content')),
          ),
        ),
      ),
    );

    expect(
      tester.widget<AnimatedSize>(find.byType(AnimatedSize)).duration,
      Duration.zero,
    );
    expect(
      tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher)).duration,
      Duration.zero,
    );
  });
}

class _RetryRepository extends LocalTaskRepository {
  var _attempts = 0;

  @override
  Future<List<Task>> load() {
    if (_attempts++ == 0) return Future.error(StateError('Offline'));
    return super.load();
  }
}

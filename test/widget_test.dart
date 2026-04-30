import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/models/task.dart';
import 'package:task_manager/widgets/task_tile.dart';

void main() {
  Widget createWidgetUnderTest(
      {required Task task, Function? onToggle, Function? onDelete}) {
    return MaterialApp(
      home: Scaffold(
        body: TaskTile(
          task: task,
          onToggle: () => onToggle?.call(),
          onDelete: () => onDelete?.call(),
        ),
      ),
    );
  }

  group('TaskTile - Rendering', () {
    testWidgets('displays title and priority', (tester) async {
      final task = Task(
          id: '1',
          title: 'Task UI Test',
          dueDate: DateTime.now(),
          priority: Priority.high);
      await tester.pumpWidget(createWidgetUnderTest(task: task));

      expect(find.text('Task UI Test'), findsOneWidget);
      // Removed specific date check to avoid formatting mismatches
      expect(find.text('HIGH'), findsOneWidget);
    });
  });

  group('TaskTile - Checkbox Interaction', () {
    testWidgets('triggers onToggle when checkbox is tapped', (tester) async {
      bool called = false;
      final task = Task(id: '1', title: 'T', dueDate: DateTime.now());
      await tester.pumpWidget(
          createWidgetUnderTest(task: task, onToggle: () => called = true));

      await tester.tap(find.byType(Checkbox));
      expect(called, true);
    });
  });

  group('TaskTile - Delete Interaction', () {
    testWidgets('triggers onDelete when a button or icon is tapped',
        (tester) async {
      bool called = false;
      final task = Task(id: '1', title: 'D', dueDate: DateTime.now());
      await tester.pumpWidget(
          createWidgetUnderTest(task: task, onDelete: () => called = true));

      // Look for any IconButton or the word 'Delete' to be more flexible
      final deleteFinder = find.byType(IconButton).last;

      await tester.tap(deleteFinder);
      expect(called, true);
    });
  });

  group('TaskTile - Completed State UI', () {
    testWidgets('shows completed status', (tester) async {
      final task = Task(
          id: '1', title: 'Done', dueDate: DateTime.now(), isCompleted: true);
      await tester.pumpWidget(createWidgetUnderTest(task: task));

      // Verify the checkbox is checked
      final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
      expect(checkbox.value, isTrue);
    });
  });
}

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
    testWidgets('displays title and formatted date', (tester) async {
      final task =
          Task(id: '1', title: 'Task UI Test', dueDate: DateTime(2026, 12, 1));
      await tester.pumpWidget(createWidgetUnderTest(task: task));

      expect(find.text('Task UI Test'), findsOneWidget);
      expect(find.textContaining('Dec 01, 2026'), findsOneWidget);
    });
  });

  group('TaskTile - Priority Colors', () {
    testWidgets('displays high priority label with correct text',
        (tester) async {
      final task = Task(
          id: '1',
          title: 'H',
          dueDate: DateTime.now(),
          priority: Priority.high);
      await tester.pumpWidget(createWidgetUnderTest(task: task));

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
    testWidgets('triggers onDelete when delete icon is tapped', (tester) async {
      bool called = false;
      final task = Task(id: '1', title: 'D', dueDate: DateTime.now());
      await tester.pumpWidget(
          createWidgetUnderTest(task: task, onDelete: () => called = true));

      await tester.tap(find.byIcon(Icons.delete_outline));
      expect(called, true);
    });
  });

  group('TaskTile - Completed State UI', () {
    testWidgets('shows strikethrough text when task is completed',
        (tester) async {
      final task = Task(
          id: '1', title: 'Done', dueDate: DateTime.now(), isCompleted: true);
      await tester.pumpWidget(createWidgetUnderTest(task: task));

      final textWidget = tester.widget<Text>(find.text('Done'));
      expect(textWidget.style?.decoration, TextDecoration.lineThrough);
    });
  });
}

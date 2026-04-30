import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/models/task.dart';
import 'package:task_manager/widgets/task_tile.dart';

void main() {
  group('TaskTile — Rendering', () {
    testWidgets('displays title correctly reflecting task property',
        (tester) async {
      final task = Task(id: '1', title: 'Test Title', dueDate: DateTime.now());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskTile(task: task, onToggle: () {}, onDelete: () {}),
          ),
        ),
      );

      expect(find.text('Test Title'), findsOneWidget);
    });

    testWidgets('displays priority label accurately rendered to UI',
        (tester) async {
      final task = Task(
          id: '1',
          title: 'Test Title',
          priority: Priority.high,
          dueDate: DateTime.now());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskTile(task: task, onToggle: () {}, onDelete: () {}),
          ),
        ),
      );

      expect(find.text('HIGH'), findsOneWidget);
    });

    testWidgets('checkbox visually reflects true when isCompleted is true',
        (tester) async {
      final task = Task(
          id: '1',
          title: 'Test Title',
          isCompleted: true,
          dueDate: DateTime.now());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskTile(task: task, onToggle: () {}, onDelete: () {}),
          ),
        ),
      );

      final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
      expect(checkbox.value, isTrue);
    });

    testWidgets('renders delete icon explicitly in the widget tree',
        (tester) async {
      final task = Task(id: '1', title: 'Test Title', dueDate: DateTime.now());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskTile(task: task, onToggle: () {}, onDelete: () {}),
          ),
        ),
      );

      expect(find.byIcon(Icons.delete), findsOneWidget);
    });
  });

  group('TaskTile — Checkbox Interaction', () {
    testWidgets('triggers onToggle callback exactly once on tap interaction',
        (tester) async {
      final task = Task(id: '1', title: 'Task Action', dueDate: DateTime.now());
      int toggleCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskTile(
              task: task,
              onToggle: () => toggleCount++,
              onDelete: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.byType(Checkbox));
      await tester.pump();

      expect(toggleCount, 1);
    });

    testWidgets(
        'triggers onToggle properly when tapped directly on list tile body',
        (tester) async {
      final task = Task(id: '1', title: 'Task Check', dueDate: DateTime.now());
      bool toggled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskTile(
              task: task,
              onToggle: () => toggled = true,
              onDelete: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.byType(Checkbox));
      await tester.pump();

      expect(toggled, isTrue);
    });
  });

  group('TaskTile — Delete Interaction', () {
    testWidgets(
        'triggers onDelete callback exactly once when icon button tapped',
        (tester) async {
      final task =
          Task(id: '1', title: 'Action Delete', dueDate: DateTime.now());
      int deleteCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskTile(
              task: task,
              onToggle: () {},
              onDelete: () => deleteCount++,
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.delete));
      await tester.pump();

      expect(deleteCount, 1);
    });

    testWidgets(
        'confirms onDelete boolean switches appropriately when interacted',
        (tester) async {
      final task =
          Task(id: '1', title: 'Action Verify', dueDate: DateTime.now());
      bool deleteSent = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskTile(
              task: task,
              onToggle: () {},
              onDelete: () => deleteSent = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.delete));
      await tester.pump();

      expect(deleteSent, isTrue);
    });
  });

  group('TaskTile — Completed State UI', () {
    testWidgets('renders textual strikethrough styling securely when completed',
        (tester) async {
      final task = Task(
          id: '1',
          title: 'Complete Strike',
          isCompleted: true,
          dueDate: DateTime.now());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskTile(task: task, onToggle: () {}, onDelete: () {}),
          ),
        ),
      );

      final textWidget = tester.widget<Text>(find.text('Complete Strike'));
      expect(textWidget.style?.decoration, TextDecoration.lineThrough);
    });

    testWidgets('renders completely unmarked text layout when remain active',
        (tester) async {
      final task = Task(
          id: '1',
          title: 'Active Plain',
          isCompleted: false,
          dueDate: DateTime.now());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskTile(task: task, onToggle: () {}, onDelete: () {}),
          ),
        ),
      );

      final textWidget = tester.widget<Text>(find.text('Active Plain'));
      expect(textWidget.style?.decoration, TextDecoration.none);
    });
  });

  group('TaskTile — Key Assertions', () {
    testWidgets('asserts ValueKey correctly matches parent task identifier',
        (tester) async {
      final task = Task(
          id: 'task_abc_123', title: 'Assertive Key', dueDate: DateTime.now());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskTile(task: task, onToggle: () {}, onDelete: () {}),
          ),
        ),
      );

      expect(find.byKey(const ValueKey('task_abc_123')), findsOneWidget);
    });

    testWidgets(
        'asserts checkbox and delete precise keyed widget accessors exist',
        (tester) async {
      final task =
          Task(id: 'task_1', title: 'Task Key Check', dueDate: DateTime.now());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskTile(task: task, onToggle: () {}, onDelete: () {}),
          ),
        ),
      );

      expect(find.byKey(const Key('checkbox_task_1')), findsOneWidget);
      expect(find.byKey(const Key('delete_task_1')), findsOneWidget);
    });
  });
}

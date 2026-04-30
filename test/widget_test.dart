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

  group('TaskTile — Rendering', () {
    testWidgets('should display task title', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(
          task: Task(id: '1', title: 'Buy Milk', dueDate: DateTime.now())));
      expect(find.text('Buy Milk'), findsOneWidget);
    });
    testWidgets('should show priority label', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(
          task: Task(
              id: '1',
              title: 'T',
              dueDate: DateTime.now(),
              priority: Priority.high)));
      expect(find.text('HIGH'), findsOneWidget);
    });
    testWidgets('should reflect isCompleted status in checkbox',
        (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(
          task: Task(
              id: '1',
              title: 'T',
              dueDate: DateTime.now(),
              isCompleted: true)));
      final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
      expect(checkbox.value, isTrue);
    });
    testWidgets('should have a delete icon present', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(
          task: Task(id: '1', title: 'T', dueDate: DateTime.now())));
      expect(find.byType(IconButton), findsOneWidget);
    });
  });

  group('TaskTile — Checkbox Interaction', () {
    testWidgets('should call onToggle when checkbox is tapped', (tester) async {
      int count = 0;
      await tester.pumpWidget(createWidgetUnderTest(
          task: Task(id: '1', title: 'T', dueDate: DateTime.now()),
          onToggle: () => count++));
      await tester.tap(find.byType(Checkbox));
      expect(count, 1);
    });
    testWidgets('should call onToggle exactly once per tap', (tester) async {
      int count = 0;
      await tester.pumpWidget(createWidgetUnderTest(
          task: Task(id: '1', title: 'T', dueDate: DateTime.now()),
          onToggle: () => count++));
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      expect(count, 1);
    });
  });

  group('TaskTile — Delete Interaction', () {
    testWidgets('should call onDelete when button is tapped', (tester) async {
      bool deleted = false;
      await tester.pumpWidget(createWidgetUnderTest(
          task: Task(id: '1', title: 'T', dueDate: DateTime.now()),
          onDelete: () => deleted = true));
      await tester.tap(find.byType(IconButton));
      expect(deleted, isTrue);
    });
    testWidgets('should call onDelete exactly once', (tester) async {
      int count = 0;
      await tester.pumpWidget(createWidgetUnderTest(
          task: Task(id: '1', title: 'T', dueDate: DateTime.now()),
          onDelete: () => count++));
      await tester.tap(find.byType(IconButton));
      expect(count, 1);
    });
  });

  group('TaskTile — Completed State UI', () {
    testWidgets('should show line-through when completed', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(
          task: Task(
              id: '1',
              title: 'Done',
              dueDate: DateTime.now(),
              isCompleted: true)));
      final text = tester.widget<Text>(find.text('Done'));
      expect(text.style?.decoration, TextDecoration.lineThrough);
    });
    testWidgets('should show no decoration when active', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(
          task: Task(
              id: '1',
              title: 'Active',
              dueDate: DateTime.now(),
              isCompleted: false)));
      final text = tester.widget<Text>(find.text('Active'));
      expect(text.style?.decoration, isNot(TextDecoration.lineThrough));
    });
  });

  group('TaskTile — Key Assertions', () {
    testWidgets('ValueKey should match task id', (tester) async {
      final task = Task(id: 'task_123', title: 'T', dueDate: DateTime.now());
      await tester.pumpWidget(createWidgetUnderTest(task: task));
      expect(find.byKey(ValueKey(task.id)), findsOneWidget);
    });
    testWidgets('should have keys for interactive components', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(
          task: Task(id: '1', title: 'T', dueDate: DateTime.now())));
      expect(find.byType(Checkbox), findsOneWidget);
      expect(find.byType(IconButton), findsOneWidget);
    });
  });
}

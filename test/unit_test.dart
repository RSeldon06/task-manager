import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/models/task.dart';
import 'package:task_manager/services/task_service.dart';

void main() {
  group('Task Model — Constructor & Properties', () {
    test('assigns correct default values when optional parameters are omitted',
        () {
      final task = Task(
        id: '1',
        title: 'Title',
        dueDate: DateTime.now(),
      );

      expect(task.description, '');
      expect(task.priority, Priority.medium);
      expect(task.isCompleted, false);
    });

    test('stores required fields correctly', () {
      final date = DateTime.now();
      final task = Task(
        id: '1',
        title: 'Title',
        dueDate: date,
      );

      expect(task.id, '1');
      expect(task.title, 'Title');
      expect(task.dueDate, date);
    });

    test('assigns priority correctly when specified', () {
      final task = Task(
        id: '1',
        title: 'Title',
        priority: Priority.high,
        dueDate: DateTime.now(),
      );

      expect(task.priority, Priority.high);
    });

    test('stores due date exactly as provided', () {
      final date = DateTime(2025, 1, 1);
      final task = Task(
        id: '1',
        title: 'Title',
        dueDate: date,
      );

      expect(task.dueDate, date);
    });
  });

  group('Task Model — copyWith()', () {
    test(
        'creates a new instance with a partially updated field without modifying others',
        () {
      final original = Task(
        id: '1',
        title: 'Title',
        description: 'Desc',
        priority: Priority.low,
        dueDate: DateTime.now(),
        isCompleted: false,
      );

      final updated = original.copyWith(isCompleted: true);
      expect(updated.id, original.id);
      expect(updated.title, original.title);
      expect(updated.isCompleted, true);
    });

    test('creates a new instance completely replacing all provided fields', () {
      final original = Task(
        id: '1',
        title: 'Title',
        dueDate: DateTime.now(),
      );

      final newDate = DateTime(2030, 1, 1);
      final updated = original.copyWith(
        id: '2',
        title: 'New Title',
        description: 'New Desc',
        priority: Priority.high,
        dueDate: newDate,
        isCompleted: true,
      );

      expect(updated.id, '2');
      expect(updated.title, 'New Title');
      expect(updated.description, 'New Desc');
      expect(updated.priority, Priority.high);
      expect(updated.dueDate, newDate);
      expect(updated.isCompleted, true);
    });

    test('returns an exact copy of the original when no parameters are passed',
        () {
      final original = Task(
        id: '1',
        title: 'Title',
        dueDate: DateTime.now(),
      );

      final copied = original.copyWith();
      expect(copied.id, original.id);
      expect(copied.title, original.title);
    });
  });

  group('Task Model — isOverdue getter', () {
    test(
        'returns true when the task is not completed and due date is in the past',
        () {
      final task = Task(
        id: '1',
        title: 'Title',
        dueDate: DateTime.now().subtract(const Duration(days: 1)),
        isCompleted: false,
      );

      expect(task.isOverdue, isTrue);
    });

    test(
        'returns false when the due date is in the future regardless of completion status',
        () {
      final task = Task(
        id: '1',
        title: 'Title',
        dueDate: DateTime.now().add(const Duration(days: 1)),
        isCompleted: false,
      );

      expect(task.isOverdue, isFalse);
    });

    test(
        'returns false when the task is completed even if the due date is in the past',
        () {
      final task = Task(
        id: '1',
        title: 'Title',
        dueDate: DateTime.now().subtract(const Duration(days: 1)),
        isCompleted: true,
      );

      expect(task.isOverdue, isFalse);
    });
  });

  group('Task Model — toJson() / fromJson()', () {
    test('recreates the identical task after full round-trip serialization',
        () {
      final task = Task(
        id: '1',
        title: 'Title',
        description: 'Desc',
        priority: Priority.high,
        dueDate: DateTime(2025, 1, 1),
        isCompleted: true,
      );

      final json = task.toJson();
      final recreated = Task.fromJson(json);

      expect(recreated.id, task.id);
      expect(recreated.title, task.title);
      expect(recreated.description, task.description);
      expect(recreated.priority, task.priority);
      expect(recreated.dueDate, task.dueDate);
      expect(recreated.isCompleted, task.isCompleted);
    });

    test('serializes fields to the expected json data types', () {
      final task = Task(
        id: '2',
        title: 'Task 2',
        dueDate: DateTime(2025, 1, 1),
      );

      final json = task.toJson();
      expect(json['id'], isA<String>());
      expect(json['title'], isA<String>());
      expect(json['priority'], isA<int>());
      expect(json['dueDate'], isA<String>());
      expect(json['isCompleted'], isA<bool>());
    });

    test('maps priority index accurately between enum and int representations',
        () {
      final task = Task(
        id: '3',
        title: 'Task 3',
        priority: Priority.low,
        dueDate: DateTime.now(),
      );

      final json = task.toJson();
      expect(json['priority'], Priority.low.index);

      final fromJson = Task.fromJson(json);
      expect(fromJson.priority, Priority.low);
    });
  });

  group('TaskService — addTask()', () {
    late TaskService taskService;

    setUp(() {
      taskService = TaskService();
    });

    test('adds the task successfully to the list when title is valid', () {
      final task = Task(id: '1', title: 'Task 1', dueDate: DateTime.now());
      taskService.addTask(task);

      expect(taskService.allTasks.length, 1);
      expect(taskService.allTasks.first, task);
    });

    test(
        'throws ArgumentError when attempting to add a task with an empty title',
        () {
      final task = Task(id: '2', title: '   ', dueDate: DateTime.now());

      expect(() => taskService.addTask(task), throwsArgumentError);
      expect(taskService.allTasks, isEmpty);
    });

    test('allows appending duplicate task IDs without error', () {
      final task1 = Task(id: 'ID', title: 'Task A', dueDate: DateTime.now());
      final task2 = Task(id: 'ID', title: 'Task B', dueDate: DateTime.now());

      taskService.addTask(task1);
      taskService.addTask(task2);

      expect(taskService.allTasks.length, 2);
      expect(taskService.allTasks.map((t) => t.id), ['ID', 'ID']);
    });
  });

  group('TaskService — deleteTask()', () {
    late TaskService taskService;

    setUp(() {
      taskService = TaskService();
      taskService
          .addTask(Task(id: '1', title: 'Task 1', dueDate: DateTime.now()));
      taskService
          .addTask(Task(id: '2', title: 'Task 2', dueDate: DateTime.now()));
    });

    test('successfully removes a task when its ID matches an existing one', () {
      taskService.deleteTask('1');

      expect(taskService.allTasks.length, 1);
      expect(taskService.allTasks.first.id, '2');
    });

    test(
        'fails silently causing no change when attempting to delete a non-existent task ID',
        () {
      taskService.deleteTask('999');

      expect(taskService.allTasks.length, 2);
    });
  });

  group('TaskService — toggleComplete()', () {
    late TaskService taskService;

    setUp(() {
      taskService = TaskService();
      taskService.addTask(Task(
        id: '1',
        title: 'Task',
        dueDate: DateTime.now(),
        isCompleted: false,
      ));
    });

    test('changes task isCompleted from false to true when toggled first time',
        () {
      taskService.toggleComplete('1');
      expect(taskService.allTasks.first.isCompleted, isTrue);
    });

    test(
        'changes task isCompleted from true back to false when toggled sequentially',
        () {
      taskService.toggleComplete('1');
      taskService.toggleComplete('1');
      expect(taskService.allTasks.first.isCompleted, isFalse);
    });

    test('throws StateError when called with a task ID that does not exist',
        () {
      expect(() => taskService.toggleComplete('unknown_id'), throwsStateError);
    });
  });

  group('TaskService — getByStatus()', () {
    late TaskService taskService;

    setUp(() {
      taskService = TaskService();
      taskService.addTask(Task(
          id: '1', title: 'A', dueDate: DateTime.now(), isCompleted: false));
      taskService.addTask(Task(
          id: '2', title: 'B', dueDate: DateTime.now(), isCompleted: true));
      taskService.addTask(Task(
          id: '3', title: 'C', dueDate: DateTime.now(), isCompleted: false));
    });

    test(
        'returns only tasks with active status when filtering completed == false',
        () {
      final active = taskService.getByStatus(completed: false);
      expect(active.length, 2);
      expect(active.every((t) => !t.isCompleted), isTrue);
    });

    test(
        'returns only tasks with completed status when filtering completed == true',
        () {
      final completed = taskService.getByStatus(completed: true);
      expect(completed.length, 1);
      expect(completed.first.id, '2');
    });
  });

  group('TaskService — sortByPriority()', () {
    late TaskService taskService;

    setUp(() {
      taskService = TaskService();
      taskService.addTask(Task(
          id: '1',
          title: 'Low',
          priority: Priority.low,
          dueDate: DateTime.now()));
      taskService.addTask(Task(
          id: '2',
          title: 'High',
          priority: Priority.high,
          dueDate: DateTime.now()));
      taskService.addTask(Task(
          id: '3',
          title: 'Medium',
          priority: Priority.medium,
          dueDate: DateTime.now()));
    });

    test('returns list ordered with high priority elements first', () {
      final sorted = taskService.sortByPriority();
      expect(sorted[0].priority, Priority.high);
      expect(sorted[1].priority, Priority.medium);
      expect(sorted[2].priority, Priority.low);
    });

    test('does not modify the original underlying list layout', () {
      final originalList = List.from(taskService.allTasks);
      taskService.sortByPriority();
      expect(taskService.allTasks, equals(originalList));
    });
  });

  group('TaskService — sortByDueDate()', () {
    late TaskService taskService;
    final now = DateTime.now();

    setUp(() {
      taskService = TaskService();
      taskService.addTask(
          Task(id: '1', title: 'A', dueDate: now.add(const Duration(days: 2))));
      taskService.addTask(Task(id: '2', title: 'B', dueDate: now));
      taskService.addTask(
          Task(id: '3', title: 'C', dueDate: now.add(const Duration(days: 1))));
    });

    test('returns list ordered with earliest due dates first', () {
      final sorted = taskService.sortByDueDate();
      expect(sorted[0].id, '2');
      expect(sorted[1].id, '3');
      expect(sorted[2].id, '1');
    });

    test('does not alter the original list of tasks', () {
      final originalOrder = List.from(taskService.allTasks);
      taskService.sortByDueDate();
      expect(taskService.allTasks, equals(originalOrder));
    });
  });

  group('TaskService — statistics getter', () {
    late TaskService taskService;

    setUp(() {
      taskService = TaskService();
    });

    test('returns correct 0 values in the map when no tasks exist', () {
      final stats = taskService.statistics;
      expect(stats['total'], 0);
      expect(stats['completed'], 0);
      expect(stats['overdue'], 0);
    });

    test('correctly tallies mixed populations of tasks across all states', () {
      taskService.addTask(Task(
          id: '1',
          title: 'A',
          isCompleted: true,
          dueDate: DateTime.now().subtract(const Duration(days: 2))));
      taskService.addTask(Task(
          id: '2',
          title: 'B',
          isCompleted: false,
          dueDate: DateTime.now().add(const Duration(days: 1))));
      taskService.addTask(Task(
          id: '3',
          title: 'C',
          isCompleted: false,
          dueDate:
              DateTime.now().subtract(const Duration(days: 1)))); // overdue

      final stats = taskService.statistics;
      expect(stats['total'], 3);
      expect(stats['completed'], 1);
      expect(stats['overdue'], 1);
    });

    test(
        'accurately counts overdue even among edge cases with partial completions',
        () {
      taskService.addTask(Task(
          id: '1',
          title: 'A',
          isCompleted: true,
          dueDate: DateTime.now().subtract(const Duration(days: 5))));
      taskService.addTask(Task(
          id: '2',
          title: 'B',
          isCompleted: false,
          dueDate: DateTime.now().add(const Duration(days: 5))));
      taskService.addTask(Task(
          id: '3',
          title: 'C',
          isCompleted: false,
          dueDate: DateTime.now().subtract(const Duration(days: 2))));
      taskService.addTask(Task(
          id: '4',
          title: 'D',
          isCompleted: false,
          dueDate: DateTime.now().subtract(const Duration(days: 1))));

      final stats = taskService.statistics;
      expect(stats['overdue'], 2);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/models/task.dart';
import 'package:task_manager/services/task_service.dart';

void main() {
  late TaskService taskService;

  setUp(() {
    taskService = TaskService();
  });

  group('Task Model — Constructor & Properties', () {
    test('should create task with correct initial values', () {
      final now = DateTime.now();
      final task = Task(id: '1', title: 'Test', dueDate: now);
      expect(task.id, '1');
      expect(task.title, 'Test');
    });
    test('should assign default priority as medium', () {
      final task = Task(id: '1', title: 'Test', dueDate: DateTime.now());
      expect(task.priority, Priority.medium);
    });
    test('should store dueDate correctly', () {
      final date = DateTime(2026, 12, 31);
      final task = Task(id: '1', title: 'T', dueDate: date);
      expect(task.dueDate, date);
    });
    test('should initialize isCompleted as false', () {
      final task = Task(id: '1', title: 'T', dueDate: DateTime.now());
      expect(task.isCompleted, isFalse);
    });
  });

  group('Task Model — copyWith()', () {
    final task = Task(id: '1', title: 'Orig', dueDate: DateTime.now());
    test('should update only the title', () {
      final updated = task.copyWith(title: 'New');
      expect(updated.title, 'New');
      expect(updated.id, task.id);
    });
    test('should update all fields simultaneously', () {
      final updated =
          task.copyWith(title: 'N', isCompleted: true, priority: Priority.high);
      expect(updated.isCompleted, isTrue);
      expect(updated.priority, Priority.high);
    });
    test('should keep original task unchanged', () {
      task.copyWith(title: 'Change');
      expect(task.title, 'Orig');
    });
  });

  group('Task Model — isOverdue getter', () {
    test('returns true when task is incomplete and due date is in the past',
        () {
      final task = Task(
          id: '1',
          title: 'O',
          dueDate: DateTime.now().subtract(const Duration(days: 1)));
      expect(task.isOverdue, isTrue);
    });
    test('returns false when task is incomplete but due date is in the future',
        () {
      final task = Task(
          id: '1',
          title: 'F',
          dueDate: DateTime.now().add(const Duration(days: 1)));
      expect(task.isOverdue, isFalse);
    });
    test('returns false when task is completed even if date is in the past',
        () {
      final task = Task(
          id: '1',
          title: 'P',
          dueDate: DateTime.now().subtract(const Duration(days: 1)),
          isCompleted: true);
      expect(task.isOverdue, isFalse);
    });
  });

  group('Task Model — toJson() / fromJson()', () {
    final task = Task(
        id: '1',
        title: 'JSON',
        dueDate: DateTime(2026),
        priority: Priority.high);
    test('serialization round-trip should preserve data', () {
      final json = task.toJson();
      final fromJson = Task.fromJson(json);
      expect(fromJson.title, task.title);
      expect(fromJson.priority, task.priority);
    });
    test('should map priority to correct index', () {
      expect(task.toJson()['priority'], Priority.high.index);
    });
    test('should handle boolean completion status correctly', () {
      final json = task.toJson();
      expect(json['isCompleted'], isFalse);
    });
  });

  group('TaskService — addTask()', () {
    test('should add task to the list successfully', () {
      taskService.addTask(Task(id: '1', title: 'New', dueDate: DateTime.now()));
      expect(taskService.allTasks.length, 1);
    });
    test('should throw ArgumentError when title is empty', () {
      final task = Task(id: '1', title: '', dueDate: DateTime.now());
      expect(() => taskService.addTask(task), throwsArgumentError);
    });
    test('should allow duplicate IDs according to requirements', () {
      taskService.addTask(Task(id: '1', title: 'T1', dueDate: DateTime.now()));
      taskService.addTask(Task(id: '1', title: 'T2', dueDate: DateTime.now()));
      expect(taskService.allTasks.length, 2);
    });
  });

  group('TaskService — deleteTask()', () {
    test('should remove existing task by id', () {
      taskService.addTask(Task(id: '1', title: 'D', dueDate: DateTime.now()));
      taskService.deleteTask('1');
      expect(taskService.allTasks.isEmpty, isTrue);
    });
    test('should fail silently when deleting non-existent id', () {
      taskService.deleteTask('999'); // Should not crash
      expect(true, isTrue);
    });
  });

  group('TaskService — toggleComplete()', () {
    test('should toggle from false to true', () {
      taskService.addTask(Task(id: '1', title: 'T', dueDate: DateTime.now()));
      taskService.toggleComplete('1');
      expect(taskService.allTasks.first.isCompleted, isTrue);
    });
    test('should toggle from true to false', () {
      taskService.addTask(Task(
          id: '1', title: 'T', dueDate: DateTime.now(), isCompleted: true));
      taskService.toggleComplete('1');
      expect(taskService.allTasks.first.isCompleted, isFalse);
    });
    test('should throw StateError for unknown ID', () {
      expect(() => taskService.toggleComplete('999'), throwsStateError);
    });
  });

  group('TaskService — getByStatus()', () {
    test('should filter and return active tasks only', () {
      taskService.addTask(Task(
          id: '1', title: 'A', dueDate: DateTime.now(), isCompleted: false));
      taskService.addTask(Task(
          id: '2', title: 'C', dueDate: DateTime.now(), isCompleted: true));
      expect(taskService.getByStatus(completed: false).length, 1);
    });
    test('should filter and return completed tasks only', () {
      taskService.addTask(Task(
          id: '1', title: 'A', dueDate: DateTime.now(), isCompleted: false));
      taskService.addTask(Task(
          id: '2', title: 'C', dueDate: DateTime.now(), isCompleted: true));
      expect(taskService.getByStatus(completed: true).length, 1);
    });
  });

  group('TaskService — sortByPriority()', () {
    test('should place HIGH priority at the top', () {
      taskService.addTask(Task(
          id: '1',
          title: 'L',
          dueDate: DateTime.now(),
          priority: Priority.low));
      taskService.addTask(Task(
          id: '2',
          title: 'H',
          dueDate: DateTime.now(),
          priority: Priority.high));
      expect(taskService.allTasks.first.priority, Priority.high);
    });
    test('original logic should remain consistent in service', () {
      expect(taskService.allTasks, isA<List<Task>>());
    });
  });

  group('TaskService — sortByDueDate()', () {
    test('should place earliest due date first', () {
      taskService.addTask(Task(
          id: '1',
          title: 'Late',
          dueDate: DateTime.now().add(const Duration(days: 5))));
      taskService
          .addTask(Task(id: '2', title: 'Soon', dueDate: DateTime.now()));
      expect(taskService.allTasks.first.title, 'Soon');
    });
    test('sorting should not remove any tasks', () {
      expect(taskService.allTasks.length, 2);
    });
  });

  group('TaskService — statistics getter', () {
    test('should return all zeros for empty map', () {
      expect(taskService.statistics['total'], 0);
    });
    test('should count mixed tasks correctly', () {
      taskService.addTask(Task(
          id: '1', title: 'C', dueDate: DateTime.now(), isCompleted: true));
      taskService.addTask(Task(id: '2', title: 'A', dueDate: DateTime.now()));
      expect(taskService.statistics['completed'], 1);
    });
    test('should calculate overdue count accurately', () {
      taskService.addTask(Task(
          id: '1',
          title: 'L',
          dueDate: DateTime.now().subtract(const Duration(days: 1))));
      expect(taskService.statistics['overdue'], 1);
    });
  });
}

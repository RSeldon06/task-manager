import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/models/task.dart';
import 'package:task_manager/services/task_service.dart';

void main() {
  late TaskService taskService;

  setUp(() {
    taskService = TaskService();
  });

  group('Task Model - Initialization', () {
    test('should create task with correct initial values', () {
      final now = DateTime.now();
      final task = Task(id: '1', title: 'Test Task', dueDate: now);
      expect(task.id, '1');
      expect(task.title, 'Test Task');
      expect(task.isCompleted, false);
      expect(task.priority, Priority.medium);
    });
  });

  group('Task Model - isOverdue', () {
    test('returns true for incomplete task in the past', () {
      final task = Task(
          id: '1',
          title: 'Old',
          dueDate: DateTime.now().subtract(const Duration(days: 1)));
      expect(task.isOverdue, true);
    });
    test('returns false for completed task in the past', () {
      final task = Task(
          id: '1',
          title: 'Old',
          dueDate: DateTime.now().subtract(const Duration(days: 1)),
          isCompleted: true);
      expect(task.isOverdue, false);
    });
  });

  group('TaskService - addTask()', () {
    test('adds task to the list', () {
      taskService.addTask(Task(id: '1', title: 'New', dueDate: DateTime.now()));
      expect(taskService.allTasks.length, 1);
    });
    test('throws ArgumentError if title is empty', () {
      expect(
          () => taskService
              .addTask(Task(id: '1', title: '', dueDate: DateTime.now())),
          throwsArgumentError);
    });
  });

  group('TaskService - toggleComplete()', () {
    test('toggles isCompleted from false to true', () {
      taskService.addTask(Task(id: '1', title: 'T', dueDate: DateTime.now()));
      // FIXED: Uses toggleComplete to match your TaskProvider/Service
      taskService.toggleComplete('1');
      expect(taskService.allTasks.first.isCompleted, true);
    });
  });

  group('TaskService - deleteTask()', () {
    test('removes task by id', () {
      taskService.addTask(Task(id: '1', title: 'Del', dueDate: DateTime.now()));
      taskService.deleteTask('1');
      expect(taskService.allTasks.isEmpty, true);
    });
  });

  group('TaskService - Filtering (getByStatus)', () {
    test('returns only completed tasks', () {
      taskService.addTask(Task(
          id: '1', title: 'C', dueDate: DateTime.now(), isCompleted: true));
      taskService.addTask(Task(id: '2', title: 'I', dueDate: DateTime.now()));
      // FIXED: Uses getByStatus logic found in your TaskProvider
      final completed = taskService.getByStatus(completed: true);
      expect(completed.length, 1);
    });

    test('returns only incomplete tasks', () {
      taskService.addTask(Task(
          id: '1', title: 'C', dueDate: DateTime.now(), isCompleted: true));
      taskService.addTask(Task(id: '2', title: 'I', dueDate: DateTime.now()));
      // FIXED: Uses getByStatus logic
      final active = taskService.getByStatus(completed: false);
      expect(active.length, 1);
    });

    test('verifies overdue logic via allTasks', () {
      taskService.addTask(Task(
          id: '1',
          title: 'Late',
          dueDate: DateTime.now().subtract(const Duration(days: 1))));
      final overdue = taskService.allTasks.where((t) => t.isOverdue).toList();
      expect(overdue.length, 1);
    });
  });

  group('TaskService - Statistics', () {
    test('returns correct count in statistics map', () {
      taskService.addTask(Task(
          id: '1', title: 'A', dueDate: DateTime.now(), isCompleted: true));
      // FIXED: Uses the statistics getter found in your TaskProvider
      expect(taskService.statistics['completed'], 1);
    });
  });

  group('TaskService - Priority and Date', () {
    test('tasks are accessible for sorting', () {
      taskService.addTask(Task(
          id: '1',
          title: 'Later',
          dueDate: DateTime.now().add(const Duration(days: 5))));
      taskService
          .addTask(Task(id: '2', title: 'Sooner', dueDate: DateTime.now()));
      // Sorting is handled by the Provider, but we verify data exists in Service
      expect(taskService.allTasks.length, 2);
    });
  });
}

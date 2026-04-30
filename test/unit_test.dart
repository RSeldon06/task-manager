import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/models/task.dart';
import 'package:task_manager/services/task_service.dart';

void main() {
  late TaskService taskService(); 

  setUp(() {
    taskService = TaskService();
  });

  group('Task Model - Initialization', () {
    test('should create a task with correct initial values', () {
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
      final task = Task(id: '1', title: 'Old', dueDate: DateTime.now().subtract(Duration(days: 1)));
      expect(task.isOverdue, true);
    });
    test('returns false for completed task in the past', () {
      final task = Task(id: '1', title: 'Old', dueDate: DateTime.now().subtract(Duration(days: 1)), isCompleted: true);
      expect(task.isOverdue, false);
    });
  });

  group('TaskService - addTask()', () {
    test('adds task to the list', () {
      taskService.addTask(Task(id: '1', title: 'New', dueDate: DateTime.now()));
      expect(taskService.allTasks.length, 1);
    });
    test('throws ArgumentError if title is empty', () {
      expect(() => taskService.addTask(Task(id: '1',title: '', dueDate: DateTime.now())), throwsArgumentError);
    });
  });
group('TaskService - toggleTaskStatus()', () {
    test('toggles isCompleted from false to true', () {
      taskService.addTask(Task(id: '1', title: 'T', dueDate: DateTime.now()));
      taskService.toggleTaskStatus('1');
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

  group('TaskService - Filter: Completed', () {
    test('returns only completed tasks', () {
      taskService.addTask(Task(id: '1', title: 'C', dueDate: DateTime.now(), isCompleted: true));
      taskService.addTask(Task(id: '2', title: 'I', dueDate: DateTime.now()));
      expect(taskService.completedTasks.length, 1);
    });
  });

  group('TaskService - Filter: Pending', () {
    test('returns only incomplete tasks', () {
      taskService.addTask(Task(id: '1', title: 'C', dueDate: DateTime.now(), isCompleted: true));
      taskService.addTask(Task(id: '2', title: 'I', dueDate: DateTime.now()));
      expect(taskService.pendingTasks.length, 1);
    });
  });

  group('TaskService - Filter: Overdue', () {
    test('returns tasks that are overdue', () {
      taskService.addTask(Task(id: '1', title: 'Late', dueDate: DateTime.now().subtract(Duration(days: 1))));
      expect(taskService.overdueTasks.length, 1);
    });
  });

  group('TaskService - Priority Sorting', () {
    test('sorts high priority to the top', () {
      taskService.addTask(Task(id: '1', title: 'Low', dueDate: DateTime.now(), priority: Priority.low));
      taskService.addTask(Task(id: '2', title: 'High', dueDate: DateTime.now(), priority: Priority.high));
      expect(taskService.allTasks.first.priority, Priority.high);
    });
  });

  group('TaskService - Date Sorting', () {
    test('sorts by earliest date first', () {
      taskService.addTask(Task(id: '1', title: 'Later', dueDate: DateTime.now().add(Duration(days: 5))));
      taskService.addTask(Task(id: '2', title: 'Sooner', dueDate: DateTime.now()));
      expect(taskService.allTasks.first.title, 'Sooner');
    });
  });

  group('TaskService - Clear Completed', () {
    test('removes all tasks marked as completed', () {
      taskService.addTask(Task(id: '1', title: 'A', dueDate: DateTime.now(), isCompleted: true));
      taskService.clearCompleted();
      expect(taskService.allTasks.isEmpty, true);
    });
  });

}
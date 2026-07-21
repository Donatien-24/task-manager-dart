import 'dart:convert';
import 'dart:io';

import '../models/task.dart';
import '../models/simple_task.dart';
import '../models/urgent_task.dart';
import '../models/priority.dart';
import '../exceptions/task_exceptions.dart';
import 'repository.dart';

/// Implémentation concrète de Repository<Task> avec persistance
/// dans un fichier JSON local.
class TaskRepository implements Repository<Task> {
  final String filePath;
  final List<Task> _tasks = [];

  TaskRepository({this.filePath = 'data/tasks.json'}) {
    load();
  }

  @override
  void add(Task item) {
    if (item.title.trim().isEmpty) {
      throw InvalidTaskDataException('le titre ne peut pas être vide');
    }
    _tasks.add(item);
    save();
  }

  @override
  List<Task> getAll() => List.unmodifiable(_tasks);

  @override
  Task? getById(String id) {
    try {
      return _tasks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  void update(String id, Task item) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) {
      throw TaskNotFoundException(id);
    }
    _tasks[index] = item;
    save();
  }

  @override
  void delete(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) {
      throw TaskNotFoundException(id);
    }
    _tasks.removeAt(index);
    save();
  }

  @override
  void save() {
    try {
      final file = File(filePath);
      file.createSync(recursive: true);
      final jsonList = _tasks.map((t) => t.toJson()).toList();
      file.writeAsStringSync(jsonEncode(jsonList));
    } catch (e) {
      throw StorageException('impossible d\'écrire le fichier ($e)');
    }
  }

  @override
  void load() {
    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        _tasks.clear();
        return;
      }
      final content = file.readAsStringSync();
      if (content.trim().isEmpty) {
        _tasks.clear();
        return;
      }
      final List<dynamic> jsonList = jsonDecode(content);
      _tasks
        ..clear()
        ..addAll(jsonList.map((e) => _taskFromJson(e as Map<String, dynamic>)));
    } catch (e) {
      throw StorageException('impossible de lire le fichier ($e)');
    }
  }

  /// Reconstruit une Task (Simple ou Urgent) à partir d'une Map JSON.
  Task _taskFromJson(Map<String, dynamic> json) {
    final type = json['type'] as String;
    final id = json['id'] as String;
    final title = json['title'] as String;
    final priority = Priority.fromString(json['priority'] as String);
    final dueDate =
        json['dueDate'] != null ? DateTime.parse(json['dueDate'] as String) : null;
    final isDone = json['isDone'] as bool;

    if (type == 'UrgentTask') {
      return UrgentTask(
        id: id,
        title: title,
        dueDate: dueDate,
        isDone: isDone,
        alertThresholdHours: json['alertThresholdHours'] as int? ?? 24,
      );
    }

    return SimpleTask(
      id: id,
      title: title,
      priority: priority,
      dueDate: dueDate,
      isDone: isDone,
    );
  }

  /// Tri par priorité (high -> low).
  List<Task> sortByPriority() {
    final sorted = List<Task>.from(_tasks);
    sorted.sort((a, b) => b.priority.index.compareTo(a.priority.index));
    return sorted;
  }

  /// Tri par date d'échéance (les tâches sans date à la fin).
  List<Task> sortByDueDate() {
    final sorted = List<Task>.from(_tasks);
    sorted.sort((a, b) {
      if (a.dueDate == null && b.dueDate == null) return 0;
      if (a.dueDate == null) return 1;
      if (b.dueDate == null) return -1;
      return a.dueDate!.compareTo(b.dueDate!);
    });
    return sorted;
  }
}
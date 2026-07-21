import 'task.dart';

/// Tâche standard (implémentation concrète de base de Task).
class SimpleTask extends Task {
  SimpleTask({
    required super.id,
    required super.title,
    required super.priority,
    super.dueDate,
    super.isDone = false,
  });

  @override
  String describe() {
    final status = isDone ? '✅' : '⬜';
    final due = dueDate != null ? ' (échéance: ${dueDate!.toLocal()})' : '';
    return '$status [${priority.label}] $title$due';
  }
}
import 'priority.dart';
import '../interfaces/persistable.dart';

/// Classe abstraite représentant une tâche.
/// Implémente JsonSerializable (interface) et sert de base à l'héritage.
abstract class Task implements JsonSerializable {
  final String id;
  String title;
  Priority priority;
  DateTime? dueDate;
  bool isDone;

  Task({
    required this.id,
    required this.title,
    required this.priority,
    this.dueDate,
    this.isDone = false,
  });

  void markAsDone() {
    isDone = true;
  }

  String describe();

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'priority': priority.name,
      'dueDate': dueDate?.toIso8601String(),
      'isDone': isDone,
      'type': runtimeType.toString(),
      ...extraFieldsToJson(),
    };
  }

  Map<String, dynamic> extraFieldsToJson() => {};

  @override
  String toString() => describe();
}
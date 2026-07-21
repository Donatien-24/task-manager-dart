import 'task.dart';
import 'priority.dart';

/// Une tâche urgente : hérite de Task et ajoute un comportement spécifique.
/// Exemple concret d'héritage demandé par le sujet (Task -> UrgentTask).
class UrgentTask extends Task {
  /// Nombre d'heures avant l'échéance à partir duquel on alerte.
  final int alertThresholdHours;

  UrgentTask({
    required super.id,
    required super.title,
    super.dueDate,
    super.isDone = false,
    this.alertThresholdHours = 24,
  }) : super(priority: Priority.high); // Une tâche urgente est toujours "high"

  /// Indique si la tâche est proche de son échéance.
  bool get isCloseToDeadline {
    if (dueDate == null) return false;
    final hoursLeft = dueDate!.difference(DateTime.now()).inHours;
    return hoursLeft <= alertThresholdHours && hoursLeft >= 0;
  }

  @override
  String describe() {
    final status = isDone ? '✅' : (isCloseToDeadline ? '🔥 URGENT' : '⏰');
    final due = dueDate != null ? ' (échéance: ${dueDate!.toLocal()})' : '';
    return '$status [${priority.label}] $title$due';
  }

  @override
  Map<String, dynamic> extraFieldsToJson() {
    return {'alertThresholdHours': alertThresholdHours};
  }
}
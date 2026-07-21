/// Exception de base pour toutes les erreurs liées aux tâches.
abstract class TaskException implements Exception {
  final String message;
  TaskException(this.message);

  @override
  String toString() => message;
}

/// Levée quand on cherche une tâche par un id qui n'existe pas.
class TaskNotFoundException extends TaskException {
  TaskNotFoundException(String id) : super('Tâche introuvable avec l\'id : $id');
}

/// Levée quand les données saisies pour une tâche sont invalides
/// (ex: titre vide, priorité inconnue, date invalide).
class InvalidTaskDataException extends TaskException {
  InvalidTaskDataException(String reason) : super('Données de tâche invalides : $reason');
}

/// Levée en cas d'échec de lecture/écriture du fichier JSON.
class StorageException extends TaskException {
  StorageException(String reason) : super('Erreur de stockage : $reason');
}
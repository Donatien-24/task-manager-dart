/// Niveau de priorité d'une tâche.
enum Priority {
  low,
  medium,
  high;

  /// Convertit une priorité en texte lisible.
  String get label {
    switch (this) {
      case Priority.low:
        return 'Low';
      case Priority.medium:
        return 'Medium';
      case Priority.high:
        return 'High';
    }
  }

  /// Convertit une chaîne (ex: venant du JSON) en Priority.
  static Priority fromString(String value) {
    return Priority.values.firstWhere(
      (p) => p.name.toLowerCase() == value.toLowerCase(),
      orElse: () => throw ArgumentError('Priorité invalide : $value'),
    );
  }
}
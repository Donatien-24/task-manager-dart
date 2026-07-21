/// Repository générique définissant les opérations CRUD de base.
/// T représente le type d'entité géré (ici, Task).
abstract class Repository<T> {
  /// Ajoute un élément.
  void add(T item);

  /// Retourne tous les éléments.
  List<T> getAll();

  /// Retourne un élément par son id, ou null si non trouvé.
  T? getById(String id);

  /// Met à jour un élément existant.
  void update(String id, T item);

  /// Supprime un élément par son id.
  void delete(String id);

  /// Sauvegarde l'état courant (ex: sur disque).
  void save();

  /// Charge les données (ex: depuis le disque).
  void load();
}
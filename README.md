# Task Manager — CLI de gestion de tâches (Dart)

Application en ligne de commande écrite en Dart pur (sans Flutter) permettant de gérer des tâches avec persistance JSON locale.

## Fonctionnalités

- Ajouter une tâche (titre, priorité low/medium/high, date limite optionnelle)
- Lister toutes les tâches, avec tri par priorité ou par date
- Marquer une tâche comme terminée
- Supprimer une tâche
- Persistance automatique dans `data/tasks.json`

## Architecture technique

- **Classes abstraites & héritage** : `Task` (abstraite) → `SimpleTask` et `UrgentTask`
- **Interface** : `JsonSerializable`, implémentée par `Task`
- **Générique** : `Repository<T>`, implémenté concrètement par `TaskRepository`
- **Exceptions personnalisées** : `TaskNotFoundException`, `InvalidTaskDataException`, `StorageException`
- **Tests unitaires** : 10 tests avec le package `test`

## Structure du projet

## Prérequis

- [Dart SDK](https://dart.dev/get-dart) 3.0 ou supérieur

Vérifier l'installation :
```bash
dart --version
```

## Installation

```bash
git clone <url-du-repo>
cd task_manager
dart pub get
```

## Lancer l'application

```bash
dart run bin/task_manager.dart
```

## Lancer les tests

```bash
dart test
```

## Exemple d'utilisation

## Auteur

Donatien


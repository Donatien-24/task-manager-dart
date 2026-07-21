import 'dart:io';

import '../models/simple_task.dart';
import '../models/urgent_task.dart';
import '../models/priority.dart';
import '../exceptions/task_exceptions.dart';
import '../repository/task_repository.dart';

/// Gère l'affichage du menu et les interactions utilisateur.
class TaskCli {
  final TaskRepository repository;

  TaskCli(this.repository);

  /// Lance la boucle principale du menu.
  void run() {
    var running = true;
    while (running) {
      _printMenu();
      final choice = stdin.readLineSync()?.trim();

      try {
        switch (choice) {
          case '1':
            _addTask();
            break;
          case '2':
            _listTasks();
            break;
          case '3':
            _markTaskAsDone();
            break;
          case '4':
            _deleteTask();
            break;
          case '5':
            running = false;
            print('Au revoir !');
            break;
          default:
            print('❌ Choix invalide, réessaie.\n');
        }
      } on TaskException catch (e) {
        print('❌ $e\n');
      } catch (e) {
        print('❌ Erreur inattendue : $e\n');
      }
    }
  }

  void _printMenu() {
    print('=== Gestionnaire de tâches ===');
    print('1. Ajouter une tâche');
    print('2. Lister les tâches');
    print('3. Marquer une tâche comme terminée');
    print('4. Supprimer une tâche');
    print('5. Quitter');
    stdout.write('Choix : ');
  }

  void _addTask() {
    stdout.write('Titre : ');
    final title = stdin.readLineSync()?.trim() ?? '';
    if (title.isEmpty) {
      throw InvalidTaskDataException('le titre ne peut pas être vide');
    }

    stdout.write('Priorité (low/medium/high) : ');
    final priorityInput = stdin.readLineSync()?.trim() ?? '';
    final priority = Priority.fromString(priorityInput);

    stdout.write('Date limite (AAAA-MM-JJ, ou laisser vide) : ');
    final dateInput = stdin.readLineSync()?.trim() ?? '';
    DateTime? dueDate;
    if (dateInput.isNotEmpty) {
      try {
        dueDate = DateTime.parse(dateInput);
      } catch (_) {
        throw InvalidTaskDataException('format de date invalide, utilise AAAA-MM-JJ');
      }
    }

    stdout.write('Est-ce une tâche urgente ? (o/n) : ');
    final isUrgent = (stdin.readLineSync()?.trim().toLowerCase() ?? 'n') == 'o';

    final id = DateTime.now().millisecondsSinceEpoch.toString();

    if (isUrgent) {
      repository.add(UrgentTask(id: id, title: title, dueDate: dueDate));
    } else {
      repository.add(SimpleTask(id: id, title: title, priority: priority, dueDate: dueDate));
    }

    print('✅ Tâche ajoutée avec succès !\n');
  }

  void _listTasks() {
    final tasks = repository.getAll();
    if (tasks.isEmpty) {
      print('Aucune tâche pour le moment.\n');
      return;
    }

    stdout.write('Trier par (1: priorité, 2: date, 3: aucun tri) : ');
    final sortChoice = stdin.readLineSync()?.trim();

    final list = switch (sortChoice) {
      '1' => repository.sortByPriority(),
      '2' => repository.sortByDueDate(),
      _ => tasks,
    };

    print('\n--- Liste des tâches (${list.length}) ---');
    for (final task in list) {
      print('[${task.id}] ${task.describe()}');
    }
    print('');
  }

  void _markTaskAsDone() {
    stdout.write('ID de la tâche à marquer comme terminée : ');
    final id = stdin.readLineSync()?.trim() ?? '';
    final task = repository.getById(id);
    if (task == null) {
      throw TaskNotFoundException(id);
    }
    task.markAsDone();
    repository.update(id, task);
    print('✅ Tâche marquée comme terminée !\n');
  }

  void _deleteTask() {
    stdout.write('ID de la tâche à supprimer : ');
    final id = stdin.readLineSync()?.trim() ?? '';
    repository.delete(id);
    print('🗑️  Tâche supprimée !\n');
  }
}
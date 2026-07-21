import 'dart:io';

import 'package:test/test.dart';
import 'package:task_manager/repository/task_repository.dart';
import 'package:task_manager/models/simple_task.dart';
import 'package:task_manager/models/urgent_task.dart';
import 'package:task_manager/models/priority.dart';
import 'package:task_manager/exceptions/task_exceptions.dart';

void main() {
  // On utilise un fichier de test dédié pour ne pas toucher aux vraies données.
  const testFilePath = 'data/test_tasks.json';

  late TaskRepository repository;

  setUp(() {
    // Nettoyage avant chaque test pour partir sur une base propre.
    final file = File(testFilePath);
    if (file.existsSync()) {
      file.deleteSync();
    }
    repository = TaskRepository(filePath: testFilePath);
  });

  tearDownAll(() {
    // Nettoyage final après tous les tests.
    final file = File(testFilePath);
    if (file.existsSync()) {
      file.deleteSync();
    }
  });

  test('ajoute une tâche et la retrouve dans getAll()', () {
    final task = SimpleTask(
      id: '1',
      title: 'Faire les courses',
      priority: Priority.medium,
    );

    repository.add(task);

    expect(repository.getAll().length, 1);
    expect(repository.getAll().first.title, 'Faire les courses');
  });

  test('lève InvalidTaskDataException si le titre est vide', () {
    final task = SimpleTask(id: '2', title: '', priority: Priority.low);

    expect(() => repository.add(task), throwsA(isA<InvalidTaskDataException>()));
  });

  test('récupère une tâche par son id avec getById()', () {
    final task = SimpleTask(id: '3', title: 'Lire un livre', priority: Priority.low);
    repository.add(task);

    final found = repository.getById('3');

    expect(found, isNotNull);
    expect(found!.title, 'Lire un livre');
  });

  test('getById() retourne null si l\'id n\'existe pas', () {
    final found = repository.getById('inexistant');
    expect(found, isNull);
  });

  test('marque une tâche comme terminée via markAsDone()', () {
    final task = SimpleTask(id: '4', title: 'Faire du sport', priority: Priority.high);
    repository.add(task);

    task.markAsDone();
    repository.update('4', task);

    final updated = repository.getById('4');
    expect(updated!.isDone, true);
  });

  test('supprime une tâche avec delete()', () {
    final task = SimpleTask(id: '5', title: 'Nettoyer', priority: Priority.low);
    repository.add(task);

    repository.delete('5');

    expect(repository.getById('5'), isNull);
    expect(repository.getAll().length, 0);
  });

  test('lève TaskNotFoundException si on supprime un id inexistant', () {
    expect(() => repository.delete('inexistant'), throwsA(isA<TaskNotFoundException>()));
  });

  test('trie les tâches par priorité (high en premier)', () {
    repository.add(SimpleTask(id: '6', title: 'A', priority: Priority.low));
    repository.add(SimpleTask(id: '7', title: 'B', priority: Priority.high));
    repository.add(SimpleTask(id: '8', title: 'C', priority: Priority.medium));

    final sorted = repository.sortByPriority();

    expect(sorted[0].priority, Priority.high);
    expect(sorted[1].priority, Priority.medium);
    expect(sorted[2].priority, Priority.low);
  });

  test('une UrgentTask a toujours la priorité high', () {
    final urgent = UrgentTask(id: '9', title: 'Urgence !');
    expect(urgent.priority, Priority.high);
  });

  test('persiste et recharge les tâches depuis le fichier JSON', () {
    repository.add(SimpleTask(id: '10', title: 'Persistant', priority: Priority.medium));

    // On recharge un nouveau repository à partir du même fichier.
    final reloaded = TaskRepository(filePath: testFilePath);

    expect(reloaded.getAll().length, 1);
    expect(reloaded.getAll().first.title, 'Persistant');
  });
}
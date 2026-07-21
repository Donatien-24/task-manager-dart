import 'package:task_manager/repository/task_repository.dart';
import 'package:task_manager/cli/task_cli.dart';

void main() {
  final repository = TaskRepository();
  final cli = TaskCli(repository);
  cli.run();
}
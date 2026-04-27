import '../data/models/task_model.dart';
import '../data/repository/task_repository.dart';

class TaskController {
  final TaskRepository _repository = TaskRepository();

  Future<List<Task>> loadTasks() => _repository.getAllTasks();
  Future<void> addTask(String title) => _repository.addTask(Task(title: title));
  Future<void> toggleTaskStatus(Task task) {
    task.isDone = !task.isDone;
    return _repository.updateTask(task);
  }
  Future<void> deleteTask(int id) => _repository.deleteTask(id);

  Future<String> exportData(List<Task> currentTasks) => _repository.exportTasks(currentTasks);
  Future<void> importData() => _repository.importTasks();
}
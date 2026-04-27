import '../models/task_model.dart';
import '../services/database_helper.dart';
import '../services/file_service.dart';

class TaskRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final FileService _fileService = FileService();

  // Thao tác DB
  Future<List<Task>> getAllTasks() => _dbHelper.getTasks();
  Future<int> addTask(Task task) => _dbHelper.insertTask(task);
  Future<int> updateTask(Task task) => _dbHelper.updateTask(task);
  Future<int> deleteTask(int id) => _dbHelper.deleteTask(id);

  // Thao tác File (Backup)
  Future<String> exportTasks(List<Task> tasks) => _fileService.exportTasksToJson(tasks);

  Future<void> importTasks() async {
    List<Task> importedTasks = await _fileService.importTasksFromJson();
    // Xóa sạch dữ liệu cũ
    await _dbHelper.clearAllTasks();
    // Ghi đè dữ liệu từ JSON vào DB
    for (var task in importedTasks) {
      await _dbHelper.insertTask(task);
    }
  }
}
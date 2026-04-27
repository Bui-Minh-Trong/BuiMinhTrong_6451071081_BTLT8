import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/task_model.dart';

class FileService {
  Future<File> _getLocalFile() async {
    // Lấy đường dẫn thư mục lưu trữ an toàn của ứng dụng
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/tasks_backup.json');
  }

  // Export: Lưu List<Task> ra file JSON
  Future<String> exportTasksToJson(List<Task> tasks) async {
    try {
      final file = await _getLocalFile();
      List<Map<String, dynamic>> jsonList = tasks.map((task) => task.toJson()).toList();
      String jsonString = jsonEncode(jsonList);

      await file.writeAsString(jsonString);
      return file.path; // Trả về đường dẫn để hiển thị thông báo
    } catch (e) {
      throw Exception('Lỗi khi Export file: $e');
    }
  }

  // Import: Đọc file JSON và trả về List<Task>
  Future<List<Task>> importTasksFromJson() async {
    try {
      final file = await _getLocalFile();
      if (!await file.exists()) {
        throw Exception('Không tìm thấy file backup nào!');
      }

      String jsonString = await file.readAsString();
      List<dynamic> jsonResponse = jsonDecode(jsonString);

      return jsonResponse.map((data) => Task.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Lỗi khi Import file: $e');
    }
  }
}
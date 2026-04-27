import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class FileService {
  // Giả lập lưu ảnh bằng cách tải 1 ảnh ngẫu nhiên và lưu ra file
  Future<String> downloadAndSaveRandomImage() async {
    try {
      // 1. Tải dữ liệu byte của ảnh ngẫu nhiên
      final response = await http.get(Uri.parse('https://picsum.photos/300'));

      // 2. Lấy đường dẫn thư mục lưu trữ nội bộ của app
      final directory = await getApplicationDocumentsDirectory();

      // 3. Tạo tên file ngẫu nhiên dựa trên thời gian
      final fileName = 'img_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = '${directory.path}/$fileName';

      // 4. Ghi byte vào file cứng
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);

      return filePath; // Trả về đường dẫn để lưu vào SQLite
    } catch (e) {
      throw Exception('Lỗi khi lưu ảnh vào file: $e');
    }
  }

  // Xóa file cứng khi user xóa khỏi DB
  Future<void> deleteLocalFile(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
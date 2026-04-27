import '../models/image_model.dart';
import '../services/database_helper.dart';
import '../services/file_service.dart';

class GalleryRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final FileService _fileService = FileService();

  Future<List<LocalImage>> getAllImages() => _dbHelper.getImages();

  // Hàm gom logic: Tải ảnh lưu vào File -> Lấy đường dẫn lưu vào DB
  Future<void> addRandomImage() async {
    String savedPath = await _fileService.downloadAndSaveRandomImage();
    await _dbHelper.insertImage(LocalImage(path: savedPath));
  }

  Future<void> removeImage(LocalImage image) async {
    await _dbHelper.deleteImage(image.id!);
    await _fileService.deleteLocalFile(image.path); // Xóa luôn file cứng cho đỡ tốn dung lượng
  }
}
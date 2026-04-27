import '../data/models/image_model.dart';
import '../data/repository/gallery_repository.dart';

class GalleryController {
  final GalleryRepository _repository = GalleryRepository();

  Future<List<LocalImage>> loadGallery() => _repository.getAllImages();
  Future<void> generateAndSaveImage() => _repository.addRandomImage();
  Future<void> deleteImage(LocalImage image) => _repository.removeImage(image);
}
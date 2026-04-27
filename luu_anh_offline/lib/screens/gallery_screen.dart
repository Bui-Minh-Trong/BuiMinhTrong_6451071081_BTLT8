import 'dart:io';
import 'package:flutter/material.dart';
import '../../data/models/image_model.dart';
import '../../common/widgets/student_header.dart';
import '../controller/gallery_controller.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final GalleryController _controller = GalleryController();
  List<LocalImage> _images = [];
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _loadImages();
  }

  Future<void> _loadImages() async {
    final images = await _controller.loadGallery();
    setState(() {
      _images = images;
    });
  }

  Future<void> _handleAddImage() async {
    setState(() => _isGenerating = true);
    try {
      await _controller.generateAndSaveImage();
      await _loadImages();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  Future<void> _handleDeleteImage(LocalImage image) async {
    await _controller.deleteImage(image);
    _loadImages();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bài 6: Offline Gallery')),
      body: Column(
        children: [
          const StudentHeader(),

          if (_isGenerating)
            const LinearProgressIndicator(),

          Expanded(
            child: _images.isEmpty
                ? const Center(child: Text('Chưa có bức ảnh nào.'))
                : GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, // Dạng lưới 3 cột
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _images.length,
              itemBuilder: (context, index) {
                final image = _images[index];
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    // Đọc ảnh từ file cứng
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(image.path),
                        fit: BoxFit.cover,
                      ),
                    ),
                    // Nút xóa ảnh nằm ở góc trên phải
                    Positioned(
                      top: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () => _handleDeleteImage(image),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(8),
                              topRight: Radius.circular(8),
                            ),
                          ),
                          child: const Icon(Icons.delete, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isGenerating ? null : _handleAddImage,
        child: const Icon(Icons.add_a_photo),
      ),
    );
  }
}
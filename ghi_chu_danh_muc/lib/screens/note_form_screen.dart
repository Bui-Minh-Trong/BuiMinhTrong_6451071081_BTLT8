import 'package:flutter/material.dart';
import '../../data/models/note_model.dart';
import '../../data/models/category_model.dart';
import '../controller/note_controller.dart';

class NoteFormScreen extends StatefulWidget {
  final Note? note;
  const NoteFormScreen({super.key, this.note});

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _controller = NoteController();

  List<Category> _categories = [];
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
      _selectedCategoryId = widget.note!.categoryId;
    }
  }

  Future<void> _loadCategories() async {
    final cats = await _controller.loadCategories();
    setState(() {
      _categories = cats;
      if (_selectedCategoryId == null && cats.isNotEmpty) {
        _selectedCategoryId = cats.first.id;
      }
    });
  }

  void _saveNote() async {
    if (_titleController.text.isEmpty || _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nhập đủ thông tin!')));
      return;
    }

    final newNote = Note(
      id: widget.note?.id,
      title: _titleController.text,
      content: _contentController.text,
      categoryId: _selectedCategoryId!,
    );

    await _controller.saveNote(newNote);
    if (mounted) Navigator.pop(context, true);
  }

  void _showAddCategoryDialog() {
    final catController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm Danh mục mới'),
        content: TextField(
          controller: catController,
          decoration: const InputDecoration(hintText: 'Tên danh mục'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          TextButton(
            onPressed: () async {
              if (catController.text.isNotEmpty) {
                await _controller.addCategory(catController.text);
                Navigator.pop(context);
                _loadCategories();
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.note == null ? 'Thêm Ghi chú' : 'Sửa Ghi chú')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _selectedCategoryId,
                    decoration: const InputDecoration(labelText: 'Danh mục', border: OutlineInputBorder()),
                    items: _categories.map((cat) {
                      return DropdownMenuItem<int>(value: cat.id, child: Text(cat.name));
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedCategoryId = val),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Colors.blue, size: 36),
                  onPressed: _showAddCategoryDialog,
                )
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Tiêu đề', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _contentController,
              decoration: const InputDecoration(labelText: 'Nội dung', border: OutlineInputBorder()),
              maxLines: 4,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveNote,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                child: const Text('LƯU GHI CHÚ'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
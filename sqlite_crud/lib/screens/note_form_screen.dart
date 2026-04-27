import 'package:flutter/material.dart';
import '../../data/models/note_model.dart';
import '../controller/note_controller.dart';

class NoteFormScreen extends StatefulWidget {
  final Note? note; // Truyền note vào nếu là sửa, null nếu là thêm mới

  const NoteFormScreen({super.key, this.note});

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _controller = NoteController();

  @override
  void initState() {
    super.initState();
    // Nếu là sửa, điền sẵn dữ liệu cũ vào text field
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
    }
  }

  void _saveNote() async {
    if (_titleController.text.isEmpty || _contentController.text.isEmpty) return;

    final newNote = Note(
      id: widget.note?.id, // Giữ lại ID nếu là cập nhật
      title: _titleController.text,
      content: _contentController.text,
    );

    await _controller.saveNote(newNote);
    if (mounted) {
      Navigator.pop(context, true); // Đóng màn hình và trả về tín hiệu true báo đã lưu
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.note == null ? 'Thêm Ghi chú' : 'Sửa Ghi chú')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Tiêu đề', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _contentController,
              decoration: const InputDecoration(labelText: 'Nội dung', border: OutlineInputBorder()),
              maxLines: 5,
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
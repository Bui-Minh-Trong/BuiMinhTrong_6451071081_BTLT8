import 'package:flutter/material.dart';
import '../../data/models/note_model.dart';
import '../../common/widgets/student_header.dart';
import '../controller/note_controller.dart';
import 'note_form_screen.dart';

class NoteListScreen extends StatefulWidget {
  const NoteListScreen({super.key});

  @override
  State<NoteListScreen> createState() => _NoteListScreenState();
}

class _NoteListScreenState extends State<NoteListScreen> {
  final NoteController _controller = NoteController();
  List<Note> _notes = [];

  @override
  void initState() {
    super.initState();
    _refreshNotes();
  }

  Future<void> _refreshNotes() async {
    final data = await _controller.loadNotes();
    setState(() {
      _notes = data;
    });
  }

  void _deleteNote(int id) async {
    await _controller.deleteNote(id);
    _refreshNotes(); // Tải lại danh sách sau khi xóa
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa ghi chú')));
    }
  }

  void _navigateToForm([Note? note]) async {
    // Chuyển sang form và chờ kết quả trả về
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => NoteFormScreen(note: note)),
    );
    if (result == true) {
      _refreshNotes(); // Nếu form trả về true (đã lưu), tiến hành load lại DB
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bài 1: Ghi chú SQLite')),
      body: Column(
        children: [
          const StudentHeader(),
          Expanded(
            child: _notes.isEmpty
                ? const Center(child: Text('Chưa có ghi chú nào. Hãy bấm + để thêm.'))
                : ListView.builder(
              itemCount: _notes.length,
              itemBuilder: (context, index) {
                final note = _notes[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: ListTile(
                    title: Text(note.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(note.content, maxLines: 1, overflow: TextOverflow.ellipsis),
                    onTap: () => _navigateToForm(note), // Bấm vào để sửa
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteNote(note.id!), // Nút xóa
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      // Nút thêm mới (Floating Action Button)
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
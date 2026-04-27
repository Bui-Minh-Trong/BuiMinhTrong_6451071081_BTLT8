import 'package:flutter/material.dart';
import '../../data/models/note_model.dart';
import '../../data/models/category_model.dart';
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
  List<Category> _categories = [];
  int _selectedCategoryId = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final cats = await _controller.loadCategories();
    final notes = await _controller.loadNotes(categoryId: _selectedCategoryId);
    setState(() {
      _categories = cats;
      _notes = notes;
    });
  }

  void _filterNotes(int categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;
    });
    _loadData();
  }

  void _deleteNote(int id) async {
    await _controller.deleteNote(id);
    _loadData();
  }

  void _navigateToForm([Note? note]) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => NoteFormScreen(note: note)),
    );
    if (result == true) _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bài 2: Ghi chú có danh mục')),
      body: Column(
        children: [
          const StudentHeader(),
          // Filter Danh mục ngang
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Tất cả'),
                  selected: _selectedCategoryId == 0,
                  onSelected: (_) => _filterNotes(0),
                ),
                const SizedBox(width: 8),
                ..._categories.map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(cat.name),
                      selected: _selectedCategoryId == cat.id,
                      onSelected: (_) => _filterNotes(cat.id!),
                    ),
                  );
                }),
              ],
            ),
          ),
          const Divider(height: 1),
          // Danh sách Ghi chú
          Expanded(
            child: _notes.isEmpty
                ? const Center(child: Text('Không có ghi chú nào.'))
                : ListView.builder(
              itemCount: _notes.length,
              itemBuilder: (context, index) {
                final note = _notes[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: ListTile(
                    title: Text(note.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('[${note.categoryName}] - ${note.content}', maxLines: 1),
                    onTap: () => _navigateToForm(note),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteNote(note.id!),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
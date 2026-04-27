import '../data/models/note_model.dart';
import '../data/models/category_model.dart';
import '../data/repository/note_repository.dart';

class NoteController {
  final NoteRepository _repository = NoteRepository();

  Future<List<Category>> loadCategories() => _repository.getAllCategories();
  Future<void> addCategory(String name) => _repository.addCategory(Category(name: name));

  Future<List<Note>> loadNotes({int? categoryId}) => _repository.getNotesByCategory(categoryId);

  Future<bool> saveNote(Note note) async {
    if (note.id == null) {
      await _repository.addNote(note);
    } else {
      await _repository.updateNote(note);
    }
    return true;
  }

  Future<bool> deleteNote(int id) async {
    await _repository.deleteNote(id);
    return true;
  }
}
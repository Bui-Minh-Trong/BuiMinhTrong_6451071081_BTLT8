import '../data/models/note_model.dart';
import '../data/repository/note_repository.dart';

class NoteController {
  final NoteRepository _repository = NoteRepository();

  Future<List<Note>> loadNotes() => _repository.getAllNotes();

  Future<bool> saveNote(Note note) async {
    if (note.id == null) {
      await _repository.addNote(note); // Thêm mới nếu chưa có ID
    } else {
      await _repository.updateNote(note); // Cập nhật nếu đã có ID
    }
    return true;
  }

  Future<bool> deleteNote(int id) async {
    await _repository.deleteNote(id);
    return true;
  }
}
import '../models/note_model.dart';
import '../models/category_model.dart';
import '../services/database_helper.dart';

class NoteRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<List<Category>> getAllCategories() => _dbHelper.getCategories();
  Future<int> addCategory(Category category) => _dbHelper.insertCategory(category);

  Future<List<Note>> getNotesByCategory(int? categoryId) => _dbHelper.getNotes(categoryId: categoryId);
  Future<int> addNote(Note note) => _dbHelper.insertNote(note);
  Future<int> updateNote(Note note) => _dbHelper.updateNote(note);
  Future<int> deleteNote(int id) => _dbHelper.deleteNote(id);
}
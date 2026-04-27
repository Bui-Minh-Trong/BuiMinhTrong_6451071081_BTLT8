import '../models/word_model.dart';
import '../services/database_helper.dart';

class DictionaryRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<bool> isDatabaseEmpty() => _dbHelper.isDictionaryEmpty();
  Future<void> importData(List<Word> words) => _dbHelper.insertBatchWords(words);
  Future<List<Word>> search(String keyword) => _dbHelper.searchWords(keyword);
}
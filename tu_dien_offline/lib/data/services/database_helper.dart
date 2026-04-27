import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/word_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'dictionary_app.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE dictionary(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            word TEXT NOT NULL,
            meaning TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // Kiểm tra xem bảng dictionary có trống không
  Future<bool> isDictionaryEmpty() async {
    Database db = await database;
    int? count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM dictionary'));
    return count == null || count == 0;
  }

  // Insert dữ liệu hàng loạt (dùng Batch để tăng tốc độ nếu JSON có hàng ngàn từ)
  Future<void> insertBatchWords(List<Word> words) async {
    Database db = await database;
    Batch batch = db.batch();
    for (var word in words) {
      batch.insert('dictionary', word.toMap());
    }
    await batch.commit(noResult: true);
  }

  // Tìm kiếm từ vựng (dùng LIKE để tìm các từ có chứa từ khóa)
  Future<List<Word>> searchWords(String keyword) async {
    Database db = await database;
    if (keyword.isEmpty) {
      // Nếu không nhập gì, hiển thị 20 từ đầu tiên
      final maps = await db.query('dictionary', limit: 20);
      return List.generate(maps.length, (i) => Word.fromMap(maps[i]));
    }

    final maps = await db.query(
      'dictionary',
      where: 'word LIKE ?',
      whereArgs: ['%$keyword%'],
      limit: 50, // Giới hạn 50 kết quả để tránh lag UI
    );
    return List.generate(maps.length, (i) => Word.fromMap(maps[i]));
  }
}
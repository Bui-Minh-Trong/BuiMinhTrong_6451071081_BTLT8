import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/image_model.dart';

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
    String path = join(await getDatabasesPath(), 'gallery_app.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE images(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            path TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertImage(LocalImage image) async {
    Database db = await database;
    return await db.insert('images', image.toMap());
  }

  Future<List<LocalImage>> getImages() async {
    Database db = await database;
    final maps = await db.query('images', orderBy: 'id DESC');
    return List.generate(maps.length, (i) => LocalImage.fromMap(maps[i]));
  }

  Future<int> deleteImage(int id) async {
    Database db = await database;
    return await db.delete('images', where: 'id = ?', whereArgs: [id]);
  }
}
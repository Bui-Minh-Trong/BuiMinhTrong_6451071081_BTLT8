import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/category_model.dart';
import '../models/expense_model.dart';
import '../models/category_total_model.dart';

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
    String path = join(await getDatabasesPath(), 'expense_manager.db');
    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        note TEXT,
        categoryId INTEGER NOT NULL,
        FOREIGN KEY (categoryId) REFERENCES categories (id) ON DELETE CASCADE
      )
    ''');

    // Tạo sẵn danh mục
    await db.insert('categories', {'name': 'Ăn uống'});
    await db.insert('categories', {'name': 'Đi lại'});
    await db.insert('categories', {'name': 'Mua sắm'});
  }

  // --- CATEGORIES ---
  Future<List<Category>> getCategories() async {
    Database db = await database;
    final maps = await db.query('categories');
    return List.generate(maps.length, (i) => Category.fromMap(maps[i]));
  }

  // --- EXPENSES ---
  Future<int> insertExpense(Expense expense) async {
    Database db = await database;
    return await db.insert('expenses', expense.toMap());
  }

  Future<List<Expense>> getExpenses() async {
    Database db = await database;
    // JOIN để lấy tên danh mục
    String query = '''
      SELECT expenses.*, categories.name as categoryName 
      FROM expenses 
      INNER JOIN categories ON expenses.categoryId = categories.id
      ORDER BY expenses.id DESC
    ''';
    final maps = await db.rawQuery(query);
    return List.generate(maps.length, (i) => Expense.fromMap(maps[i]));
  }

  Future<int> updateExpense(Expense expense) async {
    Database db = await database;
    return await db.update('expenses', expense.toMap(), where: 'id = ?', whereArgs: [expense.id]);
  }

  Future<int> deleteExpense(int id) async {
    Database db = await database;
    return await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  // --- THỐNG KÊ TỔNG TIỀN THEO DANH MỤC ---
  Future<List<CategoryTotal>> getTotalByCategory() async {
    Database db = await database;
    String query = '''
      SELECT categories.name as categoryName, SUM(expenses.amount) as totalAmount
      FROM expenses
      INNER JOIN categories ON expenses.categoryId = categories.id
      GROUP BY categories.id
    ''';
    final maps = await db.rawQuery(query);
    return List.generate(maps.length, (i) => CategoryTotal.fromMap(maps[i]));
  }
}
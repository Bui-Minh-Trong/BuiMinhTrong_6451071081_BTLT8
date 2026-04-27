import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/student_model.dart';
import '../models/course_model.dart';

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
    String path = join(await getDatabasesPath(), 'university_app.db');
    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON'); // Bật khóa ngoại
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Bảng Sinh viên
    await db.execute('''
      CREATE TABLE students(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    //  Bảng Môn học
    await db.execute('''
      CREATE TABLE courses(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    // Bảng Đăng ký (Trung gian nhiều-nhiều)
    await db.execute('''
      CREATE TABLE enrollments(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        studentId INTEGER NOT NULL,
        courseId INTEGER NOT NULL,
        FOREIGN KEY (studentId) REFERENCES students (id) ON DELETE CASCADE,
        FOREIGN KEY (courseId) REFERENCES courses (id) ON DELETE CASCADE,
        UNIQUE(studentId, courseId) -- Một sinh viên chỉ đăng ký 1 môn 1 lần
      )
    ''');

    // Dữ liệu mẫu
    await db.insert('students', {'name': 'Bùi Minh Trọng'});
    await db.insert('students', {'name': 'Nguyễn Văn A'});

    await db.insert('courses', {'name': 'Lập trình di động'});
    await db.insert('courses', {'name': 'Cơ sở dữ liệu'});
    await db.insert('courses', {'name': 'Mạng máy tính'});

    // Đăng ký mẫu cho Trọng
    await db.insert('enrollments', {'studentId': 1, 'courseId': 1});
    await db.insert('enrollments', {'studentId': 1, 'courseId': 2});
  }

  // --- THAO TÁC VỚI STUDENT ---
  Future<int> insertStudent(Student student) async {
    Database db = await database;
    return await db.insert('students', student.toMap());
  }

  // Lấy danh sách SV kèm chuỗi tên các môn đã đăng ký
  Future<List<Student>> getStudentsWithCourses() async {
    Database db = await database;
    String query = '''
      SELECT s.id, s.name, GROUP_CONCAT(c.name, ', ') as enrolledCourses
      FROM students s
      LEFT JOIN enrollments e ON s.id = e.studentId
      LEFT JOIN courses c ON e.courseId = c.id
      GROUP BY s.id
      ORDER BY s.id DESC
    ''';
    final maps = await db.rawQuery(query);
    return List.generate(maps.length, (i) => Student.fromMap(maps[i]));
  }

  // --- THAO TÁC VỚI COURSE ---
  Future<int> insertCourse(Course course) async {
    Database db = await database;
    return await db.insert('courses', course.toMap());
  }

  Future<List<Course>> getAllCourses() async {
    Database db = await database;
    final maps = await db.query('courses');
    return List.generate(maps.length, (i) => Course.fromMap(maps[i]));
  }

  // --- THAO TÁC ENROLLMENT (ĐĂNG KÝ) ---
  // Lấy danh sách ID các môn mà 1 sinh viên đã đăng ký
  Future<List<int>> getEnrolledCourseIds(int studentId) async {
    Database db = await database;
    final maps = await db.query('enrollments', columns: ['courseId'], where: 'studentId = ?', whereArgs: [studentId]);
    return maps.map((map) => map['courseId'] as int).toList();
  }

  // Thêm đăng ký
  Future<int> enrollStudent(int studentId, int courseId) async {
    Database db = await database;
    return await db.insert('enrollments', {'studentId': studentId, 'courseId': courseId}, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  // Hủy đăng ký
  Future<int> unenrollStudent(int studentId, int courseId) async {
    Database db = await database;
    return await db.delete('enrollments', where: 'studentId = ? AND courseId = ?', whereArgs: [studentId, courseId]);
  }
}
import '../models/student_model.dart';
import '../models/course_model.dart';
import '../services/database_helper.dart';

class UniversityRepository {
  final DatabaseHelper _db = DatabaseHelper();

  Future<List<Student>> getStudents() => _db.getStudentsWithCourses();
  Future<int> addStudent(String name) => _db.insertStudent(Student(name: name));

  Future<List<Course>> getCourses() => _db.getAllCourses();
  Future<int> addCourse(String name) => _db.insertCourse(Course(name: name));

  Future<List<int>> getEnrolledCourseIds(int studentId) => _db.getEnrolledCourseIds(studentId);
  Future<void> toggleEnrollment(int studentId, int courseId, bool isEnrolling) async {
    if (isEnrolling) {
      await _db.enrollStudent(studentId, courseId);
    } else {
      await _db.unenrollStudent(studentId, courseId);
    }
  }
}
import '../data/models/student_model.dart';
import '../data/models/course_model.dart';
import '../data/repository/university_repository.dart';

class UniversityController {
  final UniversityRepository _repo = UniversityRepository();

  Future<List<Student>> loadStudents() => _repo.getStudents();
  Future<void> createStudent(String name) => _repo.addStudent(name);

  Future<List<Course>> loadCourses() => _repo.getCourses();
  Future<void> createCourse(String name) => _repo.addCourse(name);

  Future<List<int>> loadEnrolledCourseIds(int studentId) => _repo.getEnrolledCourseIds(studentId);
  Future<void> updateEnrollment(int studentId, int courseId, bool isEnrolling) =>
      _repo.toggleEnrollment(studentId, courseId, isEnrolling);
}
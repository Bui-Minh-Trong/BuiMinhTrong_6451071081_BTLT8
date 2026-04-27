import 'package:flutter/material.dart';
import '../../data/models/student_model.dart';
import '../../data/models/course_model.dart';
import '../controller/university_controller.dart';

class EnrollmentScreen extends StatefulWidget {
  final Student student;
  const EnrollmentScreen({super.key, required this.student});

  @override
  State<EnrollmentScreen> createState() => _EnrollmentScreenState();
}

class _EnrollmentScreenState extends State<EnrollmentScreen> {
  final UniversityController _controller = UniversityController();

  List<Course> _allCourses = [];
  List<int> _enrolledCourseIds = []; // Chứa ID của các môn đã đăng ký
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCoursesAndEnrollments();
  }

  Future<void> _loadCoursesAndEnrollments() async {
    final courses = await _controller.loadCourses();
    final enrolledIds = await _controller.loadEnrolledCourseIds(widget.student.id!);

    setState(() {
      _allCourses = courses;
      _enrolledCourseIds = enrolledIds;
      _isLoading = false;
    });
  }

  Future<void> _toggleEnrollment(int courseId, bool? isEnrolling) async {
    if (isEnrolling == null) return;

    await _controller.updateEnrollment(widget.student.id!, courseId, isEnrolling);

    // Cập nhật lại UI nội bộ
    setState(() {
      if (isEnrolling) {
        _enrolledCourseIds.add(courseId);
      } else {
        _enrolledCourseIds.remove(courseId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Đăng ký môn: ${widget.student.name}')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _allCourses.isEmpty
          ? const Center(child: Text('Chưa có môn học nào trong hệ thống.'))
          : ListView.builder(
        itemCount: _allCourses.length,
        itemBuilder: (context, index) {
          final course = _allCourses[index];
          // Kiểm tra xem môn này có nằm trong danh sách đã đăng ký không
          final isEnrolled = _enrolledCourseIds.contains(course.id);

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: CheckboxListTile(
              title: Text(course.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              value: isEnrolled,
              activeColor: Colors.blue,
              onChanged: (bool? value) => _toggleEnrollment(course.id!, value),
            ),
          );
        },
      ),
    );
  }
}
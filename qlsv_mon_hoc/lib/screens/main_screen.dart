import 'package:flutter/material.dart';
import '../../data/models/student_model.dart';
import '../../common/widgets/student_header.dart';
import '../controller/university_controller.dart';
import 'enrollment_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final UniversityController _controller = UniversityController();
  List<Student> _students = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await _controller.loadStudents();
    setState(() => _students = data);
  }

  // Form chung để thêm Sinh viên hoặc Môn học
  void _showAddDialog(bool isStudent) {
    final txtController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isStudent ? 'Thêm Sinh viên' : 'Thêm Môn học'),
        content: TextField(
          controller: txtController,
          decoration: InputDecoration(hintText: isStudent ? 'Tên sinh viên' : 'Tên môn học'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () async {
              if (txtController.text.isNotEmpty) {
                if (isStudent) {
                  await _controller.createStudent(txtController.text);
                } else {
                  await _controller.createCourse(txtController.text);
                }
                Navigator.pop(context);
                _loadData();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Thêm thành công!')));
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  void _openEnrollment(Student student) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EnrollmentScreen(student: student)),
    );
    _loadData(); // Tải lại danh sách sau khi đăng ký môn xong để cập nhật text
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bài 7: Quản lý Sinh viên - Môn học')),
      body: Column(
        children: [
          const StudentHeader(),

          // Row chứa 2 nút Thêm
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.person_add),
                  label: const Text('Thêm SV'),
                  onPressed: () => _showAddDialog(true),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.library_add),
                  label: const Text('Thêm Môn'),
                  onPressed: () => _showAddDialog(false),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade100),
                ),
              ],
            ),
          ),
          const Divider(),

          // Danh sách Sinh viên
          Expanded(
            child: ListView.builder(
              itemCount: _students.length,
              itemBuilder: (context, index) {
                final student = _students[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(child: Text(student.id.toString())),
                    title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      student.enrolledCourses != null && student.enrolledCourses!.isNotEmpty
                          ? 'Môn học: ${student.enrolledCourses}'
                          : 'Chưa đăng ký môn nào',
                      style: TextStyle(color: student.enrolledCourses != null ? Colors.black87 : Colors.red),
                    ),
                    trailing: const Icon(Icons.edit_document, color: Colors.blue),
                    onTap: () => _openEnrollment(student), // Bấm vào để mở bảng đăng ký môn
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
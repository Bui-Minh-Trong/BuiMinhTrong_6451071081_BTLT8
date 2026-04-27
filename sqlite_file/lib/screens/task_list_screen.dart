import 'package:flutter/material.dart';
import '../../data/models/task_model.dart';
import '../../common/widgets/student_header.dart';
import '../controller/task_controller.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TaskController _controller = TaskController();
  List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    _refreshTasks();
  }

  Future<void> _refreshTasks() async {
    final tasks = await _controller.loadTasks();
    setState(() => _tasks = tasks);
  }

  // Hiện popup để nhập Task mới
  void _showAddTaskDialog() {
    final txtController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm công việc'),
        content: TextField(
          controller: txtController,
          decoration: const InputDecoration(hintText: 'Nhập tên công việc...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () async {
              if (txtController.text.isNotEmpty) {
                await _controller.addTask(txtController.text);
                Navigator.pop(context);
                _refreshTasks();
              }
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }

  void _exportToJson() async {
    try {
      final path = await _controller.exportData(_tasks);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Xuất file thành công tại: $path'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
      }
    }
  }

  void _importFromJson() async {
    try {
      await _controller.importData();
      _refreshTasks(); // Load lại giao diện sau khi import
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nhập file JSON thành công!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bài 3: To-do List & Backup')),
      body: Column(
        children: [
          const StudentHeader(),

          // Thanh chức năng Import / Export
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _exportToJson,
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Export JSON'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade100),
                ),
                ElevatedButton.icon(
                  onPressed: _importFromJson,
                  icon: const Icon(Icons.download),
                  label: const Text('Import JSON'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade100),
                ),
              ],
            ),
          ),
          const Divider(),

          // Danh sách công việc
          Expanded(
            child: _tasks.isEmpty
                ? const Center(child: Text('Chưa có công việc nào.'))
                : ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: CheckboxListTile(
                    title: Text(
                      task.title,
                      style: TextStyle(
                        decoration: task.isDone ? TextDecoration.lineThrough : null,
                        color: task.isDone ? Colors.grey : Colors.black,
                      ),
                    ),
                    value: task.isDone,
                    onChanged: (bool? value) async {
                      await _controller.toggleTaskStatus(task);
                      _refreshTasks();
                    },
                    secondary: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        await _controller.deleteTask(task.id!);
                        _refreshTasks();
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
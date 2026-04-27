import 'package:flutter/material.dart';
import '../../data/models/expense_model.dart';
import '../../data/models/category_total_model.dart';
import '../../common/widgets/student_header.dart';
import '../controller/expense_controller.dart';
import 'expense_form_screen.dart';

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  final ExpenseController _controller = ExpenseController();
  List<Expense> _expenses = [];
  List<CategoryTotal> _totals = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final expenses = await _controller.loadExpenses();
    final totals = await _controller.loadTotals();
    setState(() {
      _expenses = expenses;
      _totals = totals;
    });
  }

  void _deleteExpense(int id) async {
    await _controller.deleteExpense(id);
    _loadData();
  }

  void _navigateToForm([Expense? expense]) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ExpenseFormScreen(expense: expense)),
    );
    if (result == true) _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý chi tiêu')),
      body: Column(
        children: [
          const StudentHeader(),

          // Phân hiển thị Tổng chi tiêu theo danh mục
          if (_totals.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.grey.shade200,
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tổng chi tiêu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _totals.map((t) => Chip(
                      label: Text('${t.categoryName}: ${t.totalAmount}đ'),
                      backgroundColor: Colors.blue.shade100,
                    )).toList(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
          ],

          // Danh sách chi tiết
          Expanded(
            child: _expenses.isEmpty
                ? const Center(child: Text('Chưa có khoản chi nào.'))
                : ListView.builder(
              itemCount: _expenses.length,
              itemBuilder: (context, index) {
                final expense = _expenses[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.orange.shade100,
                      child: const Icon(Icons.attach_money, color: Colors.orange),
                    ),
                    title: Text('${expense.amount}đ', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.red)),
                    subtitle: Text('${expense.categoryName} - ${expense.note}'),
                    onTap: () => _navigateToForm(expense),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteExpense(expense.id!),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
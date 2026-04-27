import 'package:flutter/material.dart';
import '../../data/models/expense_model.dart';
import '../../data/models/category_model.dart';
import '../controller/expense_controller.dart';

class ExpenseFormScreen extends StatefulWidget {
  final Expense? expense;
  const ExpenseFormScreen({super.key, this.expense});

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _controller = ExpenseController();

  List<Category> _categories = [];
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    if (widget.expense != null) {
      _amountController.text = widget.expense!.amount.toString();
      _noteController.text = widget.expense!.note;
      _selectedCategoryId = widget.expense!.categoryId;
    }
  }

  Future<void> _loadCategories() async {
    final cats = await _controller.loadCategories();
    setState(() {
      _categories = cats;
      if (_selectedCategoryId == null && cats.isNotEmpty) {
        _selectedCategoryId = cats.first.id;
      }
    });
  }

  void _saveExpense() async {
    if (_amountController.text.isEmpty || _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng nhập số tiền và danh mục!')));
      return;
    }

    // Chuyển string thành double an toàn
    double amount = double.tryParse(_amountController.text) ?? 0.0;

    final newExpense = Expense(
      id: widget.expense?.id,
      amount: amount,
      note: _noteController.text,
      categoryId: _selectedCategoryId!,
    );

    await _controller.saveExpense(newExpense);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.expense == null ? 'Thêm Khoản Chi' : 'Sửa Khoản Chi')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Số tiền (VNĐ)', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              value: _selectedCategoryId,
              decoration: const InputDecoration(labelText: 'Danh mục', border: OutlineInputBorder()),
              items: _categories.map((cat) {
                return DropdownMenuItem<int>(value: cat.id, child: Text(cat.name));
              }).toList(),
              onChanged: (val) => setState(() => _selectedCategoryId = val),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'Ghi chú', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveExpense,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                child: const Text('LƯU'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
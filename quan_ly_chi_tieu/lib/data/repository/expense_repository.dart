import '../models/category_model.dart';
import '../models/expense_model.dart';
import '../models/category_total_model.dart';
import '../services/database_helper.dart';

class ExpenseRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<List<Category>> getCategories() => _dbHelper.getCategories();

  Future<List<Expense>> getExpenses() => _dbHelper.getExpenses();
  Future<int> addExpense(Expense expense) => _dbHelper.insertExpense(expense);
  Future<int> updateExpense(Expense expense) => _dbHelper.updateExpense(expense);
  Future<int> deleteExpense(int id) => _dbHelper.deleteExpense(id);

  Future<List<CategoryTotal>> getTotals() => _dbHelper.getTotalByCategory();
}
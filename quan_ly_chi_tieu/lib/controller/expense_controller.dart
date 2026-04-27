import '../data/models/category_model.dart';
import '../data/models/expense_model.dart';
import '../data/models/category_total_model.dart';
import '../data/repository/expense_repository.dart';

class ExpenseController {
  final ExpenseRepository _repository = ExpenseRepository();

  Future<List<Category>> loadCategories() => _repository.getCategories();
  Future<List<Expense>> loadExpenses() => _repository.getExpenses();
  Future<List<CategoryTotal>> loadTotals() => _repository.getTotals();

  Future<bool> saveExpense(Expense expense) async {
    if (expense.id == null) {
      await _repository.addExpense(expense);
    } else {
      await _repository.updateExpense(expense);
    }
    return true;
  }

  Future<bool> deleteExpense(int id) async {
    await _repository.deleteExpense(id);
    return true;
  }
}
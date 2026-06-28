
import '../../data/dao/expense_dao.dart';
import '../../data/dao/category_dao.dart';
import '../../data/models/expense.dart';
import '../../data/models/category.dart';


abstract class IExpenseRepository {
  Future<List<Expense>> getAllExpenses();
  Future<List<Expense>> getExpensesByMonth(int year, int month);
  Future<Expense?> getExpenseById(String id);
  Future<void> addExpense(Expense expense);
  Future<void> updateExpense(Expense expense);
  Future<void> deleteExpense(String id);
  Future<Map<String, double>> getCategoryTotals(int year, int month);
  Future<Map<String, double>> getDailyTotals(int year, int month);
  Future<List<Category>> getAllCategories();
  Future<void> addCategory(Category category);
  Future<void> updateCategory(Category category);
  Future<void> deleteCategory(String id);
}


class ExpenseRepository implements IExpenseRepository {
  final ExpenseDao _expenseDao;
  final CategoryDao _categoryDao;

  ExpenseRepository({
    ExpenseDao? expenseDao,
    CategoryDao? categoryDao,
  })  : _expenseDao = expenseDao ?? ExpenseDao(),
        _categoryDao = categoryDao ?? CategoryDao();

  @override
  Future<List<Expense>> getAllExpenses() async {
    final maps = await _expenseDao.findAll();
    return maps.map(Expense.fromMap).toList();
  }

  @override
  Future<List<Expense>> getExpensesByMonth(int year, int month) async {
    final maps = await _expenseDao.findByMonth(year, month);
    return maps.map(Expense.fromMap).toList();
  }

  @override
  Future<Expense?> getExpenseById(String id) async {
    final map = await _expenseDao.findById(id);
    return map != null ? Expense.fromMap(map) : null;
  }

  @override
  Future<void> addExpense(Expense expense) async {
    await _expenseDao.insert(expense);
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    await _expenseDao.update(expense);
  }

  @override
  Future<void> deleteExpense(String id) async {
    await _expenseDao.deleteById(id);
  }

  @override
  Future<Map<String, double>> getCategoryTotals(int year, int month) async {
    final rows = await _expenseDao.sumByCategory(year, month);
    return {
      for (final row in rows)
        row['category_id'] as String: (row['total'] as num).toDouble()
    };
  }

  @override
  Future<Map<String, double>> getDailyTotals(int year, int month) async {
    final rows = await _expenseDao.dailyTotals(year, month);
    return {
      for (final row in rows)
        row['day'] as String: (row['total'] as num).toDouble()
    };
  }

  @override
  Future<List<Category>> getAllCategories() async {
    final maps = await _categoryDao.findAll();
    return maps.map(Category.fromMap).toList();
  }

  @override
  Future<void> addCategory(Category category) async {
    await _categoryDao.insert(category);
  }

  @override
  Future<void> updateCategory(Category category) async {
    await _categoryDao.update(category);
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _categoryDao.deleteById(id);
  }
}

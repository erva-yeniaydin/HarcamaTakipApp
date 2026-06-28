
import 'package:flutter/foundation.dart' hide Category;
import 'package:uuid/uuid.dart';
import '../data/models/expense.dart';
import '../data/models/category.dart';
import '../data/dao/budget_dao.dart';
import '../domain/repository/expense_repository.dart';

class ExpenseProvider extends ChangeNotifier {
  final IExpenseRepository _repository;
  final BudgetDao _budgetDao;
  final _uuid = const Uuid();

  ExpenseProvider({IExpenseRepository? repository, BudgetDao? budgetDao})
      : _repository = repository ?? ExpenseRepository(),
        _budgetDao = budgetDao ?? BudgetDao();

  List<Expense> _expenses = [];
  List<Category> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;
  final Map<String, double> _budgets = {};

  List<Expense> get expenses => _expenses;
  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get selectedYear => _selectedYear;
  int get selectedMonth => _selectedMonth;

  double get monthlyTotal => _expenses.fold(0.0, (sum, e) => sum + e.amount);
  double get totalExpenses => monthlyTotal;

  String get _budgetKey => '$_selectedYear-$_selectedMonth';
  double get monthlyBudget => _budgets[_budgetKey] ?? 0.0;
  double get remainingBudget => monthlyBudget - monthlyTotal;
  bool get hasBudget => monthlyBudget > 0;

  String get selectedMonthLabel {
    const months = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    return '${months[_selectedMonth - 1]} $_selectedYear';
  }

  Category? getCategoryById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> loadData() async {
    _setLoading(true);
    try {
      await Future.wait([_loadExpenses(), _loadCategories(), _loadBudgets()]);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Veriler yüklenirken hata oluştu: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _loadExpenses() async {
    _expenses = await _repository.getExpensesByMonth(_selectedYear, _selectedMonth);
  }

  Future<void> _loadCategories() async {
    _categories = await _repository.getAllCategories();
  }

  Future<void> _loadBudgets() async {
    final all = await _budgetDao.getAllBudgets();
    _budgets.addAll(all);
  }

  Future<void> setBudget(double amount) async {
    _budgets[_budgetKey] = amount;
    await _budgetDao.setBudget(_selectedYear, _selectedMonth, amount);
    notifyListeners();
  }

  Future<void> addCategory({
    required String name,
    required String icon,
    required String colorHex,
  }) async {
    final newCategory = Category(id: _uuid.v4(), name: name, icon: icon, colorHex: colorHex);
    await _repository.addCategory(newCategory);
    await _loadCategories();
    notifyListeners();
  }

  Future<void> updateCategory(Category category) async {
    await _repository.updateCategory(category);
    await _loadCategories();
    notifyListeners();
  }

  Future<void> deleteCategory(String id) async {
    await _repository.deleteCategory(id);
    await _loadCategories();
    notifyListeners();
  }

  Future<void> selectMonth(int year, int month) async {
    _selectedYear = year;
    _selectedMonth = month;
    await loadData();
  }

  void goToPreviousMonth() {
    if (_selectedMonth == 1) {
      selectMonth(_selectedYear - 1, 12);
    } else {
      selectMonth(_selectedYear, _selectedMonth - 1);
    }
  }

  void goToNextMonth() {
    final now = DateTime.now();
    if (_selectedYear == now.year && _selectedMonth == now.month) return;
    if (_selectedMonth == 12) {
      selectMonth(_selectedYear + 1, 1);
    } else {
      selectMonth(_selectedYear, _selectedMonth + 1);
    }
  }

  Future<void> addExpense({
    required String title,
    required double amount,
    required String categoryId,
    required DateTime date,
    String? note,
  }) async {
    _setLoading(true);
    try {
      final expense = Expense(
        id: _uuid.v4(), title: title, amount: amount,
        categoryId: categoryId, date: date, note: note,
      );
      await _repository.addExpense(expense);
      await _loadExpenses();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Harcama eklenirken hata: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateExpense(Expense expense) async {
    _setLoading(true);
    try {
      await _repository.updateExpense(expense);
      await _loadExpenses();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Harcama güncellenirken hata: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteExpense(String id) async {
    try {
      await _repository.deleteExpense(id);
      _expenses.removeWhere((e) => e.id == id);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Harcama silinirken hata: $e';
      notifyListeners();
    }
  }

  Future<Map<String, double>> getCategoryTotals() async {
    return await _repository.getCategoryTotals(_selectedYear, _selectedMonth);
  }

  Future<Map<String, double>> getDailyTotals() async {
    return await _repository.getDailyTotals(_selectedYear, _selectedMonth);
  }

  Future<Map<int, double>> getYearlyMonthlyTotals() async {
    final Map<int, double> result = {};
    for (int m = 1; m <= 12; m++) {
      final totals = await _repository.getCategoryTotals(_selectedYear, m);
      result[m] = totals.values.fold(0.0, (s, v) => s + v);
    }
    return result;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
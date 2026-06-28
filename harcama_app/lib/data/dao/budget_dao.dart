
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../db_helper.dart';

class BudgetDao {
  final DatabaseHelper _dbHelper;
  final _uuid = const Uuid();

  BudgetDao({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper();

  Future<Database> get _db async => _dbHelper.database;

  Future<double?> getBudget(int year, int month) async {
    final db = await _db;
    final results = await db.query(
      'budgets',
      where: 'year = ? AND month = ?',
      whereArgs: [year, month],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return (results.first['amount'] as num).toDouble();
  }

  Future<void> setBudget(int year, int month, double amount) async {
    final db = await _db;
    await db.insert(
      'budgets',
      {
        'id': _uuid.v4(),
        'year': year,
        'month': month,
        'amount': amount,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, double>> getAllBudgets() async {
    final db = await _db;
    final results = await db.query('budgets');
    return {
      for (final row in results)
        '${row['year']}-${row['month']}':
        (row['amount'] as num).toDouble()
    };
  }

  Future<void> deleteBudget(int year, int month) async {
    final db = await _db;
    await db.delete(
      'budgets',
      where: 'year = ? AND month = ?',
      whereArgs: [year, month],
    );
  }
}
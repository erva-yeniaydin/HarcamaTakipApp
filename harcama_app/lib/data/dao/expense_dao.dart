
import 'package:sqflite/sqflite.dart';
import '../db_helper.dart';
import '../models/expense.dart';


class ExpenseDao {
  final DatabaseHelper _dbHelper;

  ExpenseDao({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper();

  Future<Database> get _db async => _dbHelper.database;

  Future<int> insert(Expense expense) async {
    final db = await _db;
    return await db.insert(
      'expenses',
      expense.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> findAll() async {
    final db = await _db;
    return await db.query('expenses', orderBy: 'date DESC');
  }

  Future<Map<String, dynamic>?> findById(String id) async {
    final db = await _db;
    final results = await db.query(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return results.isEmpty ? null : results.first;
  }

  Future<List<Map<String, dynamic>>> findByMonth(int year, int month) async {
    final db = await _db;
    final start = DateTime(year, month, 1).toIso8601String();
    final end = DateTime(year, month + 1, 1).toIso8601String();
    return await db.query(
      'expenses',
      where: 'date >= ? AND date < ?',
      whereArgs: [start, end],
      orderBy: 'date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> sumByCategory(int year, int month) async {
    final db = await _db;
    final startMonth = month.toString().padLeft(2, '0');
    final endMonth = month == 12 ? 1 : month + 1;
    final endYear = month == 12 ? year + 1 : year;
    final endMonthStr = endMonth.toString().padLeft(2, '0');

    return await db.rawQuery('''
    SELECT category_id, SUM(amount) as total
    FROM expenses
    WHERE substr(date, 1, 7) = '$year-$startMonth'
    GROUP BY category_id
    ORDER BY total DESC
  ''');
  }

  Future<List<Map<String, dynamic>>> dailyTotals(int year, int month) async {
    final db = await _db;
    final start = DateTime(year, month, 1).toIso8601String();
    final end = DateTime(year, month + 1, 1).toIso8601String();
    return await db.rawQuery('''
      SELECT substr(date, 1, 10) as day, SUM(amount) as total
      FROM expenses
      WHERE date >= ? AND date < ?
      GROUP BY substr(date, 1, 10)
      ORDER BY day ASC
    ''', [start, end]);
  }


  Future<int> update(Expense expense) async {
    final db = await _db;
    return await db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }


  Future<int> deleteById(String id) async {
    final db = await _db;
    return await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAll() async {
    final db = await _db;
    return await db.delete('expenses');
  }
}

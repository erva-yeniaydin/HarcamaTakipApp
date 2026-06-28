
import 'package:sqflite/sqflite.dart';
import '../db_helper.dart';
import '../models/category.dart';


class CategoryDao {
  final DatabaseHelper _dbHelper;

  CategoryDao({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper();

  Future<Database> get _db async => _dbHelper.database;

  Future<int> insert(Category category) async {
    final db = await _db;
    return await db.insert(
      'categories',
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> findAll() async {
    final db = await _db;
    return await db.query('categories', orderBy: 'name ASC');
  }

  Future<Map<String, dynamic>?> findById(String id) async {
    final db = await _db;
    final results = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return results.isEmpty ? null : results.first;
  }

  Future<int> update(Category category) async {
    final db = await _db;
    return await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> deleteById(String id) async {
    final db = await _db;
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }
}

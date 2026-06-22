import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/product.dart';

class ProductDao {
  static final ProductDao instance = ProductDao._internal();
  ProductDao._internal();

  Future<Database> get _db async => DatabaseHelper.instance.database;

  // --- INSERT ---
  Future<int> insertProduct(Product product) async {
    final db = await _db;
    return await db.insert(
      'products',
      product.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // --- READ ALL ---
  Future<List<Product>> getAllProducts() async {
    final db = await _db;
    final maps = await db.query('products', orderBy: 'expiry_date ASC');
    return maps.map((m) => Product.fromMap(m)).toList();
  }

  // --- READ ONE ---
  Future<Product?> getProductById(int id) async {
    final db = await _db;
    final maps = await db.query('products', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Product.fromMap(maps.first);
  }

  // --- UPDATE ---
  Future<int> updateProduct(Product product) async {
    final db = await _db;
    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  // --- DELETE ---
  Future<int> deleteProduct(int id) async {
    final db = await _db;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  // --- SEARCH ---
  Future<List<Product>> searchProducts(String query) async {
    final db = await _db;
    final maps = await db.query(
      'products',
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'expiry_date ASC',
    );
    return maps.map((m) => Product.fromMap(m)).toList();
  }

  // --- FILTER BY CATEGORY ---
  Future<List<Product>> getProductsByCategory(String category) async {
    final db = await _db;
    final maps = await db.query(
      'products',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'expiry_date ASC',
    );
    return maps.map((m) => Product.fromMap(m)).toList();
  }

  // --- SETTINGS ---
  Future<Map<String, String>> getAllSettings() async {
    final db = await _db;
    final rows = await db.query('settings');
    return {for (var r in rows) r['key'] as String: r['value'] as String};
  }

  Future<void> saveSetting(String key, String value) async {
    final db = await _db;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}

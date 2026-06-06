import 'package:characters/characters.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/category.dart';
import '../models/item.dart';
import '../utils/search_normalizer.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    _database = await openDatabase(
      join(dbPath, 'mikke_v01.db'),
      version: 1,
      onCreate: _create,
    );
    return _database!;
  }

  Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        location TEXT,
        memo TEXT,
        item_image_path TEXT,
        location_image_path TEXT,
        category_id INTEGER,
        search_count INTEGER NOT NULL DEFAULT 0,
        not_found_flag INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        confirmed_at TEXT,
        FOREIGN KEY (category_id) REFERENCES categories (id)
      )
    ''');

    final now = DateTime.now().toIso8601String();
    for (final name in ['貴重品', '書類', '薬', '家電', '工具', '生活用品', 'その他']) {
      await db.insert('categories', {
        'name': name,
        'created_at': now,
        'updated_at': now,
      });
    }
  }

  Future<List<Category>> getCategories() async {
    final db = await database;
    final rows = await db.query('categories', orderBy: 'id ASC');
    return rows.map(Category.fromMap).toList();
  }

  Future<int> addCategory(String name) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    return db.insert('categories', {'name': name, 'created_at': now, 'updated_at': now});
  }

  Future<void> deleteCategory(int id) async {
    final db = await database;
    await db.update('items', {'category_id': null}, where: 'category_id = ?', whereArgs: [id]);
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> insertItem(Item item) async {
    final db = await database;
    return db.insert('items', item.toMap()..remove('id'));
  }

  Future<void> updateItem(Item item) async {
    final db = await database;
    await db.update('items', item.toMap()..remove('id'), where: 'id = ?', whereArgs: [item.id]);
  }

  Future<void> deleteItem(int id) async {
    final db = await database;
    await db.delete('items', where: 'id = ?', whereArgs: [id]);
  }

  Future<Item?> getItem(int id) async {
    final db = await database;
    final rows = await db.query('items', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return Item.fromMap(rows.first);
  }

  Future<List<Item>> getRecentItems({int limit = 10}) async {
    final db = await database;
    final rows = await db.query('items', orderBy: 'created_at DESC', limit: limit);
    return rows.map(Item.fromMap).toList();
  }

  Future<List<Item>> getFrequentItems({int limit = 5}) async {
    final db = await database;
    final rows = await db.query(
      'items',
      where: 'search_count > 0',
      orderBy: 'search_count DESC, updated_at DESC',
      limit: limit,
    );
    return rows.map(Item.fromMap).toList();
  }

  Future<List<Item>> getAllItems({String orderBy = 'created_at DESC'}) async {
    final db = await database;
    final rows = await db.query('items', orderBy: orderBy);
    return rows.map(Item.fromMap).toList();
  }

  Future<List<Item>> searchItems(String query, {int? limit}) async {
    final normalizedQuery = normalizeSearchText(query);
    if (normalizedQuery.isEmpty) return [];

    final items = await getAllItems(orderBy: 'updated_at DESC');
    final matches = <_RankedItem>[];
    for (final item in items) {
      final normalizedName = normalizeSearchText(item.name);
      final normalizedLocation = normalizeSearchText(item.location);
      final rank = _searchRank(normalizedQuery, normalizedName, normalizedLocation);
      if (rank != null) {
        matches.add(_RankedItem(item, rank));
      }
    }

    matches.sort((a, b) {
      final rankCompare = a.rank.compareTo(b.rank);
      if (rankCompare != 0) return rankCompare;
      return b.item.updatedAt.compareTo(a.item.updatedAt);
    });

    final results = matches.map((match) => match.item).toList();
    if (limit == null || results.length <= limit) return results;
    return results.take(limit).toList();
  }

  Future<List<Item>> similarItems(String query) async {
    final trimmed = normalizeSearchText(query);
    if (trimmed.isEmpty) return getRecentItems(limit: 5);
    final first = trimmed.characters.first;
    return searchItems(first, limit: 5);
  }

  Future<void> incrementSearchCount(int id) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE items SET search_count = search_count + 1, updated_at = ? WHERE id = ?',
      [DateTime.now().toIso8601String(), id],
    );
  }

  Future<void> markFound(int id) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    await db.update(
      'items',
      {'not_found_flag': 0, 'confirmed_at': now, 'updated_at': now},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> markNotFound(int id) async {
    final db = await database;
    await db.update(
      'items',
      {'not_found_flag': 1, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

int? _searchRank(String query, String name, String location) {
  if (name == query) return 0;
  if (name.contains(query)) return 1;
  if (location == query) return 2;
  if (location.contains(query)) return 3;
  return null;
}

class _RankedItem {
  const _RankedItem(this.item, this.rank);

  final Item item;
  final int rank;
}

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/food_models.dart';
import 'seed_data.dart';

class DatabaseHelper {
  DatabaseHelper({
    this.databasePathOverride,
    this.databaseFactoryOverride,
  });

  static const String _dbName = 'hom_nay_an_gi.db';
  static const int _dbVersion = 1;

  final String? databasePathOverride;
  final DatabaseFactory? databaseFactoryOverride;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final factory = databaseFactoryOverride ?? databaseFactory;
    final path =
        databasePathOverride ?? p.join(await factory.getDatabasesPath(), _dbName);

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _dbVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _onCreate,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        emoji TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        is_custom INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE foods (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category_id INTEGER NOT NULL,
        meal_times TEXT NOT NULL,
        price_range TEXT NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        is_favorite INTEGER NOT NULL DEFAULT 0,
        is_custom INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE meal_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        food_id INTEGER,
        food_name TEXT NOT NULL,
        category_name TEXT NOT NULL,
        category_emoji TEXT NOT NULL,
        picked_at TEXT NOT NULL
      )
    ''');

    await _seedInitialData(db);
  }

  Future<void> _seedInitialData(Database db) async {
    final now = DateTime.now().toIso8601String();
    final batch = db.batch();

    for (final cat in kDefaultSeedData) {
      final categoryId = await db.insert('categories', {
        'name': cat.name,
        'emoji': cat.emoji,
        'color_value': cat.colorValue,
        'is_custom': 0,
      });

      for (final food in cat.foods) {
        batch.insert('foods', {
          'name': food.name,
          'category_id': categoryId,
          'meal_times': food.mealTimes.map((m) => m.code).join(','),
          'price_range': food.priceRange.code,
          'note': food.note,
          'is_favorite': 0,
          'is_custom': 0,
          'created_at': now,
        });
      }
    }

    await batch.commit(noResult: true);
  }

  // ---- Categories ----

  Future<List<FoodCategory>> getCategories() async {
    final db = await database;
    final rows = await db.query('categories', orderBy: 'id ASC');
    return rows.map(FoodCategory.fromMap).toList();
  }

  Future<FoodCategory> insertCategory(FoodCategory category) async {
    final db = await database;
    final id = await db.insert('categories', category.toMap());
    return category.copyWith(id: id);
  }

  Future<void> updateCategory(FoodCategory category) async {
    final db = await database;
    await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<void> deleteCategory(int categoryId) async {
    final db = await database;
    await db.delete('categories', where: 'id = ?', whereArgs: [categoryId]);
  }

  // ---- Foods ----

  Future<List<FoodItem>> getFoods() async {
    final db = await database;
    final rows = await db.query(
      'foods',
      orderBy: 'is_favorite DESC, id DESC',
    );
    return rows.map(FoodItem.fromMap).toList();
  }

  Future<FoodItem> insertFood(FoodItem food) async {
    final db = await database;
    final id = await db.insert('foods', food.toMap());
    return food.copyWith(id: id);
  }

  Future<void> updateFood(FoodItem food) async {
    final db = await database;
    await db.update(
      'foods',
      food.toMap(),
      where: 'id = ?',
      whereArgs: [food.id],
    );
  }

  Future<void> deleteFood(int foodId) async {
    final db = await database;
    await db.delete('foods', where: 'id = ?', whereArgs: [foodId]);
  }

  Future<void> toggleFavorite(int foodId, bool isFavorite) async {
    final db = await database;
    await db.update(
      'foods',
      {'is_favorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [foodId],
    );
  }

  // ---- Meal History ----

  Future<List<MealHistoryEntry>> getHistory({int limit = 100}) async {
    final db = await database;
    final rows = await db.query(
      'meal_history',
      orderBy: 'picked_at DESC, id DESC',
      limit: limit,
    );
    return rows.map(MealHistoryEntry.fromMap).toList();
  }

  Future<MealHistoryEntry> insertHistory(MealHistoryEntry entry) async {
    final db = await database;
    final id = await db.insert('meal_history', entry.toMap());
    return MealHistoryEntry(
      id: id,
      foodId: entry.foodId,
      foodName: entry.foodName,
      categoryName: entry.categoryName,
      categoryEmoji: entry.categoryEmoji,
      pickedAt: entry.pickedAt,
    );
  }

  Future<void> deleteHistoryEntry(int id) async {
    final db = await database;
    await db.delete('meal_history', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearHistory() async {
    final db = await database;
    await db.delete('meal_history');
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/database_helper.dart';
import '../models/food_models.dart';
import '../services/randomizer_service.dart';

class AppController extends ChangeNotifier {
  AppController({
    DatabaseHelper? databaseHelper,
    RandomizerService? randomizerService,
  }) : _db = databaseHelper ?? DatabaseHelper(),
       _randomizer = randomizerService ?? RandomizerService();

  static const String _prefAvoidRecentKey = 'avoid_recent_count';

  final DatabaseHelper _db;
  final RandomizerService _randomizer;

  bool _isLoading = true;
  List<FoodCategory> _categories = [];
  List<FoodItem> _foods = [];
  List<MealHistoryEntry> _history = [];
  RandomizerFilter _filter = const RandomizerFilter(avoidRecentCount: 3);

  bool get isLoading => _isLoading;
  List<FoodCategory> get categories => _categories;
  List<FoodItem> get foods => _foods;
  List<MealHistoryEntry> get history => _history;
  RandomizerFilter get filter => _filter;

  CandidatePool get currentPool => _randomizer.buildCandidatePool(
    allFoods: _foods,
    filter: _filter,
    history: _history,
  );

  FoodCategory? categoryById(int id) {
    for (final cat in _categories) {
      if (cat.id == id) return cat;
    }
    return null;
  }

  int foodCountInCategory(int categoryId) {
    return _foods.where((f) => f.categoryId == categoryId).length;
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedAvoid = prefs.getInt(_prefAvoidRecentKey) ?? 3;
      _filter = _filter.copyWith(avoidRecentCount: savedAvoid);
    } catch (_) {
      // Fallback safely in tests where SharedPreferences may not be mocked.
    }

    await reloadAll();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> reloadAll() async {
    _categories = await _db.getCategories();
    _foods = await _db.getFoods();
    _history = await _db.getHistory();
    notifyListeners();
  }

  // ---- Filters ----

  void toggleCategoryFilter(int categoryId) {
    final next = Set<int>.from(_filter.categoryIds);
    if (next.contains(categoryId)) {
      next.remove(categoryId);
    } else {
      next.add(categoryId);
    }
    _filter = _filter.copyWith(categoryIds: next);
    notifyListeners();
  }

  void setMealTimeFilter(MealTime? mealTime) {
    _filter = _filter.copyWith(mealTime: () => mealTime);
    notifyListeners();
  }

  void setPriceRangeFilter(PriceRange? priceRange) {
    _filter = _filter.copyWith(priceRange: () => priceRange);
    notifyListeners();
  }

  void setFavoritesOnly(bool value) {
    _filter = _filter.copyWith(favoritesOnly: value);
    notifyListeners();
  }

  Future<void> setAvoidRecentCount(int count) async {
    _filter = _filter.copyWith(avoidRecentCount: count);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_prefAvoidRecentKey, count);
    } catch (_) {}
  }

  void clearFilters() {
    _filter = RandomizerFilter(avoidRecentCount: _filter.avoidRecentCount);
    notifyListeners();
  }

  SpinPlan? createSpinPlan({int maxSlices = 10}) {
    return _randomizer.createSpinPlan(
      allFoods: _foods,
      filter: _filter,
      history: _history,
      maxSlices: maxSlices,
    );
  }

  // ---- Categories CRUD ----

  Future<FoodCategory> addCategory({
    required String name,
    required String emoji,
    required int colorValue,
  }) async {
    final created = await _db.insertCategory(
      FoodCategory(
        name: name.trim(),
        emoji: emoji.trim().isEmpty ? '🍽️' : emoji.trim(),
        colorValue: colorValue,
        isCustom: true,
      ),
    );
    await reloadAll();
    return created;
  }

  Future<void> updateCategory(FoodCategory category) async {
    await _db.updateCategory(category);
    await reloadAll();
  }

  Future<void> deleteCategory(int categoryId) async {
    await _db.deleteCategory(categoryId);
    final nextIds = Set<int>.from(_filter.categoryIds)..remove(categoryId);
    _filter = _filter.copyWith(categoryIds: nextIds);
    await reloadAll();
  }

  // ---- Foods CRUD ----

  Future<FoodItem> addFood({
    required String name,
    required int categoryId,
    required List<MealTime> mealTimes,
    required PriceRange priceRange,
    String note = '',
    bool isFavorite = false,
  }) async {
    final created = await _db.insertFood(
      FoodItem(
        name: name.trim(),
        categoryId: categoryId,
        mealTimes: mealTimes.isEmpty ? [MealTime.lunch] : mealTimes,
        priceRange: priceRange,
        note: note.trim(),
        isFavorite: isFavorite,
        isCustom: true,
        createdAt: DateTime.now(),
      ),
    );
    await reloadAll();
    return created;
  }

  Future<void> updateFood(FoodItem food) async {
    await _db.updateFood(food);
    await reloadAll();
  }

  Future<void> deleteFood(int foodId) async {
    await _db.deleteFood(foodId);
    await reloadAll();
  }

  Future<void> toggleFavorite(FoodItem food) async {
    if (food.id == null) return;
    await _db.toggleFavorite(food.id!, !food.isFavorite);
    await reloadAll();
  }

  // ---- History ----

  Future<void> recordPickedMeal(FoodItem food) async {
    final cat = categoryById(food.categoryId);
    await _db.insertHistory(
      MealHistoryEntry(
        foodId: food.id,
        foodName: food.name,
        categoryName: cat?.name ?? 'Khác',
        categoryEmoji: cat?.emoji ?? '🍽️',
        pickedAt: DateTime.now(),
      ),
    );
    await reloadAll();
  }

  Future<void> deleteHistoryEntry(int id) async {
    await _db.deleteHistoryEntry(id);
    await reloadAll();
  }

  Future<void> clearHistory() async {
    await _db.clearHistory();
    await reloadAll();
  }
}

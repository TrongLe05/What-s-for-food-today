import 'package:flutter_test/flutter_test.dart';
import 'package:hom_nay_an_gi/data/database_helper.dart';
import 'package:hom_nay_an_gi/main.dart';
import 'package:hom_nay_an_gi/models/food_models.dart';
import 'package:hom_nay_an_gi/services/randomizer_service.dart';
import 'package:hom_nay_an_gi/state/app_controller.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('SQLite DatabaseHelper', () {
    late DatabaseHelper db;

    setUp(() {
      db = DatabaseHelper(
        databasePathOverride: inMemoryDatabasePath,
        databaseFactoryOverride: databaseFactoryFfi,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('seeds default categories and Vietnamese dishes on first open', () async {
      final categories = await db.getCategories();
      final foods = await db.getFoods();

      expect(categories.length, greaterThanOrEqualTo(7));
      expect(foods.length, greaterThanOrEqualTo(40));
      expect(
        categories.any((c) => c.name == 'Món ăn sáng Việt Nam'),
        isTrue,
      );
      expect(categories.any((c) => c.name == 'Đồ ăn nhanh'), isTrue);
      expect(categories.any((c) => c.name == 'Món trend giới trẻ'), isTrue);
    });

    test('supports full CRUD for categories, foods, and history', () async {
      final newCat = await db.insertCategory(
        const FoodCategory(
          name: 'Đồ nhậu cuối tuần',
          emoji: '🍻',
          colorValue: 0xFFFF6B35,
          isCustom: true,
        ),
      );
      expect(newCat.id, isNotNull);

      final newFood = await db.insertFood(
        FoodItem(
          name: 'Chân gà sả tắc',
          categoryId: newCat.id!,
          mealTimes: const [MealTime.dinner, MealTime.snack],
          priceRange: PriceRange.budget,
          note: 'Cay vừa',
          isCustom: true,
          createdAt: DateTime.now(),
        ),
      );
      expect(newFood.id, isNotNull);

      await db.toggleFavorite(newFood.id!, true);
      final foods = await db.getFoods();
      final saved = foods.firstWhere((f) => f.id == newFood.id);
      expect(saved.isFavorite, isTrue);

      await db.insertHistory(
        MealHistoryEntry(
          foodId: saved.id,
          foodName: saved.name,
          categoryName: newCat.name,
          categoryEmoji: newCat.emoji,
          pickedAt: DateTime.now(),
        ),
      );
      final history = await db.getHistory();
      expect(history.length, 1);
      expect(history.first.foodName, 'Chân gà sả tắc');
    });
  });

  group('RandomizerService', () {
    final service = RandomizerService();
    final sampleFoods = [
      FoodItem(
        id: 1,
        name: 'Phở bò',
        categoryId: 1,
        mealTimes: const [MealTime.breakfast],
        priceRange: PriceRange.medium,
        createdAt: DateTime(2026),
      ),
      FoodItem(
        id: 2,
        name: 'Bánh mì',
        categoryId: 1,
        mealTimes: const [MealTime.breakfast],
        priceRange: PriceRange.budget,
        isFavorite: true,
        createdAt: DateTime(2026),
      ),
      FoodItem(
        id: 3,
        name: 'Gà rán',
        categoryId: 2,
        mealTimes: const [MealTime.lunch, MealTime.dinner],
        priceRange: PriceRange.medium,
        createdAt: DateTime(2026),
      ),
    ];

    test('avoids recently picked dishes when candidates remain', () {
      final history = [
        MealHistoryEntry(
          foodId: 1,
          foodName: 'Phở bò',
          categoryName: 'Món ăn sáng',
          categoryEmoji: '🍜',
          pickedAt: DateTime(2026, 12, 13),
        ),
      ];

      final pool = service.buildCandidatePool(
        allFoods: sampleFoods,
        filter: const RandomizerFilter(
          categoryIds: {1},
          avoidRecentCount: 3,
        ),
        history: history,
      );

      expect(pool.candidates.length, 1);
      expect(pool.candidates.first.name, 'Bánh mì');
      expect(pool.excludedRecentCount, 1);
      expect(pool.usedRecentFallback, isFalse);
    });

    test('falls back gracefully when all matching dishes are recent', () {
      final history = [
        MealHistoryEntry(
          foodId: 3,
          foodName: 'Gà rán',
          categoryName: 'Đồ ăn nhanh',
          categoryEmoji: '🍔',
          pickedAt: DateTime(2026, 12, 13),
        ),
      ];

      final pool = service.buildCandidatePool(
        allFoods: sampleFoods,
        filter: const RandomizerFilter(
          categoryIds: {2},
          avoidRecentCount: 3,
        ),
        history: history,
      );

      expect(pool.candidates.length, 1);
      expect(pool.candidates.first.name, 'Gà rán');
      expect(pool.usedRecentFallback, isTrue);
    });
  });

  testWidgets('App renders main navigation tabs after loading SQLite', (
    tester,
  ) async {
    final db = DatabaseHelper(
      databasePathOverride: inMemoryDatabasePath,
      databaseFactoryOverride: databaseFactoryFfi,
    );
    final controller = AppController(databaseHelper: db);
    await tester.runAsync(() async {
      await controller.initialize();
    });

    await tester.pumpWidget(HomNayAnGiApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Hôm Nay Ăn Gì? 🍽️'), findsOneWidget);
    expect(find.text('Quay món'), findsOneWidget);
    expect(find.text('Thực đơn'), findsOneWidget);
    expect(find.text('Lịch sử'), findsOneWidget);

    await tester.runAsync(() async {
      await db.close();
    });
  });
}

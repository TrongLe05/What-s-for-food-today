import 'dart:math';

import '../models/food_models.dart';

class RandomizerFilter {
  const RandomizerFilter({
    this.categoryIds = const {},
    this.mealTime,
    this.priceRange,
    this.favoritesOnly = false,
    this.avoidRecentCount = 3,
  });

  final Set<int> categoryIds;
  final MealTime? mealTime;
  final PriceRange? priceRange;
  final bool favoritesOnly;
  final int avoidRecentCount;

  RandomizerFilter copyWith({
    Set<int>? categoryIds,
    MealTime? Function()? mealTime,
    PriceRange? Function()? priceRange,
    bool? favoritesOnly,
    int? avoidRecentCount,
  }) {
    return RandomizerFilter(
      categoryIds: categoryIds ?? this.categoryIds,
      mealTime: mealTime != null ? mealTime() : this.mealTime,
      priceRange: priceRange != null ? priceRange() : this.priceRange,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
      avoidRecentCount: avoidRecentCount ?? this.avoidRecentCount,
    );
  }

  bool get hasActiveFilters =>
      categoryIds.isNotEmpty ||
      mealTime != null ||
      priceRange != null ||
      favoritesOnly;
}

class CandidatePool {
  const CandidatePool({
    required this.candidates,
    required this.totalMatching,
    required this.excludedRecentCount,
    required this.usedRecentFallback,
  });

  final List<FoodItem> candidates;
  final int totalMatching;
  final int excludedRecentCount;
  final bool usedRecentFallback;
}

class SpinPlan {
  const SpinPlan({
    required this.wheelItems,
    required this.winnerIndex,
    required this.usedRecentFallback,
  });

  final List<FoodItem> wheelItems;
  final int winnerIndex;
  final bool usedRecentFallback;

  FoodItem get winner => wheelItems[winnerIndex];
}

class RandomizerService {
  RandomizerService({Random? random}) : _random = random ?? Random();

  final Random _random;

  CandidatePool buildCandidatePool({
    required List<FoodItem> allFoods,
    required RandomizerFilter filter,
    required List<MealHistoryEntry> history,
  }) {
    final matching = allFoods.where((food) {
      if (filter.categoryIds.isNotEmpty &&
          !filter.categoryIds.contains(food.categoryId)) {
        return false;
      }
      if (filter.mealTime != null &&
          !food.mealTimes.contains(filter.mealTime)) {
        return false;
      }
      if (filter.priceRange != null && food.priceRange != filter.priceRange) {
        return false;
      }
      if (filter.favoritesOnly && !food.isFavorite) {
        return false;
      }
      return true;
    }).toList();

    if (matching.isEmpty || filter.avoidRecentCount <= 0) {
      return CandidatePool(
        candidates: matching,
        totalMatching: matching.length,
        excludedRecentCount: 0,
        usedRecentFallback: false,
      );
    }

    final recentIds = <int>{};
    final recentNames = <String>{};
    for (final entry in history.take(filter.avoidRecentCount)) {
      if (entry.foodId != null) {
        recentIds.add(entry.foodId!);
      }
      recentNames.add(entry.foodName.toLowerCase());
    }

    final filtered = matching.where((food) {
      final hitById = food.id != null && recentIds.contains(food.id);
      final hitByName = recentNames.contains(food.name.toLowerCase());
      return !hitById && !hitByName;
    }).toList();

    if (filtered.isEmpty) {
      return CandidatePool(
        candidates: matching,
        totalMatching: matching.length,
        excludedRecentCount: 0,
        usedRecentFallback: true,
      );
    }

    return CandidatePool(
      candidates: filtered,
      totalMatching: matching.length,
      excludedRecentCount: matching.length - filtered.length,
      usedRecentFallback: false,
    );
  }

  /// Creates a balanced slice list (up to [maxSlices]) for the lucky wheel
  /// and chooses the winning slice index.
  SpinPlan? createSpinPlan({
    required List<FoodItem> allFoods,
    required RandomizerFilter filter,
    required List<MealHistoryEntry> history,
    int maxSlices = 10,
  }) {
    final pool = buildCandidatePool(
      allFoods: allFoods,
      filter: filter,
      history: history,
    );
    if (pool.candidates.isEmpty) return null;

    final shuffled = List<FoodItem>.from(pool.candidates)..shuffle(_random);
    final wheelItems = shuffled.take(maxSlices).toList();
    final winnerIndex = _random.nextInt(wheelItems.length);

    return SpinPlan(
      wheelItems: wheelItems,
      winnerIndex: winnerIndex,
      usedRecentFallback: pool.usedRecentFallback,
    );
  }
}

enum MealTime {
  breakfast('breakfast', 'Bữa sáng', '🌅'),
  lunch('lunch', 'Bữa trưa', '☀️'),
  dinner('dinner', 'Bữa tối', '🌙'),
  snack('snack', 'Ăn vặt', '🧋');

  const MealTime(this.code, this.label, this.emoji);

  final String code;
  final String label;
  final String emoji;

  static MealTime? fromCode(String code) {
    for (final value in MealTime.values) {
      if (value.code == code) return value;
    }
    return null;
  }
}

enum PriceRange {
  budget('budget', 'Bình dân', '< 40k', '💵'),
  medium('medium', 'Vừa túi', '40k - 100k', '💳'),
  premium('premium', 'Sang chảnh', '> 100k', '✨');

  const PriceRange(this.code, this.label, this.rangeText, this.emoji);

  final String code;
  final String label;
  final String rangeText;
  final String emoji;

  static PriceRange fromCode(String code) {
    for (final value in PriceRange.values) {
      if (value.code == code) return value;
    }
    return PriceRange.medium;
  }
}

class FoodCategory {
  const FoodCategory({
    this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    this.isCustom = false,
  });

  final int? id;
  final String name;
  final String emoji;
  final int colorValue;
  final bool isCustom;

  FoodCategory copyWith({
    int? id,
    String? name,
    String? emoji,
    int? colorValue,
    bool? isCustom,
  }) {
    return FoodCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      colorValue: colorValue ?? this.colorValue,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'emoji': emoji,
      'color_value': colorValue,
      'is_custom': isCustom ? 1 : 0,
    };
  }

  factory FoodCategory.fromMap(Map<String, Object?> map) {
    return FoodCategory(
      id: map['id'] as int?,
      name: map['name'] as String,
      emoji: map['emoji'] as String,
      colorValue: map['color_value'] as int,
      isCustom: (map['is_custom'] as int? ?? 0) == 1,
    );
  }
}

class FoodItem {
  const FoodItem({
    this.id,
    required this.name,
    required this.categoryId,
    required this.mealTimes,
    required this.priceRange,
    this.note = '',
    this.isFavorite = false,
    this.isCustom = false,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final int categoryId;
  final List<MealTime> mealTimes;
  final PriceRange priceRange;
  final String note;
  final bool isFavorite;
  final bool isCustom;
  final DateTime createdAt;

  FoodItem copyWith({
    int? id,
    String? name,
    int? categoryId,
    List<MealTime>? mealTimes,
    PriceRange? priceRange,
    String? note,
    bool? isFavorite,
    bool? isCustom,
    DateTime? createdAt,
  }) {
    return FoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      mealTimes: mealTimes ?? this.mealTimes,
      priceRange: priceRange ?? this.priceRange,
      note: note ?? this.note,
      isFavorite: isFavorite ?? this.isFavorite,
      isCustom: isCustom ?? this.isCustom,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'category_id': categoryId,
      'meal_times': mealTimes.map((e) => e.code).join(','),
      'price_range': priceRange.code,
      'note': note,
      'is_favorite': isFavorite ? 1 : 0,
      'is_custom': isCustom ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory FoodItem.fromMap(Map<String, Object?> map) {
    final rawMeals = (map['meal_times'] as String? ?? '').split(',');
    final parsedMeals = rawMeals
        .map((code) => MealTime.fromCode(code.trim()))
        .whereType<MealTime>()
        .toList();

    return FoodItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      categoryId: map['category_id'] as int,
      mealTimes: parsedMeals.isEmpty ? [MealTime.lunch] : parsedMeals,
      priceRange: PriceRange.fromCode(map['price_range'] as String? ?? 'medium'),
      note: map['note'] as String? ?? '',
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
      isCustom: (map['is_custom'] as int? ?? 0) == 1,
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class MealHistoryEntry {
  const MealHistoryEntry({
    this.id,
    this.foodId,
    required this.foodName,
    required this.categoryName,
    required this.categoryEmoji,
    required this.pickedAt,
  });

  final int? id;
  final int? foodId;
  final String foodName;
  final String categoryName;
  final String categoryEmoji;
  final DateTime pickedAt;

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'food_id': foodId,
      'food_name': foodName,
      'category_name': categoryName,
      'category_emoji': categoryEmoji,
      'picked_at': pickedAt.toIso8601String(),
    };
  }

  factory MealHistoryEntry.fromMap(Map<String, Object?> map) {
    return MealHistoryEntry(
      id: map['id'] as int?,
      foodId: map['food_id'] as int?,
      foodName: map['food_name'] as String,
      categoryName: map['category_name'] as String,
      categoryEmoji: map['category_emoji'] as String,
      pickedAt:
          DateTime.tryParse(map['picked_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

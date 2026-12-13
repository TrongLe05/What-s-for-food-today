import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/food_models.dart';
import '../services/randomizer_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/lucky_wheel.dart';

class RandomizerScreen extends StatefulWidget {
  const RandomizerScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<RandomizerScreen> createState() => _RandomizerScreenState();
}

class _RandomizerScreenState extends State<RandomizerScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;
  Animation<double>? _rotationAnimation;
  double _currentRotation = 0;
  List<FoodItem>? _activeWheelItems;
  SpinPlan? _pendingPlan;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );
    _spinController.addStatusListener((status) {
      if (status == AnimationStatus.completed && _pendingPlan != null) {
        final plan = _pendingPlan!;
        _pendingPlan = null;
        HapticFeedback.mediumImpact();
        _showResultDialog(plan.winner, usedFallback: plan.usedRecentFallback);
      }
    });
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  List<FoodItem> _previewWheelItems(CandidatePool pool) {
    if (_activeWheelItems != null && _spinController.isAnimating) {
      return _activeWheelItems!;
    }
    if (_activeWheelItems != null) {
      final candidateIds = pool.candidates.map((e) => e.id).toSet();
      final stillValid =
          _activeWheelItems!.isNotEmpty &&
          _activeWheelItems!.every((item) => candidateIds.contains(item.id));
      if (stillValid) return _activeWheelItems!;
    }
    return pool.candidates.take(10).toList();
  }

  void _spinWheel() {
    if (_spinController.isAnimating) return;

    final plan = widget.controller.createSpinPlan(maxSlices: 10);
    if (plan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không có món nào khớp bộ lọc hiện tại. Hãy nới lỏng bộ lọc nhé!'),
        ),
      );
      return;
    }

    HapticFeedback.lightImpact();

    final sliceCount = plan.wheelItems.length;
    final sliceAngle = (2 * pi) / sliceCount;

    // Slice i center is at -pi/2 + (i + 0.5) * sliceAngle.
    // To align slice i center with the top pointer (-pi/2), target angle mod 2pi
    // must equal -(i + 0.5) * sliceAngle.
    final jitter = (_random.nextDouble() - 0.5) * sliceAngle * 0.5;
    final desiredMod =
        ((-(plan.winnerIndex + 0.5) * sliceAngle + jitter) % (2 * pi) + (2 * pi)) %
        (2 * pi);
    final currentMod = ((_currentRotation % (2 * pi)) + (2 * pi)) % (2 * pi);
    var delta = desiredMod - currentMod;
    if (delta < 0) delta += 2 * pi;

    final extraTurns = (5 + _random.nextInt(3)) * 2 * pi;
    final targetRotation = _currentRotation + extraTurns + delta;

    setState(() {
      _activeWheelItems = plan.wheelItems;
      _pendingPlan = plan;
      _rotationAnimation = Tween<double>(
        begin: _currentRotation,
        end: targetRotation,
      ).animate(
        CurvedAnimation(parent: _spinController, curve: Curves.easeOutCubic),
      );
    });

    _spinController
      ..reset()
      ..forward().whenComplete(() {
        _currentRotation = targetRotation % (2 * pi);
      });
  }

  void _quickPick() {
    if (_spinController.isAnimating) return;
    final plan = widget.controller.createSpinPlan(maxSlices: 10);
    if (plan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không có món nào khớp bộ lọc hiện tại!'),
        ),
      );
      return;
    }
    HapticFeedback.mediumImpact();
    _showResultDialog(plan.winner, usedFallback: plan.usedRecentFallback);
  }

  Future<void> _showResultDialog(
    FoodItem food, {
    required bool usedFallback,
  }) async {
    final category = widget.controller.categoryById(food.categoryId);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    color: Color(category?.colorValue ?? 0xFFFF6B35)
                        .withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    category?.emoji ?? '🍽️',
                    style: const TextStyle(fontSize: 40),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'HÔM NAY CHỐT MÓN',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  food.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (category != null)
                      _InfoBadge(
                        text: '${category.emoji} ${category.name}',
                        color: Color(category.colorValue),
                      ),
                    _InfoBadge(
                      text: '${food.priceRange.emoji} ${food.priceRange.rangeText}',
                      color: const Color(0xFF2A9D8F),
                    ),
                    ...food.mealTimes.map(
                      (m) => _InfoBadge(
                        text: '${m.emoji} ${m.label}',
                        color: const Color(0xFFF4A261),
                      ),
                    ),
                  ],
                ),
                if (food.note.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF5EE),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '💡 ${food.note}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ),
                ],
                if (usedFallback) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Tất cả món khớp bộ lọc đều vừa ăn gần đây nên app tạm chọn lại nhé!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange.shade800,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(dialogContext).pop();
                          _spinWheel();
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Quay lại'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: () async {
                          await widget.controller.recordPickedMeal(food);
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop();
                          }
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Đã chốt "${food.name}" và lưu vào lịch sử!',
                                ),
                              ),
                            );
                          }
                        },
                        child: const Text('Chốt ăn món này! 😋'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openFilterSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return AnimatedBuilder(
          animation: widget.controller,
          builder: (context, _) {
            final filter = widget.controller.filter;
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Bộ lọc thông minh',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (filter.hasActiveFilters)
                        TextButton(
                          onPressed: widget.controller.clearFilters,
                          child: const Text('Đặt lại'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Theo bữa ăn',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        selected: filter.mealTime == null,
                        label: const Text('Tất cả bữa'),
                        onSelected: (_) => widget.controller.setMealTimeFilter(null),
                      ),
                      ...MealTime.values.map((meal) {
                        return ChoiceChip(
                          selected: filter.mealTime == meal,
                          label: Text('${meal.emoji} ${meal.label}'),
                          onSelected: (_) => widget.controller.setMealTimeFilter(
                            filter.mealTime == meal ? null : meal,
                          ),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Mức giá mong muốn',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        selected: filter.priceRange == null,
                        label: const Text('Mọi mức giá'),
                        onSelected: (_) =>
                            widget.controller.setPriceRangeFilter(null),
                      ),
                      ...PriceRange.values.map((price) {
                        return ChoiceChip(
                          selected: filter.priceRange == price,
                          label: Text('${price.emoji} ${price.label} (${price.rangeText})'),
                          onSelected: (_) => widget.controller.setPriceRangeFilter(
                            filter.priceRange == price ? null : price,
                          ),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Tránh lặp lại món vừa ăn gần đây',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [0, 3, 5, 7].map((count) {
                      return ChoiceChip(
                        selected: filter.avoidRecentCount == count,
                        label: Text(count == 0 ? 'Tắt' : '$count món gần nhất'),
                        onSelected: (_) =>
                            widget.controller.setAvoidRecentCount(count),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Chỉ quay trong các món yêu thích ❤️',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    value: filter.favoritesOnly,
                    onChanged: widget.controller.setFavoritesOnly,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: Text(
                        'Áp dụng (${widget.controller.currentPool.candidates.length} món phù hợp)',
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final filter = widget.controller.filter;
        final pool = widget.controller.currentPool;
        final wheelItems = _previewWheelItems(pool);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Hôm Nay Ăn Gì? 🍽️'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: TextButton.icon(
                  onPressed: _openFilterSheet,
                  icon: Badge(
                    isLabelVisible: filter.hasActiveFilters,
                    child: const Icon(Icons.tune_rounded),
                  ),
                  label: const Text(
                    'Bộ lọc',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category chips row
                SizedBox(
                  height: 46,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          selected: filter.categoryIds.isEmpty,
                          label: const Text('Tất cả'),
                          onSelected: (_) {
                            if (filter.categoryIds.isNotEmpty) {
                              for (final id in List<int>.from(filter.categoryIds)) {
                                widget.controller.toggleCategoryFilter(id);
                              }
                            }
                          },
                        ),
                      ),
                      ...widget.controller.categories.map((cat) {
                        final selected = filter.categoryIds.contains(cat.id);
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            selected: selected,
                            label: Text('${cat.emoji} ${cat.name}'),
                            onSelected: (_) =>
                                widget.controller.toggleCategoryFilter(cat.id!),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                // Quick meal time strip
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      ...MealTime.values.map((meal) {
                        final active = filter.mealTime == meal;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            selected: active,
                            visualDensity: VisualDensity.compact,
                            label: Text('${meal.emoji} ${meal.label}'),
                            onSelected: (_) => widget.controller.setMealTimeFilter(
                              active ? null : meal,
                            ),
                          ),
                        );
                      }),
                      if (filter.priceRange != null)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InputChip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              '${filter.priceRange!.emoji} ${filter.priceRange!.rangeText}',
                            ),
                            onDeleted: () =>
                                widget.controller.setPriceRangeFilter(null),
                          ),
                        ),
                      if (filter.favoritesOnly)
                        InputChip(
                          visualDensity: VisualDensity.compact,
                          label: const Text('❤️ Yêu thích'),
                          onDeleted: () =>
                              widget.controller.setFavoritesOnly(false),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // Pool status banner
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E8),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          size: 18,
                          color: AppTheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            pool.candidates.isEmpty
                                ? 'Chưa có món nào khớp bộ lọc — thử bỏ bớt điều kiện nhé!'
                                : '${pool.candidates.length} món sẵn sàng'
                                      '${pool.excludedRecentCount > 0 ? ' • Đã tránh ${pool.excludedRecentCount} món vừa ăn' : ''}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                // Lucky Wheel
                Center(
                  child: AnimatedBuilder(
                    animation: _spinController,
                    builder: (context, _) {
                      final angle = _spinController.isAnimating
                          ? (_rotationAnimation?.value ?? _currentRotation)
                          : _currentRotation;
                      return LuckyWheel(
                        items: wheelItems,
                        rotationAngle: angle,
                        isSpinning: _spinController.isAnimating,
                        onSpinTap: _spinWheel,
                        emojiForFood: (food) =>
                            widget.controller.categoryById(food.categoryId)?.emoji ??
                            '🍽️',
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                // Primary action buttons
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: FilledButton.icon(
                          onPressed: pool.candidates.isEmpty ||
                                  _spinController.isAnimating
                              ? null
                              : _spinWheel,
                          icon: const Icon(Icons.casino_rounded),
                          label: Text(
                            _spinController.isAnimating
                                ? 'Đang quay...'
                                : 'Quay vòng may mắn',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: OutlinedButton.icon(
                          onPressed: pool.candidates.isEmpty ||
                                  _spinController.isAnimating
                              ? null
                              : _quickPick,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Icon(Icons.bolt_rounded),
                          label: const Text(
                            'Chọn nhanh',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color.withValues(alpha: 0.95),
        ),
      ),
    );
  }
}

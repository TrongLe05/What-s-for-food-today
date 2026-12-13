import 'package:flutter/material.dart';

import '../models/food_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/category_manager_sheet.dart';
import '../widgets/food_form_sheet.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final TextEditingController _searchController = TextEditingController();
  int? _selectedCategoryId;
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openFoodForm({FoodItem? existing}) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => FoodFormSheet(
        controller: widget.controller,
        existingFood: existing,
        initialCategoryId: _selectedCategoryId,
      ),
    );
  }

  Future<void> _openCategoryManager() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => CategoryManagerSheet(controller: widget.controller),
    );
  }

  Future<void> _confirmDelete(FoodItem food) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa món ăn?'),
        content: Text('Bạn có chắc muốn xóa "${food.name}" khỏi thực đơn không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade600),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirmed == true && food.id != null) {
      await widget.controller.deleteFood(food.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final query = _searchController.text.trim().toLowerCase();
        final filteredFoods = widget.controller.foods.where((food) {
          if (_selectedCategoryId != null &&
              food.categoryId != _selectedCategoryId) {
            return false;
          }
          if (_favoritesOnly && !food.isFavorite) return false;
          if (query.isNotEmpty &&
              !food.name.toLowerCase().contains(query) &&
              !food.note.toLowerCase().contains(query)) {
            return false;
          }
          return true;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: Text('Thực đơn (${widget.controller.foods.length})'),
            actions: [
              TextButton.icon(
                onPressed: _openCategoryManager,
                icon: const Icon(Icons.category_outlined, size: 19),
                label: const Text(
                  'Danh mục',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openFoodForm(),
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_rounded),
            label: const Text(
              'Thêm món',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Tìm tên món ăn hoặc ghi chú...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        selected: _favoritesOnly,
                        label: const Text('❤️ Yêu thích'),
                        onSelected: (val) => setState(() => _favoritesOnly = val),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        selected: _selectedCategoryId == null,
                        label: const Text('Tất cả'),
                        onSelected: (_) =>
                            setState(() => _selectedCategoryId = null),
                      ),
                    ),
                    ...widget.controller.categories.map((cat) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          selected: _selectedCategoryId == cat.id,
                          label: Text('${cat.emoji} ${cat.name}'),
                          onSelected: (_) => setState(() {
                            _selectedCategoryId =
                                _selectedCategoryId == cat.id ? null : cat.id;
                          }),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: filteredFoods.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('🥣', style: TextStyle(fontSize: 48)),
                              const SizedBox(height: 10),
                              const Text(
                                'Không tìm thấy món ăn nào',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Bấm nút "Thêm món" bên dưới để bổ sung món tủ của bạn nhé!',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppTheme.textMuted),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                        itemCount: filteredFoods.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final food = filteredFoods[index];
                          final cat = widget.controller.categoryById(food.categoryId);
                          final catColor = Color(cat?.colorValue ?? 0xFFFF6B35);

                          return Card(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () => _openFoodForm(existing: food),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: catColor.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        cat?.emoji ?? '🍽️',
                                        style: const TextStyle(fontSize: 24),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            food.name,
                                            style: const TextStyle(
                                              fontSize: 15.5,
                                              fontWeight: FontWeight.w800,
                                              color: AppTheme.textDark,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 4,
                                            children: [
                                              Text(
                                                '${cat?.name ?? 'Khác'} • ${food.priceRange.rangeText}',
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  color: AppTheme.textMuted,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Wrap(
                                            spacing: 4,
                                            children: food.mealTimes
                                                .map(
                                                  (m) => Text(
                                                    '${m.emoji}${m.label}',
                                                    style: TextStyle(
                                                      fontSize: 11.5,
                                                      color: Colors.grey.shade700,
                                                    ),
                                                  ),
                                                )
                                                .toList(),
                                          ),
                                          if (food.note.isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              food.note,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey.shade600,
                                                fontStyle: FontStyle.italic,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        food.isFavorite
                                            ? Icons.favorite_rounded
                                            : Icons.favorite_border_rounded,
                                        color: food.isFavorite
                                            ? Colors.redAccent
                                            : Colors.grey.shade500,
                                      ),
                                      onPressed: () =>
                                          widget.controller.toggleFavorite(food),
                                    ),
                                    PopupMenuButton<String>(
                                      onSelected: (action) {
                                        if (action == 'edit') {
                                          _openFoodForm(existing: food);
                                        } else if (action == 'delete') {
                                          _confirmDelete(food);
                                        }
                                      },
                                      itemBuilder: (_) => const [
                                        PopupMenuItem(
                                          value: 'edit',
                                          child: Text('Chỉnh sửa'),
                                        ),
                                        PopupMenuItem(
                                          value: 'delete',
                                          child: Text(
                                            'Xóa món',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

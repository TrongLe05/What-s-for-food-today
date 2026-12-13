import 'package:flutter/material.dart';

import '../models/food_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

class FoodFormSheet extends StatefulWidget {
  const FoodFormSheet({
    super.key,
    required this.controller,
    this.existingFood,
    this.initialCategoryId,
  });

  final AppController controller;
  final FoodItem? existingFood;
  final int? initialCategoryId;

  @override
  State<FoodFormSheet> createState() => _FoodFormSheetState();
}

class _FoodFormSheetState extends State<FoodFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _noteController;

  late int _selectedCategoryId;
  late Set<MealTime> _selectedMealTimes;
  late PriceRange _selectedPriceRange;
  late bool _isFavorite;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingFood;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _noteController = TextEditingController(text: existing?.note ?? '');

    final categories = widget.controller.categories;
    _selectedCategoryId =
        existing?.categoryId ??
        widget.initialCategoryId ??
        (categories.isNotEmpty ? categories.first.id! : 1);

    _selectedMealTimes = existing != null
        ? Set<MealTime>.from(existing.mealTimes)
        : {MealTime.lunch, MealTime.dinner};

    _selectedPriceRange = existing?.priceRange ?? PriceRange.medium;
    _isFavorite = existing?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMealTimes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chọn ít nhất 1 bữa ăn phù hợp nhé!')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final existing = widget.existingFood;
      if (existing == null) {
        await widget.controller.addFood(
          name: _nameController.text,
          categoryId: _selectedCategoryId,
          mealTimes: _selectedMealTimes.toList(),
          priceRange: _selectedPriceRange,
          note: _noteController.text,
          isFavorite: _isFavorite,
        );
      } else {
        await widget.controller.updateFood(
          existing.copyWith(
            name: _nameController.text.trim(),
            categoryId: _selectedCategoryId,
            mealTimes: _selectedMealTimes.toList(),
            priceRange: _selectedPriceRange,
            note: _noteController.text.trim(),
            isFavorite: _isFavorite,
          ),
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = widget.controller.categories;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 24),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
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
              Text(
                widget.existingFood == null ? 'Thêm món ăn mới' : 'Chỉnh sửa món ăn',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Tên món ăn *',
                  hintText: 'VD: Bún đậu mắm tôm, Gà nướng phô mai...',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập tên món ăn';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<int>(
                initialValue: categories.any((c) => c.id == _selectedCategoryId)
                    ? _selectedCategoryId
                    : (categories.isNotEmpty ? categories.first.id : null),
                decoration: const InputDecoration(labelText: 'Danh mục'),
                items: categories.map((cat) {
                  return DropdownMenuItem<int>(
                    value: cat.id,
                    child: Text('${cat.emoji}  ${cat.name}'),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCategoryId = val);
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'Phù hợp cho bữa ăn',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: MealTime.values.map((meal) {
                  final selected = _selectedMealTimes.contains(meal);
                  return FilterChip(
                    selected: selected,
                    label: Text('${meal.emoji} ${meal.label}'),
                    onSelected: (val) {
                      setState(() {
                        if (val) {
                          _selectedMealTimes.add(meal);
                        } else {
                          _selectedMealTimes.remove(meal);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Text(
                'Mức giá ước tính',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: PriceRange.values.map((range) {
                  final selected = _selectedPriceRange == range;
                  return ChoiceChip(
                    selected: selected,
                    label: Text('${range.emoji} ${range.label} (${range.rangeText})'),
                    onSelected: (_) => setState(() => _selectedPriceRange = range),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Ghi chú / Quán ruột (tuỳ chọn)',
                  hintText: 'VD: Quán cô Ba đầu ngõ, thêm trứng ốp la...',
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Đánh dấu món yêu thích',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                value: _isFavorite,
                onChanged: (val) => setState(() => _isFavorite = val),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: Text(
                    _saving
                        ? 'Đang lưu...'
                        : (widget.existingFood == null ? 'Thêm món' : 'Lưu thay đổi'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

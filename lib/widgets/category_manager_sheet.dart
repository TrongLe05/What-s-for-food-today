import 'package:flutter/material.dart';

import '../models/food_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

class CategoryManagerSheet extends StatefulWidget {
  const CategoryManagerSheet({super.key, required this.controller});

  final AppController controller;

  @override
  State<CategoryManagerSheet> createState() => _CategoryManagerSheetState();
}

class _CategoryManagerSheetState extends State<CategoryManagerSheet> {
  static const List<String> _emojiChoices = [
    '🍜',
    '🍔',
    '🔥',
    '🍛',
    '🍣',
    '🍡',
    '🥗',
    '🍕',
    '🍗',
    '🧋',
    '🍲',
    '🥩',
    '🍤',
    '🍰',
    '🌮',
    '🥘',
  ];

  Future<void> _openEditor({FoodCategory? existing}) async {
    final nameController = TextEditingController(text: existing?.name ?? '');
    var selectedEmoji = existing?.emoji ?? '🍽️';
    var selectedColor = existing?.colorValue ?? AppTheme.categoryColorOptions.first;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(existing == null ? 'Tạo danh mục mới' : 'Sửa danh mục'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Tên danh mục',
                        hintText: 'VD: Đồ nhậu, Món chay, Trà sữa...',
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Chọn biểu tượng',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _emojiChoices.map((emoji) {
                        final active = selectedEmoji == emoji;
                        return InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => setDialogState(() => selectedEmoji = emoji),
                          child: Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active
                                  ? AppTheme.primary.withValues(alpha: 0.16)
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(10),
                              border: active
                                  ? Border.all(color: AppTheme.primary, width: 1.8)
                                  : null,
                            ),
                            child: Text(emoji, style: const TextStyle(fontSize: 20)),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Màu sắc',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AppTheme.categoryColorOptions.map((colorVal) {
                        final active = selectedColor == colorVal;
                        return GestureDetector(
                          onTap: () => setDialogState(() => selectedColor = colorVal),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Color(colorVal),
                              shape: BoxShape.circle,
                              border: active
                                  ? Border.all(color: AppTheme.textDark, width: 2.5)
                                  : null,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Hủy'),
                ),
                FilledButton(
                  onPressed: () async {
                    final trimmed = nameController.text.trim();
                    if (trimmed.isEmpty) return;
                    try {
                      if (existing == null) {
                        await widget.controller.addCategory(
                          name: trimmed,
                          emoji: selectedEmoji,
                          colorValue: selectedColor,
                        );
                      } else {
                        await widget.controller.updateCategory(
                          existing.copyWith(
                            name: trimmed,
                            emoji: selectedEmoji,
                            colorValue: selectedColor,
                          ),
                        );
                      }
                      if (dialogContext.mounted) {
                        Navigator.of(dialogContext).pop(true);
                      }
                    } catch (_) {
                      if (dialogContext.mounted) {
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          const SnackBar(
                            content: Text('Tên danh mục đã tồn tại, hãy chọn tên khác!'),
                          ),
                        );
                      }
                    }
                  },
                  child: const Text('Lưu'),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved == true && mounted) {
      setState(() {});
    }
  }

  Future<void> _confirmDelete(FoodCategory category) async {
    final count = widget.controller.foodCountInCategory(category.id!);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Xóa "${category.name}"?'),
        content: Text(
          count > 0
              ? 'Danh mục này đang có $count món ăn. Xóa danh mục sẽ xóa luôn các món thuộc danh mục này.'
              : 'Bạn có chắc muốn xóa danh mục này không?',
        ),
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

    if (confirmed == true) {
      await widget.controller.deleteCategory(category.id!);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final categories = widget.controller.categories;
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                children: [
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Quản lý danh mục',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => _openEditor(),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Thêm'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      itemCount: categories.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        final count = widget.controller.foodCountInCategory(cat.id!);
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Color(cat.colorValue).withValues(alpha: 0.16),
                              child: Text(cat.emoji, style: const TextStyle(fontSize: 20)),
                            ),
                            title: Text(
                              cat.name,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text('$count món ăn'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () => _openEditor(existing: cat),
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.delete_outline,
                                    color: categories.length > 1
                                        ? Colors.red.shade400
                                        : Colors.grey.shade400,
                                  ),
                                  onPressed: categories.length > 1
                                      ? () => _confirmDelete(cat)
                                      : null,
                                ),
                              ],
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
      },
    );
  }
}

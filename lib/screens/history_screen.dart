import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../state/app_controller.dart';
import '../theme/app_theme.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.controller});

  final AppController controller;

  String _mostPickedFoodName() {
    if (controller.history.isEmpty) return 'Chưa có';
    final counts = <String, int>{};
    for (final entry in controller.history) {
      counts[entry.foodName] = (counts[entry.foodName] ?? 0) + 1;
    }
    var bestName = controller.history.first.foodName;
    var bestCount = 0;
    counts.forEach((name, count) {
      if (count > bestCount) {
        bestCount = count;
        bestName = name;
      }
    });
    return bestName;
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa toàn bộ lịch sử?'),
        content: const Text(
          'Hành động này sẽ xóa danh sách các món bạn đã chốt trước đây.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade600),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Xóa hết'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.clearHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('dd/MM/yyyy • HH:mm');

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final history = controller.history;
        final favoriteCount = controller.foods.where((f) => f.isFavorite).length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Lịch sử ăn uống'),
            actions: [
              if (history.isNotEmpty)
                TextButton(
                  onPressed: () => _confirmClearAll(context),
                  child: const Text(
                    'Xóa hết',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: '🍽️',
                        label: 'Đã chốt',
                        value: '${history.length} bữa',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        icon: '❤️',
                        label: 'Yêu thích',
                        value: '$favoriteCount món',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        icon: '🏆',
                        label: 'Ăn nhiều nhất',
                        value: _mostPickedFoodName(),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: history.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('📅', style: TextStyle(fontSize: 48)),
                              SizedBox(height: 10),
                              Text(
                                'Chưa có lịch sử món đã ăn',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Hãy quay vòng may mắn và bấm "Chốt ăn món này!" để app ghi nhớ và tránh trùng món nhé.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppTheme.textMuted),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: history.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final entry = history[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppTheme.primary.withValues(
                                  alpha: 0.14,
                                ),
                                child: Text(
                                  entry.categoryEmoji,
                                  style: const TextStyle(fontSize: 20),
                                ),
                              ),
                              title: Text(
                                entry.foodName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              subtitle: Text(
                                '${entry.categoryName}\n${dateFmt.format(entry.pickedAt)}',
                              ),
                              isThreeLine: true,
                              trailing: IconButton(
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  color: Colors.grey.shade500,
                                ),
                                onPressed: entry.id != null
                                    ? () => controller.deleteHistoryEntry(entry.id!)
                                    : null,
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final String icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppTheme.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: AppTheme.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

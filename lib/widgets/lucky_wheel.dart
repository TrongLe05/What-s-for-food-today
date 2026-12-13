import 'dart:math';

import 'package:flutter/material.dart';

import '../models/food_models.dart';
import '../theme/app_theme.dart';

class LuckyWheel extends StatelessWidget {
  const LuckyWheel({
    super.key,
    required this.items,
    required this.rotationAngle,
    required this.isSpinning,
    required this.onSpinTap,
    required this.emojiForFood,
    this.size = 310,
  });

  final List<FoodItem> items;
  final double rotationAngle;
  final bool isSpinning;
  final VoidCallback onSpinTap;
  final String Function(FoodItem food) emojiForFood;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size + 24,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 20,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.22),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Transform.rotate(
                angle: rotationAngle,
                child: CustomPaint(
                  size: Size.square(size),
                  painter: _LuckyWheelPainter(
                    items: items,
                    emojiForFood: emojiForFood,
                  ),
                ),
              ),
            ),
          ),
          // Center Spin Button
          Positioned(
            top: 20 + (size / 2) - 38,
            child: GestureDetector(
              onTap: isSpinning ? null : onSpinTap,
              child: AnimatedScale(
                scale: isSpinning ? 0.94 : 1.0,
                duration: const Duration(milliseconds: 180),
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFF884B), AppTheme.primaryDark],
                    ),
                    border: Border.all(color: Colors.white, width: 4.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.22),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    isSpinning ? '...' : 'QUAY',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Top Pointer Needle
          Positioned(
            top: 2,
            child: CustomPaint(
              size: const Size(36, 38),
              painter: _PointerPainter(),
            ),
          ),
        ],
      ),
    );
  }
}

class _LuckyWheelPainter extends CustomPainter {
  _LuckyWheelPainter({
    required this.items,
    required this.emojiForFood,
  });

  final List<FoodItem> items;
  final String Function(FoodItem food) emojiForFood;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2;
    final wheelRadius = outerRadius - 10;

    // Outer cream/gold ring
    final ringPaint = Paint()
      ..color = const Color(0xFF2B211E)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, outerRadius, ringPaint);

    if (items.isEmpty) {
      final emptyPaint = Paint()..color = const Color(0xFFFFE5D4);
      canvas.drawCircle(center, wheelRadius, emptyPaint);
      return;
    }

    final sliceCount = items.length;
    final sliceAngle = (2 * pi) / sliceCount;
    final rect = Rect.fromCircle(center: center, radius: wheelRadius);

    for (var i = 0; i < sliceCount; i++) {
      final startAngle = -pi / 2 + (i * sliceAngle);
      final slicePaint = Paint()
        ..color = AppTheme.wheelPalette[i % AppTheme.wheelPalette.length]
        ..style = PaintingStyle.fill;

      canvas.drawArc(rect, startAngle, sliceAngle, true, slicePaint);

      // Divider line between slices
      final borderPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawArc(rect, startAngle, sliceAngle, true, borderPaint);

      // Draw dish label along the slice bisector
      final food = items[i];
      final emoji = emojiForFood(food);
      final shortName = _truncateLabel(food.name, sliceCount > 8 ? 11 : 14);
      final midAngle = startAngle + sliceAngle / 2;

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(midAngle);

      final textPainter = TextPainter(
        text: TextSpan(
          text: '$emoji $shortName',
          style: TextStyle(
            color: Colors.white,
            fontSize: sliceCount > 8 ? 11 : 12.5,
            fontWeight: FontWeight.w800,
            shadows: const [
              Shadow(
                color: Color(0x66000000),
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: wheelRadius - 56);

      textPainter.paint(
        canvas,
        Offset(46, -textPainter.height / 2),
      );
      canvas.restore();
    }

    // Decorative bulb dots along the outer rim
    const dotCount = 16;
    for (var i = 0; i < dotCount; i++) {
      final angle = (2 * pi / dotCount) * i;
      final dotCenter = Offset(
        center.dx + (outerRadius - 5) * cos(angle),
        center.dy + (outerRadius - 5) * sin(angle),
      );
      final dotPaint = Paint()
        ..color = i.isEven ? const Color(0xFFFFD166) : Colors.white;
      canvas.drawCircle(dotCenter, 2.8, dotPaint);
    }
  }

  String _truncateLabel(String text, int maxChars) {
    if (text.length <= maxChars) return text;
    return '${text.substring(0, maxChars - 1)}…';
  }

  @override
  bool shouldRepaint(covariant _LuckyWheelPainter oldDelegate) {
    return oldDelegate.items != items;
  }
}

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(size.width * 0.14, size.height * 0.22)
      ..quadraticBezierTo(size.width / 2, 0, size.width * 0.86, size.height * 0.22)
      ..close();

    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.4), 5, false);

    final fillPaint = Paint()
      ..color = const Color(0xFFE63946)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    final strokePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8;
    canvas.drawPath(path, strokePaint);

    canvas.drawCircle(
      Offset(size.width / 2, size.height * 0.32),
      4,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

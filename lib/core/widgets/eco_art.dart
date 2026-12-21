import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Рисует масштабируемую эко-иллюстрацию для главного экрана и сканера.
class EcoArt extends StatelessWidget {
  const EcoArt({super.key});
  @override
  Widget build(BuildContext context) =>
      const CustomPaint(painter: _EcoPainter(), size: Size(145, 145));
}

class _EcoPainter extends CustomPainter {
  const _EcoPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 145;
    canvas.save();
    canvas.scale(scale);
    final paint = Paint()..color = AppColors.fresh.withValues(alpha: .35);
    canvas.drawCircle(const Offset(73, 73), 67, paint);
    paint
      ..color = AppColors.lime.withValues(alpha: .35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(const Offset(73, 73), 57, paint);
    paint
      ..style = PaintingStyle.fill
      ..color = AppColors.lime;
    final leaf = Path()
      ..moveTo(65, 112)
      ..quadraticBezierTo(17, 85, 30, 38)
      ..quadraticBezierTo(74, 46, 77, 94)
      ..quadraticBezierTo(83, 50, 123, 36)
      ..quadraticBezierTo(130, 94, 71, 115)
      ..close();
    canvas.drawPath(leaf, paint);
    paint
      ..color = AppColors.forest
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawLine(const Offset(70, 113), const Offset(39, 53), paint);
    canvas.drawLine(const Offset(72, 111), const Offset(112, 52), paint);
    paint
      ..style = PaintingStyle.fill
      ..color = AppColors.coral;
    final pot = Path()
      ..moveTo(35, 111)
      ..lineTo(110, 111)
      ..lineTo(99, 137)
      ..lineTo(47, 137)
      ..close();
    canvas.drawPath(pot, paint);
    paint.color = AppColors.lime;
    for (final p in [const Offset(15, 43), const Offset(131, 101)]) {
      canvas.drawCircle(p, math.max(2, size.width / 60), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _EcoPainter oldDelegate) => false;
}

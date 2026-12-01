import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// خلفية هادية: إضاءتين ناعمتين وموجتين بطيئين جدًا.
/// اتشال الجريد والمربعات الطايرة، واتبطّأت الحركة، وبتقف لو الجهاز
/// مفعّل "تقليل الحركة".
class CinematicBackground extends StatefulWidget {
  const CinematicBackground({super.key, required this.child});

  final Widget child;

  @override
  State<CinematicBackground> createState() => _CinematicBackgroundState();
}

class _CinematicBackgroundState extends State<CinematicBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion =
      AnimationController(vsync: this, duration: const Duration(seconds: 45));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _motion.stop();
    } else if (!_motion.isAnimating) {
      _motion.repeat();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _motion,
        builder: (context, child) => CustomPaint(
          painter:
              _FieldPainter(progress: _motion.value, dark: AppColors.darkMode),
          child: child,
        ),
        child: RepaintBoundary(child: widget.child),
      );
}

class _FieldPainter extends CustomPainter {
  _FieldPainter({required this.progress, required this.dark});

  final double progress;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.background);

    // إضاءة بنفسجي من فوق
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.gold.withValues(alpha: dark ? 0.14 : 0.16),
            AppColors.gold.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(
            center: Offset(size.width * 0.5, size.height * 0.12),
            radius: size.shortestSide * 0.75)),
    );

    // إضاءة دافية (خوخي) من تحت الشمال
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.coral.withValues(alpha: dark ? 0.08 : 0.10),
            AppColors.coral.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(
            center: Offset(size.width * 0.12, size.height * 0.95),
            radius: size.shortestSide * 0.7)),
    );

    // موجتين خفاف
    final wave = Paint()..style = PaintingStyle.fill;
    for (var layer = 0; layer < 2; layer++) {
      final path = Path()..moveTo(0, size.height);
      final amplitude = 16.0 + layer * 10;
      final yBase = size.height * (0.80 + layer * 0.07);
      for (var x = 0.0; x <= size.width; x += 14) {
        final y = yBase +
            math.sin((x / size.width) * (4 + layer) +
                    progress * math.pi * 2 +
                    layer) *
                amplitude;
        path.lineTo(x, y);
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      wave.color = AppColors.gold
          .withValues(alpha: (dark ? 0.10 : 0.07) - layer * 0.02);
      canvas.drawPath(path, wave);
    }
  }

  @override
  bool shouldRepaint(covariant _FieldPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.dark != dark;
}
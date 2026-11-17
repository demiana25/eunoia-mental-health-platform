import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class CinematicBackground extends StatefulWidget {
  const CinematicBackground({super.key, required this.child});

  final Widget child;

  @override
  State<CinematicBackground> createState() => _CinematicBackgroundState();
}

class _CinematicBackgroundState extends State<CinematicBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _motion,
        builder: (context, child) => CustomPaint(
          painter: _FieldPainter(progress: _motion.value, dark: AppColors.darkMode),
          child: child,
        ),
        child: widget.child,
      );
}

class _FieldPainter extends CustomPainter {
  _FieldPainter({required this.progress, required this.dark});

  final double progress;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.background);

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [AppColors.gold.withValues(alpha: dark ? 0.18 : 0.28), Colors.transparent],
      ).createShader(Rect.fromCircle(center: Offset(size.width * 0.5, size.height * 0.38), radius: size.shortestSide * 0.55));
    canvas.drawRect(Offset.zero & size, glow);

    final grid = Paint()
      ..color = AppColors.gold.withValues(alpha: dark ? 0.045 : 0.08)
      ..strokeWidth = 1;
    const gap = 72.0;
    for (var x = 0.0; x <= size.width; x += gap) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y <= size.height; y += gap) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    for (var i = 0; i < 5; i++) {
      final phase = progress * math.pi * 2 + i * 1.3;
      final center = Offset(
        size.width * (0.18 + 0.16 * i) + math.sin(phase) * 30,
        size.height * (0.22 + (i % 3) * 0.22) + math.cos(phase) * 22,
      );
      canvas.drawCircle(
        center,
        70 + i * 28,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = AppColors.gold.withValues(alpha: dark ? 0.12 : 0.18),
      );
    }

    final drift = progress * size.width * 0.08;
    for (var i = 0; i < 16; i++) {
      final seed = i * 137.0;
      final x = (seed * 3.1 + drift * (0.4 + (i % 3) * 0.25)) % (size.width + 40) - 20;
      final y = (seed * 1.7 + math.sin(progress * math.pi * 2 + i) * 16) % size.height;
      final side = 4.0 + (i % 4);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y), width: side, height: side), const Radius.circular(1.5)),
        Paint()..color = AppColors.gold.withValues(alpha: 0.18 + (i % 5) * 0.05),
      );
    }

    final wave = Paint()..style = PaintingStyle.fill;
    for (var layer = 0; layer < 4; layer++) {
      final path = Path()..moveTo(0, size.height);
      final amplitude = 22.0 + layer * 14;
      final yBase = size.height * (0.62 + layer * 0.08);
      for (var x = 0.0; x <= size.width; x += 10) {
        final y = yBase + math.sin((x / size.width) * (5 + layer) + progress * math.pi * 2 + layer) * amplitude;
        path.lineTo(x, y);
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      wave.color = (layer.isEven ? AppColors.forest : AppColors.surface).withValues(alpha: dark ? 0.5 - layer * 0.07 : 0.28);
      canvas.drawPath(path, wave);
    }
  }

  @override
  bool shouldRepaint(covariant _FieldPainter oldDelegate) => oldDelegate.progress != progress || oldDelegate.dark != dark;
}

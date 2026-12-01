import 'dart:math' as math;

import 'package:flutter/material.dart';

/// خلفية المشهد: سما وتلال بتتغير حسب وقت اليوم.
/// الوضع الداكن = ليل بنجوم. الوضع الفاتح = فجر / نهار / غروب هادي.
/// ثابتة من غير حركة علشان تفضل مريحة.
class SkyScene extends StatelessWidget {
  const SkyScene({super.key, required this.dark, required this.hour});

  final bool dark;
  final int hour;

  int _phase() {
    if (dark) return 3;
    if (hour >= 5 && hour < 8) return 0; // فجر
    if (hour >= 8 && hour < 16) return 1; // نهار
    return 2; // غروب / مساء
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: CustomPaint(painter: _SkyPainter(_phase())),
      );
}

class _Palette {
  const _Palette(this.top, this.bottom, this.hillFar, this.hillNear, this.glow);
  final Color top, bottom, hillFar, hillNear, glow;
}

const _palettes = [
  // فجر
  _Palette(Color(0xFFFBE4D6), Color(0xFFEEE3F5), Color(0xFFE2D3EE),
      Color(0xFFD6C6E8), Color(0xFFF6C9A8)),
  // نهار
  _Palette(Color(0xFFDCEBFA), Color(0xFFF5EFF9), Color(0xFFE3E0F3),
      Color(0xFFD8D4EE), Color(0xFFFFF1B8)),
  // غروب
  _Palette(Color(0xFFF1D9DE), Color(0xFFE3D8F2), Color(0xFFD5C7E9),
      Color(0xFFC7B6E0), Color(0xFFF2B6A0)),
  // ليل
  _Palette(Color(0xFF14122A), Color(0xFF2B2650), Color(0xFF2F2A55),
      Color(0xFF38326A), Color(0xFFEDE6FF)),
];

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.phase);
  final int phase;

  @override
  void paint(Canvas canvas, Size size) {
    final pal = _palettes[phase];
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;

    // السما
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [pal.top, pal.bottom],
        ).createShader(rect),
    );

    // نجوم (بالليل بس)
    if (phase == 3) {
      final rnd = math.Random(11);
      for (var i = 0; i < 45; i++) {
        final x = rnd.nextDouble() * w;
        final y = rnd.nextDouble() * h * .55;
        final r = .7 + rnd.nextDouble() * 1.2;
        final a = .35 + rnd.nextDouble() * .5;
        canvas.drawCircle(
            Offset(x, y), r, Paint()..color = Colors.white.withValues(alpha: a));
      }
    }

    // شمس / قمر بإضاءة ناعمة
    final sun = Offset(w * .82, h * .13);
    canvas.drawCircle(
      sun,
      90,
      Paint()
        ..shader = RadialGradient(colors: [
          pal.glow.withValues(alpha: phase == 3 ? .30 : .5),
          pal.glow.withValues(alpha: 0),
        ]).createShader(Rect.fromCircle(center: sun, radius: 90)),
    );
    canvas.drawCircle(
        sun, 22, Paint()..color = pal.glow.withValues(alpha: phase == 3 ? .95 : .85));

    // تلال
    final far = Path()
      ..moveTo(0, h * .78)
      ..cubicTo(w * .25, h * .70, w * .5, h * .84, w * .75, h * .76)
      ..cubicTo(w * .88, h * .72, w * .95, h * .76, w, h * .74)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(far, Paint()..color = pal.hillFar);

    final near = Path()
      ..moveTo(0, h * .88)
      ..cubicTo(w * .3, h * .80, w * .6, h * .94, w, h * .84)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(near, Paint()..color = pal.hillNear);
  }

  @override
  bool shouldRepaint(covariant _SkyPainter old) => old.phase != phase;
}
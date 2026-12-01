import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mood_faces.dart' show motionMs;

/// الدبدوب الرفيق: وشه ووقفته بيتغيروا حسب المزاج.
/// level: 0 = ترحيب (بيلوّح)، 5 = مبسوط ... 1 = مضغوط (بيحضنك).
class CompanionBear extends StatefulWidget {
  const CompanionBear({super.key, required this.level, this.width = 220});

  final int level;
  final double width;

  @override
  State<CompanionBear> createState() => _CompanionBearState();
}

class _CompanionBearState extends State<CompanionBear>
    with TickerProviderStateMixin {
  // حركة التنفس والرمشة (5 ثواني بتتكرر)
  late final AnimationController _idle =
      AnimationController(vsync: this, duration: const Duration(seconds: 5));
  // تلويحة الترحيب (مرة واحدة)
  late final AnimationController _wave =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
  bool _reduce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = MediaQuery.of(context).disableAnimations;
    if (_reduce) {
      _idle.stop();
      _wave.value = 1;
    } else {
      if (!_idle.isAnimating) _idle.repeat();
      if (widget.level == 0 && _wave.value == 0) _wave.forward();
    }
  }

  @override
  void didUpdateWidget(covariant CompanionBear old) {
    super.didUpdateWidget(old);
    if (widget.level == 0 && old.level != 0 && !_reduce) _wave.forward(from: 0);
  }

  @override
  void dispose() {
    _idle.dispose();
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: Listenable.merge([_idle, _wave]),
        builder: (context, _) {
          final t = _idle.value;
          final breath = _reduce ? 0.0 : math.sin(t * math.pi * 2);
          final blink = !_reduce && t > .955;
          final w = _wave.value;
          final swing = (widget.level == 0 && !_reduce)
              ? math.sin(w * math.pi * 6) * .28 * (1 - w)
              : 0.0;
          return TweenAnimationBuilder<double>(
            key: ValueKey(widget.level),
            tween: Tween(begin: .93, end: 1),
            duration: motionMs(context, 380),
            curve: Curves.easeOutBack,
            builder: (context, pop, child) => Transform.scale(
              scale: pop * (1 + .014 * breath),
              alignment: Alignment.bottomCenter,
              child: child,
            ),
            child: SizedBox(
              width: widget.width,
              height: widget.width * 255 / 210,
              child: CustomPaint(
                painter: _BearPainter(
                    level: widget.level, blink: blink, swing: swing),
              ),
            ),
          );
        },
      );
}

class _BearPainter extends CustomPainter {
  const _BearPainter(
      {required this.level, required this.blink, required this.swing});

  final int level;
  final bool blink;
  final double swing;

  static const _outline = Color(0xFF59433C);
  static const _fur = Color(0xFFD69D75);
  static const _furLight = Color(0xFFE4B58F);
  static const _innerEar = Color(0xFFEEC7AA);
  static const _darkColor = Color(0xFF352922);

  void _arm(Canvas canvas, Offset pivot, double angle, Paint fill, Paint stroke,
      {bool mirror = false}) {
    canvas.save();
    if (mirror) {
      canvas.translate(204, 0);
      canvas.scale(-1, 1);
    }
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(angle);
    final r = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-8, -13, 48, 26), const Radius.circular(13));
    canvas.drawRRect(r, fill);
    canvas.drawRRect(r, stroke);
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 210, size.height / 255);

    final stroke = Paint()
      ..color = _outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = _fur;
    final light = Paint()..color = _furLight;
    final dark = Paint()..color = _darkColor;

    // ---- الودان ----
    for (final c in const [Offset(52, 56), Offset(152, 56)]) {
      canvas.drawCircle(c, 28, fill);
      canvas.drawCircle(c, 28, stroke);
      canvas.drawCircle(c.translate(0, 1), 15, Paint()..color = _innerEar);
    }

    // ---- الجسم والرجلين والبطن ----
    canvas.drawOval(const Rect.fromLTWH(48, 125, 108, 114), fill);
    canvas.drawOval(const Rect.fromLTWH(48, 125, 108, 114), stroke);
    for (final r in const [
      Rect.fromLTWH(43, 215, 58, 35),
      Rect.fromLTWH(105, 215, 58, 35),
    ]) {
      canvas.drawOval(r, fill);
      canvas.drawOval(r, stroke);
    }
    canvas.drawOval(const Rect.fromLTWH(61, 151, 82, 66), light);
    canvas.drawOval(const Rect.fromLTWH(61, 151, 82, 66), stroke);

    // ---- الدراعات (الوقفة بتتغير حسب المزاج) ----
    double rightA = 1.3, leftA = 1.3, py = 142;
    switch (level) {
      case 0: // ترحيب: دراع مرفوع بيلوّح
        rightA = -1.0 + swing;
        leftA = 1.25;
        break;
      case 5: // مبسوط: الاتنين مرفوعين
        rightA = -1.15;
        leftA = -1.15;
        break;
      case 2: // قلقان: بيقرّب دراعاته
        rightA = 2.3;
        leftA = 2.3;
        py = 150;
        break;
      case 1: // مضغوط: بيحضنك
        rightA = 2.75;
        leftA = 2.75;
        py = 152;
        break;
      default:
        break;
    }
    _arm(canvas, Offset(150, py), rightA, fill, stroke);
    _arm(canvas, Offset(150, py), leftA, fill, stroke, mirror: true);

    // ---- الراس ----
    canvas.drawOval(const Rect.fromLTWH(34, 22, 136, 125), fill);
    canvas.drawOval(const Rect.fromLTWH(34, 22, 136, 125), stroke);

    // ---- الوش ----
    final cheekAlpha = (level == 1 || level == 2) ? .4 : .72;
    final cheek = Paint()
      ..color = const Color(0xFFD98680).withValues(alpha: cheekAlpha);
    canvas.drawOval(const Rect.fromLTWH(55, 92, 22, 11), cheek);
    canvas.drawOval(const Rect.fromLTWH(126, 92, 22, 11), cheek);
    canvas.drawOval(const Rect.fromLTWH(80, 94, 44, 31), light);
    canvas.drawOval(const Rect.fromLTWH(80, 94, 44, 31), stroke);
    canvas.drawOval(const Rect.fromLTWH(95, 98, 14, 9), dark);
    canvas.drawLine(const Offset(102, 106), const Offset(102, 113), stroke);

    // العيون
    void eye(Offset c) {
      if (level == 5) {
        canvas.drawArc(Rect.fromCenter(center: c, width: 16, height: 13),
            math.pi, math.pi, false, stroke);
      } else if (level == 4) {
        canvas.drawArc(Rect.fromCenter(center: c, width: 16, height: 13), 0,
            math.pi, false, stroke);
      } else if (blink) {
        canvas.drawLine(c.translate(-6, 0), c.translate(6, 0), stroke);
      } else if (level == 1) {
        canvas.drawCircle(c, 5.4, dark);
        canvas.drawCircle(
            c.translate(-1.6, -1.9), 1.7, Paint()..color = Colors.white);
      } else {
        canvas.drawCircle(c, 4, dark);
      }
    }

    eye(const Offset(77, 83));
    eye(const Offset(127, 83));

    // الحواجب (للقلق والضغط بس)
    if (level == 2) {
      canvas.drawLine(const Offset(65, 69), const Offset(89, 62), stroke);
      canvas.drawLine(const Offset(115, 62), const Offset(139, 69), stroke);
    } else if (level == 1) {
      canvas.drawLine(const Offset(65, 72), const Offset(89, 61), stroke);
      canvas.drawLine(const Offset(115, 61), const Offset(139, 72), stroke);
    }

    // الفم
    switch (level) {
      case 5:
        final mouth = Path()
          ..moveTo(90, 113)
          ..quadraticBezierTo(102, 134, 114, 113)
          ..close();
        canvas.drawPath(mouth, Paint()..color = const Color(0xFF8A4B4B));
        canvas.drawPath(mouth, stroke);
        break;
      case 3:
        canvas.drawLine(const Offset(96, 116), const Offset(108, 116), stroke);
        break;
      case 2:
        canvas.drawPath(
            Path()
              ..moveTo(94, 119)
              ..quadraticBezierTo(102, 111, 110, 119),
            stroke);
        break;
      case 1:
        canvas.drawPath(
            Path()
              ..moveTo(93, 121)
              ..quadraticBezierTo(102, 109, 111, 121),
            stroke);
        // دمعة صغيرة
        canvas.drawOval(Rect.fromCenter(center: const Offset(66, 102), width: 6, height: 9),
            Paint()..color = const Color(0xFF9FD0EE));
        break;
      default: // 0 و 4: ابتسامة هادية
        canvas.drawArc(const Rect.fromLTWH(92, 106, 21, 13), 0, math.pi, false,
            stroke);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BearPainter old) =>
      old.level != level || old.blink != blink || old.swing != swing;
}
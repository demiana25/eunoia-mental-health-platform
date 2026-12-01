import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class EunoiaBear extends StatefulWidget {
  const EunoiaBear(
      {super.key,
      this.breathing = false,
      this.count = '4',
      this.phase = 0,
      this.phaseSeconds = 4,
      this.showBadge = true});
  final bool breathing;
  final String count;
  final int phase;
  final int phaseSeconds;
  final bool showBadge;

  @override
  State<EunoiaBear> createState() => _EunoiaBearState();
}

class _EunoiaBearState extends State<EunoiaBear>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );
  late final Animation<double> _scale = Tween<double>(begin: .92, end: 1.1)
      .animate(CurvedAnimation(parent: _breath, curve: Curves.easeInOut));

  @override
  void initState() {
    super.initState();
    if (widget.breathing) _animatePhase(resume: false);
  }

  @override
  void didUpdateWidget(covariant EunoiaBear oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.breathing && _breath.isAnimating) {
      _breath.stop();
    } else if (widget.breathing &&
        (!oldWidget.breathing || oldWidget.phase != widget.phase)) {
      _animatePhase(resume: !oldWidget.breathing);
    }
  }

  void _animatePhase({required bool resume}) {
    if (widget.phase == 1) {
      _breath.value = 1;
      _breath.stop();
      return;
    }
    final seconds = resume ? widget.phaseSeconds : (widget.phase == 0 ? 4 : 6);
    _breath.duration = Duration(seconds: seconds.clamp(1, 6));
    if (widget.phase == 0) {
      _breath.forward();
    } else {
      _breath.reverse();
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 220,
        height: 270,
        child: AnimatedBuilder(
          animation: _breath,
          builder: (context, _) => Stack(
            clipBehavior: Clip.none,
            children: [
              Align(
                alignment: Alignment.bottomCenter,
                child: Transform.scale(
                  scale: widget.breathing ? _scale.value : .98,
                  alignment: const Alignment(0, .8),
                  child: const CustomPaint(
                    size: Size(210, 255),
                    painter: _BearPainter(),
                  ),
                ),
              ),
              if (widget.showBadge)
              Positioned(
                right: 8,
                top: 18 + math.sin(_breath.value * math.pi * 2) * 4,
                child: Container(
                  width: 58,
                  height: 67,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2D279),
                    shape: BoxShape.circle,
                    border:
                        Border.all(color: const Color(0xFF6A5149), width: 2),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.gold.withValues(alpha: .28),
                          blurRadius: 20),
                    ],
                  ),
                  child: Text(widget.count,
                      style: const TextStyle(
                          color: Color(0xFF46362F),
                          fontSize: 19,
                          fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      );
}

class _BearPainter extends CustomPainter {
  const _BearPainter();

  static const _outline = Color(0xFF59433C);
  static const _fur = Color(0xFFD69D75);
  static const _furLight = Color(0xFFE4B58F);
  static const _innerEar = Color(0xFFEEC7AA);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 210, size.height / 255);
    final stroke = Paint()
      ..color = _outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final fill = Paint()..color = _fur;

    // Balloon string and paw.
    canvas.drawLine(const Offset(162, 109), const Offset(171, 72), stroke);

    // Ears and body silhouette.
    canvas.drawCircle(const Offset(52, 56), 28, fill);
    canvas.drawCircle(const Offset(152, 56), 28, fill);
    canvas.drawCircle(const Offset(52, 56), 28, stroke);
    canvas.drawCircle(const Offset(152, 56), 28, stroke);
    final earPaint = Paint()..color = _innerEar;
    canvas.drawCircle(const Offset(52, 57), 15, earPaint);
    canvas.drawCircle(const Offset(152, 57), 15, earPaint);
    canvas.drawOval(const Rect.fromLTWH(48, 125, 108, 114), fill);
    canvas.drawOval(const Rect.fromLTWH(48, 125, 108, 114), stroke);

    // Feet, legs, arms and round head.
    canvas.drawOval(const Rect.fromLTWH(43, 215, 58, 35), fill);
    canvas.drawOval(const Rect.fromLTWH(43, 215, 58, 35), stroke);
    canvas.drawOval(const Rect.fromLTWH(105, 215, 58, 35), fill);
    canvas.drawOval(const Rect.fromLTWH(105, 215, 58, 35), stroke);
    canvas.drawOval(const Rect.fromLTWH(132, 121, 42, 26), fill);
    canvas.drawOval(const Rect.fromLTWH(132, 121, 42, 26), stroke);
    canvas.drawOval(const Rect.fromLTWH(34, 22, 136, 125), fill);
    canvas.drawOval(const Rect.fromLTWH(34, 22, 136, 125), stroke);

    // Face, cheeks, muzzle and belly.
    final dark = Paint()..color = const Color(0xFF352922);
    canvas.drawCircle(const Offset(77, 83), 4, dark);
    canvas.drawCircle(const Offset(127, 83), 4, dark);
    final cheek = Paint()
      ..color = const Color(0xFFD98680).withValues(alpha: .72);
    canvas.drawOval(const Rect.fromLTWH(55, 92, 22, 11), cheek);
    canvas.drawOval(const Rect.fromLTWH(126, 92, 22, 11), cheek);
    canvas.drawOval(
        const Rect.fromLTWH(80, 94, 44, 31), Paint()..color = _furLight);
    canvas.drawOval(const Rect.fromLTWH(80, 94, 44, 31), stroke);
    canvas.drawOval(const Rect.fromLTWH(95, 98, 14, 9), dark);
    canvas.drawLine(const Offset(102, 106), const Offset(102, 115), stroke);
    canvas.drawArc(
        const Rect.fromLTWH(94, 106, 17, 11), 0, math.pi, false, stroke);
    canvas.drawOval(
        const Rect.fromLTWH(61, 151, 82, 66), Paint()..color = _furLight);
    canvas.drawOval(const Rect.fromLTWH(61, 151, 82, 66), stroke);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BearPainter oldDelegate) => false;
}
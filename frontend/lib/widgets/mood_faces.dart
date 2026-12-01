import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// level: 5 = أحسن إحساس ... 1 = أصعب إحساس.
/// الأسماء هي نفسها المتخزنة قبل كده، فالبيانات القديمة شغالة.
class MoodOption {
  const MoodOption(this.label, this.level);
  final String label;
  final int level;
}

const kMoodOptions = [
  MoodOption('مبسوط', 5),
  MoodOption('رايق', 4),
  MoodOption('متوازن', 3),
  MoodOption('قلقان', 2),
  MoodOption('مضغوط', 1),
];

/// بيرجع Duration.zero لو الجهاز مفعّل "تقليل الحركة".
Duration motionMs(BuildContext context, int ms) =>
    MediaQuery.of(context).disableAnimations
        ? Duration.zero
        : Duration(milliseconds: ms);

class MoodFace extends StatelessWidget {
  const MoodFace({
    super.key,
    required this.option,
    required this.size,
    required this.selected,
    required this.dimmed,
    required this.onTap,
  });

  final MoodOption option;
  final double size;
  final bool selected, dimmed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.moodColor(option.label);
    return Semantics(
      button: true,
      selected: selected,
      label: option.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: AnimatedOpacity(
            duration: motionMs(context, 300),
            opacity: dimmed ? .62 : 1,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  scale: selected ? 1.14 : 1,
                  duration: motionMs(context, 320),
                  curve: Curves.easeOutBack,
                  child: AnimatedContainer(
                    duration: motionMs(context, 320),
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? AppColors.cream.withValues(alpha: .5)
                            : Colors.transparent,
                        width: 2.5,
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                  color: color.withValues(alpha: .55),
                                  blurRadius: 22,
                                  spreadRadius: 1)
                            ]
                          : const [],
                    ),
                    child: CustomPaint(
                      painter: MoodFacePainter(
                        level: option.level,
                        fill: color,
                        ink: const Color(0xFF3A2E45),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedDefaultTextStyle(
                  duration: motionMs(context, 250),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                    color: selected
                        ? AppColors.cream
                        : AppColors.cream.withValues(alpha: .78),
                  ),
                  child: Text(option.label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MoodFacePainter extends CustomPainter {
  const MoodFacePainter(
      {required this.level, required this.fill, required this.ink});

  final int level;
  final Color fill, ink;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    Offset p(double x, double y) => Offset(x * s, y * s);

    canvas.drawCircle(p(.5, .5), s / 2, Paint()..color = fill);

    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * .05
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final dot = Paint()..color = ink;
    final cheek = Paint()
      ..color = const Color(0xFFE88FA0).withValues(alpha: .35);

    final eyeL = p(.34, .42), eyeR = p(.66, .42);
    Rect eyeRect(Offset c) =>
        Rect.fromCenter(center: c, width: s * .17, height: s * .14);

    switch (level) {
      case 5:
        canvas.drawArc(eyeRect(eyeL), math.pi, math.pi, false, line);
        canvas.drawArc(eyeRect(eyeR), math.pi, math.pi, false, line);
        canvas.drawPath(
            Path()
              ..moveTo(s * .30, s * .58)
              ..quadraticBezierTo(s * .5, s * .84, s * .70, s * .58),
            line);
        canvas.drawCircle(p(.20, .58), s * .07, cheek);
        canvas.drawCircle(p(.80, .58), s * .07, cheek);
        break;
      case 4:
        canvas.drawArc(eyeRect(eyeL), 0, math.pi, false, line);
        canvas.drawArc(eyeRect(eyeR), 0, math.pi, false, line);
        canvas.drawPath(
            Path()
              ..moveTo(s * .38, s * .62)
              ..quadraticBezierTo(s * .5, s * .72, s * .62, s * .62),
            line);
        canvas.drawCircle(p(.22, .58), s * .06, cheek);
        canvas.drawCircle(p(.78, .58), s * .06, cheek);
        break;
      case 3:
        canvas.drawCircle(eyeL, s * .042, dot);
        canvas.drawCircle(eyeR, s * .042, dot);
        canvas.drawLine(p(.38, .64), p(.62, .64), line);
        break;
      case 2:
        canvas.drawCircle(eyeL, s * .042, dot);
        canvas.drawCircle(eyeR, s * .042, dot);
        canvas.drawLine(p(.24, .33), p(.41, .27), line);
        canvas.drawLine(p(.59, .27), p(.76, .33), line);
        canvas.drawPath(
            Path()
              ..moveTo(s * .38, s * .68)
              ..quadraticBezierTo(s * .5, s * .60, s * .62, s * .68),
            line);
        break;
      default:
        canvas.drawPath(
            Path()
              ..moveTo(s * .27, s * .35)
              ..lineTo(s * .40, s * .43)
              ..lineTo(s * .27, s * .51),
            line);
        canvas.drawPath(
            Path()
              ..moveTo(s * .73, s * .35)
              ..lineTo(s * .60, s * .43)
              ..lineTo(s * .73, s * .51),
            line);
        canvas.drawPath(
            Path()
              ..moveTo(s * .34, s * .67)
              ..quadraticBezierTo(s * .42, s * .59, s * .50, s * .67)
              ..quadraticBezierTo(s * .58, s * .75, s * .66, s * .67),
            line);
    }
  }

  @override
  bool shouldRepaint(covariant MoodFacePainter old) =>
      old.level != level || old.fill != fill || old.ink != ink;
}
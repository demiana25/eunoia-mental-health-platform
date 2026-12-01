import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/eunoia_store.dart';
import '../data/mood_logic.dart';
import '../theme/app_theme.dart';
import 'app_scaffold.dart' show AppCard;
import 'mood_faces.dart' show kMoodOptions, motionMs;

const _dayNames = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

int _daysBetween(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day)
        .difference(DateTime.utc(a.year, a.month, a.day))
        .inDays;

Widget _line(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: TextStyle(
                    color: AppColors.cream, fontSize: 14.5, height: 1.6)),
          ),
        ],
      ),
    );

// ======================================================================
// الحديقة: كل يوم سجّلت فيه إحساسك بيطلع فيه زهرة بلون الإحساس
// ======================================================================

class MoodGarden extends StatelessWidget {
  MoodGarden({super.key});

  final store = EunoiaStore.instance;

  @override
  Widget build(BuildContext context) {
    final days = MoodLogic.byDay(store);
    final today = DateUtils.dateOnly(DateTime.now());
    final cells = [
      for (var i = 27; i >= 0; i--)
        DateTime(today.year, today.month, today.day - i)
    ];
    final logged = cells.where(days.containsKey).length;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('حديقتك',
              textAlign: TextAlign.start,
              style: TextStyle(
                  color: AppColors.gold,
                  fontSize: 22,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('كل يوم تسجّل فيه إحساسك بتطلع فيه زهرة. آخر 28 يوم.',
              style: TextStyle(color: AppColors.muted, height: 1.6)),
          const SizedBox(height: 16),
          LayoutBuilder(builder: (context, box) {
            const gap = 8.0;
            final size =
                ((box.maxWidth - gap * 6) / 7).clamp(28.0, 52.0).toDouble();
            return Center(
              child: SizedBox(
                width: size * 7 + gap * 6,
                child: Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (var i = 0; i < cells.length; i++)
                      _cell(context, cells[i], days[cells[i]], size, i,
                          cells[i] == today),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 6,
            children: [
              for (final o in kMoodOptions)
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.moodColor(o.label)),
                  ),
                  const SizedBox(width: 5),
                  Text(o.label,
                      style: TextStyle(color: AppColors.muted, fontSize: 12.5)),
                ]),
            ],
          ),
          ..._insights(days, today, logged),
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, DateTime d, Map<String, dynamic>? m,
      double size, int i, bool isToday) {
    final label = m?['label']?.toString();
    final level = m == null ? null : MoodLogic.levelOf(m);
    final tags = m == null ? <String>[] : MoodLogic.tagsOf(m);
    final msg = StringBuffer('${_dayNames[d.weekday - 1]} ${d.day}/${d.month}');
    if (label != null) msg.write(' · $label');
    if (tags.isNotEmpty) msg.write('\n${tags.join('، ')}');

    // عدد البتلات بيختلف حسب الإحساس علشان اللون مايكونش هو الدليل الوحيد
    const petalsByLevel = {5: 8, 4: 7, 3: 6, 2: 5, 1: 4};
    Widget flower = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FlowerPainter(
          color: label == null ? null : AppColors.moodColor(label),
          petals: petalsByLevel[level] ?? 6,
          today: isToday,
          border: AppColors.border,
          ink: AppColors.cream,
        ),
      ),
    );
    if (label != null) {
      flower = TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: motionMs(context, 350 + i * 20),
        curve: Curves.easeOutBack,
        builder: (c, v, child) => Opacity(
          opacity: v.clamp(0.0, 1.0).toDouble(),
          child: Transform.scale(scale: v, child: child),
        ),
        child: flower,
      );
    }
    return Tooltip(
      message: msg.toString(),
      triggerMode: TooltipTriggerMode.tap,
      child: flower,
    );
  }

  List<Widget> _insights(
      Map<DateTime, Map<String, dynamic>> days, DateTime today, int logged) {
    if (logged == 0) {
      return [
        const SizedBox(height: 12),
        _line(Icons.eco_outlined,
            'لما تسجّل إحساسك من الرئيسية، هتطلع أول زهرة هنا.'),
      ];
    }

    final out = <Widget>[
      const SizedBox(height: 6),
      _line(Icons.eco_outlined, '$logged يوم من آخر 28 يوم.'),
    ];

    // أكتر إحساس + أكتر سبب في آخر 28 يوم
    final labelCounts = <String, int>{};
    final tagCounts = <String, int>{};
    final recent = <int>[];
    final previous = <int>[];
    for (var i = 0; i < 28; i++) {
      final e = days[DateTime(today.year, today.month, today.day - i)];
      if (e == null) continue;
      final label = e['label']?.toString();
      if (label != null) labelCounts[label] = (labelCounts[label] ?? 0) + 1;
      for (final t in MoodLogic.tagsOf(e)) {
        tagCounts[t] = (tagCounts[t] ?? 0) + 1;
      }
      final l = MoodLogic.levelOf(e);
      if (l != null) {
        if (i < 7) {
          recent.add(l);
        } else if (i < 14) {
          previous.add(l);
        }
      }
    }

    if (logged >= 3 && labelCounts.isNotEmpty) {
      final top =
          labelCounts.entries.reduce((a, b) => a.value >= b.value ? a : b);
      out.add(_line(Icons.mood_rounded, 'أكتر إحساس ظهر: ${top.key}.'));
    }

    if (recent.length >= 2 && previous.length >= 2) {
      double avg(List<int> v) => v.reduce((a, b) => a + b) / v.length;
      final diff = avg(recent) - avg(previous);
      if (diff >= .5) {
        out.add(_line(Icons.wb_sunny_outlined,
            'الأسبوع ده كان أهدى شوية من اللي قبله.'));
      } else if (diff <= -.5) {
        out.add(_line(Icons.favorite_border,
            'الأسبوع ده كان أتقل شوية من اللي قبله. ده طبيعي، والمهم تفضل رحيم بنفسك.'));
      }
    }

    if (tagCounts.isNotEmpty) {
      final top = tagCounts.entries.reduce((a, b) => a.value >= b.value ? a : b);
      if (top.value >= 2) {
        out.add(_line(Icons.sell_outlined,
            'أكتر حاجة اتكررت كسبب: ${top.key} (${top.value} مرات).'));
      }
    }
    return out;
  }
}

class _FlowerPainter extends CustomPainter {
  const _FlowerPainter({
    required this.color,
    required this.petals,
    required this.today,
    required this.border,
    required this.ink,
  });

  final Color? color;
  final int petals;
  final bool today;
  final Color border, ink;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final c = Offset(size.width / 2, size.height / 2);
    final ringPaint = Paint()
      ..color = ink.withValues(alpha: .35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    // يوم مفيهوش تسجيل: نقطة صغيرة (بذرة)
    if (color == null) {
      canvas.drawCircle(c, s * .11, Paint()..color = border);
      if (today) canvas.drawCircle(c, s * .36, ringPaint);
      return;
    }

    final petalR = s * (petals >= 7 ? .15 : .18);
    final ring = s * .24;
    final fill = Paint()..color = color!;
    final edge = Paint()
      ..color = ink.withValues(alpha: .25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < petals; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / petals;
      final p = c + Offset(math.cos(a), math.sin(a)) * ring;
      canvas.drawCircle(p, petalR, fill);
      canvas.drawCircle(p, petalR, edge);
    }
    canvas.drawCircle(c, s * .13, Paint()..color = const Color(0xFFFFF0B8));
    canvas.drawCircle(c, s * .13, edge);
    if (today) canvas.drawCircle(c, s * .47, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _FlowerPainter old) =>
      old.color != color ||
      old.petals != petals ||
      old.today != today ||
      old.border != border ||
      old.ink != ink;
}

// ======================================================================
// آخر نشاطك
// ======================================================================

class _Item {
  const _Item(this.date, this.icon, this.title);
  final DateTime date;
  final IconData icon;
  final String title;
}

class RecentActivityCard extends StatelessWidget {
  RecentActivityCard({super.key});

  final store = EunoiaStore.instance;

  String _cut(String s, int n) {
    final line = s.split('\n').first.trim();
    return line.length > n ? '${line.substring(0, n)}...' : line;
  }

  String _when(DateTime d) {
    final n = _daysBetween(DateUtils.dateOnly(d), DateUtils.dateOnly(DateTime.now()));
    if (n <= 0) return 'النهارده';
    if (n == 1) return 'امبارح';
    if (n == 2) return 'من يومين';
    if (n <= 10) return 'من $n أيام';
    return 'من $n يوم';
  }

  List<_Item> _items() {
    final out = <_Item>[];
    for (final m in store.moods) {
      final d = DateTime.tryParse(m['date']?.toString() ?? '');
      if (d != null) {
        out.add(_Item(d, Icons.mood_rounded, 'تسجيل إحساس · ${m['label']}'));
      }
    }
    for (final e in store.entries) {
      final d = DateTime.tryParse(e['date']?.toString() ?? '');
      if (d == null) continue;
      final text = (e['text'] ?? '').toString();
      switch (e['kind']) {
        case 'gratitude':
          out.add(_Item(d, Icons.favorite_border, 'لحظة امتنان · ${_cut(text, 28)}'));
          break;
        case 'problem':
          out.add(_Item(d, Icons.extension_rounded,
              'مشكلة جديدة · ${_cut(text.replaceFirst('المشكلة:', ''), 28)}'));
          break;
        case 'update':
          out.add(_Item(d, Icons.trending_up_rounded, 'تحديث على مشكلة'));
          break;
        default:
          out.add(_Item(d, Icons.edit_note_rounded, 'يومية جديدة'));
      }
    }
    for (final s in store.chatSessions) {
      final d = DateTime.tryParse(s['createdAt'] ?? '');
      if (d != null) out.add(_Item(d, Icons.chat_bubble_outline_rounded, 'جلسة احكي'));
    }
    for (final a in store.assessments) {
      final d = DateTime.tryParse(a['date']?.toString() ?? '');
      if (d != null) out.add(_Item(d, Icons.insights_outlined, 'متابعة اختيارية'));
    }
    out.sort((a, b) => b.date.compareTo(a.date));
    return out.take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('آخر نشاطك',
              style: TextStyle(
                  color: AppColors.gold,
                  fontSize: 22,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          if (items.isEmpty)
            Text('لما تبدأ تستخدم المساحة، هتلاقي آخر خطواتك هنا.',
                style: TextStyle(color: AppColors.muted, height: 1.6))
          else
            for (final it in items)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle, color: AppColors.rail),
                      child: Icon(it.icon, size: 19, color: AppColors.gold),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(it.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: AppColors.cream,
                                  fontWeight: FontWeight.w600)),
                          Text(_when(it.date),
                              style: TextStyle(
                                  color: AppColors.muted, fontSize: 12.5)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
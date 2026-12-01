import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'eunoia_store.dart';
import 'mood_logic.dart';
import 'problem_logic.dart';

/// بيحدد الشاشة اللي الاقتراح بيودّي لها.
enum RecAction { breathe, relax, talk, journal, newProblem, safety, checkin, problemChat }

class Recommendation {
  const Recommendation({
    required this.id,
    required this.title,
    required this.reason,
    required this.cta,
    required this.action,
    required this.icon,
    required this.accentLabel,
    this.payload = '',
  });

  final String id, title, reason, cta;
  final RecAction action;
  final IconData icon;

  /// اسم مزاج بنستعمله بس لاختيار لون الكارت.
  final String accentLabel;

  /// بيانات إضافية (مثلًا رقم المشكلة للمتابعة).
  final String payload;
}

/// محرك توصيات بقواعد بسيطة وواضحة، بيشتغل على بيانات الجهاز بس.
/// بيرجّع اقتراح واحد (أو null)، وكل اقتراح معاه "السبب".
/// الترتيب = الأولوية: الأمان الأول، وبعدها المزاج، وبعدها باقي العوامل.
class RecommendationEngine {
  RecommendationEngine._();

  static const _dismissKey = 'eunoia-rec-dismissed';

  static DateTime _shift(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  static int _daysBetween(DateTime a, DateTime b) =>
      DateTime.utc(b.year, b.month, b.day)
          .difference(DateTime.utc(a.year, a.month, a.day))
          .inDays;

  /// [includeMoodNow] = false بيستبعد القواعد المبنية على مزاج اللحظة
  /// (لأن الرد الفوري عليه بيظهر جنب الدبدوب خلاص).
  static Recommendation? pick(
    EunoiaStore store, {
    required Set<String> dismissed,
    DateTime? now,
    bool includeMoodNow = true,
  }) {
    final t = now ?? DateTime.now();
    final today = DateUtils.dateOnly(t);
    final days = MoodLogic.byDay(store);
    final todayEntry = days[today];
    final todayLevel =
        todayEntry == null ? null : MoodLogic.levelOf(todayEntry);
    final todayLabel = todayEntry?['label']?.toString();

    bool ok(String id) => !dismissed.contains(id);

    // 1) أيام تقيلة ورا بعض → نفكّره بالناس اللي حواليه (مش تشخيص)
    final startDay = todayEntry != null ? today : _shift(today, -1);
    var streak = 0;
    for (var i = 0; i < 14; i++) {
      final e = days[_shift(startDay, -i)];
      final l = e == null ? null : MoodLogic.levelOf(e);
      if (l != null && l <= 2) {
        streak++;
      } else {
        break;
      }
    }
    if (streak >= 3 && ok('low-streak')) {
      return const Recommendation(
        id: 'low-streak',
        title: 'تحب نفتح خطة الأمان ونشوف مين تقدر تكلمه؟',
        reason: 'آخر كام يوم كانوا تقال عليك.',
        cta: 'افتح خطة الأمان',
        action: RecAction.safety,
        icon: Icons.volunteer_activism_rounded,
        accentLabel: 'قلقان',
      );
    }

    // 2) مزاج النهارده صعب
    if (includeMoodNow && todayLevel != null && todayLevel <= 2) {
      if (todayLabel == 'مضغوط' && ok('low-today')) {
        return const Recommendation(
          id: 'low-today',
          title: 'تمرين صغير يخفف التوتر',
          reason: 'علشان إحساسك النهارده مضغوط.',
          cta: 'أخفف التوتر',
          action: RecAction.relax,
          icon: Icons.self_improvement_rounded,
          accentLabel: 'مضغوط',
        );
      }
      if (todayLabel == 'قلقان' && ok('low-today')) {
        return const Recommendation(
          id: 'low-today',
          title: 'دقيقة تنفّس بإيقاع هادي',
          reason: 'علشان إحساسك النهارده قلقان.',
          cta: 'ناخد نفس سوا',
          action: RecAction.breathe,
          icon: Icons.air_rounded,
          accentLabel: 'قلقان',
        );
      }
    }

    // 3) متابعة مشكلة مستحقة اليوم، أو مشكلة لسه من غير خطوات
    for (final p in store.problemPlans) {
      if (ProblemLogic.isResolved(p)) continue;
      final pid = (p['id'] ?? '').toString();
      var title = (p['title'] ?? '').toString();
      if (title.length > 36) title = '${title.substring(0, 36)}...';

      final cid = 'checkin-$pid';
      if (ProblemLogic.isCheckinDue(p, t) && ok(cid)) {
        final step = ProblemLogic.currentStep(p);
        return Recommendation(
          id: cid,
          title: 'متابعة «$title»',
          reason: 'كنا متفقين على خطوة: «${step?['text'] ?? ''}».',
          cta: 'نتابع دلوقتي',
          action: RecAction.checkin,
          icon: Icons.event_available_rounded,
          accentLabel: 'رايق',
          payload: pid,
        );
      }

      final sid = 'steps-$pid';
      if (ProblemLogic.needsSteps(p) && ok(sid)) {
        return Recommendation(
          id: sid,
          title: 'نفكّر في خطوات صغيرة لـ«$title»؟',
          reason: 'سجّلتها في يومياتك ولسه من غير خطة.',
          cta: 'يلا نفكر',
          action: RecAction.problemChat,
          icon: Icons.extension_rounded,
          accentLabel: 'قلقان',
          payload: pid,
        );
      }
    }

    // أسباب اتكررت في آخر 7 أيام
    final tagCounts = <String, int>{};
    for (var i = 0; i < 7; i++) {
      final e = days[_shift(today, -i)];
      if (e == null) continue;
      for (final tag in MoodLogic.tagsOf(e)) {
        tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
      }
    }

    // 4) النوم
    if ((tagCounts['نوم'] ?? 0) >= 3 && ok('sleep')) {
      return const Recommendation(
        id: 'sleep',
        title: 'تمرين تهدئة قبل النوم',
        reason: 'النوم اتكرر كسبب في الأسبوع ده.',
        cta: 'نبدأ تنفّس هادي',
        action: RecAction.breathe,
        icon: Icons.bedtime_outlined,
        accentLabel: 'رايق',
      );
    }

    // 5) الدراسة أو الشغل
    if (((tagCounts['دراسة'] ?? 0) + (tagCounts['شغل'] ?? 0)) >= 3 &&
        ok('work-break')) {
      return const Recommendation(
        id: 'work-break',
        title: 'استراحة قصيرة بين الشغل أو المذاكرة',
        reason: 'الدراسة أو الشغل اتكرروا كسبب في الأسبوع ده.',
        cta: 'أخفف التوتر',
        action: RecAction.relax,
        icon: Icons.self_improvement_rounded,
        accentLabel: 'مضغوط',
      );
    }

    // 6) غياب 3 أيام أو أكتر → ترحيب من غير لوم
    if (days.isNotEmpty) {
      final last = days.keys.reduce((a, b) => a.isAfter(b) ? a : b);
      if (_daysBetween(last, today) >= 3 && ok('welcome-back')) {
        return const Recommendation(
          id: 'welcome-back',
          title: 'حمد لله على السلامة. تحب تطمّن على نفسك؟',
          reason: 'من غير أي التزام، حتى لو دقيقة.',
          cta: 'عايز أتكلم',
          action: RecAction.talk,
          icon: Icons.waving_hand_rounded,
          accentLabel: 'متوازن',
        );
      }
    }

    // 7) الوقت متأخر
    if ((t.hour >= 22 || t.hour < 5) && ok('night')) {
      return const Recommendation(
        id: 'night',
        title: 'تمرين تهدئة قبل النوم',
        reason: 'الوقت متأخر، والجسم محتاج يهدى.',
        cta: 'نبدأ تنفّس هادي',
        action: RecAction.breathe,
        icon: Icons.bedtime_outlined,
        accentLabel: 'رايق',
      );
    }

    // 8) إحساس حلو ولسه مفيش لحظة امتنان النهارده
    if (includeMoodNow && todayLevel != null && todayLevel >= 4) {
      final hasGratitudeToday = store.entries.any((e) {
        if (e['kind'] != 'gratitude') return false;
        final d = DateTime.tryParse(e['date']?.toString() ?? '');
        return d != null && DateUtils.isSameDay(d, today);
      });
      if (!hasGratitudeToday && ok('gratitude')) {
        return const Recommendation(
          id: 'gratitude',
          title: 'سجّل لحظة امتنان صغيرة',
          reason: 'إحساسك النهارده حلو، خلّيه يتسجل.',
          cta: 'افتح اليوميات',
          action: RecAction.journal,
          icon: Icons.favorite_border,
          accentLabel: 'مبسوط',
        );
      }
    }

    return null;
  }

  // ---------- "مش دلوقتي": بتتحفظ لباقي اليوم بس ----------

  static String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  static Future<Set<String>> loadDismissed() async {
    final prefs = await SharedPreferences.getInstance();
    final prefix = '${_dayKey(DateTime.now())}|';
    return (prefs.getStringList(_dismissKey) ?? const <String>[])
        .where((e) => e.startsWith(prefix))
        .map((e) => e.substring(prefix.length))
        .toSet();
  }

  static Future<void> dismiss(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final prefix = '${_dayKey(DateTime.now())}|';
    final list = (prefs.getStringList(_dismissKey) ?? const <String>[])
        .where((e) => e.startsWith(prefix))
        .toList();
    if (!list.contains('$prefix$id')) list.add('$prefix$id');
    await prefs.setStringList(_dismissKey, list);
  }
}
import 'package:flutter/material.dart';

import 'daily_messages.dart';
import 'eunoia_store.dart';

/// منطق المزاج (التخزين، القراءة، واختيار الرسالة) في مكان واحد.
class MoodLogic {
  MoodLogic._();

  static const labelLevels = {
    'مبسوط': 5,
    'رايق': 4,
    'متوازن': 3,
    'قلقان': 2,
    'مضغوط': 1,
  };

  /// مستوى المزاج (5 أحسن ... 1 أصعب). بيشتغل مع التسجيلات القديمة اللي
  /// مفيهاش level عن طريق الاسم.
  static int? levelOf(Map<String, dynamic> m) {
    final l = m['level'];
    if (l is num) return l.toInt();
    return labelLevels[m['label']?.toString()];
  }

  static List<String> tagsOf(Map<String, dynamic> m) =>
      ((m['tags'] as List?) ?? const []).map((t) => t.toString()).toList();

  /// آخر تسجيل في كل يوم (المفتاح = اليوم من غير ساعة).
  static Map<DateTime, Map<String, dynamic>> byDay(EunoiaStore store) {
    final out = <DateTime, Map<String, dynamic>>{};
    for (final m in store.moods) {
      final d = DateTime.tryParse(m['date']?.toString() ?? '');
      if (d == null) continue;
      final day = DateUtils.dateOnly(d);
      final prev = out[day];
      final prevDate = prev == null
          ? null
          : DateTime.tryParse(prev['date']?.toString() ?? '');
      if (prev == null || prevDate == null || prevDate.isBefore(d)) {
        out[day] = m;
      }
    }
    return out;
  }

  /// تسجيل مزاج النهارده (أو null لو لسه).
  static Map<String, dynamic>? todayEntry(EunoiaStore store) =>
      byDay(store)[DateUtils.dateOnly(DateTime.now())];

  /// بيحفظ مزاج النهارده (تسجيل واحد في اليوم، والأحدث بيحل محل القديم).
  static Future<void> save(EunoiaStore store, String label, int level) async {
    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    store.moods.removeWhere((entry) {
      final d = DateTime.tryParse(entry['date']?.toString() ?? '');
      return d != null && DateUtils.isSameDay(d, today);
    });
    store.moods.add({
      'label': label,
      'level': level,
      'date': now.toIso8601String(),
      'tags': <String>[],
    });
    await store.save();
  }

  static Future<void> saveTags(EunoiaStore store, Set<String> tags) async {
    final entry = todayEntry(store);
    if (entry == null) return;
    entry['tags'] = tags.toList();
    await store.save();
  }

  /// الرسالة المناسبة للمزاج، ثابتة طول اليوم، و[shuffle] بيغيّرها.
  static int messageIndex(String label, int shuffle) {
    final day = DateUtils.dateOnly(DateTime.now())
        .difference(DateTime(2024, 1, 1))
        .inDays;
    final int start, count;
    if (label == 'مبسوط' || label == 'رايق') {
      start = upliftingDailyMessageStart;
      count = supportiveDailyMessageStart - upliftingDailyMessageStart;
    } else if (label == 'متوازن') {
      start = 0;
      count = upliftingDailyMessageStart;
    } else {
      start = supportiveDailyMessageStart;
      count = dailyMessages.length - supportiveDailyMessageStart;
    }
    return start + ((day + shuffle) % count);
  }
}
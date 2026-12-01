import 'eunoia_store.dart';

/// منطق "رحلة المشكلة": خطوات صغيرة + متابعة يومية + تقدم محسوب من الخطوات.
/// شغال فوق نفس Map بتاع المشكلة في store.problemPlans، فالبيانات القديمة
/// (من غير steps/checkins) بتتكمّل تلقائيًا بـ ensure().
class ProblemLogic {
  ProblemLogic._();

  static const answerLabels = {
    'done': 'عملتها',
    'partial': 'عملت جزء منها',
    'notyet': 'لسه',
    'stuck': 'محتاج مساعدة فيها',
  };

  static DateTime _nextMorning(DateTime now) =>
      DateTime(now.year, now.month, now.day + 1, 9);

  // ---------------- إنشاء وتجهيز ----------------

  static Map<String, dynamic> create({
    required String title,
    required List<String> answers,
  }) {
    final now = DateTime.now();
    return {
      'id': now.microsecondsSinceEpoch.toString(),
      'title': title,
      'answers': answers,
      'createdAt': now.toIso8601String(),
      'dueAt': now.add(const Duration(days: 7)).toIso8601String(),
      'progress': 0,
      'status': 'active',
      'updates': <Map<String, dynamic>>[],
      'steps': <Map<String, dynamic>>[],
      'checkins': <Map<String, dynamic>>[],
      'nextCheckinAt': _nextMorning(now).toIso8601String(),
    };
  }

  /// بيكمّل الحقول الناقصة في المشاكل القديمة.
  static void ensure(Map<String, dynamic> p) {
    if (p['steps'] is! List) p['steps'] = <Map<String, dynamic>>[];
    if (p['checkins'] is! List) p['checkins'] = <Map<String, dynamic>>[];
    if (p['updates'] is! List) p['updates'] = <Map<String, dynamic>>[];
    p['status'] ??= 'active';
    p['nextCheckinAt'] ??= _nextMorning(DateTime.now()).toIso8601String();
  }

  static List<Map<String, dynamic>> steps(Map<String, dynamic> p) {
    ensure(p);
    return (p['steps'] as List).cast<Map<String, dynamic>>();
  }

  static List<Map<String, dynamic>> checkins(Map<String, dynamic> p) {
    ensure(p);
    return (p['checkins'] as List).cast<Map<String, dynamic>>();
  }

  static List<Map<String, dynamic>> updates(Map<String, dynamic> p) {
    ensure(p);
    return (p['updates'] as List).cast<Map<String, dynamic>>();
  }

  static Map<String, dynamic>? lastCheckin(Map<String, dynamic> p) {
    final c = checkins(p);
    return c.isEmpty ? null : c.last;
  }

  static Map<String, dynamic>? findById(EunoiaStore store, String id) {
    for (final p in store.problemPlans) {
      if (p['id']?.toString() == id) return p;
    }
    return null;
  }

  static bool isResolved(Map<String, dynamic> p) => p['status'] == 'resolved';

  // ---------------- الخطوات والتقدم ----------------

  static int progressOf(Map<String, dynamic> p) {
    if (isResolved(p)) return 100;
    final s = steps(p);
    if (s.isEmpty) return ((p['progress'] as num?)?.toInt() ?? 0).clamp(0, 95);
    final done = s.where((e) => e['status'] == 'done').length;
    return (done * 100 / s.length).round().clamp(0, 95);
  }

  static void syncProgress(Map<String, dynamic> p) =>
      p['progress'] = progressOf(p);

  static void addUpdate(Map<String, dynamic> p, String text) =>
      updates(p).add({'date': DateTime.now().toIso8601String(), 'text': text});

  static int addSteps(Map<String, dynamic> p, List<String> texts) {
    final list = steps(p);
    var added = 0;
    for (final raw in texts) {
      final t = raw.trim();
      if (t.isEmpty || list.any((s) => s['text'] == t)) continue;
      list.add({
        'id': '${DateTime.now().microsecondsSinceEpoch}$added',
        'text': t,
        'status': 'todo',
        'createdAt': DateTime.now().toIso8601String(),
      });
      added++;
    }
    syncProgress(p);
    return added;
  }

  static void toggleStep(Map<String, dynamic> p, String id) {
    for (final s in steps(p)) {
      if (s['id'] != id) continue;
      if (s['status'] == 'done') {
        s['status'] = 'todo';
        s.remove('doneAt');
      } else {
        s['status'] = 'done';
        s['doneAt'] = DateTime.now().toIso8601String();
        addUpdate(p, 'خلّصت: ${s['text']}');
      }
    }
    syncProgress(p);
  }

  static void removeStep(Map<String, dynamic> p, String id) {
    steps(p).removeWhere((s) => s['id'] == id);
    syncProgress(p);
  }

  /// أول خطوة لسه ما خلصتش.
  static Map<String, dynamic>? currentStep(Map<String, dynamic> p) {
    for (final s in steps(p)) {
      if (s['status'] != 'done') return s;
    }
    return null;
  }

  // ---------------- المتابعة اليومية ----------------

  static DateTime? nextCheckinAt(Map<String, dynamic> p) =>
      DateTime.tryParse(p['nextCheckinAt']?.toString() ?? '');

  /// المتابعة مستحقة: المشكلة شغالة، فيها خطوة لسه، وميعادها جه.
  static bool isCheckinDue(Map<String, dynamic> p, [DateTime? now]) {
    if (isResolved(p) || currentStep(p) == null) return false;
    final n = nextCheckinAt(p);
    return n != null && !n.isAfter(now ?? DateTime.now());
  }

  static bool needsSteps(Map<String, dynamic> p) =>
      !isResolved(p) && steps(p).isEmpty;

  static Map<String, dynamic>? dueProblem(EunoiaStore store, [DateTime? now]) {
    for (final p in store.problemPlans) {
      if (isCheckinDue(p, now)) return p;
    }
    return null;
  }

  /// سؤال المتابعة بيتغير حسب آخر إجابة (من غير ضغط أو لوم).
  static String checkinQuestion(Map<String, dynamic> p) {
    final title = (p['title'] ?? '').toString();
    final step = currentStep(p);
    if (step == null) {
      return steps(p).isEmpty
          ? 'لسه ما حددناش خطوة صغيرة لـ«$title». تحب نفكر فيها سوا؟'
          : 'كل الخطوات اللي حددناها خلصت. إيه اللي حصل في «$title»؟ لسه محتاج خطوة تانية ولا اتحلت؟';
    }
    final s = step['text'];
    switch (lastCheckin(p)?['answer']) {
      case 'stuck':
        return 'كنا واقفين عند «$s». إيه اللي صعّبها؟ نصغّرها لخطوة أبسط؟';
      case 'notyet':
        return 'من غير ضغط: خطوة «$s» لسه ممكنة النهارده، ولا تحب نصغّرها؟';
      case 'partial':
        return 'كويس إنك بدأت في «$s». إيه اللي فاضل منها؟';
      default:
        return 'إيه الأخبار مع «$s»؟ عملتها؟';
    }
  }

  /// بيسجّل المتابعة، ويحدد ميعاد المتابعة الجاية (بكرة 9 الصبح)،
  /// وبيضيف نشاط في اليوميات.
  static Future<void> checkin(
    EunoiaStore store,
    Map<String, dynamic> p,
    String answer, {
    String note = '',
  }) async {
    final now = DateTime.now();
    final step = currentStep(p);
    final cleanNote = note.trim();
    checkins(p).add({
      'date': now.toIso8601String(),
      'answer': answer,
      'note': cleanNote,
      'stepId': step?['id'],
      'stepText': step?['text'],
    });

    final label = (step?['text'] ?? 'الخطوة').toString();
    String text;
    switch (answer) {
      case 'done':
        if (step != null) {
          step['status'] = 'done';
          step['doneAt'] = now.toIso8601String();
        }
        text = 'خلّصت: $label';
        break;
      case 'partial':
        text = 'عملت جزء من: $label';
        break;
      case 'stuck':
        text = 'محتاج مساعدة في: $label';
        break;
      default:
        text = 'لسه على: $label';
    }
    if (cleanNote.isNotEmpty) text += ' — $cleanNote';
    addUpdate(p, text);

    p['lastCheckinAt'] = now.toIso8601String();
    p['nextCheckinAt'] = _nextMorning(now).toIso8601String();
    syncProgress(p);

    store.entries.add({
      'id': now.microsecondsSinceEpoch.toString(),
      'kind': 'update',
      'problemId': p['id'],
      'date': now.toIso8601String(),
      'text': 'متابعة المشكلة: $text',
      'feelings': <String>[],
    });
    await store.save();
  }

  static Future<void> markResolved(
      EunoiaStore store, Map<String, dynamic> p) async {
    p['status'] = 'resolved';
    p['progress'] = 100;
    addUpdate(p, 'المشكلة اتحلت.');
    await store.save();
  }

  // ---------------- مساعدات للعرض ----------------

  static String whenLabel(DateTime d, [DateTime? now]) {
    final n = now ?? DateTime.now();
    final diff = DateTime.utc(d.year, d.month, d.day)
        .difference(DateTime.utc(n.year, n.month, n.day))
        .inDays;
    if (diff == 0) return 'النهارده';
    if (diff == 1) return 'بكرة';
    if (diff == -1) return 'امبارح';
    if (diff > 1) return diff <= 10 ? 'بعد $diff أيام' : 'بعد $diff يوم';
    final past = -diff;
    return past <= 10 ? 'من $past أيام' : 'من $past يوم';
  }
}
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/auth_session.dart';
import '../data/problem_logic.dart';

class ChatReply {
  const ChatReply(this.text, {this.steps = const [], this.fromAi = false});
  final String text;

  /// خطوات صغيرة مقترحة (اختيارية). الشاشة بتعرضها بزرار "ضيف لخطتي".
  final List<String> steps;
  final bool fromAi;
}

/// عميل خدمة الشات. العقد (request/response) متوثق في docs/chat_api_contract.md.
/// لو الخدمة مش متاحة بيرجّع null، والشاشة بتكمّل بالردود المحلية (LocalCoach).
class ChatService {
  ChatService({Uri? baseUrl})
      : baseUrl = baseUrl ??
<<<<<<< Updated upstream
            Uri.parse(const String.fromEnvironment('API_BASE_URL',
                defaultValue: 'http://localhost:3000'));
=======
            Uri.parse(
              const String.fromEnvironment(
                'API_BASE_URL',
                defaultValue: 'http://localhost:3000',
              ),
            );
>>>>>>> Stashed changes

  final Uri baseUrl;
  static const _timeout = Duration(seconds: 25);

  /// mode: chat | problem_brainstorm | problem_chat | problem_checkin
  Future<ChatReply?> reply({
    required List<Map<String, String>> history,
    required String mode,
    Map<String, dynamic>? problem,
  }) async {
    try {
      final token = await AuthSession.token;
      final res = await http
          .post(
            baseUrl.resolve('/api/chat'),
            headers: {
              'content-type': 'application/json',
              if (token != null) 'authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'mode': mode,
              'messages': history,
              if (problem != null) 'problem': _summary(problem),
            }),
          )
          .timeout(_timeout);
      if (res.statusCode < 200 || res.statusCode >= 300) return null;
<<<<<<< Updated upstream
      final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
=======
      final data =
          jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
>>>>>>> Stashed changes
      final text = (data['reply'] ?? '').toString().trim();
      if (text.isEmpty) return null;
      final steps = ((data['steps'] as List?) ?? const [])
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .take(4)
          .toList();
      return ChatReply(text, steps: steps, fromAi: true);
    } catch (_) {
      return null;
    }
  }

  /// ملخص صغير للمشكلة (مش كل البيانات) علشان نبعت أقل قدر لازم.
  Map<String, dynamic> _summary(Map<String, dynamic> p) {
    final cs = ProblemLogic.checkins(p);
    return {
      'title': p['title'],
      'answers': p['answers'],
      'progress': ProblemLogic.progressOf(p),
      'steps': [
        for (final s in ProblemLogic.steps(p))
<<<<<<< Updated upstream
          {'text': s['text'], 'status': s['status']}
      ],
      'checkins': [
        for (final c in cs.length > 5 ? cs.sublist(cs.length - 5) : cs)
          {'date': c['date'], 'answer': c['answer'], 'note': c['note']}
=======
          {'text': s['text'], 'status': s['status']},
      ],
      'checkins': [
        for (final c in cs.length > 5 ? cs.sublist(cs.length - 5) : cs)
          {'date': c['date'], 'answer': c['answer'], 'note': c['note']},
>>>>>>> Stashed changes
      ],
    };
  }
}

/// ردود محلية بسيطة (من غير ذكاء اصطناعي) بتشتغل لو الخدمة مش متصلة.
/// مش بديل للـ AI، بس بتخلي الرحلة (خطوات ← متابعة) شغالة من غيره.
class LocalCoach {
  LocalCoach._();

  static ChatReply reply({
    required String mode,
    required String text,
    Map<String, dynamic>? problem,
  }) {
    switch (mode) {
<<<<<<< Updated upstream
=======
      case 'listen':
        return const ChatReply('أنا سامعك، خد وقتك واحكي براحتك. 🤍');
>>>>>>> Stashed changes
      case 'problem_brainstorm':
        final blob = problem == null
            ? text
            : '${problem['title'] ?? ''} ${(problem['answers'] as List? ?? const []).join(' ')}';
        return ChatReply(
          'دي كام خطوة صغيرة تقدر تبدأ بيها. اختار اللي يناسبك وضيفها لخطتك، وأنا هسألك عنها كل يوم من غير ضغط.',
          steps: _templates(blob),
        );
      case 'problem_checkin':
        return _checkin(problem);
      default:
        return ChatReply(_chat(text, hasProblem: problem != null));
    }
  }

  static List<String> _templates(String blob) {
    bool has(String pattern) =>
        RegExp(pattern, caseSensitive: false).hasMatch(blob);
    if (has(r'نسي|نسيان|forget')) {
      return [
        'اختار مكان واحد ثابت (ورقة أو تطبيق ملاحظات) واكتب فيه أي حاجة مهمة فورًا',
        'حط تنبيه على الموبايل للحاجة اللي بتنساها أكتر، في وقتها بالظبط',
        'قبل النوم، اكتب 3 حاجات لبكرة في دقيقتين',
      ];
    }
    if (has(r'نوم|سهر|أرق|sleep')) {
      return [
        'حدد ميعاد نوم تقريبي ثابت وجرّبه 3 أيام',
        'قبل النوم بنص ساعة، بعّد الموبايل واعمل حاجة هادية',
        'اكتب أي أفكار شاغلاك على ورقة قبل ما تنام',
      ];
    }
    if (has(r'مذاكر|دراس|امتحان|شغل|study|exam|work')) {
      return [
        'قسّم المهمة لجزء 25 دقيقة، وبعدها استراحة 5 دقايق',
        'اختار أصغر جزء ممكن وابدأ بيه النهارده',
        'حدد وقت ثابت للمذاكرة وحاول تلتزم بيه 3 أيام',
      ];
    }
    if (has(r'قلق|توتر|خوف|خايف|anxi|stress')) {
      return [
        'جرّب تمرين التنفس دقيقة قبل ما تبدأ اللي قلقان منه',
        'اكتب القلق في جملة، وبعدها اكتب أصغر خطوة تقدر تعملها فيه',
        'كلّم حد تثق فيه عن اللي شاغلك',
      ];
    }
    if (has(r'أهل|اهل|صاحب|صحاب|علاقة|زعل|خناق')) {
      return [
        'حدد اللي عايز تقوله في جملتين قبل ما تتكلم',
        'اختار وقت هادي للكلام، مش وقت زعل',
        'اكتب إحساسك الأول على ورقة قبل الكلام',
      ];
    }
    return [
      'اكتب المشكلة في جملة واحدة واضحة',
      'اختار أصغر جزء فيها تقدر تبدأ بيه النهارده في 10 دقايق',
      'فكّر مين ممكن يساعدك فيها، وكلّمه',
    ];
  }

  static ChatReply _checkin(Map<String, dynamic>? p) {
    if (p == null) return const ChatReply('تمام. أخبارك إيه دلوقتي؟');
    final last = ProblemLogic.lastCheckin(p);
    final step = ProblemLogic.currentStep(p);
    final s = (step?['text'] ?? 'الخطوة').toString();
    switch (last?['answer']) {
      case 'done':
<<<<<<< Updated upstream
        return ChatReply(step != null
            ? 'برافو على الخطوة دي. الخطوة الجاية: «$s». تحب نبدأ بيها بكرة؟'
            : 'برافو، كل الخطوات خلصت. تحب نضيف خطوة تانية، ولا نعتبر المشكلة اتحلت؟');
      case 'partial':
        return const ChatReply('كويس إنك بدأت. إيه اللي فاضل منها؟ ممكن نكمّلها بكرة.');
=======
        return ChatReply(
          step != null
              ? 'برافو على الخطوة دي. الخطوة الجاية: «$s». تحب نبدأ بيها بكرة؟'
              : 'برافو، كل الخطوات خلصت. تحب نضيف خطوة تانية، ولا نعتبر المشكلة اتحلت؟',
        );
      case 'partial':
        return const ChatReply(
          'كويس إنك بدأت. إيه اللي فاضل منها؟ ممكن نكمّلها بكرة.',
        );
>>>>>>> Stashed changes
      case 'stuck':
        return ChatReply(
          'شكرًا إنك قلت إنها صعبة، ومفيش مشكلة. خلّينا نصغّرها:',
          steps: [
            'اكتب بس أول حاجة في: $s',
            'اطلب مساعدة حد تثق فيه في الخطوة دي',
          ],
        );
      default:
        return ChatReply(
          'مفيش مشكلة، الأيام بتختلف. ده نسخة أصغر ممكن تسهّل البداية:',
          steps: ['اعمل أول دقيقتين بس من: $s'],
        );
    }
  }

  static String _chat(String text, {required bool hasProblem}) {
<<<<<<< Updated upstream
    if (RegExp(r'نوم|مرهق|تعب|إرهاق|sleep|tired|exhausted', caseSensitive: false)
        .hasMatch(text)) {
      return 'واضح إن الراحة شاغلة بالك. إيه تغيير صغير ممكن يسهّل عليك الليلة؟';
    }
    if (RegExp(r'شغل|دراسة|امتحان|جامعة|work|study|exam|university',
            caseSensitive: false)
        .hasMatch(text)) {
      return 'ضغط الشغل أو الدراسة ممكن يبقى تقيل. إيه أول خطوة صغيرة تقدر تعملها من غير ما تحل كل حاجة مرة واحدة؟';
    }
    if (RegExp(r'قلق|خايف|توتر|anxiety|worried|stress|afraid',
            caseSensitive: false)
        .hasMatch(text)) {
=======
    if (RegExp(
      r'نوم|مرهق|تعب|إرهاق|sleep|tired|exhausted',
      caseSensitive: false,
    ).hasMatch(text)) {
      return 'واضح إن الراحة شاغلة بالك. إيه تغيير صغير ممكن يسهّل عليك الليلة؟';
    }
    if (RegExp(
      r'شغل|دراسة|امتحان|جامعة|work|study|exam|university',
      caseSensitive: false,
    ).hasMatch(text)) {
      return 'ضغط الشغل أو الدراسة ممكن يبقى تقيل. إيه أول خطوة صغيرة تقدر تعملها من غير ما تحل كل حاجة مرة واحدة؟';
    }
    if (RegExp(
      r'قلق|خايف|توتر|anxiety|worried|stress|afraid',
      caseSensitive: false,
    ).hasMatch(text)) {
>>>>>>> Stashed changes
      return 'القلق مرهق فعلًا. تحب نجرب نفس هادي سوا، ولا تفضل تكمل حكي؟';
    }
    return hasProblem
        ? 'فهمتك. تحب نحوّل ده لخطوة صغيرة تضيفها لخطتك؟'
        : 'شكرًا إنك حكيت لي. تحب تقول لي أكتر عن الجزء اللي مأثر عليك؟';
  }
<<<<<<< Updated upstream
}
=======
}
>>>>>>> Stashed changes

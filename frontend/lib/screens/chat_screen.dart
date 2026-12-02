import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../data/eunoia_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';
import '../data/problem_logic.dart';
import '../services/chat_service.dart';
import '../widgets/checkin_sheet.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, this.problem, this.listenOnly = false});
  final Map<String, dynamic>? problem;
  final bool listenOnly;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final store = EunoiaStore.instance;
  final input = TextEditingController();
  final scroll = ScrollController();
  final recorder = AudioRecorder();
  final player = AudioPlayer();
  String activeSession = '';
  String? recordingPath;
  bool recording = false;
  bool sending = false;
  final service = ChatService();
  bool aiOnline = false;

  @override
  void initState() {
    super.initState();
    store.addListener(_refresh);
    _prepareSessions();
  }

  Future<void> _prepareSessions() async {
<<<<<<< Updated upstream
=======
    if (widget.listenOnly) {
      final sid = DateTime.now().microsecondsSinceEpoch.toString();
      store.chatSessions.add({
        'id': sid,
        'title': 'فضفضة',
        'createdAt': DateTime.now().toIso8601String(),
      });
      await store.save();
      if (mounted) setState(() => activeSession = sid);
      return;
    }
>>>>>>> Stashed changes
    final problem = widget.problem;
    if (problem != null) {
      ProblemLogic.ensure(problem);
      var sid = problem['chatSessionId']?.toString() ?? '';
      final exists =
          sid.isNotEmpty && store.chatSessions.any((s) => s['id'] == sid);
      if (!exists) {
        // أول مرة: جلسة مربوطة بالمشكلة، ويونويا يبدأ يقترح خطوات
        sid = DateTime.now().microsecondsSinceEpoch.toString();
        final title = problem['title']?.toString() ?? 'متابعة مشكلة';
        store.chatSessions.add({
          'id': sid,
          'title': 'مشكلة · ${title.characters.take(22)}',
          'createdAt': DateTime.now().toIso8601String(),
          'problemId': problem['id']?.toString() ?? '',
        });
        problem['chatSessionId'] = sid;
        await store.save();
        if (mounted) setState(() => activeSession = sid);
        await _startProblemConversation(problem);
      } else {
        // رجوع لنفس الجلسة، ولو فيه متابعة مستحقة بنسأل عنها
        if (mounted) setState(() => activeSession = sid);
        await _maybeAskCheckin(problem);
      }
      return;
    }
    if (store.chatSessions.isEmpty) {
      final ids = <String>{};
      for (final message in store.chat) {
        final id = message['sessionId'] ?? 'legacy';
        message['sessionId'] = id;
        ids.add(id);
      }
      if (ids.isEmpty) {
        store.chatSessions.add({
          'id': DateTime.now().microsecondsSinceEpoch.toString(),
          'title': 'جلسة جديدة',
          'createdAt': DateTime.now().toIso8601String(),
        });
      }
      for (final id in ids) {
        final messages = store.chat.where(
          (message) => message['sessionId'] == id,
        );
        final userMessages = messages.where(
          (message) => message['from'] == 'user',
        );
        final first = userMessages.isEmpty ? null : userMessages.first;
        final firstText = first?['text'] ?? '';
        store.chatSessions.add({
          'id': id,
          'title': firstText.isEmpty
              ? 'جلسة سابقة'
              : firstText.characters.take(28).toString(),
          'createdAt': DateTime.now().toIso8601String(),
        });
      }
      await store.save();
    }
    if (!mounted) return;
    setState(() => activeSession = store.chatSessions.last['id'] ?? '');
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  String get _greeting => widget.listenOnly
      ? 'خد راحتك واحكي اللي جواك 🤍\nأنا هنا أسمعك من غير أحكام أو نصايح.'
      : 'أهلًا بيك في «احكي» 🤍\nأنا مساحة أسمعك وأساعدك ترتب أفكارك. تحب تحكي لي إيه شاغل بالك؟';

  List<Map<String, String>> get _messages => store.chat
      .where((message) => message['sessionId'] == activeSession)
      .toList(growable: false);

  Future<void> _newSession() async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    store.chatSessions.add({
      'id': id,
      'title': 'جلسة جديدة',
      'createdAt': DateTime.now().toIso8601String(),
    });
    setState(() => activeSession = id);
    await store.save();
  }

<<<<<<< Updated upstream
=======
  Future<void> _deleteSession(String id) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الجلسة؟'),
        content: const Text('هتتحذف الجلسة ورسائلها نهائيًا.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('احذف')),
        ],
      ),
    );
    if (yes != true) return;
    store.chatSessions.removeWhere((session) => session['id'] == id);
    store.chat.removeWhere((message) => message['sessionId'] == id);
    await store.save();
    if (!mounted) return;
    if (activeSession == id) {
      await _newSession();
    } else {
      setState(() {});
    }
  }

>>>>>>> Stashed changes
  // ---------------- رحلة المشكلة ----------------

  /// المشكلة المربوطة بالجلسة الحالية (أو null لو جلسة عادية).
  Map<String, dynamic>? get _problem {
    for (final s in store.chatSessions) {
      if (s['id'] != activeSession) continue;
      final pid = s['problemId'];
      if (pid == null || pid.isEmpty) return null;
      return ProblemLogic.findById(store, pid);
    }
    return null;
  }

  Future<void> _startProblemConversation(Map<String, dynamic> problem) async {
    final title = problem['title']?.toString() ?? 'المشكلة';
    final answers = (problem['answers'] as List? ?? const [])
        .map((a) => a.toString())
        .toList();
    store.chat.add({
      'from': 'bot',
      'sessionId': activeSession,
      'text':
<<<<<<< Updated upstream
          'خلّينا نفكّر سوا في «$title».${answers.length > 1 ? '\nأكتر جزء شاغلك: ${answers[1]}' : ''}${answers.length > 2 ? '\nاللي بتتمنى يتغير: ${answers[2]}' : ''}\n\nهقترح عليك خطوات صغيرة، وإنت تختار اللي يناسبك.',
=======
          'خلّينا نفكّر سوا في «$title».${answers.length > 1 ? '\nبدأت من: ${answers[1]}' : ''}${answers.length > 2 ? '\nتأثيرها عليك: ${answers[2]}' : ''}\n\nهقترح عليك خطوات صغيرة، وإنت تختار اللي يناسبك.',
>>>>>>> Stashed changes
    });
    await store.save();
    if (mounted) setState(() {});
    await _botReply(mode: 'problem_brainstorm');
  }

  Future<void> _maybeAskCheckin(Map<String, dynamic> problem) async {
    if (!ProblemLogic.isCheckinDue(problem)) return;
    final q = ProblemLogic.checkinQuestion(problem);
    final msgs = _messages;
    if (msgs.isNotEmpty && msgs.last['text'] == q) return;
    store.chat.add({'from': 'bot', 'text': q, 'sessionId': activeSession});
    await store.save();
    _scrollToEnd();
  }

  /// بيطلب رد من الـ AI (لو متاح) وإلا بيستخدم الردود المحلية.
  Future<void> _botReply({required String mode, String userText = ''}) async {
    if (mounted) setState(() => sending = true);
    final problem = _problem;
    final all = <Map<String, String>>[
      for (final m in _messages)
        if ((m['text'] ?? '').isNotEmpty)
          {
            'role': m['from'] == 'user' ? 'user' : 'assistant',
            'content': m['text']!,
          },
    ];
    final history = all.length > 12 ? all.sublist(all.length - 12) : all;
<<<<<<< Updated upstream
    var reply =
        await service.reply(history: history, problem: problem, mode: mode);
=======
    var reply = await service.reply(
      history: history,
      problem: problem,
      mode: mode,
    );
>>>>>>> Stashed changes
    aiOnline = reply != null;
    reply ??= LocalCoach.reply(mode: mode, text: userText, problem: problem);
    store.chat.add({
      'from': 'bot',
      'text': reply.text,
      'sessionId': activeSession,
      if (reply.steps.isNotEmpty) 'steps': jsonEncode(reply.steps),
    });
    await store.save();
    if (mounted) setState(() => sending = false);
    _scrollToEnd();
  }

  Future<void> _openCheckin(Map<String, dynamic> p) async {
    final r = await showCheckinSheet(context, p);
    if (!mounted || r == null) return;
    if (r == 'resolved') {
      _notice('مبروك! المشكلة اتحلت.');
      return;
    }
    final label = ProblemLogic.answerLabels[r];
    store.chat.add({
      'from': 'user',
<<<<<<< Updated upstream
      'text': r == 'more' ? 'عايز نفكر في خطوة تانية.' : 'متابعة النهارده: ${label ?? r}',
      'sessionId': activeSession,
    });
    await store.save();
    await _botReply(mode: r == 'more' ? 'problem_brainstorm' : 'problem_checkin');
=======
      'text': r == 'more'
          ? 'عايز نفكر في خطوة تانية.'
          : 'متابعة النهارده: ${label ?? r}',
      'sessionId': activeSession,
    });
    await store.save();
    await _botReply(
      mode: r == 'more' ? 'problem_brainstorm' : 'problem_checkin',
    );
>>>>>>> Stashed changes
  }

  Widget _problemStrip(Map<String, dynamic> p) {
    final steps = ProblemLogic.steps(p);
    final done = steps.where((s) => s['status'] == 'done').length;
    final progress = ProblemLogic.progressOf(p);
    final step = ProblemLogic.currentStep(p);
    final due = ProblemLogic.isCheckinDue(p);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
<<<<<<< Updated upstream
          color: AppColors.surface2.withValues(alpha: .5),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: due ? AppColors.coral : AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.extension_rounded, size: 18, color: AppColors.gold),
          const SizedBox(width: 8),
          Expanded(
              child: Text((p['title'] ?? '').toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: AppColors.cream, fontWeight: FontWeight.bold))),
          Text('$progress%',
              style: TextStyle(
                  color: AppColors.gold, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 8),
        LinearProgressIndicator(
=======
        color: AppColors.surface2.withValues(alpha: .5),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: due ? AppColors.coral : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.extension_rounded, size: 18, color: AppColors.gold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  (p['title'] ?? '').toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.cream,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '$progress%',
                style: TextStyle(
                  color: AppColors.gold,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
>>>>>>> Stashed changes
            value: progress / 100,
            minHeight: 6,
            color: AppColors.gold,
            backgroundColor: AppColors.border,
<<<<<<< Updated upstream
            borderRadius: BorderRadius.circular(8)),
        const SizedBox(height: 8),
        Text(
=======
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 8),
          Text(
>>>>>>> Stashed changes
            step == null
                ? (steps.isEmpty
                    ? 'لسه من غير خطوات. اطلب من يونويا تقترح.'
                    : 'كل الخطوات خلصت.')
                : 'الخطوة الحالية: ${step['text']}  ($done/${steps.length})',
<<<<<<< Updated upstream
            style: TextStyle(color: AppColors.muted, fontSize: 13)),
        const SizedBox(height: 6),
        Wrap(spacing: 8, children: [
          if (steps.isNotEmpty)
            OutlinedButton.icon(
                onPressed: () => _openCheckin(p),
                icon: const Icon(Icons.event_available_rounded, size: 18),
                label: Text(due ? 'متابعة النهارده' : 'سجّل متابعة')),
          TextButton.icon(
              onPressed:
                  sending ? null : () => _botReply(mode: 'problem_brainstorm'),
              icon: const Icon(Icons.lightbulb_outline, size: 18),
              label: const Text('اقترح خطوات')),
        ]),
      ]),
=======
            style: TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              if (steps.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () => _openCheckin(p),
                  icon: const Icon(Icons.event_available_rounded, size: 18),
                  label: Text(due ? 'متابعة النهارده' : 'سجّل متابعة'),
                ),
              TextButton.icon(
                onPressed: sending
                    ? null
                    : () => _botReply(mode: 'problem_brainstorm'),
                icon: const Icon(Icons.lightbulb_outline, size: 18),
                label: const Text('اقترح خطوات'),
              ),
            ],
          ),
        ],
      ),
>>>>>>> Stashed changes
    );
  }

  List<Widget> _stepsBlock(Map<String, String> message) {
    final raw = message['steps'];
    if (raw == null || raw.isEmpty) return const [];
    List<String> steps;
    try {
      steps = (jsonDecode(raw) as List).map((e) => e.toString()).toList();
    } catch (_) {
      return const [];
    }
    if (steps.isEmpty) return const [];
    final problem = _problem;
    return [
      const SizedBox(height: 10),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
<<<<<<< Updated upstream
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('خطوات صغيرة مقترحة',
              style: TextStyle(
                  color: AppColors.gold,
                  fontWeight: FontWeight.bold,
                  fontSize: 13)),
          for (final s in steps) _stepSuggestion(problem, s),
        ]),
=======
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'خطوات صغيرة مقترحة',
              style: TextStyle(
                color: AppColors.gold,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            for (final s in steps) _stepSuggestion(problem, s),
          ],
        ),
>>>>>>> Stashed changes
      ),
    ];
  }

  Widget _stepSuggestion(Map<String, dynamic>? problem, String text) {
    final added = problem != null &&
        ProblemLogic.steps(problem).any((s) => s['text'] == text);
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
      decoration: BoxDecoration(
<<<<<<< Updated upstream
          color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        Expanded(
            child: Text(text,
                style: TextStyle(color: AppColors.cream, height: 1.5))),
        TextButton.icon(
          onPressed: problem == null || added
              ? null
              : () async {
                  ProblemLogic.addSteps(problem, [text]);
                  await store.save();
                },
          icon: Icon(added ? Icons.check : Icons.add, size: 18),
          label: Text(added ? 'اتضافت' : 'ضيف لخطتي'),
        ),
      ]),
=======
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: AppColors.cream, height: 1.5),
            ),
          ),
          TextButton.icon(
            onPressed: problem == null || added
                ? null
                : () async {
                    ProblemLogic.addSteps(problem, [text]);
                    await store.save();
                  },
            icon: Icon(added ? Icons.check : Icons.add, size: 18),
            label: Text(added ? 'اتضافت' : 'ضيف لخطتي'),
          ),
        ],
      ),
>>>>>>> Stashed changes
    );
  }

  Future<void> send() async {
    final text = input.text.trim();
    if (text.isEmpty || sending) return;
    input.clear();
    final session = store.chatSessions.firstWhere(
      (s) => s['id'] == activeSession,
      orElse: () => {'id': activeSession, 'title': 'جلسة جديدة'},
    );
    if (session['title'] == 'جلسة جديدة') {
      session['title'] = text.characters.take(28).toString();
    }
    store.chat.add({'from': 'user', 'text': text, 'sessionId': activeSession});
    setState(() => sending = true);

    final normalized =
        text.replaceAll(RegExp('[إأآ]'), 'ا').replaceAll('ى', 'ي');
    // فحص الأمان بيتم على الجهاز قبل ما أي حاجة تتبعت لأي خدمة
    final crisis = [
      'انتحر',
      'أقتل نفسي',
      'اذي نفسي',
      'أؤذي نفسي',
      'مش عايز أعيش',
      'kill myself',
      'suicide',
      'end my life',
<<<<<<< Updated upstream
      'hurt myself'
=======
      'hurt myself',
>>>>>>> Stashed changes
    ].any(normalized.toLowerCase().contains);
    if (crisis) {
      store.chat.add({
        'from': 'bot',
        'text':
            'أنا آسف إنك بتمر بالوجع ده. سلامتك أهم حاجة دلوقتي. لو في خطر مباشر، روح لشخص قريب أو لمكان آمن واتصل بالطوارئ المحلية فورًا. يونويا مش خدمة طوارئ.',
        'sessionId': activeSession,
      });
      await store.save();
      if (mounted) setState(() => sending = false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('خلّينا نركز على سلامتك'),
            content: const Text(
              'لو في خطر فوري، اتصل بالطوارئ المحلية أو خلي حد قريب يفضل معاك. يونويا مش خدمة طوارئ.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('حاضر'),
              ),
            ],
          ),
        );
      });
      _scrollToEnd();
      return;
    }
    await _botReply(
<<<<<<< Updated upstream
        mode: _problem != null ? 'problem_chat' : 'chat', userText: text);
=======
      mode: _problem != null
          ? 'problem_chat'
          : (widget.listenOnly ? 'listen' : 'chat'),
      userText: text,
    );
>>>>>>> Stashed changes
  }

  Future<void> toggleRecording() async {
    if (recording) {
      final path = await recorder.stop() ?? recordingPath;
      if (path != null) {
        final session = store.chatSessions.firstWhere(
          (s) => s['id'] == activeSession,
          orElse: () => {'id': activeSession, 'title': 'جلسة جديدة'},
        );
        if (session['title'] == 'جلسة جديدة') session['title'] = 'رسالة صوتية';
        store.chat.add({
          'from': 'user',
          'audio': path,
          'text': '',
          'sessionId': activeSession,
        });
        await store.save();
      }
      if (mounted) setState(() => recording = false);
      return;
    }
    if (!await recorder.hasPermission()) {
      _notice('اسمحي باستخدام الميكروفون لتسجيل رسالة صوتية.');
      return;
    }
    final path = kIsWeb
        ? 'eunoia-${DateTime.now().microsecondsSinceEpoch}.m4a'
        : '${(await getApplicationDocumentsDirectory()).path}/eunoia-${DateTime.now().microsecondsSinceEpoch}.wav';
    recordingPath = path;
    try {
      await recorder.start(
        const RecordConfig(encoder: AudioEncoder.wav),
        path: path,
      );
      if (mounted) setState(() => recording = true);
    } catch (_) {
      _notice('تعذر بدء التسجيل الصوتي على هذا الجهاز.');
    }
  }

  Future<void> playVoice(String path) async {
    try {
      if (kIsWeb) {
        await player.play(UrlSource(path));
      } else {
        await player.play(DeviceFileSource(path));
      }
    } catch (_) {
      _notice('التسجيل الصوتي غير متاح الآن.');
    }
  }

  void _notice(String message) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );

  void _scrollToEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scroll.hasClients) {
          scroll.animateTo(
            scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });

  @override
  void dispose() {
    store.removeListener(_refresh);
    input.dispose();
    scroll.dispose();
    recorder.dispose();
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 780;
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Row(
              children: [
                if (wide) SizedBox(width: 255, child: _sessionRail()),
                Expanded(child: _chatPanel(wide: wide)),
              ],
            ),
          );
        },
      );

  Widget _sessionRail() => Container(
        margin: const EdgeInsets.fromLTRB(12, 12, 8, 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'جلساتك',
                    style: TextStyle(
                      color: AppColors.gold,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _newSession,
                  icon: const Icon(Icons.add_comment_outlined),
                  tooltip: 'جلسة جديدة',
                ),
              ],
            ),
            const Divider(),
            Expanded(child: _sessionList()),
          ],
        ),
      );

<<<<<<< Updated upstream
  Widget _sessionList() => ListView(children: [
        for (final session in store.chatSessions.reversed)
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              dense: true,
              selected: activeSession == session['id'],
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              selectedTileColor: AppColors.surface2,
              leading: Icon(
=======
  Widget _sessionList() => ListView(
        children: [
          for (final session in store.chatSessions.reversed)
            Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                dense: true,
                selected: activeSession == session['id'],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                selectedTileColor: AppColors.surface2,
                leading: Icon(
>>>>>>> Stashed changes
                  (session['problemId'] ?? '').isNotEmpty
                      ? Icons.extension_rounded
                      : Icons.chat_bubble_outline,
                  size: 18,
<<<<<<< Updated upstream
                  color: AppColors.gold),
              title: Text(session['title'] ?? 'جلسة',
=======
                  color: AppColors.gold,
                ),
                title: Text(
                  session['title'] ?? 'جلسة',
>>>>>>> Stashed changes
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.cream, fontSize: 13),
                ),
                subtitle: Text(
                  _dateLabel(session['createdAt']),
                  style: TextStyle(color: AppColors.muted, fontSize: 10),
                ),
                trailing: IconButton(
                  tooltip: 'حذف الجلسة',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _deleteSession(session['id'] ?? ''),
                  icon: Icon(Icons.delete_outline,
                      size: 18, color: AppColors.coral),
                ),
                onTap: () =>
                    setState(() => activeSession = session['id'] ?? ''),
              ),
            ),
        ],
      );

  Widget _chatPanel({required bool wide}) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
            child: Row(
              children: [
                Expanded(
                  child: PageHeading(
                    eyebrow: 'مساحة كلام من غير أحكام',
                    title: 'احكي',
<<<<<<< Updated upstream
                    subtitle: 'خد راحتك في الكلام. مش لازم ترتب أفكارك.')),
            if (!wide)
              IconButton(
                  onPressed: () => showModalBottomSheet<void>(
                        context: context,
                        builder: (context) => SafeArea(
                            child: SizedBox(
                                height: MediaQuery.sizeOf(context).height * .62,
                                child: _sessionRail())),
                      ),
                  icon: const Icon(Icons.history_rounded),
                  tooltip: 'جلساتك'),
            IconButton(
                onPressed: _newSession,
                icon: const Icon(Icons.add_comment_outlined),
                tooltip: 'جلسة جديدة'),
          ]),
        ),
        Expanded(
            child: Center(
                child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: Container(
            margin: const EdgeInsets.fromLTRB(14, 4, 14, 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.gold.withValues(alpha: .08),
                      blurRadius: 24)
                ]),
            child: Column(children: [
              Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: AppColors.rail,
                      borderRadius: BorderRadius.circular(15)),
                  child: Text('يونويا · مساحة خاصة · مش بديل عن مختص',
                      textAlign: TextAlign.right,
                      style: TextStyle(color: AppColors.gold))),
              if (_problem != null) _problemStrip(_problem!),
              Expanded(
                  child: ListView(
                controller: scroll,
                padding: const EdgeInsets.symmetric(vertical: 12),
                children: [
                  if (_messages.isEmpty)
                    _bubble({'from': 'bot', 'text': _greeting}),
                  for (final message in _messages) _bubble(message),
                  if (sending)
                    Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: CircularProgressIndicator(
                                color: AppColors.gold, strokeWidth: 2))),
                ],
              )),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                    child: TextField(
                  controller: input,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 1000,
                  onSubmitted: (_) => send(),
                  decoration: InputDecoration(
                      counterText: '',
                      hintText: 'اكتب بالعربي أو English...',
                      hintTextDirection: TextDirection.rtl,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18))),
                )),
                const SizedBox(width: 6),
                IconButton.filledTonal(
                  onPressed: toggleRecording,
                  tooltip: recording ? 'إيقاف وإرسال التسجيل' : 'تسجيل صوت',
                  icon: Icon(
                      recording
                          ? Icons.stop_circle_outlined
                          : Icons.mic_none_rounded,
                      color: recording ? AppColors.coral : AppColors.gold),
                ),
                const SizedBox(width: 4),
                IconButton.filled(
                    onPressed: send,
                    icon: const Icon(Icons.send_rounded),
                    tooltip: 'إرسال'),
              ]),
              if (recording)
                Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                        'جاري تسجيل صوتك… اضغطي الميكروفون للإيقاف والإرسال.',
                        style:
                            TextStyle(color: AppColors.coral, fontSize: 11))),
              Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                      aiOnline
                      ? 'يونويا بيرد بالذكاء الاصطناعي، ورسايلك بتتبعت للخدمة علشان يرد. مش بديل عن مختص.'
                      : 'ردود تجريبية جاهزة؛ الخدمة غير متصلة بنموذج ذكاء اصطناعي.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted, fontSize: 10))),
            ]),
=======
                    subtitle: 'خد راحتك في الكلام. مش لازم ترتب أفكارك.',
                  ),
                ),
                if (!wide)
                  IconButton(
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      builder: (context) => SafeArea(
                        child: SizedBox(
                          height: MediaQuery.sizeOf(context).height * .62,
                          child: _sessionRail(),
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.history_rounded),
                    tooltip: 'جلساتك',
                  ),
                IconButton(
                  onPressed: _newSession,
                  icon: const Icon(Icons.add_comment_outlined),
                  tooltip: 'جلسة جديدة',
                ),
              ],
            ),
>>>>>>> Stashed changes
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: Container(
                  margin: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.gold.withValues(alpha: .08),
                        blurRadius: 24,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.rail,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(
                          'يونويا · مساحة خاصة · مش بديل عن مختص',
                          textAlign: TextAlign.right,
                          style: TextStyle(color: AppColors.gold),
                        ),
                      ),
                      if (_problem != null) _problemStrip(_problem!),
                      Expanded(
                        child: ListView(
                          controller: scroll,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          children: [
                            if (_messages.isEmpty)
                              _bubble({'from': 'bot', 'text': _greeting}),
                            for (final message in _messages) _bubble(message),
                            if (sending)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: CircularProgressIndicator(
                                    color: AppColors.gold,
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: input,
                              textAlign: TextAlign.right,
                              textDirection: TextDirection.rtl,
                              minLines: 1,
                              maxLines: 4,
                              maxLength: 1000,
                              onSubmitted: (_) => send(),
                              decoration: InputDecoration(
                                counterText: '',
                                hintText: 'اكتب بالعربي أو English...',
                                hintTextDirection: TextDirection.rtl,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton.filledTonal(
                            onPressed: toggleRecording,
                            tooltip: recording
                                ? 'إيقاف وإرسال التسجيل'
                                : 'تسجيل صوت',
                            icon: Icon(
                              recording
                                  ? Icons.stop_circle_outlined
                                  : Icons.mic_none_rounded,
                              color:
                                  recording ? AppColors.coral : AppColors.gold,
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton.filled(
                            onPressed: send,
                            icon: const Icon(Icons.send_rounded),
                            tooltip: 'إرسال',
                          ),
                        ],
                      ),
                      if (recording)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            'جاري تسجيل صوتك… اضغطي الميكروفون للإيقاف والإرسال.',
                            style:
                                TextStyle(color: AppColors.coral, fontSize: 11),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          aiOnline
                              ? 'يونويا بيرد بالذكاء الاصطناعي، ورسايلك بتتبعت للخدمة علشان يرد. مش بديل عن مختص.'
                              : 'ردود تجريبية جاهزة؛ الخدمة غير متصلة بنموذج ذكاء اصطناعي.',
                          textAlign: TextAlign.center,
                          style:
                              TextStyle(color: AppColors.muted, fontSize: 10),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );

  Widget _bubble(Map<String, String> message) {
    final fromUser = message['from'] == 'user';
    final audio = message['audio'];
    return Align(
      alignment: fromUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(13),
        constraints: const BoxConstraints(maxWidth: 560),
        decoration: BoxDecoration(
<<<<<<< Updated upstream
            color: fromUser ? AppColors.surface2 : AppColors.rail,
            borderRadius: BorderRadius.circular(17)),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
          audio == null
            ? Directionality(
                textDirection:
                    RegExp(r'[\u0600-\u06FF]').hasMatch(message['text'] ?? '')
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                child: Text(message['text'] ?? '',
                    textAlign: TextAlign.right,
                    style: TextStyle(color: AppColors.cream, height: 1.6)),
              )
            : Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                    onPressed: () => playVoice(audio),
                    icon: Icon(Icons.play_circle_fill_rounded,
                        color: AppColors.gold)),
                Text('تسجيل صوتي', style: TextStyle(color: AppColors.cream)),
              ]),
          ..._stepsBlock(message),
        ]),
=======
          color: fromUser ? AppColors.surface2 : AppColors.rail,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            audio == null
                ? Directionality(
                    textDirection: RegExp(r'[\u0600-\u06FF]')
                            .hasMatch(message['text'] ?? '')
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    child: Text(
                      message['text'] ?? '',
                      textAlign: TextAlign.right,
                      style: TextStyle(color: AppColors.cream, height: 1.6),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => playVoice(audio),
                        icon: Icon(
                          Icons.play_circle_fill_rounded,
                          color: AppColors.gold,
                        ),
                      ),
                      Text(
                        'تسجيل صوتي',
                        style: TextStyle(color: AppColors.cream),
                      ),
                    ],
                  ),
            ..._stepsBlock(message),
          ],
        ),
>>>>>>> Stashed changes
      ),
    );
  }

  String _dateLabel(String? value) {
    final date = DateTime.tryParse(value ?? '');
    if (date == null) return '';
    return '${date.day}/${date.month}/${date.year}';
  }
}
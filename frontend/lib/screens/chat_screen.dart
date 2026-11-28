import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../data/eunoia_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, this.problem});
  final Map<String, dynamic>? problem;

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

  @override
  void initState() {
    super.initState();
    store.addListener(_refresh);
    _prepareSessions();
  }

  Future<void> _prepareSessions() async {
    final problem = widget.problem;
    if (problem != null) {
      final id = DateTime.now().microsecondsSinceEpoch.toString();
      final title = problem['title']?.toString() ?? 'متابعة مشكلة';
      final answers = (problem['answers'] as List? ?? const [])
          .map((answer) => answer.toString())
          .toList();
      final updates = (problem['updates'] as List? ?? const []).cast<Map>();
      final latest = updates.isEmpty ? null : updates.last['text']?.toString();
      store.chatSessions.add({
        'id': id,
        'title': 'متابعة · ${title.characters.take(22)}',
        'createdAt': DateTime.now().toIso8601String(),
      });
      store.chat.add({
        'from': 'bot',
        'sessionId': id,
        'text':
            'خلّينا نتابع المشكلة: $title${answers.length > 1 ? '\nأكتر جزء شاغلك: ${answers[1]}' : ''}${answers.length > 2 ? '\nاللي تتمني يتغير: ${answers[2]}' : ''}${latest == null ? '' : '\nآخر تحديث منك: $latest'}\n\nإيه اللي حصل من آخر مرة؟',
      });
      await store.save();
      if (mounted) setState(() => activeSession = id);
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
        final messages =
            store.chat.where((message) => message['sessionId'] == id);
        final userMessages =
            messages.where((message) => message['from'] == 'user');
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

  String get _greeting =>
      'أهلًا بيك في «احكي» 🤍\nأنا مساحة أسمعك وأساعدك ترتب أفكارك. تحب تحكي لي إيه شاغل بالك؟';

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

  Future<void> send() async {
    final text = input.text.trim();
    if (text.isEmpty || sending) return;
    input.clear();
    final session = store.chatSessions.firstWhere(
        (s) => s['id'] == activeSession,
        orElse: () => {'id': activeSession, 'title': 'جلسة جديدة'});
    if (session['title'] == 'جلسة جديدة') {
      session['title'] = text.characters.take(28).toString();
    }
    store.chat.add({'from': 'user', 'text': text, 'sessionId': activeSession});
    setState(() => sending = true);

    final normalized =
        text.replaceAll(RegExp('[إأآ]'), 'ا').replaceAll('ى', 'ي');
    String reply;
    if ([
      'انتحر',
      'أقتل نفسي',
      'اذي نفسي',
      'أؤذي نفسي',
      'مش عايز أعيش',
      'مش عايز أعيش',
      'kill myself',
      'suicide',
      'end my life',
      'hurt myself'
    ].any(normalized.toLowerCase().contains)) {
      reply =
          'أنا آسف إنك بتمر بالوجع ده. سلامتك أهم حاجة دلوقتي. لو في خطر مباشر، روح لشخص قريب أو لمكان آمن واتصل بالطوارئ المحلية فورًا. يونويا مش خدمة طوارئ.';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
                  title: const Text('خلّينا نركز على سلامتك'),
                  content: const Text(
                      'لو في خطر فوري، اتصل بالطوارئ المحلية أو خلي حد قريب يفضل معاك. يونويا مش خدمة طوارئ.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('حاضر'))
                  ],
                ));
      });
    } else if (RegExp(r'نوم|مرهق|تعب|إرهاق|sleep|tired|exhausted',
            caseSensitive: false)
        .hasMatch(text)) {
      reply =
          'واضح إن الراحة شاغلة بالك. إيه تغيير صغير ممكن يسهّل عليك الليلة؟';
    } else if (RegExp(r'شغل|دراسة|امتحان|جامعة|work|study|exam|university',
            caseSensitive: false)
        .hasMatch(text)) {
      reply =
          'ضغط الشغل أو الدراسة ممكن يبقى تقيل. إيه أول خطوة صغيرة تقدر تعملها من غير ما تحل كل حاجة مرة واحدة؟';
    } else if (RegExp(r'قلق|خايف|توتر|anxiety|worried|stress|afraid',
            caseSensitive: false)
        .hasMatch(text)) {
      reply = 'القلق مرهق فعلًا. تحب نجرب نفس هادي سوا، ولا تفضل تكمل حكي؟';
    } else {
      reply = 'شكرًا إنك حكيت لي. تحب تقول لي أكتر عن الجزء اللي مأثر عليك؟';
    }
    store.chat.add({'from': 'bot', 'text': reply, 'sessionId': activeSession});
    await store.save();
    if (mounted) setState(() => sending = false);
    _scrollToEnd();
  }

  Future<void> toggleRecording() async {
    if (recording) {
      final path = await recorder.stop() ?? recordingPath;
      if (path != null) {
        final session = store.chatSessions.firstWhere(
            (s) => s['id'] == activeSession,
            orElse: () => {'id': activeSession, 'title': 'جلسة جديدة'});
        if (session['title'] == 'جلسة جديدة') session['title'] = 'رسالة صوتية';
        store.chat.add({
          'from': 'user',
          'audio': path,
          'text': '',
          'sessionId': activeSession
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
      await recorder.start(const RecordConfig(encoder: AudioEncoder.wav),
          path: path);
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
          scroll.animateTo(scroll.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut);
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
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final wide = constraints.maxWidth >= 780;
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Row(children: [
            if (wide) SizedBox(width: 255, child: _sessionRail()),
            Expanded(child: _chatPanel(wide: wide)),
          ]),
        );
      });

  Widget _sessionRail() => Container(
        margin: const EdgeInsets.fromLTRB(12, 12, 8, 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border)),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
                child: Text('جلساتك',
                    style: TextStyle(
                        color: AppColors.gold,
                        fontSize: 19,
                        fontWeight: FontWeight.bold))),
            IconButton(
                onPressed: _newSession,
                icon: const Icon(Icons.add_comment_outlined),
                tooltip: 'جلسة جديدة'),
          ]),
          const Divider(),
          Expanded(child: _sessionList()),
        ]),
      );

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
              leading: Icon(Icons.chat_bubble_outline,
                  size: 18, color: AppColors.gold),
              title: Text(session['title'] ?? 'جلسة',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.cream, fontSize: 13)),
              subtitle: Text(_dateLabel(session['createdAt']),
                  style: TextStyle(color: AppColors.muted, fontSize: 10)),
              onTap: () => setState(() => activeSession = session['id'] ?? ''),
            ),
          ),
      ]);

  Widget _chatPanel({required bool wide}) => Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
          child: Row(children: [
            Expanded(
                child: PageHeading(
                    eyebrow: 'مساحة كلام من غير أحكام',
                    title: 'احكي',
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
                      'ردود تجريبية جاهزة؛ الخدمة ليست متصلة بنموذج ذكاء اصطناعي.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted, fontSize: 10))),
            ]),
          ),
        ))),
      ]);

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
            color: fromUser ? AppColors.surface2 : AppColors.rail,
            borderRadius: BorderRadius.circular(17)),
        child: audio == null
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
      ),
    );
  }

  String _dateLabel(String? value) {
    final date = DateTime.tryParse(value ?? '');
    if (date == null) return '';
    return '${date.day}/${date.month}/${date.year}';
  }
}

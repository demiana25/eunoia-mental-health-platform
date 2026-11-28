import 'package:flutter/material.dart';

import '../data/eunoia_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';
import 'chat_screen.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key, this.onTab});
  final ValueChanged<int>? onTab;

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final store = EunoiaStore.instance;
  final gratitudeController = TextEditingController();
  final progressControllers = <String, TextEditingController>{};
  final expanded = <String>{};

  @override
  void initState() {
    super.initState();
    store.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _saveGratitude() async {
    final text = gratitudeController.text.trim();
    if (text.isEmpty) return;
    store.entries.add({
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'kind': 'gratitude',
      'text': text,
      'feelings': <String>['امتنان'],
      'date': DateTime.now().toIso8601String(),
    });
    gratitudeController.clear();
    await store.save();
  }

  Future<void> _saveProgress(Map<String, dynamic> problem) async {
    final id = problem['id']?.toString() ?? '';
    final text = (progressControllers[id]?.text ?? '').trim();
    if (text.isEmpty) {
      _notice('اكتب إيه اللي حصل من آخر مرة.');
      return;
    }
    final now = DateTime.now();
    final updates = (problem['updates'] as List? ?? <dynamic>[])
        .cast<Map<String, dynamic>>();
    updates.add({'date': now.toIso8601String(), 'text': text});
    problem['updates'] = updates;
    problem['progress'] =
        (((problem['progress'] as num?)?.toInt() ?? 0) + 20).clamp(0, 95);
    store.entries.add({
      'id': now.microsecondsSinceEpoch.toString(),
      'kind': 'update',
      'problemId': id,
      'date': now.toIso8601String(),
      'text': 'متابعة المشكلة: $text',
      'feelings': <String>[],
    });
    progressControllers[id]?.clear();
    await store.save();
    if (mounted) _notice('اتسجلت خطوة جديدة في تقدمك.');
  }

  Future<void> _markResolved(Map<String, dynamic> problem) async {
    final now = DateTime.now();
    problem['status'] = 'resolved';
    problem['progress'] = 100;
    final updates = (problem['updates'] as List? ?? <dynamic>[])
        .cast<Map<String, dynamic>>();
    updates.add({'date': now.toIso8601String(), 'text': 'المشكلة اتحلت.'});
    problem['updates'] = updates;
    await store.save();
  }

  Future<void> _followWithEunoia(Map<String, dynamic> problem) async {
    final id = problem['id']?.toString() ?? '';
    if ((progressControllers[id]?.text ?? '').trim().isNotEmpty) {
      await _saveProgress(problem);
    }
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('متابعة مع يونويا')),
          body: ChatScreen(problem: problem),
        ),
      ),
    );
  }

  void _notice(String message) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );

  @override
  void dispose() {
    store.removeListener(_refresh);
    gratitudeController.dispose();
    for (final controller in progressControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 42),
        children: [
          PageHeading(
            eyebrow: 'كلماتك ومساحتك',
            title: 'يومياتي',
            subtitle: 'مشاكلك وخطواتك الصغيرة ومساحة للحاجات اللي فرّحتك.',
          ),
          const SizedBox(height: 18),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('المشاكل اللي سجلتيها',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                        color: AppColors.gold,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                if (store.problemPlans.isEmpty)
                  Text('لما تفكي مشكلة، هتظهر هنا مع إجاباتك وموعد المراجعة.',
                      textAlign: TextAlign.right,
                      style: TextStyle(color: AppColors.muted))
                else
                  ...store.problemPlans.reversed.map(_problemCard),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _gratitudeCard(),
        ],
      );

  Widget _problemCard(Map<String, dynamic> problem) {
    final id = problem['id']?.toString() ?? '';
    final controller =
        progressControllers.putIfAbsent(id, TextEditingController.new);
    final isExpanded = expanded.contains(id);
    final resolved = problem['status'] == 'resolved';
    final progress =
        resolved ? 100 : ((problem['progress'] as num?)?.toInt() ?? 0);
    final due = DateTime.tryParse(problem['dueAt']?.toString() ?? '');
    final answers = (problem['answers'] as List? ?? const [])
        .map((e) => e.toString())
        .toList();
    final updates = problem['updates'] as List? ?? const [];
    final lastUpdate = updates.isEmpty ? null : updates.last as Map;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.rail,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('المشكلة: ${problem['title'] ?? ''}',
            textAlign: TextAlign.right,
            style: TextStyle(
                color: AppColors.cream,
                fontWeight: FontWeight.bold,
                fontSize: 16)),
        if (answers.length > 1 || answers.length > 2) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: .6),
                borderRadius: BorderRadius.circular(14)),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (answers.length > 1)
                    Text('أكتر جزء شاغلني: ${answers[1]}',
                        textAlign: TextAlign.right,
                        style: TextStyle(color: AppColors.muted, height: 1.6)),
                  if (answers.length > 2)
                    Text('اللي أتمنى يتغير: ${answers[2]}',
                        textAlign: TextAlign.right,
                        style: TextStyle(color: AppColors.muted, height: 1.6)),
                ]),
          ),
        ],
        const SizedBox(height: 8),
        Text('موعد المراجعة: ${due == null ? 'بعد أسبوع' : _date(due)}',
            textAlign: TextAlign.right,
            style: TextStyle(color: AppColors.coral, fontSize: 11)),
        if (isExpanded) ...[
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
                child: Text('نسبة التقدم',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                        color: AppColors.cream, fontWeight: FontWeight.bold))),
            Text('$progress%',
                style: TextStyle(
                    color: resolved ? const Color(0xFF8BBF96) : AppColors.gold,
                    fontSize: 19,
                    fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 6),
          LinearProgressIndicator(
              value: progress / 100,
              minHeight: 7,
              color: resolved ? const Color(0xFF8BBF96) : AppColors.gold,
              backgroundColor: AppColors.border,
              borderRadius: BorderRadius.circular(8)),
          const SizedBox(height: 10),
          Text(
              lastUpdate == null
                  ? 'إيه اللي حصل من آخر مرة؟'
                  : 'آخر مرة: ${lastUpdate['text']}',
              textAlign: TextAlign.right,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.muted, fontSize: 12)),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            minLines: 2,
            maxLines: 4,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            decoration: const InputDecoration(
                hintText: 'اكتب إيه اللي حصل من آخر مرة...'),
          ),
          const SizedBox(height: 8),
          Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 4,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _followWithEunoia(problem),
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('تابعيها مع يونويا'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _saveProgress(problem),
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('احفظي التقدم'),
                ),
              ]),
        ],
        const SizedBox(height: 4),
        Row(children: [
          if (!resolved)
            TextButton.icon(
              onPressed: () => _markResolved(problem),
              icon: const Icon(Icons.check_circle_outline, size: 17),
              label: const Text('المشكلة اتحلت'),
            )
          else
            Text('المشكلة اتحلت ✓', style: TextStyle(color: AppColors.gold)),
          const Spacer(),
          TextButton.icon(
            onPressed: () => setState(
                () => isExpanded ? expanded.remove(id) : expanded.add(id)),
            icon: Icon(
                isExpanded ? Icons.expand_less : Icons.trending_up_rounded,
                size: 18),
            label: Text(isExpanded ? 'إخفاء سجل التقدم' : 'سجل تقدمك'),
          ),
        ]),
      ]),
    );
  }

  Widget _gratitudeCard() => AppCard(
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('مساحة الامتنان',
              textAlign: TextAlign.right,
              style: TextStyle(
                  color: AppColors.coral, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text('إيه حاجة صغيرة فرّحتك النهارده؟',
              textAlign: TextAlign.right,
              style: TextStyle(
                  color: AppColors.gold,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          TextField(
            controller: gratitudeController,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            decoration:
                const InputDecoration(hintText: 'حتى لو تفصيلة بسيطة...'),
          ),
          Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                  onPressed: _saveGratitude,
                  icon: const Icon(Icons.favorite_border),
                  label: const Text('احفظي اللحظة'))),
          for (final entry in store.entries
              .where((e) => e['kind'] == 'gratitude')
              .toList()
              .reversed
              .take(3))
            Padding(
                padding: const EdgeInsets.only(top: 7),
                child: Text('♡  ${entry['text']}',
                    textAlign: TextAlign.right,
                    style: TextStyle(color: AppColors.muted))),
        ]),
      );

  String _date(DateTime date) => '${date.day}/${date.month}/${date.year}';
}

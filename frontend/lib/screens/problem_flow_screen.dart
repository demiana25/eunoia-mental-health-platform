import 'package:flutter/material.dart';

import '../data/eunoia_store.dart';
import '../data/problem_logic.dart';
import '../theme/app_theme.dart';
import '../widgets/cinematic_background.dart';
import 'chat_screen.dart';

class ProblemFlowScreen extends StatefulWidget {
  const ProblemFlowScreen({super.key});

  @override
  State<ProblemFlowScreen> createState() => _ProblemFlowScreenState();
}

class _ProblemFlowScreenState extends State<ProblemFlowScreen> {
  final _answers = List.generate(3, (_) => TextEditingController());
  int _step = 0;
  static const _questions = [
    ('إيه المشكلة اللي محتاج تتعامل معاها؟', 'اكتبها من غير ما تحلها دلوقتي.'),
    ('إمتى بدأت المشكلة دي؟', 'من إمتى المشكلة دي مأثرة عليك؟'),
    (
      'إيه تأثير المشكلة دي في حياتك؟',
      'احكي عن تأثيرها على يومك أو مشاعرك أو علاقاتك.',
    ),
  ];

  Future<void> _next() async {
    if (_answers[_step].text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('اكتب إجابتك أو خطوة صغيرة قبل المتابعة.'),
        ),
      );
      return;
    }
    if (_step < _questions.length - 1) {
      setState(() => _step++);
      return;
    }

    final store = EunoiaStore.instance;
    final now = DateTime.now();
    final plan = ProblemLogic.create(
      title: _answers.first.text.trim(),
      answers: _answers.map((answer) => answer.text.trim()).toList(),
    );
    final id = plan['id'];
    store.problemPlans.add(plan);
    store.entries.add({
      'id': id,
      'kind': 'problem',
      'problemId': id,
      'date': now.toIso8601String(),
      'text':
<<<<<<< Updated upstream
          'المشكلة: ${plan['title']}\nأكتر جزء شاغلني: ${_answers[1].text.trim()}\nاللي أتمنى يتغير: ${_answers[2].text.trim()}',
=======
          'المشكلة: ${plan['title']}\nبدأت: ${_answers[1].text.trim()}\nتأثيرها: ${_answers[2].text.trim()}',
>>>>>>> Stashed changes
      'feelings': <String>[],
    });
    await store.save();
    if (!mounted) return;
<<<<<<< Updated upstream
    final startChat = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('اتسجلت في يومياتك'),
        content: const Text(
            'تحب نفكر سوا في خطوات صغيرة تبدأ بيها؟ هتلاقي الخطة والمتابعة اليومية في يومياتك.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('بعدين')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('يلا نفكر')),
        ],
      ),
    );
    if (!mounted) return;
    if (startChat == true) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('نفكر في خطوات')),
            body: ChatScreen(problem: plan),
          ),
        ),
      );
    } else {
      Navigator.pop(context);
    }
=======
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('نفكر في خطوات')),
          body: ChatScreen(problem: plan),
        ),
      ),
    );
>>>>>>> Stashed changes
  }

  @override
  void dispose() {
    for (final answer in _answers) {
      answer.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = _questions[_step];
    return Scaffold(
      appBar: AppBar(title: const Text('نفكّها خطوة خطوة')),
      body: CinematicBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: ListView(
              padding: const EdgeInsets.all(22),
              children: [
                Text(
                  'مساحة ترتيب مشكلة',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: AppColors.coral,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'نفكّها خطوة خطوة',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'مش لازم توصل للحل كله دلوقتي. نبدأ بخطوة واحدة مناسبة.',
                  textAlign: TextAlign.right,
                  style: TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 24),
                _glowCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Text(
                            'الخطوة ${_step + 1} من ${_questions.length}',
                            style: TextStyle(
                              color: AppColors.coral,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          ...List.generate(
                            _questions.length,
                            (index) => Container(
                              width: 24,
                              height: 5,
                              margin: const EdgeInsets.only(left: 6),
                              decoration: BoxDecoration(
                                color: index <= _step
                                    ? AppColors.gold
                                    : AppColors.border,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_step > 0) ...[
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.rail,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            'المشكلة: ${_answers[0].text}',
                            textAlign: TextAlign.right,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: AppColors.muted),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350),
                        child: Text(
                          current.$1,
                          key: ValueKey(_step),
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: AppColors.gold,
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        current.$2,
                        textAlign: TextAlign.right,
                        style: TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        key: ValueKey('answer-$_step'),
                        controller: _answers[_step],
                        autofocus: true,
                        maxLines: 1,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _next(),
                        decoration: InputDecoration(
                          hintText: _step == 0
                              ? 'اكتب المشكلة هنا...'
                              : 'اكتب إجابتك براحتك...',
                          filled: true,
                          fillColor: AppColors.rail,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          FilledButton(
                            onPressed: _next,
                            child: Text(
                              _step == _questions.length - 1
                                  ? 'احفظ في يومياتي'
                                  : 'كمّل',
                            ),
                          ),
                          const Spacer(),
                          if (_step > 0)
                            OutlinedButton(
                              onPressed: () => setState(() => _step--),
                              child: const Text('السابق'),
                            ),
                        ],
                      ),
                      if (_step == _questions.length - 1) ...[
                        const SizedBox(height: 14),
                        Text(
                          'هنحدد لك موعد مراجعة بعد ٧ أيام، وتقدر تتابع التقدم من يومياتك.',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _glowCard({required Widget child}) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: .93),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.gold.withValues(alpha: .32)),
          boxShadow: [
            BoxShadow(
                color: AppColors.gold.withValues(alpha: .15), blurRadius: 32),
          ],
        ),
        child: child,
      );
}

class ProblemUpdateScreen extends StatefulWidget {
  const ProblemUpdateScreen({super.key, required this.problem});
  final Map<String, dynamic> problem;

  @override
  State<ProblemUpdateScreen> createState() => _ProblemUpdateScreenState();
}

class _ProblemUpdateScreenState extends State<ProblemUpdateScreen> {
  final _note = TextEditingController();

  Future<void> _saveUpdate() async {
    final text = _note.text.trim();
    if (text.isEmpty) return;
    final now = DateTime.now();
    final updates = (widget.problem['updates'] as List? ?? <dynamic>[])
        .cast<Map<String, dynamic>>();
    updates.add({'date': now.toIso8601String(), 'text': text});
    widget.problem['updates'] = updates;
    widget.problem['progress'] =
        (((widget.problem['progress'] as num?)?.toInt() ?? 0) + 20).clamp(
      0,
      95,
    );
    final store = EunoiaStore.instance;
    store.entries.add({
      'id': now.microsecondsSinceEpoch.toString(),
      'kind': 'update',
      'problemId': widget.problem['id'],
      'date': now.toIso8601String(),
      'text': 'متابعة المشكلة: $text',
      'feelings': <String>[],
    });
    await store.save();
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('إيه اللي حصل من آخر مرة؟')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              widget.problem['title'] as String? ?? '',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: AppColors.gold,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _note,
              autofocus: true,
              minLines: 4,
              maxLines: 7,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _saveUpdate(),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              decoration: const InputDecoration(
                hintText: 'خطوة عملتها، حاجة اتغيرت، أو حاجة لسه شاغلاك...',
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
                onPressed: _saveUpdate, child: const Text('احفظ التقدم')),
          ],
        ),
      );
}
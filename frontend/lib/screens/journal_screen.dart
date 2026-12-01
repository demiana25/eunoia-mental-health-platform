import 'package:flutter/material.dart';

import '../data/eunoia_store.dart';
import '../data/problem_logic.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/checkin_sheet.dart';
import '../widgets/problem_card.dart';
import 'chat_screen.dart';
import 'problem_flow_screen.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key, this.onTab});
  final ValueChanged<int>? onTab;

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final store = EunoiaStore.instance;
  final gratitudeController = TextEditingController();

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

  // بيفتح نفس جلسة المشكلة (مش جلسة جديدة كل مرة)
  void _openChat(Map<String, dynamic> problem) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('مع يونويا')),
          body: ChatScreen(problem: problem),
        ),
      ),
    );
  }

  Future<void> _checkin(Map<String, dynamic> problem) async {
    final r = await showCheckinSheet(context, problem);
    if (!mounted || r == null) return;
    if (r == 'stuck' || r == 'more') {
      _openChat(problem);
    } else if (r == 'resolved') {
      _notice('مبروك! المشكلة اتحلت.');
    } else {
      _notice('اتسجلت متابعتك. نكمل بكرة.');
    }
  }

  void _notice(String message) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );

  @override
  void dispose() {
    store.removeListener(_refresh);
    gratitudeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final all = store.problemPlans.reversed.toList();
    final active = all.where((p) => !ProblemLogic.isResolved(p)).toList();
    final resolved = all.where(ProblemLogic.isResolved).toList();

    Widget card(Map<String, dynamic> p) => ProblemJourneyCard(
          key: ValueKey(p['id']),
          problem: p,
          onChat: () => _openChat(p),
          onCheckin: () => _checkin(p),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 42),
      children: [
        PageHeading(
          eyebrow: 'كلماتك ومساحتك',
          title: 'يومياتي',
          subtitle: 'مشاكلك وخطواتك الصغيرة ومساحة للحاجات اللي فرّحتك.',
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text('مشاكلك وخطواتك',
                  style: TextStyle(
                      color: AppColors.gold,
                      fontSize: 22,
                      fontWeight: FontWeight.bold)),
            ),
            FilledButton.tonalIcon(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ProblemFlowScreen())),
              icon: const Icon(Icons.add_rounded),
              label: const Text('مشكلة جديدة'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (all.isEmpty)
          AppCard(
            child: Text(
                'لما تسجّل مشكلة، هتتحول لخطة بخطوات صغيرة، ويونويا هيتابع معاك كل يوم من غير ضغط.',
                style: TextStyle(color: AppColors.muted, height: 1.7)),
          )
        else ...[
          for (final p in active) card(p),
          if (resolved.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('اللي اتحلت',
                style: TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.bold,
                    fontSize: 15)),
            const SizedBox(height: 8),
            for (final p in resolved) card(p),
          ],
        ],
        const SizedBox(height: 10),
        _gratitudeCard(),
      ],
    );
  }

  Widget _gratitudeCard() => AppCard(
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('مساحة الامتنان',
              textAlign: TextAlign.start,
              style: TextStyle(
                  color: AppColors.coral, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text('إيه حاجة صغيرة فرّحتك النهارده؟',
              style: TextStyle(
                  color: AppColors.gold,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          TextField(
            controller: gratitudeController,
            textDirection: TextDirection.rtl,
            decoration:
                const InputDecoration(hintText: 'حتى لو تفصيلة بسيطة...'),
          ),
          Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.tonalIcon(
                  onPressed: _saveGratitude,
                  icon: const Icon(Icons.favorite_border),
                  label: const Text('احفظ اللحظة'))),
          for (final entry in store.entries
              .where((e) => e['kind'] == 'gratitude')
              .toList()
              .reversed
              .take(3))
            Padding(
                padding: const EdgeInsets.only(top: 7),
                child: Text('♡  ${entry['text']}',
                    style: TextStyle(color: AppColors.muted))),
        ]),
      );
}
import 'package:flutter/material.dart';

import '../data/eunoia_store.dart';
import '../data/problem_logic.dart';
import '../theme/app_theme.dart';

/// كارت "رحلة المشكلة" في اليوميات: تقدم + خطوات + متابعة + كمّل مع يونويا.
class ProblemJourneyCard extends StatefulWidget {
  const ProblemJourneyCard({
    super.key,
    required this.problem,
    required this.onChat,
    required this.onCheckin,
  });

  final Map<String, dynamic> problem;
  final VoidCallback onChat, onCheckin;

  @override
  State<ProblemJourneyCard> createState() => _ProblemJourneyCardState();
}

class _ProblemJourneyCardState extends State<ProblemJourneyCard> {
  final store = EunoiaStore.instance;
  bool _details = false;

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _toggle(String id) async {
    ProblemLogic.toggleStep(widget.problem, id);
    await store.save();
  }

  Future<void> _remove(String id) async {
    ProblemLogic.removeStep(widget.problem, id);
    await store.save();
  }

  Future<void> _resolve() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('المشكلة اتحلت؟'),
        content: const Text(
          'هتتنقل لقسم المشاكل اللي اتحلت، وتقدر تفضل تشوفها.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('لسه'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('اتحلت'),
          ),
        ],
      ),
    );
    if (ok == true) await ProblemLogic.markResolved(store, widget.problem);
  }

  Future<void> _deleteProblem() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف المشكلة؟'),
        content: const Text(
          'هتتحذف المشكلة وخطواتها وسجل متابعتها من يومياتك.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('احذف'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    final id = widget.problem['id']?.toString();
    store.problemPlans.removeWhere((p) => p['id']?.toString() == id);
    store.entries.removeWhere((e) => e['problemId']?.toString() == id);
    final sessionId = widget.problem['chatSessionId']?.toString();
    if (sessionId != null && sessionId.isNotEmpty) {
      store.chatSessions.removeWhere((s) => s['id'] == sessionId);
      store.chat.removeWhere((m) => m['sessionId'] == sessionId);
    }
    await store.save();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.problem;
    ProblemLogic.ensure(p);
    final resolved = ProblemLogic.isResolved(p);
    final steps = ProblemLogic.steps(p);
    final done = steps.where((s) => s['status'] == 'done').length;
    final progress = ProblemLogic.progressOf(p);
    final due = ProblemLogic.isCheckinDue(p);
    final next = ProblemLogic.nextCheckinAt(p);
    final last = ProblemLogic.lastCheckin(p);
    final accent = resolved ? AppColors.moodColor('رايق') : AppColors.gold;
    final answers =
        (p['answers'] as List? ?? const []).map((e) => e.toString()).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: due ? AppColors.coral : AppColors.border,
          width: due ? 1.6 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: .08),
            blurRadius: 20,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ---- العنوان + التقدم ----
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.moodColor('قلقان').withValues(alpha: .5),
                ),
                child: Icon(
                  Icons.extension_rounded,
                  color: AppColors.cream,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (p['title'] ?? '').toString(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.cream,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        height: 1.4,
                      ),
                    ),
                    Text(
                      resolved
                          ? 'اتحلت'
                          : (steps.isEmpty
                              ? 'لسه من غير خطوات'
                              : '$done من ${steps.length} خطوات'),
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'حذف المشكلة',
                onPressed: _deleteProblem,
                icon: Icon(Icons.delete_outline, color: AppColors.coral),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 52,
                height: 52,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: progress / 100,
                        strokeWidth: 5,
                        color: accent,
                        backgroundColor: AppColors.border,
                      ),
                    ),
                    Text(
                      '$progress%',
                      style: TextStyle(
                        color: AppColors.cream,
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // ---- متابعة النهارده ----
          if (!resolved && due) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.coral.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.coral.withValues(alpha: .5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'فيه متابعة النهارده',
                    style: TextStyle(
                      color: AppColors.coral,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ProblemLogic.checkinQuestion(p),
                    style: TextStyle(
                      color: AppColors.cream,
                      height: 1.6,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FilledButton.icon(
                      onPressed: widget.onCheckin,
                      icon: const Icon(Icons.event_available_rounded, size: 20),
                      label: const Text('نتابع'),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (!resolved && steps.isNotEmpty && next != null) ...[
            const SizedBox(height: 10),
            Text(
              'المتابعة الجاية: ${ProblemLogic.whenLabel(next)}',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
          ],

          // ---- الخطوات ----
          const SizedBox(height: 14),
          Text(
            'خطوات الخطة',
            style: TextStyle(
              color: AppColors.gold,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          if (steps.isEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'لسه مفيش خطوات. خلّي يونويا تقترح عليك خطوات صغيرة تبدأ بيها.',
              style: TextStyle(color: AppColors.muted, height: 1.6),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                onPressed: widget.onChat,
                icon: const Icon(Icons.lightbulb_outline, size: 20),
                label: const Text('نفكر سوا في خطوات'),
              ),
            ),
          ] else
            for (final s in steps)
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: resolved ? null : () => _toggle(s['id'].toString()),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      Icon(
                        s['status'] == 'done'
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: s['status'] == 'done'
                            ? AppColors.moodColor('رايق')
                            : AppColors.muted,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          (s['text'] ?? '').toString(),
                          style: TextStyle(
                            color: s['status'] == 'done'
                                ? AppColors.muted
                                : AppColors.cream,
                            height: 1.5,
                            decoration: s['status'] == 'done'
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                      if (_details && !resolved)
                        IconButton(
                          tooltip: 'حذف الخطوة',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _remove(s['id'].toString()),
                          icon: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.muted,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          // ---- آخر متابعة ----
          if (last != null) ...[
            const SizedBox(height: 12),
            Text(
              'آخر متابعة: ${ProblemLogic.answerLabels[last['answer']] ?? ''} · ${ProblemLogic.whenLabel(DateTime.tryParse(last['date']?.toString() ?? '') ?? DateTime.now())}',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
          ],

          // ---- الأزرار ----
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.tonalIcon(
                onPressed: widget.onChat,
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 19),
                label: const Text('كمّل مع يونويا'),
              ),
              if (!resolved && steps.isNotEmpty && !due)
                TextButton.icon(
                  onPressed: widget.onCheckin,
                  icon: const Icon(Icons.event_available_rounded, size: 19),
                  label: const Text('سجّل متابعة'),
                ),
              if (!resolved)
                TextButton.icon(
                  onPressed: _resolve,
                  icon: const Icon(Icons.check_circle_outline, size: 19),
                  label: const Text('المشكلة اتحلت'),
                ),
              TextButton.icon(
                onPressed: () => setState(() => _details = !_details),
                icon: Icon(
                  _details ? Icons.expand_less : Icons.expand_more,
                  size: 20,
                ),
                label: Text(_details ? 'إخفاء التفاصيل' : 'التفاصيل'),
              ),
            ],
          ),

          // ---- التفاصيل ----
          if (_details) ...[
            const Divider(height: 24),
            if (answers.isNotEmpty)
              Text(
                'إيه المشكلة؟ ${answers[0]}',
                style: TextStyle(color: AppColors.muted, height: 1.6),
              ),
            if (answers.length > 1)
              Text(
                'إمتى بدأت المشكلة دي؟ ${answers[1]}',
                style: TextStyle(color: AppColors.muted, height: 1.6),
              ),
            if (answers.length > 2)
              Text(
                'إيه تأثير المشكلة في حياتك؟ ${answers[2]}',
                style: TextStyle(color: AppColors.muted, height: 1.6),
              ),
            const SizedBox(height: 10),
            Text(
              'سجل المتابعات',
              style: TextStyle(
                color: AppColors.gold,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            if (ProblemLogic.checkins(p).isEmpty)
              Text(
                'لسه مفيش متابعات.',
                style: TextStyle(color: AppColors.muted, fontSize: 13),
              )
            else
              for (final c in ProblemLogic.checkins(p).reversed.take(6))
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '${ProblemLogic.whenLabel(DateTime.tryParse(c['date']?.toString() ?? '') ?? DateTime.now())} · ${ProblemLogic.answerLabels[c['answer']] ?? ''}${(c['note'] ?? '').toString().isEmpty ? '' : ' — ${c['note']}'}',
                    style: TextStyle(
                      color: AppColors.cream,
                      fontSize: 13.5,
                      height: 1.5,
                    ),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}

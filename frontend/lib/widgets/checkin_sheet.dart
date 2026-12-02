import 'package:flutter/material.dart';
<<<<<<< Updated upstream
=======
import 'package:flutter/services.dart';
>>>>>>> Stashed changes

import '../data/eunoia_store.dart';
import '../data/problem_logic.dart';
import '../theme/app_theme.dart';

/// ورقة المتابعة اليومية. بترجّع:
/// 'done' | 'partial' | 'notyet' | 'stuck' (إجابة المتابعة)،
/// أو 'resolved' (المشكلة اتحلت)، أو 'more' (محتاج خطوات تانية)، أو null (قفلها).
Future<String?> showCheckinSheet(
        BuildContext context, Map<String, dynamic> problem) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: _CheckinSheet(problem: problem),
      ),
    );

class _CheckinSheet extends StatefulWidget {
  const _CheckinSheet({required this.problem});
  final Map<String, dynamic> problem;

  @override
  State<_CheckinSheet> createState() => _CheckinSheetState();
}

class _CheckinSheetState extends State<_CheckinSheet> {
  final store = EunoiaStore.instance;
  final _note = TextEditingController();
  String? _answer;
  bool _saving = false;

  static const _options = [
    ('done', 'عملتها', Icons.check_circle_outline),
    ('partial', 'عملت جزء منها', Icons.timelapse_rounded),
    ('notyet', 'لسه', Icons.hourglass_empty_rounded),
    ('stuck', 'محتاج مساعدة فيها', Icons.support_agent_rounded),
  ];

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final a = _answer;
    if (a == null || _saving) return;
    setState(() => _saving = true);
    await ProblemLogic.checkin(store, widget.problem, a, note: _note.text);
    if (mounted) Navigator.pop(context, a);
  }

  Future<void> _resolve() async {
    await ProblemLogic.markResolved(store, widget.problem);
    if (mounted) Navigator.pop(context, 'resolved');
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.problem;
    final title = (p['title'] ?? '').toString();
    final step = ProblemLogic.currentStep(p);
    final allDone = step == null && ProblemLogic.steps(p).isNotEmpty;

<<<<<<< Updated upstream
    return Padding(
      padding: EdgeInsets.fromLTRB(
          22, 22, 22, 22 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('متابعة «$title»',
                style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (step == null) ...[
              Text(
                  allDone
                      ? 'كل الخطوات اللي حددناها خلصت. إيه اللي بعد كده؟'
                      : 'لسه مفيش خطوات للمشكلة دي. تحب نفكر فيها سوا؟',
                  style: TextStyle(
                      color: AppColors.cream, fontSize: 16, height: 1.7)),
              const SizedBox(height: 16),
              Wrap(spacing: 10, runSpacing: 8, children: [
                if (allDone)
                  FilledButton.icon(
                      onPressed: _resolve,
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('المشكلة اتحلت')),
                OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context, 'more'),
                    icon: const Icon(Icons.lightbulb_outline),
                    label: Text(allDone ? 'محتاج خطوة تانية' : 'نفكر سوا')),
              ]),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: AppColors.rail,
                    borderRadius: BorderRadius.circular(16)),
                child: Text('الخطوة: ${step['text']}',
                    style: TextStyle(
                        color: AppColors.cream,
                        fontWeight: FontWeight.w600,
                        height: 1.6)),
              ),
              const SizedBox(height: 14),
              Text('عملت الخطوة دي؟',
                  style: TextStyle(
                      color: AppColors.cream,
                      fontSize: 17,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              for (final o in _options)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: _answer == o.$1
                        ? AppColors.gold.withValues(alpha: .16)
                        : AppColors.rail,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => setState(() => _answer = o.$1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 13),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: _answer == o.$1
                                  ? AppColors.gold
                                  : AppColors.border,
                              width: _answer == o.$1 ? 1.6 : 1),
                        ),
                        child: Row(children: [
                          Icon(o.$3, color: AppColors.gold, size: 22),
                          const SizedBox(width: 12),
                          Text(o.$2,
                              style: TextStyle(
                                  color: AppColors.cream, fontSize: 15.5)),
                        ]),
                      ),
                    ),
                  ),
                ),
              TextField(
                controller: _note,
                minLines: 1,
                maxLines: 3,
                textDirection: TextDirection.rtl,
                decoration:
                    const InputDecoration(hintText: 'تحب تضيف حاجة؟ (اختياري)'),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: _answer == null || _saving ? null : _submit,
                child: const Text('تمام'),
              ),
            ],
          ],
=======
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.enter &&
            _answer != null) {
          _submit();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            22, 22, 22, 22 + MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('متابعة «$title»',
                  style: TextStyle(
                      color: AppColors.gold,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              if (step == null) ...[
                Text(
                    allDone
                        ? 'كل الخطوات اللي حددناها خلصت. إيه اللي بعد كده؟'
                        : 'لسه مفيش خطوات للمشكلة دي. تحب نفكر فيها سوا؟',
                    style: TextStyle(
                        color: AppColors.cream, fontSize: 16, height: 1.7)),
                const SizedBox(height: 16),
                Wrap(spacing: 10, runSpacing: 8, children: [
                  if (allDone)
                    FilledButton.icon(
                        onPressed: _resolve,
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('المشكلة اتحلت')),
                  OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context, 'more'),
                      icon: const Icon(Icons.lightbulb_outline),
                      label: Text(allDone ? 'محتاج خطوة تانية' : 'نفكر سوا')),
                ]),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: AppColors.rail,
                      borderRadius: BorderRadius.circular(16)),
                  child: Text('الخطوة: ${step['text']}',
                      style: TextStyle(
                          color: AppColors.cream,
                          fontWeight: FontWeight.w600,
                          height: 1.6)),
                ),
                const SizedBox(height: 14),
                Text('عملت الخطوة دي؟',
                    style: TextStyle(
                        color: AppColors.cream,
                        fontSize: 17,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                for (final o in _options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: _answer == o.$1
                          ? AppColors.gold.withValues(alpha: .16)
                          : AppColors.rail,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => setState(() => _answer = o.$1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 13),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: _answer == o.$1
                                    ? AppColors.gold
                                    : AppColors.border,
                                width: _answer == o.$1 ? 1.6 : 1),
                          ),
                          child: Row(children: [
                            Icon(o.$3, color: AppColors.gold, size: 22),
                            const SizedBox(width: 12),
                            Text(o.$2,
                                style: TextStyle(
                                    color: AppColors.cream, fontSize: 15.5)),
                          ]),
                        ),
                      ),
                    ),
                  ),
                TextField(
                  controller: _note,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) {
                    if (_answer != null) _submit();
                  },
                  textDirection: TextDirection.rtl,
                  decoration: const InputDecoration(
                      hintText: 'تحب تضيف حاجة؟ (اختياري)'),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: _answer == null || _saving ? null : _submit,
                  child: const Text('تمام'),
                ),
              ],
            ],
          ),
>>>>>>> Stashed changes
        ),
      ),
    );
  }
<<<<<<< Updated upstream
}
=======
}
>>>>>>> Stashed changes

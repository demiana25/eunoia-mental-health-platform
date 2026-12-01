import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/daily_messages.dart';
import '../data/eunoia_store.dart';
import '../data/mood_logic.dart';
import '../data/problem_logic.dart';
import '../data/recommendation_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/checkin_sheet.dart';
import '../widgets/companion_bear.dart';
import '../widgets/mood_faces.dart';
import '../widgets/next_step_card.dart';
import '../widgets/sky_scene.dart';
import 'breathing_screen.dart';
import 'chat_screen.dart';
import 'problem_flow_screen.dart';
import 'tension_relief_screen.dart';

const _reasons = [
  'نوم',
  'دراسة',
  'شغل',
  'أهل',
  'أصحاب',
  'صحة',
  'مفيش سبب معين',
];

class _Suggest {
  const _Suggest(this.label, this.icon, this.run);
  final String label;
  final IconData icon;
  final VoidCallback run;
}

/// الصفحة الرئيسية: مشهد هادي، الدبدوب بيسألك، وبيرد عليك بعد ما تختاري.
/// [onSelect] بتغيّر التاب: 1 يومياتي، 2 احكي، 5 خطة الأمان.
class HomeTab extends StatefulWidget {
  const HomeTab({super.key, required this.onSelect});

  final ValueChanged<int> onSelect;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final store = EunoiaStore.instance;
  String? _selected;
  final Set<String> _tags = {};
  int _shuffle = 0;
  bool _showTags = false;
  Set<String> _dismissed = {};

  @override
  void initState() {
    super.initState();
    _readToday();
    store.addListener(_onStore);
    RecommendationEngine.loadDismissed().then((d) {
      if (mounted) setState(() => _dismissed = d);
    });
  }

  @override
  void dispose() {
    store.removeListener(_onStore);
    super.dispose();
  }

  void _onStore() {
    if (mounted) setState(_readToday);
  }

  void _readToday() {
    final e = MoodLogic.todayEntry(store);
    _selected = e?['label'] as String?;
    _tags
      ..clear()
      ..addAll(((e?['tags'] as List?) ?? const []).map((t) => t.toString()));
  }

  Future<void> _pick(MoodOption o) async {
    if (_selected == o.label) return;
    HapticFeedback.selectionClick();
    setState(() {
      _selected = o.label;
      _shuffle = 0;
      _tags.clear();
      _showTags = false;
    });
    await MoodLogic.save(store, o.label, o.level);
  }

  Future<void> _toggleTag(String tag) async {
    setState(() => _tags.contains(tag) ? _tags.remove(tag) : _tags.add(tag));
    await MoodLogic.saveTags(store, _tags);
  }

  void _push(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  Future<void> _run(Recommendation rec) async {
    switch (rec.action) {
      case RecAction.breathe:
        _push(const BreathingScreen());
        break;
      case RecAction.relax:
        _push(const TensionReliefScreen());
        break;
      case RecAction.talk:
        widget.onSelect(2);
        break;
      case RecAction.journal:
        widget.onSelect(1);
        break;
      case RecAction.newProblem:
        _push(const ProblemFlowScreen());
        break;
      case RecAction.safety:
        widget.onSelect(5);
        break;
      case RecAction.problemChat:
        final p = ProblemLogic.findById(store, rec.payload);
        if (p != null) _openProblemChat(p);
        break;
      case RecAction.checkin:
        final p = ProblemLogic.findById(store, rec.payload);
        if (p == null) break;
        final r = await showCheckinSheet(context, p);
        if (!mounted || r == null) break;
        if (r == 'stuck' || r == 'more') _openProblemChat(p);
        break;
    }
  }

  void _openProblemChat(Map<String, dynamic> p) => _push(Scaffold(
        appBar: AppBar(title: const Text('مع يونويا')),
        body: ChatScreen(problem: p),
      ));

  Future<void> _dismiss(String id) async {
    setState(() => _dismissed = {..._dismissed, id});
    await RecommendationEngine.dismiss(id);
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h >= 5 && h < 12) return 'صباح الخير';
    if (h >= 12 && h < 18) return 'نهارك سعيد';
    return 'مساء الخير';
  }

  (_Suggest, _Suggest?) _suggestionsFor(String label) {
    final talk = _Suggest(
        'عايز أتكلم', Icons.chat_bubble_outline, () => widget.onSelect(2));
    final journal = (String text) =>
        _Suggest(text, Icons.edit_note_rounded, () => widget.onSelect(1));
    switch (label) {
      case 'مبسوط':
        return (journal('سجّل اللحظة دي في يومياتك'), null);
      case 'رايق':
        return (journal('اكتب اللي في بالك'), null);
      case 'متوازن':
        return (talk, null);
      case 'قلقان':
        return (
          _Suggest('ناخد نفس سوا', Icons.air_rounded,
              () => _push(const BreathingScreen())),
          talk
        );
      default:
        return (
          _Suggest('أخفف التوتر', Icons.self_improvement_rounded,
              () => _push(const TensionReliefScreen())),
          talk
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final level = selected == null
        ? 0
        : kMoodOptions.firstWhere((o) => o.label == selected).level;
    final color = AppColors.moodColor(selected);
    final name = store.name.trim();
    // قواعد المزاج الفوري مستبعدة هنا لأن ردها بيظهر جنب الدبدوب
    final rec = RecommendationEngine.pick(store,
        dismissed: _dismissed, includeMoodNow: false);

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: SkyScene(dark: AppColors.darkMode, hour: DateTime.now().hour),
        ),
        LayoutBuilder(builder: (context, box) {
          final wide = box.maxWidth >= 768;
          final side = wide ? 32.0 : 16.0;
          final centered = (box.maxWidth - 560) / 2;
          final hPad = centered > side ? centered : side;
          // الدبدوب بيصغّر لو الشاشة قصيرة، علشان الوجوه تفضل ظاهرة من غير scroll
          final bearW = ((box.maxHeight - 500) * 210 / 255)
              .clamp(120.0, wide ? 230.0 : 190.0)
              .toDouble();
          return ListView(
            padding: EdgeInsets.fromLTRB(hPad, wide ? 24 : 12, hPad, 40),
            children: [
              Text(
                '${_greeting()}${name.isEmpty ? '' : '، $name'}',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: AppColors.cream,
                    fontSize: wide ? 26 : 22,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),

              // ---------- الدبدوب بيتكلم ----------
              _bubble(context, selected, color),
              Center(child: CompanionBear(level: level, width: bearW)),
              const SizedBox(height: 6),

              // ---------- الوجوه ----------
              Container(
                padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: .72),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppColors.border),
                ),
                child: LayoutBuilder(builder: (context, b) {
                  final slot = b.maxWidth / kMoodOptions.length;
                  final face = (slot - 10).clamp(44.0, 70.0).toDouble();
                  return Row(children: [
                    for (final o in kMoodOptions)
                      Expanded(
                        child: MoodFace(
                          option: o,
                          size: face,
                          selected: selected == o.label,
                          dimmed: selected != null && selected != o.label,
                          onTap: () => _pick(o),
                        ),
                      ),
                  ]);
                }),
              ),

              // ---------- الخطوة الجاية (بعد الاختيار) ----------
              AnimatedSize(
                duration: motionMs(context, 450),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: selected == null
                    ? const SizedBox(width: double.infinity)
                    : _Reveal(key: ValueKey(selected), child: _extras(selected, color)),
              ),

              // ---------- خطوتك الجاية (توصية واحدة بسببها) ----------
              AnimatedSize(
                duration: motionMs(context, 450),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: rec == null
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(top: 18),
                        child: _Reveal(
                          key: ValueKey(rec.id),
                          child: NextStepCard(
                            rec: rec,
                            onGo: () {
                              _run(rec);
                              _dismiss(rec.id);
                            },
                            onDismiss: () => _dismiss(rec.id),
                          ),
                        ),
                      ),
              ),

              // ---------- حاجات تانية ----------
              const SizedBox(height: 26),
              Text('أو نعمل حاجة تانية؟',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted, fontSize: 14)),
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  _Pill(
                      label: 'ناخد نفس سوا',
                      icon: Icons.air_rounded,
                      accent: AppColors.moodColor('رايق'),
                      onTap: () => _push(const BreathingScreen())),
                  _Pill(
                      label: 'أخفف التوتر',
                      icon: Icons.self_improvement_rounded,
                      accent: AppColors.moodColor('مضغوط'),
                      onTap: () => _push(const TensionReliefScreen())),
                  _Pill(
                      label: 'عايز أتكلم',
                      icon: Icons.chat_bubble_outline_rounded,
                      accent: AppColors.moodColor('متوازن'),
                      onTap: () => widget.onSelect(2)),
                  _Pill(
                      label: 'نفكّ مشكلة',
                      icon: Icons.extension_rounded,
                      accent: AppColors.moodColor('قلقان'),
                      onTap: () => _push(const ProblemFlowScreen())),
                ],
              ),
              const SizedBox(height: 18),
              Center(
                child: TextButton.icon(
                  onPressed: () => widget.onSelect(5),
                  icon: Icon(Icons.shield_outlined, size: 18, color: AppColors.gold),
                  label: Text('افتح خطة الأمان لو الدنيا تقلت عليك',
                      style: TextStyle(color: AppColors.gold, fontSize: 14)),
                ),
              ),
            ],
          );
        }),
      ],
    );
  }

  // الفقاعة: قبل الاختيار = سؤال، بعده = رسالة على لسان الدبدوب.
  Widget _bubble(BuildContext context, String? selected, Color color) {
    final Widget content;
    if (selected == null) {
      content = Column(
        key: const ValueKey('hello'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('إزيك النهارده؟',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppColors.cream,
                  fontSize: 23,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('اختار الوجه اللي شبه إحساسك، وأنا هنا معاك.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 15, height: 1.6)),
          const SizedBox(height: 6),
        ],
      );
    } else {
      final index = MoodLogic.messageIndex(selected, _shuffle);
      final msg = dailyMessages[index];
      final fav = store.favoriteDailyMessages.contains(index);
      content = Column(
        key: ValueKey('msg-$selected-$index'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(msg.text,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppColors.cream,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  height: 1.75)),
          const SizedBox(height: 6),
          Text(msg.note,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 15, height: 1.6)),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'رسالة تانية',
                onPressed: () => setState(() => _shuffle++),
                icon: Icon(Icons.refresh_rounded, color: AppColors.muted),
              ),
              IconButton(
                tooltip: fav ? 'إزالة من المفضلة' : 'حفظ في المفضلة',
                onPressed: () async {
                  setState(() => fav
                      ? store.favoriteDailyMessages.remove(index)
                      : store.favoriteDailyMessages.add(index));
                  await store.save();
                },
                icon: Icon(fav ? Icons.favorite : Icons.favorite_border,
                    color: fav ? AppColors.coral : AppColors.muted),
              ),
            ],
          ),
        ],
      );
    }
    return _Bubble(
      border: selected == null ? AppColors.border : color,
      child: AnimatedSwitcher(
          duration: motionMs(context, 350), child: content),
    );
  }

  // الاقتراح + "إيه اللي أثّر؟" + رابط خطة الأمان للمزاج الصعب.
  Widget _extras(String label, Color color) {
    final (primary, secondary) = _suggestionsFor(label);
    final low = label == 'قلقان' || label == 'مضغوط';
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: primary.run,
                icon: Icon(primary.icon, size: 20),
                label: Text(primary.label),
              ),
              if (secondary != null)
                OutlinedButton.icon(
                  onPressed: secondary.run,
                  icon: Icon(secondary.icon, size: 20),
                  label: Text(secondary.label),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.cream,
                    backgroundColor: AppColors.surface.withValues(alpha: .6),
                    side: BorderSide(color: AppColors.border),
                  ),
                ),
            ],
          ),
          TextButton.icon(
            onPressed: () => setState(() => _showTags = !_showTags),
            icon: Icon(_showTags ? Icons.expand_less : Icons.expand_more,
                size: 20, color: AppColors.muted),
            label: Text('إيه اللي أثّر؟ (اختياري)',
                style: TextStyle(color: AppColors.muted, fontSize: 13.5)),
          ),
          if (_showTags)
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in _reasons)
                  ChoiceChip(
                    label: Text(r),
                    selected: _tags.contains(r),
                    showCheckmark: false,
                    onSelected: (_) => _toggleTag(r),
                    selectedColor: color.withValues(alpha: .55),
                    backgroundColor: AppColors.surface.withValues(alpha: .8),
                    side: BorderSide(
                        color: _tags.contains(r) ? color : AppColors.border),
                    labelStyle:
                        TextStyle(color: AppColors.cream, fontSize: 13.5),
                  ),
              ],
            ),
          if (low)
            TextButton(
              onPressed: () => widget.onSelect(5),
              child: Text('لو الحمل تقيل أوي دلوقتي، افتح خطة الأمان ←',
                  style: TextStyle(color: AppColors.gold, fontSize: 13.5)),
            ),
        ],
      ),
    );
  }
}

// ======================================================================
// فقاعة الكلام (بذيل بيشاور على الدبدوب)
// ======================================================================

class _Bubble extends StatelessWidget {
  const _Bubble({required this.border, required this.child});

  final Color border;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Color?>(
        tween: ColorTween(begin: border, end: border),
        duration: motionMs(context, 500),
        builder: (context, c, _) {
          final col = c ?? border;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: col, width: 1.6),
                  boxShadow: [
                    BoxShadow(
                        color: col.withValues(alpha: .18),
                        blurRadius: 28,
                        offset: const Offset(0, 10)),
                  ],
                ),
                child: child,
              ),
              Transform.translate(
                offset: const Offset(0, -1.6),
                child: CustomPaint(
                  size: const Size(30, 14),
                  painter: _TailPainter(fill: AppColors.surface, stroke: col),
                ),
              ),
            ],
          );
        },
      );
}

class _TailPainter extends CustomPainter {
  const _TailPainter({required this.fill, required this.stroke});
  final Color fill, stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final tri = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(tri, Paint()..color = fill);
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(size.width / 2, size.height)
        ..lineTo(size.width, 0),
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _TailPainter old) =>
      old.fill != fill || old.stroke != stroke;
}

// ======================================================================
// عناصر صغيرة
// ======================================================================

/// ظهور هادي بيشتغل مرة لما تختاري مزاج.
class _Reveal extends StatelessWidget {
  const _Reveal({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: motionMs(context, 650),
        curve: Curves.easeOutCubic,
        builder: (context, v, child) => Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, (1 - v) * 16), child: child),
        ),
        child: child,
      );
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Color.alphaBlend(accent.withValues(alpha: .22),
            AppColors.surface.withValues(alpha: .92)),
        shape: StadiumBorder(
            side: BorderSide(color: accent.withValues(alpha: .6))),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: AppColors.cream),
                const SizedBox(width: 8),
                Text(label,
                    style: TextStyle(
                        color: AppColors.cream,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      );
}
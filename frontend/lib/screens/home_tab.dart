import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/daily_messages.dart';
import '../data/eunoia_store.dart';
import '../data/mood_logic.dart';
import '../theme/app_theme.dart';
import '../widgets/companion_bear.dart';
import '../widgets/mood_faces.dart';
import '../widgets/sky_scene.dart';
import 'breathing_screen.dart';
import 'problem_flow_screen.dart';
import 'tension_relief_screen.dart';

/// الصفحة الرئيسية: مشهد هادي، الدبدوب بيسألك، وبيرد عليك بعد ما تختار.
/// [onSelect] بتغيّر التاب: 1 يومياتي، 2 احكي، 5 خطة الأمان.
class HomeTab extends StatefulWidget {
  const HomeTab(
      {super.key, required this.onSelect, required this.onListenOnly});

  final ValueChanged<int> onSelect;
  final VoidCallback onListenOnly;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final store = EunoiaStore.instance;
  String? _selected;
  int _shuffle = 0;

  @override
  void initState() {
    super.initState();
    _readToday();
    store.addListener(_onStore);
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
  }
    String _greeting() {
    final h = DateTime.now().hour;
    return (h >= 5 && h < 12) ? 'صباح الخير' : 'مساء الخير';
  }

  Future<void> _pick(MoodOption o) async {
    if (_selected == o.label) return;
    HapticFeedback.selectionClick();
    setState(() {
      _selected = o.label;
      _shuffle = 0;
    });
    await MoodLogic.save(store, o.label, o.level);
  }

  void _push(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final level = selected == null
        ? 0
        : kMoodOptions.firstWhere((o) => o.label == selected).level;
    final color = AppColors.moodColor(selected);
    final name = store.name.trim();

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: SkyScene(dark: AppColors.darkMode, hour: DateTime.now().hour),
        ),
        LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth >= 768;
            final side = wide ? 32.0 : 16.0;
            final centered = (box.maxWidth - 840) / 2;
            final hPad = centered > side ? centered : side;
            // الدبدوب بيصغّر لو الشاشة قصيرة، علشان الوجوه تفضل ظاهرة من غير scroll
            final bearW = ((box.maxHeight - 500) * 210 / 255)
                .clamp(120.0, wide ? 230.0 : 190.0)
                .toDouble();
            return ListView(
              padding: EdgeInsets.fromLTRB(hPad, wide ? 24 : 12, hPad, 40),
              children: [
                Text(
              name.isEmpty ? _greeting() : '${_greeting()} يا $name',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.cream,
                    fontSize: wide ? 26 : 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),

                // ---------- الدبدوب بيتكلم ----------
                _bubble(context, selected, color),
                Center(
                  child: CompanionBear(level: level, width: bearW),
                ),
                const SizedBox(height: 6),

                // ---------- الوجوه ----------
                Container(
                  padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: .72),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: LayoutBuilder(
                    builder: (context, b) {
                      final slot = b.maxWidth / kMoodOptions.length;
                      final face = (slot - 10).clamp(44.0, 70.0).toDouble();
                      return Row(
                        children: [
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
                        ],
                      );
                    },
                  ),
                ),

                if (selected == 'قلقان' || selected == 'مضغوط')
                  _moodActions(selected!),
                const SizedBox(height: 24),
                _exercisePanel(level),
                const SizedBox(height: 24),
                Text(
                  'اختار نوع المساحة اللي محتاجها',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.cream,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) =>
                      _supportCards(constraints.maxWidth),
                ),
                const SizedBox(height: 18),
                Center(
                  child: TextButton.icon(
                    onPressed: () => widget.onSelect(5),
                    icon: Icon(
                      Icons.shield_outlined,
                      size: 18,
                      color: AppColors.gold,
                    ),
                    label: Text(
                      'افتح خطة الأمان لو الدنيا تقلت عليك',
                      style: TextStyle(color: AppColors.gold, fontSize: 14),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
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
          Text(
            'أنا هنا معاك',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.cream,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'اختار الوجه اللي شبه إحساسك النهارده.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 15, height: 1.6),
          ),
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
          Text(
            msg.text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.cream,
              fontSize: 21,
              fontWeight: FontWeight.w700,
              height: 1.75,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            msg.note,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 15, height: 1.6),
          ),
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
                  setState(
                    () => fav
                        ? store.favoriteDailyMessages.remove(index)
                        : store.favoriteDailyMessages.add(index),
                  );
                  await store.save();
                },
                icon: Icon(
                  fav ? Icons.favorite : Icons.favorite_border,
                  color: fav ? AppColors.coral : AppColors.muted,
                ),
              ),
            ],
          ),
        ],
      );
    }
    return _Bubble(
      border: selected == null ? AppColors.border : color,
      child: AnimatedSwitcher(duration: motionMs(context, 350), child: content),
    );
  }

  Widget _exercisePanel(int level) => LayoutBuilder(
        builder: (context, constraints) {
          final bear = CompanionBear(level: level, width: 120);
          final content = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'حاسس إن دماغك مش متظبطة؟ الدنيا ملخبطة ومش عارف تبدأ منين؟',
                textAlign: TextAlign.right,
                style: TextStyle(
                    color: AppColors.cream,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    height: 1.45),
              ),
              const SizedBox(height: 8),
              Text(
                'مش لازم تحل كل حاجة دلوقتي. اختار تمرين يساعدك تهدى خطوة خطوة.',
                textAlign: TextAlign.right,
                style: TextStyle(
                    color: AppColors.muted, fontSize: 15, height: 1.7),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: () => _push(const BreathingScreen()),
                    icon: const Icon(Icons.air_rounded),
                    label: const Text('ناخد نفس سوا'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _push(const TensionReliefScreen()),
                    icon: const Icon(Icons.self_improvement_rounded),
                    label: const Text('تمرين تخفيف التوتر'),
                  ),
                ],
              ),
            ],
          );
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Container(
                padding: EdgeInsets.all(constraints.maxWidth < 600 ? 16 : 24),
                decoration: BoxDecoration(
                  color: AppColors.surface2.withValues(alpha: .96),
                  borderRadius: BorderRadius.circular(28),
                  border:
                      Border.all(color: AppColors.gold.withValues(alpha: .38)),
                  boxShadow: [
                    BoxShadow(
                        color: AppColors.gold.withValues(alpha: .12),
                        blurRadius: 24,
                        offset: const Offset(0, 8))
                  ],
                ),
                child: constraints.maxWidth < 600
                    ? Column(children: [bear, content])
                    : Row(children: [
                        bear,
                        const SizedBox(width: 18),
                        Expanded(child: content)
                      ]),
              ),
            ),
          );
        },
      );

  Widget _moodActions(String mood) {
    final anxious = mood == 'قلقان';
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 8,
        children: [
          FilledButton.icon(
            onPressed: () => _push(
              anxious ? const BreathingScreen() : const TensionReliefScreen(),
            ),
            icon: Icon(
              anxious ? Icons.air_rounded : Icons.self_improvement_rounded,
            ),
            label: Text(anxious ? 'تمرين التنفس' : 'تمرين التوتر'),
          ),
          OutlinedButton.icon(
            onPressed: () => widget.onSelect(5),
            icon: const Icon(Icons.shield_outlined),
            label: const Text('خطة الأمان'),
          ),
        ],
      ),
    );
  }

  Widget _supportCards(double width) {
    final cards = <Widget>[
      _actionCard(
          icon: Icons.hearing_outlined,
          title: 'عايز أفضفض',
          body: 'مساحة تسمعك من غير أحكام.',
          onTap: widget.onListenOnly),
      _actionCard(
          icon: Icons.forum_outlined,
          title: 'عايز أتكلم وأفكر',
          body: 'حوار يساعدك ترتب أفكارك.',
          onTap: () => widget.onSelect(2)),
      _actionCard(
          icon: Icons.extension_rounded,
          title: 'نفكّ مشكلة',
          body: 'اكتب المشكلة وابدأ حوارًا لإيجاد خطوات.',
          onTap: () => _push(const ProblemFlowScreen())),
    ];
    if (width < 690) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final card in cards)
            SizedBox(
                width: 220,
                child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child: card))
        ]),
      );
    }
    return Row(children: [
      for (var i = 0; i < cards.length; i++) ...[
        if (i > 0) const SizedBox(width: 12),
        Expanded(child: cards[i]),
      ],
    ]);
  }

  Widget _actionCard({
    required IconData icon,
    required String title,
    required String body,
    required VoidCallback onTap,
  }) =>
      _homeCard(
        icon: icon,
        title: title,
        body: body,
        color: AppColors.gold,
        onTap: onTap,
      );

  Widget _homeCard({
    required IconData icon,
    required String title,
    required String body,
    required Color color,
    required VoidCallback onTap,
    String? action,
  }) =>
      Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: color.withValues(alpha: .55)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(icon, color: color, size: 30),
                const SizedBox(height: 10),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.cream,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted, height: 1.55),
                ),
                if (action != null) ...[
                  const SizedBox(height: 12),
                  FilledButton(onPressed: onTap, child: Text(action)),
                ],
              ],
            ),
          ),
        ),
      );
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
                      offset: const Offset(0, 10),
                    ),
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

/// ظهور هادي بيشتغل مرة لما تختار مزاج.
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
          child: Transform.translate(
              offset: Offset(0, (1 - v) * 16), child: child),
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
        color: Color.alphaBlend(
          accent.withValues(alpha: .22),
          AppColors.surface.withValues(alpha: .92),
        ),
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
                Text(
                  label,
                  style: TextStyle(
                    color: AppColors.cream,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

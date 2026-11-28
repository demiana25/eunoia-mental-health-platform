// ignore_for_file: use_build_context_synchronously, prefer_const_constructors_in_immutables

import 'package:flutter/material.dart';

import '../data/eunoia_store.dart';
import '../data/daily_messages.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';
import 'breathing_screen.dart';
import 'tension_relief_screen.dart';
import 'chat_screen.dart';
import 'journal_screen.dart';
import 'profile_screen.dart';
import 'rating_screen.dart';
import 'safety_screen.dart';
import 'problem_flow_screen.dart';
import 'favorite_messages_screen.dart';
import '../widgets/eunoia_bear.dart';

class DashboardScreen extends StatefulWidget {
  DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int index = 0;

  final store = EunoiaStore.instance;

  String? selectedMood;
  bool _dailyMessageHovered = false;

  final moods = const [
    ('مبسوط', '😄'),
    ('رايق', '😌'),
    ('متوازن', '😐'),
    ('قلقان', '😟'),
    ('مضغوط', '😣'),
  ];

  @override
  void initState() {
    super.initState();
    store.addListener(_refresh);
    store.load();
  }

  @override
  void dispose() {
    store.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) {
      final today = DateUtils.dateOnly(DateTime.now());
      final todayMoods = store.moods.where((mood) {
        final date = DateTime.tryParse(mood['date']?.toString() ?? '');
        return date != null && DateUtils.isSameDay(date, today);
      }).toList();
      selectedMood = todayMoods.isEmpty
          ? null
          : todayMoods.last['label'] as String?;
      setState(() {});
    }
  }

  Future<void> _selectMood(String mood) async {
    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    setState(() => selectedMood = mood);
    store.moods.removeWhere((entry) {
      final date = DateTime.tryParse(entry['date']?.toString() ?? '');
      return date != null && DateUtils.isSameDay(date, today);
    });
    store.moods.add({'label': mood, 'date': now.toIso8601String()});
    await store.save();
  }

  void _select(int i) {
    setState(() => index = i);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _home(),
      JournalScreen(onTab: _select),
      ChatScreen(),
      RatingScreen(),
      ProfileScreen(onTab: _select),
      SafetyScreen(),
      const FavoriteMessagesScreen(),
    ];

    return AppScaffold(
      title: 'يونويا · مساحتك الآمنة',
      selectedIndex: index,
      onSelect: _select,
      child: pages[index],
    );
  }

  // ================= HOME =================

  Widget _home() => LayoutBuilder(builder: (context, constraints) {
        final wide = constraints.maxWidth >= 768;
        final items = [
          (
            'أنا سامعك',
            'فضفض براحتك، من غير أحكام ولا استعجال.',
            Icons.hearing_rounded,
            2
          ),
          (
            'فهم إحساسك',
            'احكي اللي شاغلك وخد وقتك في ترتيب أفكارك.',
            Icons.cloud_outlined,
            2
          ),
          (
            'فكّي المشكلة',
            'نكتبها ونقسمها لخطوات صغيرة وواضحة.',
            Icons.extension_rounded,
            -1
          ),
        ];
        return ListView(
            padding: EdgeInsets.fromLTRB(
                wide ? 40 : 15, wide ? 28 : 14, wide ? 40 : 15, 36),
            children: [
              _moodTracker(),
              const SizedBox(height: 14),
              _dailyMessageCard(),
              const SizedBox(height: 18),
              _heroCard(),
              const SizedBox(height: 28),
              Text('إيه اللي محتاجه دلوقتي؟',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                      color: AppColors.cream,
                      fontSize: 24,
                      fontWeight: FontWeight.bold)),
              Text('اختار اللي محتاجه دلوقتي',
                  textAlign: TextAlign.right,
                  style: TextStyle(color: AppColors.muted)),
              const SizedBox(height: 16),
              LayoutBuilder(builder: (context, box) {
                final columns =
                    box.maxWidth > 880 ? 3 : (box.maxWidth > 550 ? 2 : 1);
                return GridView.count(
                  crossAxisCount: columns,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: columns == 1 ? 2.05 : 1.55,
                  children: [
                    for (final item in items)
                      _quickCard(item.$1, item.$2, item.$3, item.$4)
                  ],
                );
              }),
              const SizedBox(height: 8),
              Center(
                  child: Text('♡ · خدها واحدة واحدة · EUNOIA',
                      style: TextStyle(color: AppColors.muted, fontSize: 12))),
            ],
          );
      });

  Widget _moodTracker() => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(23),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('حاسس بإيه دلوقتي؟',
                textAlign: TextAlign.right,
                style: TextStyle(
                    color: AppColors.cream,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text('اختار أقرب إحساس ليك، وتقدر تغيّره في أي وقت.',
                textAlign: TextAlign.right,
                style: TextStyle(color: AppColors.muted, fontSize: 12)),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final mood in moods)
                  ChoiceChip(
                    selected: selectedMood == mood.$1,
                    onSelected: (_) => _selectMood(mood.$1),
                    selectedColor: AppColors.gold.withValues(alpha: .24),
                    backgroundColor: AppColors.rail,
                    side: BorderSide(
                      color: selectedMood == mood.$1
                          ? AppColors.gold
                          : AppColors.border,
                    ),
                    label: Text('${mood.$2}  ${mood.$1}'),
                    labelStyle: TextStyle(
                      color: selectedMood == mood.$1
                          ? AppColors.gold
                          : AppColors.cream,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ],
        ),
      );

  // ================= HERO CARD =================

  Widget _dailyMessageCard() {
    final dayNumber = DateUtils.dateOnly(DateTime.now())
        .difference(DateTime(2024, 1, 1))
        .inDays;
    final uplifting = selectedMood == 'مبسوط' || selectedMood == 'رايق';
    final messageStart = selectedMood == null
        ? 0
        : uplifting
            ? upliftingDailyMessageStart
            : supportiveDailyMessageStart;
    final messageCount = selectedMood == null
        ? upliftingDailyMessageStart
        : uplifting
            ? supportiveDailyMessageStart - upliftingDailyMessageStart
            : dailyMessages.length - supportiveDailyMessageStart;
    final messageIndex = messageStart + (dayNumber % messageCount);
    final message = dailyMessages[messageIndex];
    final isFavorite = store.favoriteDailyMessages.contains(messageIndex);
    return MouseRegion(
      onEnter: (_) => setState(() => _dailyMessageHovered = true),
      onExit: (_) => setState(() => _dailyMessageHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _dailyMessageHovered ? -6 : 0, 0),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.gold.withValues(alpha: _dailyMessageHovered ? .72 : .32)),
          boxShadow: [
            BoxShadow(
              color: AppColors.gold.withValues(alpha: _dailyMessageHovered ? .22 : .07),
              blurRadius: _dailyMessageHovered ? 25 : 12,
              spreadRadius: _dailyMessageHovered ? 1 : 0,
              offset: Offset(0, _dailyMessageHovered ? 10 : 2),
            ),
          ],
        ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(Icons.wb_sunny_outlined, color: AppColors.gold),
          const SizedBox(width: 9),
          Expanded(child: Text('رسالة ليك النهارده', textAlign: TextAlign.right,
              style: TextStyle(color: AppColors.gold, fontSize: 17, fontWeight: FontWeight.bold))),
          IconButton(
            tooltip: isFavorite ? 'إزالة من المفضلة' : 'حفظ في المفضلة',
            onPressed: () async {
              setState(() {
                if (isFavorite) {
                  store.favoriteDailyMessages.remove(messageIndex);
                } else {
                  store.favoriteDailyMessages.add(messageIndex);
                }
              });
              await store.save();
            },
            icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? AppColors.coral : AppColors.muted),
          ),
        ]),
        const SizedBox(height: 8),
        Text(message.text, textAlign: TextAlign.right,
            style: TextStyle(color: AppColors.cream, fontSize: 19, fontWeight: FontWeight.w700, height: 1.7)),
        const SizedBox(height: 5),
        Text(message.note, textAlign: TextAlign.right,
            style: TextStyle(color: AppColors.muted, height: 1.6)),
      ]),
      ),
    );
  }

  Widget _heroCard() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.gold.withValues(alpha: .25)),
          boxShadow: [
            BoxShadow(
                color: AppColors.gold.withValues(alpha: .18),
                blurRadius: 38,
                spreadRadius: 1)
          ],
        ),
        child: LayoutBuilder(builder: (context, box) {
          final compact = box.maxWidth < 570;
          final bear = const EunoiaBear();
          final copy = Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('مساحة صغيرة ليك وسط الرحمة',
                  style: TextStyle(
                      color: AppColors.gold,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              RichText(
                  textAlign: TextAlign.right,
                  text: TextSpan(
                    style: TextStyle(
                        color: AppColors.cream,
                        fontSize: compact ? 27 : 35,
                        fontWeight: FontWeight.bold,
                        height: 1.35),
                    children: [
                      const TextSpan(text: 'حاسس إن دماغك '),
                      TextSpan(
                          text: 'مش متظبطة؟',
                          style: TextStyle(color: AppColors.coral)),
                      const TextSpan(
                          text: '\nالدنيا ملخبطة ومش عارف تبدأ منين؟'),
                    ],
                  )),
              const SizedBox(height: 10),
              Text(
                  'ولا يهمك... مش لازم تحلي كل حاجة دلوقتي، نهدى سوا وبعدها ناخدها واحدة واحدة.',
                  textAlign: TextAlign.right,
                  style: TextStyle(color: AppColors.muted, height: 1.7)),
              const SizedBox(height: 18),
              Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const BreathingScreen())),
                      icon: const Icon(Icons.air_rounded),
                      label: const Text('ناخد نفس سوا'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TensionReliefScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.accessibility_new_rounded),
                      label: const Text('أخفف التوتر'),
                    ),
                    OutlinedButton.icon(
                        onPressed: () => _select(2),
                        icon: const Icon(Icons.chat_bubble_outline),
                        label: const Text('عايز أتكلم')),
                  ]),
            ],
          );
          return compact
              ? Column(children: [bear, const SizedBox(height: 4), copy])
              : Row(textDirection: TextDirection.ltr, children: [
                  SizedBox(width: 215, child: bear),
                  const SizedBox(width: 16),
                  Expanded(child: copy)
                ]);
        }),
      );

  // ================= QUICK CARDS =================

  Widget _quickCard(String title, String description, IconData icon, int tab) =>
      _GlowHoverCard(
        onTap: () {
          if (tab == -1) {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ProblemFlowScreen()));
          } else {
            _select(tab);
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: AppColors.surface2,
                    borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, color: AppColors.gold, size: 23)),
            const SizedBox(height: 12),
            Text(title,
                textAlign: TextAlign.right,
                style: TextStyle(
                    color: AppColors.cream,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text(description,
                textAlign: TextAlign.right,
                style: TextStyle(
                    color: AppColors.muted, fontSize: 13, height: 1.5)),
          ],
        ),
      );
}

class _GlowHoverCard extends StatefulWidget {
  const _GlowHoverCard({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback onTap;
  @override
  State<_GlowHoverCard> createState() => _GlowHoverCardState();
}

class _GlowHoverCardState extends State<_GlowHoverCard> {
  bool _hover = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            padding: const EdgeInsets.all(19),
            transform: Matrix4.translationValues(0, _hover ? -5 : 0, 0),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                  color: _hover
                      ? AppColors.gold.withValues(alpha: .6)
                      : AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: _hover ? .24 : .12),
                  blurRadius: _hover ? 26 : 16,
                  spreadRadius: _hover ? 1 : 0,
                )
              ],
            ),
            child: widget.child,
          ),
        ),
      );
}

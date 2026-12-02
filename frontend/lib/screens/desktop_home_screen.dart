import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/eunoia_store.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/cinematic_background.dart';
import '../widgets/theme_toggle_button.dart';
import 'auth_screen.dart';

class DesktopHomeScreen extends StatefulWidget {
  const DesktopHomeScreen({super.key});

  @override
  State<DesktopHomeScreen> createState() => _DesktopHomeScreenState();
}

class _DesktopHomeScreenState extends State<DesktopHomeScreen> {
  static const double _navHeight = 76;

  final _scroll = ScrollController();

  final _homeKey = GlobalKey();
  final _featuresKey = GlobalKey();
  final _aboutKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    EunoiaStore.instance.addListener(_onThemeChanged);
  }

  void _onThemeChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    EunoiaStore.instance.removeListener(_onThemeChanged);
    _scroll.dispose();
    super.dispose();
  }

  /// بما إن كل الـ sections متبنية دايمًا (SingleChildScrollView + Column)
  /// فالـ key.currentContext عمره ما بيبقى null، والتنقل شغال من أي قسم لأي قسم.
  void _goTo(GlobalKey key) {
    if (!_scroll.hasClients) return;

    final targetContext = key.currentContext;
    if (targetContext == null) return;

    final targetObject = targetContext.findRenderObject();
    if (targetObject is! RenderBox) return;

    final viewport = RenderAbstractViewport.maybeOf(targetObject);
    if (viewport == null) return;

    // الـ offset المطلوب عشان بداية القسم تظهر فوق، ونطرح ارتفاع النافبار.
    final reveal = viewport.getOffsetToReveal(targetObject, 0.0).offset;
    final targetOffset = (reveal - _navHeight).clamp(
      _scroll.position.minScrollExtent,
      _scroll.position.maxScrollExtent,
    );

    _scroll.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOutCubic,
    );
  }

  void _openAuth(bool register) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AuthScreen(startAsRegister: register),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CinematicBackground(
        child: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                controller: _scroll,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _hero(),
                    _features(),
                    _about(),
                    _footer(),
                  ],
                ),
              ),
            ),
            Positioned(top: 0, left: 0, right: 0, child: _navbar()),
          ],
        ),
      ),
    );
  }

  // ================= NAVBAR =================

  Widget _navbar() {
    return Container(
      height: _navHeight,
      padding: const EdgeInsets.symmetric(horizontal: 45),
      decoration: BoxDecoration(
        color: AppColors.rail,
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Row(
        children: [
          BrandMark(
            light: AppColors.darkMode,
            compact: true,
            arabic: true,
          ),
          const Spacer(),
          _navButton('الرئيسية', () => _goTo(_homeKey)),
          _navButton('المزايا', () => _goTo(_featuresKey)),
          _navButton('عن يونويا', () => _goTo(_aboutKey)),
          const SizedBox(width: 15),
          ThemeToggleButton(compact: true),
          const SizedBox(width: 15),
          OutlinedButton(
            onPressed: () => _openAuth(false),
            child: const Text('تسجيل الدخول'),
          ),
          const SizedBox(width: 10),
          FilledButton(
            onPressed: () => _openAuth(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: Colors.white,
            ),
            child: const Text('ابدأ الآن'),
          ),
        ],
      ),
    );
  }

  Widget _navButton(String label, VoidCallback action) {
    return TextButton(
      onPressed: action,
      child: Text(
        label,
        style: TextStyle(
          color: AppColors.muted,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ================= HERO =================

  Widget _hero() {
    return Container(
      key: _homeKey,
      constraints: const BoxConstraints(minHeight: 540),
      padding: const EdgeInsets.fromLTRB(65, 112, 65, 42),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1150),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _tag(),
                    const SizedBox(height: 25),
                    Text(
                      'مساحة أهدأ\nلنفسك',
                      textAlign: TextAlign.right,
                      style: GoogleFonts.amiri(
                        color: AppColors.gold,
                        fontSize: 58,
                        height: 1.25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      'تقدر هنا تطمّن على نفسك، وتلاحظ أنماطك، وتلاقي خطوات صغيرة للأمام. بلا أحكام، بلا ضغوط، وبلا تشخيص.',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 17,
                        height: 1.9,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton.icon(
                          onPressed: () => _openAuth(true),
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('ابدأ مساحتك'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.gold,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 25,
                              vertical: 19,
                            ),
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () => _openAuth(false),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.cream,
                            side: BorderSide(color: AppColors.border),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 25,
                              vertical: 19,
                            ),
                          ),
                          child: const Text('عندي حساب بالفعل'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 65),
              Expanded(
                flex: 5,
                child: _welcomePanel(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.eco_outlined, color: AppColors.gold, size: 17),
          const SizedBox(width: 9),
          Text(
            'رفاهية هادئة · من غير تشخيص',
            style: TextStyle(
              color: AppColors.gold,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _welcomePanel() {
    return Container(
      padding: const EdgeInsets.all(35),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: .92),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.spa_outlined, color: AppColors.gold, size: 42),
          const SizedBox(height: 22),
          Text(
            'ابدأ من هنا',
            style: TextStyle(
              color: AppColors.gold,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'مش لازم يكون عندك كل الإجابات. أحيانًا خطوة صغيرة كفاية.',
            style: TextStyle(
              color: AppColors.cream,
              fontSize: 19,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 28),
          _miniFeature(Icons.air, 'خد لحظة للتنفّس'),
          _miniFeature(Icons.edit_note, 'اكتب اللي جواك'),
          _miniFeature(Icons.favorite_border, 'جهّز خطة أمانك'),
        ],
      ),
    );
  }

  Widget _miniFeature(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Row(
        children: [
          Icon(icon, color: AppColors.gold, size: 23),
          const SizedBox(width: 13),
          Text(
            label,
            style: TextStyle(color: AppColors.muted, fontSize: 14),
          ),
        ],
      ),
    );
  }

  // ================= FEATURES =================

  Widget _features() {
    final items = [
      (
        Icons.air,
        'تنفّس هادئ',
        'تمارين تنفّس بسيطة تقدر تبدأها وتوقفها وقت ما تحب.',
      ),
      (
        Icons.edit_note,
        'يومياتك',
        'مساحة خاصة تكتب فيها أفكارك وإحساسك براحتك.',
      ),
      (
        Icons.forum_outlined,
        'احكي',
        'مساحة كلام تجريبية تساعدك ترتب أفكارك.',
      ),
      (
        Icons.insights_outlined,
        'متابعة اختيارية',
        'لاحظ التغيّر في إحساسك مع الوقت من غير درجات.',
      ),
      (
        Icons.favorite_border,
        'خطة الأمان',
        'اكتب خطوات وأشخاص تقدر ترجع لهم وقت الضغط.',
      ),
      (
        Icons.lock_outline,
        'الخصوصية',
        'مساحتك الشخصية مرتبطة بحسابك.',
      ),
      (
        Icons.face_retouching_natural_outlined,
        'تحليل تعابير الوش (Facial Emotion)',
        'تحليل عميق للفيديو بالـ CNN الذكي بيقرأ تعابير الوش الدقيقة والمشاعر من غير أي مجهود منك.',
      ),
      (
        Icons.mic_none_outlined,
        'كشف نبرة الصوت والضغط (Voice Stress)',
        'استخراج بصمة الصوت بترددات MFCC عشان يلقط نبرة كلامك ومستوى الضغط والتوتر بمنتهى الدقة.',
      ),
    ];

    return Container(
      key: _featuresKey,
      padding: const EdgeInsets.symmetric(horizontal: 65, vertical: 48),
      color: AppColors.rail.withValues(alpha: .55),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1150),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'كل اللي تحتاجه في مكان واحد',
                style: GoogleFonts.amiri(
                  color: AppColors.gold,
                  fontSize: 35,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'مساحات دعم نفسي مع تقنيات ذكية متطورة لفهم مشاعرك وصوتك.',
                style: TextStyle(color: AppColors.muted, fontSize: 16),
              ),
              const SizedBox(height: 35),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1030),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 2.25,
                    ),
                    itemBuilder: (context, i) {
                      final item = items[i];
                      return _featureCard(
                        item.$1,
                        item.$2,
                        item.$3,
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _featureCard(IconData icon, String title, String body) {
    return _HoverFeatureCard(
      icon: icon,
      title: title,
      body: body,
    );
  }

  // ================= ABOUT =================

  Widget _about() {
    return Container(
      key: _aboutKey,
      padding: const EdgeInsets.symmetric(horizontal: 65, vertical: 90),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            children: [
              Icon(Icons.eco_outlined, color: AppColors.gold, size: 35),
              const SizedBox(height: 18),
              Text(
                'يونويا مساحة ليك',
                textAlign: TextAlign.center,
                style: GoogleFonts.amiri(
                  color: AppColors.cream,
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                'أداة للتأمل والدعم الذاتي. تساعدك تلاحظ مشاعرك وتتعامل معاها بهدوء، لكنها ليست تشخيصًا أو بديلًا عن المساعدة المتخصصة.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 16,
                  height: 1.9,
                ),
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: () => _openAuth(true),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 18,
                  ),
                ),
                child: const Text('أنشئ مساحتك'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _footer() {
    return Container(
      padding: const EdgeInsets.all(25),
      color: AppColors.rail,
      child: Center(
        child: Text(
          'EUNOIA · رفاهيتك ملك لك',
          style: TextStyle(color: AppColors.muted),
        ),
      ),
    );
  }
}

class _HoverFeatureCard extends StatefulWidget {
  const _HoverFeatureCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  State<_HoverFeatureCard> createState() => _HoverFeatureCardState();
}

class _HoverFeatureCardState extends State<_HoverFeatureCard> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => hovered = true),
      onExit: (_) => setState(() => hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.translationValues(0, hovered ? -5 : 0, 0),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
          boxShadow: hovered
              ? [
                  BoxShadow(
                    color: AppColors.gold.withValues(alpha: .15),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(widget.icon, color: AppColors.gold, size: 29),
            const SizedBox(height: 14),
            Text(
              widget.title,
              style: TextStyle(
                color: AppColors.cream,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                widget.body,
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

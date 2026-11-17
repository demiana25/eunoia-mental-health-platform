
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/eunoia_store.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/cinematic_background.dart';
import '../widgets/theme_toggle_button.dart';
import 'auth_screen.dart';

class MobileHomeScreen extends StatefulWidget {
  const MobileHomeScreen({super.key});

  @override
  State<MobileHomeScreen> createState() => _MobileHomeScreenState();
}

class _MobileHomeScreenState extends State<MobileHomeScreen> {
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
    super.dispose();
  }

  void _openAuthh(BuildContext context, bool register) {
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
        child: SafeArea(
          child: Column(
            children: [
              _appBar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 35),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _hero(context),
                      const SizedBox(height: 35),
                      _sectionTitle(
                        'مساحتك في يونويا',
                        'أدوات بسيطة تساعدك تهتم بنفسك.',
                      ),
                      const SizedBox(height: 18),
                      _features(),
                      const SizedBox(height: 35),
                      _about(),
                      const SizedBox(height: 25),
                      _disclaimer(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= APP BAR =================

  Widget _appBar() {
    return Container(
      height: 65,
      padding: const EdgeInsets.symmetric(horizontal: 17),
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
          ThemeToggleButton(compact: true),
        ],
      ),
    );
  }

  // ================= HERO =================

  Widget _hero(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.eco_outlined, color: AppColors.gold, size: 17),
                const SizedBox(width: 8),
                Text(
                  'رفاهية هادئة · من غير تشخيص',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 27),
        Text(
          'مساحة أهدأ',
          textAlign: TextAlign.right,
          style: GoogleFonts.cairo(
            color: AppColors.gold,
            fontSize: 39,
            fontWeight: FontWeight.w800,
            height: 1.4,
          ),
        ),
        Text(
          'لنفسك',
          textAlign: TextAlign.right,
          style: GoogleFonts.cairo(
            color: AppColors.cream,
            fontSize: 39,
            fontWeight: FontWeight.w800,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 13),
        Text(
          'تقدر هنا تطمّن على نفسك، وتلاحظ أنماطك، وتلاقي خطوات صغيرة للأمام. بلا أحكام، بلا ضغوط، وبلا تشخيص.',
          textAlign: TextAlign.right,
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 14,
            height: 1.9,
          ),
        ),
        const SizedBox(height: 25),
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            onPressed: () => _openAuthh(context, true),
            icon: const Icon(Icons.arrow_back),
            label: const Text('ابدأ مساحتك'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: AppColors.forestDark,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 50,
          child: OutlinedButton(
            onPressed: () => _openAuthh(context, false),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.cream,
              side: BorderSide(color: AppColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: const Text('تسجيل الدخول'),
          ),
        ),
        const SizedBox(height: 25),
        _welcomeCard(),
      ],
    );
  }

  Widget _welcomeCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.spa_outlined, color: AppColors.gold, size: 32),
          const SizedBox(height: 14),
          Text(
            'ابدأ من المكان اللي أنت فيه',
            style: TextStyle(
              color: AppColors.gold,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            'مش لازم يكون عندك كل الإجابات. أحيانًا خطوة صغيرة كفاية.',
            style: TextStyle(
              color: AppColors.muted,
              height: 1.8,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ================= FEATURES =================

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          textAlign: TextAlign.right,
          style: GoogleFonts.cairo(
            color: AppColors.gold,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          textAlign: TextAlign.right,
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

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
        'اكتب اللي في بالك من غير ترتيب أو أحكام.',
      ),
      (
        Icons.forum_outlined,
        'احكي',
        'مساحة كلام تجريبية تساعدك ترتب أفكارك.',
      ),
      (
        Icons.insights_outlined,
        'متابعة اختيارية',
        'لاحظ التغيّر في إحساسك مع الوقت.',
      ),
      (
        Icons.favorite_border,
        'خطة الأمان',
        'خطوات وأشخاص تقدر ترجع لهم وقت الضغط.',
      ),
      (
        Icons.lock_outline,
        'الخصوصية',
        'مساحتك الشخصية مرتبطة بحسابك.',
      ),
    ];

    return Column(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _featureCard(
              item.$1,
              item.$2,
              item.$3,
            ),
          ),
      ],
    );
  }

  Widget _featureCard(
    IconData icon,
    String title,
    String description,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.gold),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.cream,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= ABOUT =================

  Widget _about() {
    return Container(
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        color: AppColors.rail,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(Icons.eco_outlined, color: AppColors.gold, size: 32),
          const SizedBox(height: 13),
          Text(
            'عن يونويا',
            style: GoogleFonts.cairo(
              color: AppColors.gold,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'يونويا مساحة للتأمل والدعم الذاتي. تساعدك تلاحظ مشاعرك وتتعامل معاها بهدوء، لكنها ليست تشخيصًا أو بديلًا عن المساعدة المتخصصة.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 13,
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _disclaimer() {
    return Text(
      'EUNOIA · رفاهيتك ملك لك\nأداة دعم وتأمل فقط، وليست بديلًا عن الاستشارة المتخصصة.',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: AppColors.muted,
        fontSize: 11,
        height: 1.8,
      ),
    );
  }
}

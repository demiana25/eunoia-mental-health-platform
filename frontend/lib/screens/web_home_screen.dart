
// import 'package:flutter/material.dart';
// import 'package:flutter/rendering.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../data/auth_session.dart';
// import '../data/eunoia_store.dart';
// import '../theme/app_theme.dart';
// import '../widgets/brand_mark.dart';
// import '../widgets/cinematic_background.dart';
// import '../widgets/theme_toggle_button.dart';
// import 'auth_screen.dart';
// import 'dashboard_screen.dart';

// class WebHomeScreen extends StatefulWidget {
//   const WebHomeScreen({super.key});

//   @override
//   State<WebHomeScreen> createState() => _WebHomeScreenState();
// }

// class _WebHomeScreenState extends State<WebHomeScreen> with TickerProviderStateMixin {
//   static const double _navHeight = 68;

//   final _scroll = ScrollController();
//   final _featuresKey = GlobalKey();
//   final _stepsKey = GlobalKey();
//   final _problemKey = GlobalKey();
//   final _solutionKey = GlobalKey();
//   final _toolsKey = GlobalKey();
//   final _privacyKey = GlobalKey();
//   final _aboutKey = GlobalKey();

//   late final AnimationController _boot = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
//   late final AnimationController _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
//   late final AnimationController _float = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);
//   bool _signedIn = false;

//   @override
//   void initState() {
//     super.initState();
//     EunoiaStore.instance.addListener(_onThemeChanged);
//     _boot.forward();
//     _boot.addStatusListener((status) {
//       if (status == AnimationStatus.completed && mounted) {
//         _intro.forward();
//       }
//     });
//     AuthSession.isLoggedIn.then((value) {
//       if (mounted) setState(() => _signedIn = value);
//     });
//   }

//   void _onThemeChanged() {
//     if (mounted) setState(() {});
//   }

//   @override
//   void dispose() {
//     EunoiaStore.instance.removeListener(_onThemeChanged);
//     _scroll.dispose();
//     _boot.dispose();
//     _intro.dispose();
//     _float.dispose();
//     super.dispose();
//   }

//   /// بما إن كل الـ sections متبنية دايمًا (SingleChildScrollView + Column)
//   /// فالـ key.currentContext عمره ما بيبقى null، والتنقل شغال من أي قسم لأي قسم.
//   void _to(GlobalKey key) {
//     if (!_scroll.hasClients) return;

//     final targetContext = key.currentContext;
//     if (targetContext == null) return;

//     final targetObject = targetContext.findRenderObject();
//     if (targetObject is! RenderBox) return;

//     final viewport = RenderAbstractViewport.maybeOf(targetObject);
//     if (viewport == null) return;

//     // الـ offset المطلوب عشان بداية القسم تظهر فوق، ونطرح ارتفاع النافبار.
//     final reveal = viewport.getOffsetToReveal(targetObject, 0.0).offset;
//     final targetOffset = (reveal - _navHeight).clamp(
//       _scroll.position.minScrollExtent,
//       _scroll.position.maxScrollExtent,
//     );

//     _scroll.animateTo(
//       targetOffset,
//       duration: const Duration(milliseconds: 700),
//       curve: Curves.easeInOutCubic,
//     );
//   }

//   Future<void> _openAuth({required bool register}) async {
//     if (_signedIn && !register) {
//       final email = await AuthSession.email;
//       if (email != null) await EunoiaStore.instance.activateAccount(email);
//       if (!mounted) return;
//       Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DashboardScreen()));
//       return;
//     }
//     if (!mounted) return;
//     Navigator.push(context, MaterialPageRoute(builder: (_) => AuthScreen(startAsRegister: register)));
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       body: LayoutBuilder(
//         builder: (context, constraints) {
//           const designWidth = 1280.0;
//           final page = SizedBox(
//             width: constraints.maxWidth < designWidth ? designWidth : constraints.maxWidth,
//             height: constraints.maxHeight,
//             child: CinematicBackground(child: _frame()),
//           );
//           if (constraints.maxWidth >= designWidth) return page;
//           return SingleChildScrollView(scrollDirection: Axis.horizontal, child: page);
//         },
//       ),
//     );
//   }

//   Widget _frame() => Stack(
//         children: [
//           Positioned.fill(
//             child: SingleChildScrollView(
//               controller: _scroll,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   _hero(),
//                   _featuresSection(),
//                   _stepsSection(),
//                   _problemSection(),
//                   _solutionSection(),
//                   _toolsSection(),
//                   _privacySection(),
//                   _aboutSection(),
//                   _footer(),
//                 ],
//               ),
//             ),
//           ),
//           Positioned(top: 0, left: 0, right: 0, child: _nav()),
//           AnimatedBuilder(
//             animation: _boot,
//             builder: (context, _) {
//               if (_boot.isCompleted) return const SizedBox.shrink();
//               final fade = (1.0 - (_boot.value.clamp(0.7, 1.0) - 0.7) / 0.3).clamp(0.0, 1.0);
//               if (fade <= 0.001) return const SizedBox.shrink();
//               return Positioned.fill(
//                 child: IgnorePointer(
//                   child: Opacity(
//                     opacity: fade,
//                     child: ColoredBox(
//                       color: AppColors.background,
//                       child: Center(
//                         child: Text(
//                           'E U N O I A',
//                           style: GoogleFonts.cairo(
//                             color: AppColors.gold,
//                             fontSize: 22,
//                             letterSpacing: 8,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//         ],
//       );

//   Widget _nav() => Container(
//         height: _navHeight,
//         padding: const EdgeInsets.symmetric(horizontal: 28),
//         decoration: BoxDecoration(
//           color: AppColors.rail,
//           border: Border(
//             bottom: BorderSide(
//               color: AppColors.border,
//               width: 1,
//             ),
//           ),
//         ),
//         child: Row(
//           children: [
//             BrandMark(light: AppColors.darkMode, compact: true, arabic: true),
//             Expanded(
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   _navLink('المزايا', () => _to(_featuresKey)),
//                   _navLink('كيف تعمل', () => _to(_stepsKey)),
//                   _navLink('التحدي', () => _to(_problemKey)),
//                   _navLink('الحل', () => _to(_solutionKey)),
//                   _navLink('الأدوات', () => _to(_toolsKey)),
//                   _navLink('الخصوصية', () => _to(_privacyKey)),
//                   _navLink('عن يونويا', () => _to(_aboutKey)),
//                 ],
//               ),
//             ),
//             ThemeToggleButton(compact: true),
//             const SizedBox(width: 8),
//             TextButton(
//               onPressed: () => _openAuth(register: false),
//               child: Text(
//                 _signedIn ? 'مساحتك' : 'تسجيل الدخول',
//                 style: TextStyle(color: AppColors.cream, fontWeight: FontWeight.w700, fontSize: 13),
//               ),
//             ),
//             const SizedBox(width: 8),
//             _outlineButton(_signedIn ? 'ادخل' : 'ابدأ', () => _openAuth(register: !_signedIn)),
//           ],
//         ),
//       );

//   Widget _navLink(String label, VoidCallback onTap) => TextButton(
//         onPressed: onTap,
//         style: TextButton.styleFrom(
//           padding: const EdgeInsets.symmetric(horizontal: 12),
//           minimumSize: const Size(0, 36),
//         ),
//         child: Text(
//           label,
//           style: TextStyle(color: AppColors.muted, fontSize: 13, fontWeight: FontWeight.w700),
//         ),
//       );

//   Widget _hero() {
//     final fade = CurvedAnimation(parent: _intro, curve: Curves.easeOutCubic);
//     return SizedBox(
//       height: 920,
//       child: FadeTransition(
//         opacity: fade,
//         child: SlideTransition(
//           position: Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero).animate(fade),
//           child: Padding(
//             padding: const EdgeInsets.fromLTRB(72, 120, 72, 28),
//             child: Column(
//               children: [
//                 Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Container(
//                       width: 42,
//                       height: 42,
//                       decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(12)),
//                       child: Icon(Icons.eco_outlined, color: AppColors.forestDark, size: 24),
//                     ),
//                     const SizedBox(width: 12),
//                     Text(
//                       'E U N O I A',
//                       style: GoogleFonts.cairo(color: AppColors.cream, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: 2),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 22),
//                 Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Container(width: 6, height: 6, decoration: BoxDecoration(color: AppColors.gold, shape: BoxShape.circle)),
//                     const SizedBox(width: 8),
//                     Text('رفاهية هادئة · من غير تشخيص', style: TextStyle(color: AppColors.gold, fontSize: 12, letterSpacing: 1.4, fontWeight: FontWeight.w700)),
//                   ],
//                 ),
//                 const SizedBox(height: 14),
//                 Text('فهم أهدأ', style: TextStyle(color: AppColors.muted, fontSize: 14, letterSpacing: 3, fontWeight: FontWeight.w700)),
//                 const SizedBox(height: 8),
//                 Text('مساحة أهدأ', textAlign: TextAlign.center, style: GoogleFonts.cairo(color: AppColors.gold, fontSize: 84, height: 1.02, fontWeight: FontWeight.w800)),
//                 Text('لنفسك', textAlign: TextAlign.center, style: GoogleFonts.cairo(color: AppColors.cream, fontSize: 84, height: 1.02, fontWeight: FontWeight.w800)),
//                 const SizedBox(height: 16),
//                 ConstrainedBox(
//                   constraints: const BoxConstraints(maxWidth: 640),
//                   child: Text(
//                     'تقدر هنا تطمّن على نفسك، وتلاحظ أنماطك، وتلاقي خطوات صغيرة للأمام. بلا أحكام، بلا ضغوط، وبلا تشخيص.',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.8),
//                   ),
//                 ),
//                 const SizedBox(height: 26),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     _outlineButton('ابدأ المساحة', () => _openAuth(register: true), icon: Icons.arrow_back),
//                     const SizedBox(width: 14),
//                     _ghostButton('تسجيل الدخول', () => _openAuth(register: false)),
//                   ],
//                 ),
//                 const SizedBox(height: 36),
//                 _stats(),
//                 const Spacer(),
//                 AnimatedBuilder(
//                   animation: _float,
//                   builder: (context, _) => Transform.translate(
//                     offset: Offset(0, 8 * _float.value),
//                     child: Column(
//                       children: [
//                         Text('مرر لأسفل', style: TextStyle(color: AppColors.muted, fontSize: 11, letterSpacing: 2)),
//                         Icon(Icons.keyboard_arrow_down, color: AppColors.gold, size: 20),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _stats() => Container(
//         padding: const EdgeInsets.only(top: 18),
//         decoration: BoxDecoration(border: Border(top: BorderSide(color: AppColors.border.withValues(alpha: 0.7)))),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             _stat('تنفّس', 'لحظة هدوء'),
//             _stat('يوميات', 'مساحة خاصة'),
//             _stat('خطة', 'أمانك'),
//             Container(width: 1, height: 36, margin: const EdgeInsets.symmetric(horizontal: 18), color: AppColors.border),
//             Text('ابدأ بهدوء  ·  بلا تشخيص', style: TextStyle(color: AppColors.muted, fontSize: 12, letterSpacing: 0.6)),
//           ],
//         ),
//       );

//   Widget _stat(String value, String label) => Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 22),
//         child: Column(
//           children: [
//             Text(value, style: GoogleFonts.cairo(color: AppColors.gold, fontSize: 26, fontWeight: FontWeight.w800)),
//             const SizedBox(height: 2),
//             Text(label, style: TextStyle(color: AppColors.muted, fontSize: 11, letterSpacing: 0.4)),
//           ],
//         ),
//       );

//   Widget _featuresSection() => _section(
//         key: _featuresKey,
//         eyebrow: 'ما الذي تجده هنا',
//         title: 'مساحات وتقنيات ذكية\nتعمل معًا',
//         subtitle: 'أدوات يونويا المتكاملة: تنفّس، كتابة، حكي، متابعة، أمان، مع إمكانيات ذكاء اصطناعي تفهم تعابيرك وصوتك من غير تشخيص أو قياس.',
//         child: GridView.count(
//           crossAxisCount: 3,
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           crossAxisSpacing: 18,
//           mainAxisSpacing: 18,
//           childAspectRatio: 1.48,
//           children: const [
//             HoverCard(
//               child: _FeatureCardContent('01', Icons.air, 'تنفّس هادئ', 'دقيقة أو دقيقتين من الشهيق والزفير، وتقدر توقف لو الإحساس مش مريح.'),
//             ),
//             HoverCard(
//               child: _FeatureCardContent('02', Icons.edit_note, 'يومياتك', 'اكتب اللي في بالك من غير ترتيب. اليوميات محفوظة على جهازك.'),
//             ),
//             HoverCard(
//               child: _FeatureCardContent('03', Icons.forum_outlined, 'احكي', 'مساحة كلام تجريبية تساعدك ترتب أفكارك، ومش بديل عن مختص.'),
//             ),
//             HoverCard(
//               child: _FeatureCardContent('04', Icons.insights_outlined, 'متابعة اختيارية', 'أسئلة قصيرة تلاحظ بيها التغيّر. مفيش درجة، ومفيش تشخيص.'),
//             ),
//             HoverCard(
//               child: _FeatureCardContent('05', Icons.favorite_border, 'خطة الأمان', 'خطوات ترجع لها وقت الضغط: علامات، أشخاص، وأماكن أمان.'),
//             ),
//             HoverCard(
//               child: _FeatureCardContent('06', Icons.lock_outline, 'خصوصيتك', 'حسابك يفتح مساحتك. أفكارك تفضل شخصية، من غير ملف عام.'),
//             ),
//             HoverCard(
//               child: _FeatureCardContent('07', Icons.face_retouching_natural_outlined, 'تحليل تعابير الوش (Facial Emotion)', 'تحليل عميق للفيديو بالـ CNN الذكي بيقرأ تعابير الوش الدقيقة والمشاعر من غير أي مجهود منك.'),
//             ),
//             HoverCard(
//               child: _FeatureCardContent('08', Icons.mic_none_outlined, 'كشف نبرة الصوت والضغط (Voice Stress)', 'استخراج بصمة الصوت بترددات MFCC عشان يلقط نبرة كلامك ومستوى الضغط والتوتر بمنتهى الدقة.'),
//             ),
//           ],
//         ),
//       );

//   Widget _stepsSection() => _section(
//         key: _stepsKey,
//         eyebrow: 'كيف تعمل',
//         title: 'من أول دخول\nلحد خطوة صغيرة',
//         subtitle: 'ست خطوات بهدوء، بنفس مسار التطبيق: حساب، مساحة، إحساس، كتابة، تنفّس، ثم مراجعة.',
//         child: GridView.count(
//           crossAxisCount: 2,
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           crossAxisSpacing: 18,
//           mainAxisSpacing: 18,
//           childAspectRatio: 3.6,
//           children: const [
//             HoverCard(
//               child: _StepCardContent('01', Icons.person_add_alt_1_outlined, 'أنشئ حسابك', 'اسم، بريد، كلمة مرور، ورقم طوارئ.'),
//             ),
//             HoverCard(
//               child: _StepCardContent('02', Icons.dashboard_outlined, 'ادخل مساحتك', 'لوحة واحدة تجمع أدواتك.'),
//             ),
//             HoverCard(
//               child: _StepCardContent('03', Icons.mood_outlined, 'سجّل إحساسك', 'اختَر الأقرب لك، من غير حكم.'),
//             ),
//             HoverCard(
//               child: _StepCardContent('04', Icons.edit_outlined, 'اكتب يومية', 'إحساس واحد يكفي كبداية.'),
//             ),
//             HoverCard(
//               child: _StepCardContent('05', Icons.air, 'تنفّس بهدوء', 'شهيق، ثبات، ثم زفير أطول.'),
//             ),
//             HoverCard(
//               child: _StepCardContent('06', Icons.insights_outlined, 'راجع بهدوء', 'شوف تسجيلاتك عبر الوقت.'),
//             ),
//           ],
//         ),
//       );

//   Widget _problemSection() => Padding(
//         key: _problemKey,
//         padding: const EdgeInsets.fromLTRB(72, 36, 72, 12),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text('التحدي', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 12)),
//                   const SizedBox(height: 12),
//                   Text('اليوم تقيل لما مفيش مكان ترجع له.', style: GoogleFonts.cairo(color: AppColors.cream, fontSize: 40, fontWeight: FontWeight.w800, height: 1.25)),
//                   const SizedBox(height: 14),
//                   Text(
//                     'الكلام لوحده مش دايمًا كفاية. أحيانًا محتاج مساحة تكتب فيها، ولحظة تنفّس، وخطة تعرف ترجع لها قبل ما الضغط يكبر. يونويا اتبنت للأيام الواضحة... والأيام اللي مش كذلك.',
//                     style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.8),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(width: 36),
//             const Expanded(child: HoverCard(child: _SignalPanel())),
//           ],
//         ),
//       );

//   Widget _solutionSection() => Padding(
//         key: _solutionKey,
//         padding: const EdgeInsets.fromLTRB(72, 36, 72, 12),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             const Expanded(child: HoverCard(child: _CheckPanel())),
//             const SizedBox(width: 36),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text('الحل', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 12)),
//                   const SizedBox(height: 12),
//                   RichText(
//                     text: TextSpan(
//                       style: GoogleFonts.cairo(color: AppColors.cream, fontSize: 40, fontWeight: FontWeight.w800, height: 1.25),
//                       children: [
//                         const TextSpan(text: 'مكان واحد. '),
//                         TextSpan(text: 'خطوات صغيرة.', style: TextStyle(color: AppColors.gold)),
//                         const TextSpan(text: ' صورة أهدأ.'),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                   Text(
//                     'يونويا تجمع التنفّس واليوميات والحكي وخطة الأمان في مساحة خاصة. تلاحظ الإشارة من غير وصمة، وتفضل أنت صاحب الخطوة الجاية. مش تشخيص، ومش خدمة طوارئ.',
//                     style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.8),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       );

//   Widget _toolsSection() => _section(
//         key: _toolsKey,
//         eyebrow: 'الأدوات',
//         title: 'أربع ممارسات،\nوطبقة أمان',
//         subtitle: 'كل أداة ليها دور واضح. تقدر تستخدم واحدة، أو تمشي بينهم براحتك.',
//         child: GridView.count(
//           crossAxisCount: 2,
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           crossAxisSpacing: 18,
//           mainAxisSpacing: 18,
//           childAspectRatio: 2.15,
//           children: const [
//             HoverCard(
//               child: _FeatureCardContent('01', Icons.air, 'التنفّس', 'مؤقت بسيط: أربع ثوانٍ شهيق، ثانيتان ثبات، ست ثوانٍ زفير. توقف في أي لحظة.'),
//             ),
//             HoverCard(
//               child: _FeatureCardContent('02', Icons.edit_note, 'اليوميات', 'نص حر وإحساسات اختيارية. محفوظة محليًا مع حسابك على الجهاز.'),
//             ),
//             HoverCard(
//               child: _FeatureCardContent('03', Icons.forum_outlined, 'الحكي', 'ردود تجريبية تساعدك تفكر بصوت عالٍ، مع تنبيه لو الكلام فيه خطر.'),
//             ),
//             HoverCard(
//               child: _FeatureCardContent('04', Icons.shield_outlined, 'الأمان والمتابعة', 'خطة تكتبها بنفسك، وأسئلة متابعة اختيارية من غير درجة.'),
//             ),
//           ],
//         ),
//       );

//   Widget _privacySection() => Padding(
//         key: _privacyKey,
//         padding: const EdgeInsets.fromLTRB(72, 36, 72, 12),
//         child: Column(
//           children: [
//             Text('الخصوصية', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
//             const SizedBox(height: 10),
//             Text('بياناتك مش منتج.', textAlign: TextAlign.center, style: GoogleFonts.cairo(color: AppColors.cream, fontSize: 42, fontWeight: FontWeight.w800)),
//             const SizedBox(height: 8),
//             ConstrainedBox(
//               constraints: const BoxConstraints(maxWidth: 680),
//               child: Text(
//                 'الرفاهية أمر شخصي. يونويا تخلي وقتك هادي، والبيانات مربوطة بحسابك على هذا الجهاز.',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.7),
//               ),
//             ),
//             const SizedBox(height: 26),
//             const Row(
//               children: [
//                 Expanded(child: HoverCard(child: _FeatureCardContent('01', Icons.phonelink_lock, 'حسابك مفتاح مساحتك', 'الدخول والخروج عبر نفس خدمة المصادقة الموجودة في التطبيق.'))),
//                 SizedBox(width: 16),
//                 Expanded(child: HoverCard(child: _FeatureCardContent('02', Icons.sd_storage_outlined, 'حفظ محلي', 'اليوميات والإحساس وخطة الأمان تتسجل على الجهاز بعد تسجيل الدخول.'))),
//                 SizedBox(width: 16),
//                 Expanded(child: HoverCard(child: _FeatureCardContent('03', Icons.health_and_safety_outlined, 'حدود واضحة', 'أداة دعم وتأمل. ليست تشخيصًا، وليست بديلًا عن رعاية مختص أو الطوارئ.'))),
//               ],
//             ),
//           ],
//         ),
//       );

//   Widget _aboutSection() => Container(
//         key: _aboutKey,
//         margin: const EdgeInsets.fromLTRB(72, 36, 72, 12),
//         padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 72),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(28),
//           border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
//           color: AppColors.surface.withValues(alpha: 0.55),
//         ),
//         child: Column(
//           children: [
//             Icon(Icons.eco_outlined, color: AppColors.gold, size: 28),
//             const SizedBox(height: 16),
//             Text('ابدأ النهارده', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 12)),
//             const SizedBox(height: 10),
//             Text('ابدأ من المكان اللي أنت فيه.', textAlign: TextAlign.center, style: GoogleFonts.cairo(color: AppColors.cream, fontSize: 44, fontWeight: FontWeight.w800, height: 1.25)),
//             const SizedBox(height: 12),
//             ConstrainedBox(
//               constraints: const BoxConstraints(maxWidth: 640),
//               child: Text('مساحة خاصة، خطوات صغيرة، ومن غير أحكام. رحلتك للوضوح تبدأ لما تقرر.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.7)),
//             ),
//             const SizedBox(height: 24),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 _outlineButton('أنشئ مساحتي', () => _openAuth(register: true)),
//                 const SizedBox(width: 14),
//                 _ghostButton('ادخل لو عندك حساب', () => _openAuth(register: false)),
//               ],
//             ),
//             const SizedBox(height: 22),
//             Wrap(
//               alignment: WrapAlignment.center,
//               spacing: 22,
//               children: [
//                 _chip('تنفّس'),
//                 _chip('يوميات'),
//                 _chip('حكي'),
//                 _chip('خطة أمان'),
//               ],
//             ),
//             const SizedBox(height: 18),
//             Text('أداة دعم وتأمل فقط — ليست بديلًا عن الاستشارة المتخصصة.', style: TextStyle(color: AppColors.coral, fontSize: 13)),
//           ],
//         ),
//       );

//   Widget _chip(String label) => Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(Icons.circle, size: 7, color: AppColors.gold),
//           const SizedBox(width: 6),
//           Text(label, style: TextStyle(color: AppColors.muted, fontSize: 13)),
//         ],
//       );

//   Widget _footer() => Padding(
//         padding: const EdgeInsets.fromLTRB(72, 28, 72, 36),
//         child: Column(
//           children: [
//             Divider(color: AppColors.border.withValues(alpha: 0.7)),
//             const SizedBox(height: 18),
//             Row(
//               children: [
//                 Text('يونويا', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800)),
//                 const SizedBox(width: 16),
//                 Text('رفاهيتك ملك لك.', style: TextStyle(color: AppColors.muted)),
//                 const Spacer(),
//                 TextButton(onPressed: () => _openAuth(register: false), child: Text('تسجيل الدخول', style: TextStyle(color: AppColors.muted))),
//                 TextButton(onPressed: () => _openAuth(register: true), child: Text('إنشاء حساب', style: TextStyle(color: AppColors.muted))),
//                 TextButton(onPressed: () => _to(_privacyKey), child: Text('الخصوصية', style: TextStyle(color: AppColors.muted))),
//                 TextButton(onPressed: () => _to(_aboutKey), child: Text('عن يونويا', style: TextStyle(color: AppColors.muted))),
//               ],
//             ),
//           ],
//         ),
//       );

//   Widget _section({required GlobalKey key, required String eyebrow, required String title, required String subtitle, required Widget child}) => Padding(
//         key: key,
//         padding: const EdgeInsets.fromLTRB(72, 48, 72, 12),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(eyebrow, style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 12)),
//             const SizedBox(height: 10),
//             Text(title, style: GoogleFonts.cairo(color: AppColors.cream, fontSize: 46, fontWeight: FontWeight.w800, height: 1.15)),
//             const SizedBox(height: 10),
//             ConstrainedBox(
//               constraints: const BoxConstraints(maxWidth: 640),
//               child: Text(subtitle, style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.7)),
//             ),
//             const SizedBox(height: 26),
//             child,
//           ],
//         ),
//       );

//   Widget _outlineButton(String label, VoidCallback onTap, {IconData? icon}) => OutlinedButton.icon(
//         onPressed: onTap,
//         style: OutlinedButton.styleFrom(
//           foregroundColor: AppColors.gold,
//           side: BorderSide(color: AppColors.gold.withValues(alpha: 0.85)),
//           padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
//         ),
//         icon: Icon(icon ?? Icons.arrow_back, size: 16),
//         label: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
//       );

//   Widget _ghostButton(String label, VoidCallback onTap) => FilledButton(
//         onPressed: onTap,
//         style: FilledButton.styleFrom(
//           backgroundColor: AppColors.surface,
//           foregroundColor: AppColors.cream,
//           padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
//         ),
//         child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
//       );
// }

// /// A smooth interactive hover card that gently lifts up and deepens its glow on mouse hover.
// class HoverCard extends StatefulWidget {
//   const HoverCard({super.key, required this.child});
//   final Widget child;

//   @override
//   State<HoverCard> createState() => _HoverCardState();
// }

// class _HoverCardState extends State<HoverCard> {
//   bool _hovered = false;

//   @override
//   Widget build(BuildContext context) {
//     return MouseRegion(
//       onEnter: (_) => setState(() => _hovered = true),
//       onExit: (_) => setState(() => _hovered = false),
//       cursor: SystemMouseCursors.click,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 240),
//         curve: Curves.easeOutCubic,
//         transform: Matrix4.translationValues(0, _hovered ? -7 : 0, 0),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(22),
//           boxShadow: _hovered
//               ? [
//                   BoxShadow(
//                     color: AppColors.gold.withValues(alpha: AppColors.darkMode ? 0.22 : 0.16),
//                     blurRadius: 22,
//                     offset: const Offset(0, 10),
//                   ),
//                 ]
//               : const [],
//         ),
//         child: widget.child,
//       ),
//     );
//   }
// }

// class _FeatureCardContent extends StatelessWidget {
//   const _FeatureCardContent(this.index, this.icon, this.title, this.body);

//   final String index;
//   final IconData icon;
//   final String title;
//   final String body;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: AppColors.surface.withValues(alpha: 0.90),
//         borderRadius: BorderRadius.circular(22),
//         border: Border.all(color: AppColors.border),
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 width: 42,
//                 height: 42,
//                 decoration: BoxDecoration(
//                   color: AppColors.gold.withValues(alpha: 0.14),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Icon(icon, color: AppColors.gold, size: 22),
//               ),
//               const Spacer(),
//               Text(
//                 index,
//                 style: TextStyle(
//                   color: AppColors.muted.withValues(alpha: 0.7),
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 18),
//           Text(
//             title,
//             style: TextStyle(
//               color: AppColors.cream,
//               fontSize: 17,
//               fontWeight: FontWeight.w800,
//             ),
//           ),
//           const SizedBox(height: 6),
//           Text(
//             body,
//             style: TextStyle(
//               color: AppColors.muted,
//               height: 1.45,
//               fontSize: 13,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _StepCardContent extends StatelessWidget {
//   const _StepCardContent(this.index, this.icon, this.title, this.body);
//   final String index;
//   final IconData icon;
//   final String title;
//   final String body;

//   @override
//   Widget build(BuildContext context) => Container(
//         padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
//         decoration: BoxDecoration(
//           color: AppColors.surface.withValues(alpha: 0.90),
//           borderRadius: BorderRadius.circular(18),
//           border: Border.all(color: AppColors.border),
//         ),
//         child: Row(
//           children: [
//             Container(
//               width: 42,
//               height: 42,
//               alignment: Alignment.center,
//               decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
//               child: Text(index, style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800)),
//             ),
//             const SizedBox(width: 14),
//             Icon(icon, color: AppColors.gold, size: 20),
//             const SizedBox(width: 10),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text(title, style: TextStyle(color: AppColors.cream, fontWeight: FontWeight.w800)),
//                   const SizedBox(height: 2),
//                   Text(body, style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.35)),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       );
// }

// class _SignalPanel extends StatelessWidget {
//   const _SignalPanel();

//   @override
//   Widget build(BuildContext context) => Container(
//         padding: const EdgeInsets.all(20),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(28),
//           border: Border.all(color: AppColors.gold.withValues(alpha: 0.28)),
//           gradient: LinearGradient(
//             begin: Alignment.topRight,
//             end: Alignment.bottomLeft,
//             colors: [AppColors.surface, AppColors.rail],
//           ),
//         ),
//         child: const Column(
//           children: [
//             _SignalRow(Icons.air, 'تنفّس', 'لحظة حاضر', 'شهيق هادي، ثم زفير أطول.'),
//             SizedBox(height: 12),
//             _SignalRow(Icons.edit_note, 'يوميات', 'كتابة حرة', 'إحساس واحد يكفي كبداية.'),
//             SizedBox(height: 12),
//             _SignalRow(Icons.forum_outlined, 'حكي', 'مساحة كلام', 'ترتب أفكارك من غير حكم.'),
//           ],
//         ),
//       );
// }

// class _SignalRow extends StatelessWidget {
//   const _SignalRow(this.icon, this.title, this.badge, this.body);
//   final IconData icon;
//   final String title;
//   final String badge;
//   final String body;

//   @override
//   Widget build(BuildContext context) => Container(
//         padding: const EdgeInsets.all(14),
//         decoration: BoxDecoration(
//           color: AppColors.background.withValues(alpha: 0.45),
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: AppColors.border),
//         ),
//         child: Row(
//           children: [
//             Icon(icon, color: AppColors.gold),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(title, style: TextStyle(color: AppColors.cream, fontWeight: FontWeight.w800)),
//                   Text(body, style: TextStyle(color: AppColors.muted, fontSize: 12)),
//                 ],
//               ),
//             ),
//             Text(badge, style: TextStyle(color: AppColors.gold, fontSize: 11, fontWeight: FontWeight.w700)),
//           ],
//         ),
//       );
// }

// class _CheckPanel extends StatelessWidget {
//   const _CheckPanel();

//   @override
//   Widget build(BuildContext context) {
//     const items = [
//       'تنفّس قصير تقدر توقفه في أي لحظة',
//       'يوميات محفوظة على جهازك',
//       'حكي تجريبي من غير تشخيص',
//       'خطة أمان تكتبها بنفسك',
//     ];
//     return Container(
//       padding: const EdgeInsets.all(22),
//       decoration: BoxDecoration(
//         color: AppColors.surface.withValues(alpha: 0.88),
//         borderRadius: BorderRadius.circular(28),
//         border: Border.all(color: AppColors.border),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           for (final item in items)
//             Padding(
//               padding: const EdgeInsets.symmetric(vertical: 10),
//               child: Row(
//                 children: [
//                   Icon(Icons.check_circle_outline, color: AppColors.gold, size: 18),
//                   const SizedBox(width: 10),
//                   Expanded(child: Text(item, style: TextStyle(color: AppColors.cream, height: 1.4))),
//                 ],
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }




// ignore_for_file: prefer_const_constructors
// ملحوظة: الـ const متشال عمدًا من الكروت عشان تتبني تاني لما الثيم يتغير.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/auth_session.dart';
import '../data/eunoia_store.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/cinematic_background.dart';
import '../widgets/theme_toggle_button.dart';
import 'auth_screen.dart';
import 'dashboard_screen.dart';

class WebHomeScreen extends StatefulWidget {
  const WebHomeScreen({super.key});

  @override
  State<WebHomeScreen> createState() => _WebHomeScreenState();
}

class _WebHomeScreenState extends State<WebHomeScreen> with TickerProviderStateMixin {
  static const double _navHeight = 68;

  final _scroll = ScrollController();
  final _featuresKey = GlobalKey();
  final _stepsKey = GlobalKey();
  final _problemKey = GlobalKey();
  final _solutionKey = GlobalKey();
  final _toolsKey = GlobalKey();
  final _privacyKey = GlobalKey();
  final _aboutKey = GlobalKey();

  late final AnimationController _boot = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  late final AnimationController _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
  late final AnimationController _float = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);
  bool _signedIn = false;

  @override
  void initState() {
    super.initState();
    EunoiaStore.instance.addListener(_onThemeChanged);
    _boot.forward();
    _boot.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        _intro.forward();
      }
    });
    AuthSession.isLoggedIn.then((value) {
      if (mounted) setState(() => _signedIn = value);
    });
  }

  void _onThemeChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    EunoiaStore.instance.removeListener(_onThemeChanged);
    _scroll.dispose();
    _boot.dispose();
    _intro.dispose();
    _float.dispose();
    super.dispose();
  }

  /// بما إن كل الـ sections متبنية دايمًا (SingleChildScrollView + Column)
  /// فالـ key.currentContext عمره ما بيبقى null، والتنقل شغال من أي قسم لأي قسم.
  void _to(GlobalKey key) {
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

  Future<void> _openAuth({required bool register}) async {
    if (_signedIn && !register) {
      final email = await AuthSession.email;
      if (email != null) await EunoiaStore.instance.activateAccount(email);
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DashboardScreen()));
      return;
    }
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => AuthScreen(startAsRegister: register)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          const designWidth = 1280.0;
          final page = SizedBox(
            width: constraints.maxWidth < designWidth ? designWidth : constraints.maxWidth,
            height: constraints.maxHeight,
            child: CinematicBackground(child: _frame()),
          );
          if (constraints.maxWidth >= designWidth) return page;
          return SingleChildScrollView(scrollDirection: Axis.horizontal, child: page);
        },
      ),
    );
  }

  Widget _frame() => Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              controller: _scroll,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _hero(),
                  _featuresSection(),
                  _stepsSection(),
                  _problemSection(),
                  _solutionSection(),
                  _toolsSection(),
                  _privacySection(),
                  _aboutSection(),
                  _footer(),
                ],
              ),
            ),
          ),
          Positioned(top: 0, left: 0, right: 0, child: _nav()),
          AnimatedBuilder(
            animation: _boot,
            builder: (context, _) {
              if (_boot.isCompleted) return const SizedBox.shrink();
              final fade = (1.0 - (_boot.value.clamp(0.7, 1.0) - 0.7) / 0.3).clamp(0.0, 1.0);
              if (fade <= 0.001) return const SizedBox.shrink();
              return Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: fade,
                    child: ColoredBox(
                      color: AppColors.background,
                      child: Center(
                        child: Text(
                          'E U N O I A',
                          style: GoogleFonts.cairo(
                            color: AppColors.gold,
                            fontSize: 22,
                            letterSpacing: 8,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      );

  Widget _nav() => Container(
        height: _navHeight,
        padding: const EdgeInsets.symmetric(horizontal: 28),
        decoration: BoxDecoration(
          color: AppColors.rail,
          border: Border(
            bottom: BorderSide(
              color: AppColors.border,
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            BrandMark(light: AppColors.darkMode, compact: true, arabic: true),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _navLink('المزايا', () => _to(_featuresKey)),
                  _navLink('كيف تعمل', () => _to(_stepsKey)),
                  _navLink('التحدي', () => _to(_problemKey)),
                  _navLink('الحل', () => _to(_solutionKey)),
                  _navLink('الأدوات', () => _to(_toolsKey)),
                  _navLink('الخصوصية', () => _to(_privacyKey)),
                  _navLink('عن يونويا', () => _to(_aboutKey)),
                ],
              ),
            ),
            ThemeToggleButton(compact: true),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => _openAuth(register: false),
              child: Text(
                _signedIn ? 'مساحتك' : 'تسجيل الدخول',
                style: TextStyle(color: AppColors.cream, fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
            const SizedBox(width: 8),
            _outlineButton(_signedIn ? 'ادخل' : 'ابدأ', () => _openAuth(register: !_signedIn)),
          ],
        ),
      );

  Widget _navLink(String label, VoidCallback onTap) => TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          minimumSize: const Size(0, 36),
        ),
        child: Text(
          label,
          style: TextStyle(color: AppColors.muted, fontSize: 13, fontWeight: FontWeight.w700),
        ),
      );

  Widget _hero() {
    final fade = CurvedAnimation(parent: _intro, curve: Curves.easeOutCubic);
    return SizedBox(
      height: 920,
      child: FadeTransition(
        opacity: fade,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero).animate(fade),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(72, 120, 72, 28),
            child: Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(12)),
                      child: Icon(Icons.eco_outlined, color: AppColors.forestDark, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'E U N O I A',
                      style: GoogleFonts.cairo(color: AppColors.cream, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: 2),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 6, height: 6, decoration: BoxDecoration(color: AppColors.gold, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Text('رفاهية هادئة · من غير تشخيص', style: TextStyle(color: AppColors.gold, fontSize: 12, letterSpacing: 1.4, fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 14),
                Text('فهم أهدأ', style: TextStyle(color: AppColors.muted, fontSize: 14, letterSpacing: 3, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text('مساحة أهدأ', textAlign: TextAlign.center, style: GoogleFonts.cairo(color: AppColors.gold, fontSize: 84, height: 1.02, fontWeight: FontWeight.w800)),
                Text('لنفسك', textAlign: TextAlign.center, style: GoogleFonts.cairo(color: AppColors.cream, fontSize: 84, height: 1.02, fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Text(
                    'تقدر هنا تطمّن على نفسك، وتلاحظ أنماطك، وتلاقي خطوات صغيرة للأمام. بلا أحكام، بلا ضغوط، وبلا تشخيص.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.8),
                  ),
                ),
                const SizedBox(height: 26),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _outlineButton('ابدأ المساحة', () => _openAuth(register: true), icon: Icons.arrow_back),
                    const SizedBox(width: 14),
                    _ghostButton('تسجيل الدخول', () => _openAuth(register: false)),
                  ],
                ),
                const SizedBox(height: 36),
                _stats(),
                const Spacer(),
                AnimatedBuilder(
                  animation: _float,
                  builder: (context, _) => Transform.translate(
                    offset: Offset(0, 8 * _float.value),
                    child: Column(
                      children: [
                        Text('مرر لأسفل', style: TextStyle(color: AppColors.muted, fontSize: 11, letterSpacing: 2)),
                        Icon(Icons.keyboard_arrow_down, color: AppColors.gold, size: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stats() => Container(
        padding: const EdgeInsets.only(top: 18),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: AppColors.border.withValues(alpha: 0.7)))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _stat('تنفّس', 'لحظة هدوء'),
            _stat('يوميات', 'مساحة خاصة'),
            _stat('خطة', 'أمانك'),
            Container(width: 1, height: 36, margin: const EdgeInsets.symmetric(horizontal: 18), color: AppColors.border),
            Text('ابدأ بهدوء  ·  بلا تشخيص', style: TextStyle(color: AppColors.muted, fontSize: 12, letterSpacing: 0.6)),
          ],
        ),
      );

  Widget _stat(String value, String label) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Column(
          children: [
            Text(value, style: GoogleFonts.cairo(color: AppColors.gold, fontSize: 26, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: AppColors.muted, fontSize: 11, letterSpacing: 0.4)),
          ],
        ),
      );

  Widget _featuresSection() => _section(
        key: _featuresKey,
        eyebrow: 'ما الذي تجده هنا',
        title: 'مساحات وتقنيات ذكية\nتعمل معًا',
        subtitle: 'أدوات يونويا المتكاملة: تنفّس، كتابة، حكي، متابعة، أمان، مع إمكانيات ذكاء اصطناعي تفهم تعابيرك وصوتك من غير تشخيص أو قياس.',
        child: GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 18,
          mainAxisSpacing: 18,
          childAspectRatio: 1.48,
          children: [
            HoverCard(
              child: _FeatureCardContent('01', Icons.air, 'تنفّس هادئ', 'دقيقة أو دقيقتين من الشهيق والزفير، وتقدر توقف لو الإحساس مش مريح.'),
            ),
            HoverCard(
              child: _FeatureCardContent('02', Icons.edit_note, 'يومياتك', 'اكتب اللي في بالك من غير ترتيب. اليوميات محفوظة على جهازك.'),
            ),
            HoverCard(
              child: _FeatureCardContent('03', Icons.forum_outlined, 'احكي', 'مساحة كلام تجريبية تساعدك ترتب أفكارك، ومش بديل عن مختص.'),
            ),
            HoverCard(
              child: _FeatureCardContent('04', Icons.insights_outlined, 'متابعة اختيارية', 'أسئلة قصيرة تلاحظ بيها التغيّر. مفيش درجة، ومفيش تشخيص.'),
            ),
            HoverCard(
              child: _FeatureCardContent('05', Icons.favorite_border, 'خطة الأمان', 'خطوات ترجع لها وقت الضغط: علامات، أشخاص، وأماكن أمان.'),
            ),
            HoverCard(
              child: _FeatureCardContent('06', Icons.lock_outline, 'خصوصيتك', 'حسابك يفتح مساحتك. أفكارك تفضل شخصية، من غير ملف عام.'),
            ),
            HoverCard(
              child: _FeatureCardContent('07', Icons.face_retouching_natural_outlined, 'تحليل تعابير الوش (Facial Emotion)', 'تحليل عميق للفيديو بالـ CNN الذكي بيقرأ تعابير الوش الدقيقة والمشاعر من غير أي مجهود منك.'),
            ),
            HoverCard(
              child: _FeatureCardContent('08', Icons.mic_none_outlined, 'كشف نبرة الصوت والضغط (Voice Stress)', 'استخراج بصمة الصوت بترددات MFCC عشان يلقط نبرة كلامك ومستوى الضغط والتوتر بمنتهى الدقة.'),
            ),
          ],
        ),
      );

  Widget _stepsSection() => _section(
        key: _stepsKey,
        eyebrow: 'كيف تعمل',
        title: 'من أول دخول\nلحد خطوة صغيرة',
        subtitle: 'ست خطوات بهدوء، بنفس مسار التطبيق: حساب، مساحة، إحساس، كتابة، تنفّس، ثم مراجعة.',
        child: GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 18,
          mainAxisSpacing: 18,
          childAspectRatio: 3.6,
          children: [
            HoverCard(
              child: _StepCardContent('01', Icons.person_add_alt_1_outlined, 'أنشئ حسابك', 'اسم، بريد، كلمة مرور، ورقم طوارئ.'),
            ),
            HoverCard(
              child: _StepCardContent('02', Icons.dashboard_outlined, 'ادخل مساحتك', 'لوحة واحدة تجمع أدواتك.'),
            ),
            HoverCard(
              child: _StepCardContent('03', Icons.mood_outlined, 'سجّل إحساسك', 'اختَر الأقرب لك، من غير حكم.'),
            ),
            HoverCard(
              child: _StepCardContent('04', Icons.edit_outlined, 'اكتب يومية', 'إحساس واحد يكفي كبداية.'),
            ),
            HoverCard(
              child: _StepCardContent('05', Icons.air, 'تنفّس بهدوء', 'شهيق، ثبات، ثم زفير أطول.'),
            ),
            HoverCard(
              child: _StepCardContent('06', Icons.insights_outlined, 'راجع بهدوء', 'شوف تسجيلاتك عبر الوقت.'),
            ),
          ],
        ),
      );

  Widget _problemSection() => Padding(
        key: _problemKey,
        padding: const EdgeInsets.fromLTRB(72, 36, 72, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('التحدي', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 12)),
                  const SizedBox(height: 12),
                  Text('اليوم تقيل لما مفيش مكان ترجع له.', style: GoogleFonts.cairo(color: AppColors.cream, fontSize: 40, fontWeight: FontWeight.w800, height: 1.25)),
                  const SizedBox(height: 14),
                  Text(
                    'الكلام لوحده مش دايمًا كفاية. أحيانًا محتاج مساحة تكتب فيها، ولحظة تنفّس، وخطة تعرف ترجع لها قبل ما الضغط يكبر. يونويا اتبنت للأيام الواضحة... والأيام اللي مش كذلك.',
                    style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.8),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 36),
            Expanded(child: HoverCard(child: _SignalPanel())),
          ],
        ),
      );

  Widget _solutionSection() => Padding(
        key: _solutionKey,
        padding: const EdgeInsets.fromLTRB(72, 36, 72, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: HoverCard(child: _CheckPanel())),
            const SizedBox(width: 36),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('الحل', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 12)),
                  const SizedBox(height: 12),
                  RichText(
                    text: TextSpan(
                      style: GoogleFonts.cairo(color: AppColors.cream, fontSize: 40, fontWeight: FontWeight.w800, height: 1.25),
                      children: [
                        const TextSpan(text: 'مكان واحد. '),
                        TextSpan(text: 'خطوات صغيرة.', style: TextStyle(color: AppColors.gold)),
                        const TextSpan(text: ' صورة أهدأ.'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'يونويا تجمع التنفّس واليوميات والحكي وخطة الأمان في مساحة خاصة. تلاحظ الإشارة من غير وصمة، وتفضل أنت صاحب الخطوة الجاية. مش تشخيص، ومش خدمة طوارئ.',
                    style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.8),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _toolsSection() => _section(
        key: _toolsKey,
        eyebrow: 'الأدوات',
        title: 'أربع ممارسات،\nوطبقة أمان',
        subtitle: 'كل أداة ليها دور واضح. تقدر تستخدم واحدة، أو تمشي بينهم براحتك.',
        child: GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 18,
          mainAxisSpacing: 18,
          childAspectRatio: 2.15,
          children: [
            HoverCard(
              child: _FeatureCardContent('01', Icons.air, 'التنفّس', 'مؤقت بسيط: أربع ثوانٍ شهيق، ثانيتان ثبات، ست ثوانٍ زفير. توقف في أي لحظة.'),
            ),
            HoverCard(
              child: _FeatureCardContent('02', Icons.edit_note, 'اليوميات', 'نص حر وإحساسات اختيارية. محفوظة محليًا مع حسابك على الجهاز.'),
            ),
            HoverCard(
              child: _FeatureCardContent('03', Icons.forum_outlined, 'الحكي', 'ردود تجريبية تساعدك تفكر بصوت عالٍ، مع تنبيه لو الكلام فيه خطر.'),
            ),
            HoverCard(
              child: _FeatureCardContent('04', Icons.shield_outlined, 'الأمان والمتابعة', 'خطة تكتبها بنفسك، وأسئلة متابعة اختيارية من غير درجة.'),
            ),
          ],
        ),
      );

  Widget _privacySection() => Padding(
        key: _privacyKey,
        padding: const EdgeInsets.fromLTRB(72, 36, 72, 12),
        child: Column(
          children: [
            Text('الخصوصية', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
            const SizedBox(height: 10),
            Text('بياناتك مش منتج.', textAlign: TextAlign.center, style: GoogleFonts.cairo(color: AppColors.cream, fontSize: 42, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Text(
                'الرفاهية أمر شخصي. يونويا تخلي وقتك هادي، والبيانات مربوطة بحسابك على هذا الجهاز.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.7),
              ),
            ),
            const SizedBox(height: 26),
            Row(
              children: [
                Expanded(child: HoverCard(child: _FeatureCardContent('01', Icons.phonelink_lock, 'حسابك مفتاح مساحتك', 'الدخول والخروج عبر نفس خدمة المصادقة الموجودة في التطبيق.'))),
                SizedBox(width: 16),
                Expanded(child: HoverCard(child: _FeatureCardContent('02', Icons.sd_storage_outlined, 'حفظ محلي', 'اليوميات والإحساس وخطة الأمان تتسجل على الجهاز بعد تسجيل الدخول.'))),
                SizedBox(width: 16),
                Expanded(child: HoverCard(child: _FeatureCardContent('03', Icons.health_and_safety_outlined, 'حدود واضحة', 'أداة دعم وتأمل. ليست تشخيصًا، وليست بديلًا عن رعاية مختص أو الطوارئ.'))),
              ],
            ),
          ],
        ),
      );

  Widget _aboutSection() => Container(
        key: _aboutKey,
        margin: const EdgeInsets.fromLTRB(72, 36, 72, 12),
        padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 72),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
          color: AppColors.surface.withValues(alpha: 0.55),
        ),
        child: Column(
          children: [
            Icon(Icons.eco_outlined, color: AppColors.gold, size: 28),
            const SizedBox(height: 16),
            Text('ابدأ النهارده', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 12)),
            const SizedBox(height: 10),
            Text('ابدأ من المكان اللي أنت فيه.', textAlign: TextAlign.center, style: GoogleFonts.cairo(color: AppColors.cream, fontSize: 44, fontWeight: FontWeight.w800, height: 1.25)),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Text('مساحة خاصة، خطوات صغيرة، ومن غير أحكام. رحلتك للوضوح تبدأ لما تقرر.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.7)),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _outlineButton('أنشئ مساحتي', () => _openAuth(register: true)),
                const SizedBox(width: 14),
                _ghostButton('ادخل لو عندك حساب', () => _openAuth(register: false)),
              ],
            ),
            const SizedBox(height: 22),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 22,
              children: [
                _chip('تنفّس'),
                _chip('يوميات'),
                _chip('حكي'),
                _chip('خطة أمان'),
              ],
            ),
            const SizedBox(height: 18),
            Text('أداة دعم وتأمل فقط — ليست بديلًا عن الاستشارة المتخصصة.', style: TextStyle(color: AppColors.coral, fontSize: 13)),
          ],
        ),
      );

  Widget _chip(String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 7, color: AppColors.gold),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: AppColors.muted, fontSize: 13)),
        ],
      );

  Widget _footer() => Padding(
        padding: const EdgeInsets.fromLTRB(72, 28, 72, 36),
        child: Column(
          children: [
            Divider(color: AppColors.border.withValues(alpha: 0.7)),
            const SizedBox(height: 18),
            Row(
              children: [
                Text('يونويا', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800)),
                const SizedBox(width: 16),
                Text('رفاهيتك ملك لك.', style: TextStyle(color: AppColors.muted)),
                const Spacer(),
                TextButton(onPressed: () => _openAuth(register: false), child: Text('تسجيل الدخول', style: TextStyle(color: AppColors.muted))),
                TextButton(onPressed: () => _openAuth(register: true), child: Text('إنشاء حساب', style: TextStyle(color: AppColors.muted))),
                TextButton(onPressed: () => _to(_privacyKey), child: Text('الخصوصية', style: TextStyle(color: AppColors.muted))),
                TextButton(onPressed: () => _to(_aboutKey), child: Text('عن يونويا', style: TextStyle(color: AppColors.muted))),
              ],
            ),
          ],
        ),
      );

  Widget _section({required GlobalKey key, required String eyebrow, required String title, required String subtitle, required Widget child}) => Padding(
        key: key,
        padding: const EdgeInsets.fromLTRB(72, 48, 72, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(eyebrow, style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 12)),
            const SizedBox(height: 10),
            Text(title, style: GoogleFonts.cairo(color: AppColors.cream, fontSize: 46, fontWeight: FontWeight.w800, height: 1.15)),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Text(subtitle, style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.7)),
            ),
            const SizedBox(height: 26),
            child,
          ],
        ),
      );

  Widget _outlineButton(String label, VoidCallback onTap, {IconData? icon}) => OutlinedButton.icon(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.gold,
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.85)),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        ),
        icon: Icon(icon ?? Icons.arrow_back, size: 16),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
      );

  Widget _ghostButton(String label, VoidCallback onTap) => FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.cream,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      );
}

/// A smooth interactive hover card that gently lifts up and deepens its glow on mouse hover.
class HoverCard extends StatefulWidget {
  const HoverCard({super.key, required this.child});
  final Widget child;

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hovered ? -7 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: AppColors.gold.withValues(alpha: AppColors.darkMode ? 0.22 : 0.16),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ]
              : const [],
        ),
        child: widget.child,
      ),
    );
  }
}

class _FeatureCardContent extends StatelessWidget {
  const _FeatureCardContent(this.index, this.icon, this.title, this.body);

  final String index;
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.gold, size: 22),
              ),
              const Spacer(),
              Text(
                index,
                style: TextStyle(
                  color: AppColors.muted.withValues(alpha: 0.7),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: TextStyle(
              color: AppColors.cream,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: TextStyle(
              color: AppColors.muted,
              height: 1.45,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepCardContent extends StatelessWidget {
  const _StepCardContent(this.index, this.icon, this.title, this.body);
  final String index;
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.90),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
              child: Text(index, style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 14),
            Icon(icon, color: AppColors.gold, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title, style: TextStyle(color: AppColors.cream, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(body, style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.35)),
                ],
              ),
            ),
          ],
        ),
      );
}

class _SignalPanel extends StatelessWidget {
  const _SignalPanel();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.28)),
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [AppColors.surface, AppColors.rail],
          ),
        ),
        child: Column(
          children: [
            _SignalRow(Icons.air, 'تنفّس', 'لحظة حاضر', 'شهيق هادي، ثم زفير أطول.'),
            SizedBox(height: 12),
            _SignalRow(Icons.edit_note, 'يوميات', 'كتابة حرة', 'إحساس واحد يكفي كبداية.'),
            SizedBox(height: 12),
            _SignalRow(Icons.forum_outlined, 'حكي', 'مساحة كلام', 'ترتب أفكارك من غير حكم.'),
          ],
        ),
      );
}

class _SignalRow extends StatelessWidget {
  const _SignalRow(this.icon, this.title, this.badge, this.body);
  final IconData icon;
  final String title;
  final String badge;
  final String body;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.background.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.gold),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: AppColors.cream, fontWeight: FontWeight.w800)),
                  Text(body, style: TextStyle(color: AppColors.muted, fontSize: 12)),
                ],
              ),
            ),
            Text(badge, style: TextStyle(color: AppColors.gold, fontSize: 11, fontWeight: FontWeight.w700)),
          ],
        ),
      );
}

class _CheckPanel extends StatelessWidget {
  const _CheckPanel();

  @override
  Widget build(BuildContext context) {
    const items = [
      'تنفّس قصير تقدر توقفه في أي لحظة',
      'يوميات محفوظة على جهازك',
      'حكي تجريبي من غير تشخيص',
      'خطة أمان تكتبها بنفسك',
    ];
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Icon(Icons.check_circle_outline, color: AppColors.gold, size: 18),
                  const SizedBox(width: 10),
                  Expanded(child: Text(item, style: TextStyle(color: AppColors.cream, height: 1.4))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
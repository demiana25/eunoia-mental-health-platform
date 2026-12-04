// // ignore_for_file: prefer_const_constructors_in_immutables

// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';

// import '../data/auth_session.dart';
// import '../data/eunoia_store.dart';
// import '../services/auth_service.dart';
// import '../theme/app_theme.dart';
// import '../widgets/brand_mark.dart';
// import '../widgets/cinematic_background.dart';
// import '../widgets/theme_toggle_button.dart';
// import 'dashboard_screen.dart';
// import 'desktop_home_screen.dart';
// import 'mobile_home_screen.dart';
// import 'web_home_screen.dart';

// class AuthScreen extends StatefulWidget {
//   AuthScreen({super.key, this.startAsRegister = true});
//   final bool startAsRegister;
//   @override
//   State<AuthScreen> createState() => _AuthScreenState();
// }

// class _AuthScreenState extends State<AuthScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _name = TextEditingController();
//   final _email = TextEditingController();
//   final _password = TextEditingController();
//   final _phone = TextEditingController();
//   final _service = AuthService();
//   late bool isRegister;
//   bool hidePassword = true;
//   bool busy = false;

//   void _navigateHome(BuildContext context) {
//     if (Navigator.canPop(context)) {
//       Navigator.pop(context);
//     } else {
//       Widget homeScreen;
//       if (kIsWeb) {
//         homeScreen = const WebHomeScreen();
//       } else if (defaultTargetPlatform == TargetPlatform.android ||
//           defaultTargetPlatform == TargetPlatform.iOS) {
//         homeScreen = const MobileHomeScreen();
//       } else {
//         homeScreen = const DesktopHomeScreen();
//       }
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (_) => homeScreen),
//       );
//     }
//   }

//   @override
//   void initState() {
//     super.initState();
//     isRegister = widget.startAsRegister;
//   }

//   @override
//   void dispose() {
//  _googleAuthSubscription?.cancel();
//    super.dispose();
//   }

//   Future<void> _submit() async {
//     if (!_formKey.currentState!.validate() || busy) return;
//     setState(() => busy = true);
//     try {
//       final email = _email.text.trim().toLowerCase();
//       final result = isRegister
//           ? await _service.register(
//               name: _name.text,
//               email: email,
//               password: _password.text,
//               emergencyPhone: _phone.text,
//             )
//           : await _service.login(email: email, password: _password.text);
//       final user = Map<String, dynamic>.from(result['user'] as Map);
//       await AuthSession.save(email: email, token: result['token'] as String);
//       final apiPhone = (user['emergencyPhone'] ?? user['emergency_phone'] ?? '')
//           .toString()
//           .trim();
//       await EunoiaStore.instance.activateAccount(
//         email,
//         accountName: user['name']?.toString(),
//         preferredName: isRegister ? _name.text.trim() : null,
//         emergencyPhone: isRegister ? _phone.text.trim() : apiPhone,
//       );
//       if (!mounted) return;
//       Navigator.pushAndRemoveUntil(
//         context,
//         MaterialPageRoute(builder: (_) => DashboardScreen()),
//         (_) => false,
//       );
//     } on AuthApiException catch (e) {
//       final backendError =
//           e.errors.isNotEmpty ? e.errors.first['message'] as String? : null;
//       _notice(backendError ?? _translateError(e.message));
//     } catch (_) {
//       _notice('تعذر الاتصال بالباك. تأكد من تشغيله ومن عنوان IP الكمبيوتر.');
//     } finally {
//       if (mounted) setState(() => busy = false);
//     }
//   }

//   String _translateError(String message) {
//     if (message == 'Email already registered') {
//       return 'البريد مسجل بالفعل. سجّل الدخول بدل إنشاء حساب جديد.';
//     }
//     if (message == 'Invalid email or password') {
//       return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
//     }
//     if (message ==
//         'Account exists. Sign in with your password to link Google securely later.') {
//       return 'هذا البريد له حساب بالفعل. سجّل الدخول بكلمة المرور.';
//     }
//     return message;
//   }

//   @override
//   Widget build(BuildContext context) => Scaffold(
//         backgroundColor: AppColors.background,
//         body: CinematicBackground(
//           child: SafeArea(
//             child: Column(
//               children: [
//                 Padding(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
//                   child: Row(
//                     children: [
//                       IconButton(
//                         onPressed: () => _navigateHome(context),
//                         icon: Icon(Icons.arrow_forward, color: AppColors.gold),
//                       ),
//                       BrandMark(
//                         light: AppColors.darkMode,
//                         compact: true,
//                         arabic: true,
//                       ),
//                       const Spacer(),
//                       ThemeToggleButton(compact: true),
//                     ],
//                   ),
//                 ),
//                 Expanded(
//                   child: Center(
//                     child: SingleChildScrollView(
//                       padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
//                       child: ConstrainedBox(
//                         constraints: const BoxConstraints(maxWidth: 560),
//                         child: Container(
//                           padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
//                           decoration: BoxDecoration(
//                             color: AppColors.surface.withValues(alpha: 0.92),
//                             borderRadius: BorderRadius.circular(28),
//                             border: Border.all(
//                               color: AppColors.gold.withValues(alpha: 0.35),
//                             ),
//                           ),
//                           child: Form(
//                             key: _formKey,
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.stretch,
//                               children: [
//                                 AnimatedSwitcher(
//                                   duration: const Duration(milliseconds: 420),
//                                   switchInCurve: Curves.easeOutCubic,
//                                   switchOutCurve: Curves.easeInCubic,
//                                   transitionBuilder: (child, animation) =>
//                                       FadeTransition(
//                                     opacity: animation,
//                                     child: SlideTransition(
//                                       position: Tween<Offset>(
//                                         begin: const Offset(0, .12),
//                                         end: Offset.zero,
//                                       ).animate(animation),
//                                       child: child,
//                                     ),
//                                   ),
//                                   child: Text(
//                                     isRegister
//                                         ? 'افسح مساحة لنفسك'
//                                         : 'أهلًا بعودتك',
//                                     key: ValueKey('auth-eyebrow-$isRegister'),
//                                     textAlign: TextAlign.right,
//                                     style: TextStyle(
//                                       color: AppColors.coral,
//                                       fontSize: 16,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(height: 8),
//                                 AnimatedSwitcher(
//                                   duration: const Duration(milliseconds: 460),
//                                   switchInCurve: Curves.easeOutCubic,
//                                   switchOutCurve: Curves.easeInCubic,
//                                   transitionBuilder: (child, animation) =>
//                                       FadeTransition(
//                                     opacity: animation,
//                                     child: SlideTransition(
//                                       position: Tween<Offset>(
//                                         begin: const Offset(0, .12),
//                                         end: Offset.zero,
//                                       ).animate(animation),
//                                       child: child,
//                                     ),
//                                   ),
//                                   child: Text(
//                                     isRegister
//                                         ? 'ابدأ بهدوء.'
//                                         : 'سعداء برؤيتك.',
//                                     key: ValueKey('auth-title-$isRegister'),
//                                     textAlign: TextAlign.right,
//                                     style: TextStyle(
//                                       color: AppColors.cream,
//                                       fontSize: 36,
//                                       fontWeight: FontWeight.w800,
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(height: 8),
//                                 AnimatedSwitcher(
//                                   duration: const Duration(milliseconds: 420),
//                                   transitionBuilder: (child, animation) =>
//                                       FadeTransition(
//                                     opacity: animation,
//                                     child: child,
//                                   ),
//                                   child: Text(
//                                     isRegister
//                                         ? 'بضع تفاصيل، ثم تصبح مساحتك الخاصة جاهزة.'
//                                         : 'مساحتك الشخصية بانتظارك.',
//                                     key: ValueKey('auth-copy-$isRegister'),
//                                     textAlign: TextAlign.right,
//                                     style: TextStyle(
//                                       color: AppColors.muted,
//                                       fontSize: 16,
//                                       height: 1.6,
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(height: 22),
//                                 Container(
//                                   height: 52,
//                                   padding: const EdgeInsets.all(4),
//                                   decoration: BoxDecoration(
//                                     color: AppColors.rail,
//                                     borderRadius: BorderRadius.circular(28),
//                                     border: Border.all(color: AppColors.border),
//                                   ),
//                                   child: Row(
//                                     children: [
//                                       _tab('إنشاء حساب', true),
//                                       _tab('تسجيل الدخول', false),
//                                     ],
//                                   ),
//                                 ),
//                                 const SizedBox(height: 18),
//                                 AnimatedSize(
//                                   duration: const Duration(milliseconds: 420),
//                                   curve: Curves.easeInOutCubic,
//                                   child: AnimatedSwitcher(
//                                     duration: const Duration(milliseconds: 300),
//                                     child: isRegister
//                                         ? Padding(
//                                             key:
//                                                 const ValueKey('register-name'),
//                                             padding: const EdgeInsets.only(
//                                               bottom: 14,
//                                             ),
//                                             child: _field(
//                                               'اسمك',
//                                               'بماذا نناديك؟',
//                                               Icons.person_outline,
//                                               controller: _name,
//                                               validator: (v) => (v
//                                                               ?.trim()
//                                                               .length ??
//                                                           0) <
//                                                       2
//                                                   ? 'اكتب اسمًا من حرفين على الأقل'
//                                                   : null,
//                                             ),
//                                           )
//                                         : const SizedBox(
//                                             key: ValueKey('login-name'),
//                                           ),
//                                   ),
//                                 ),
//                                 _field(
//                                   'البريد الإلكتروني',
//                                   'you@example.com',
//                                   Icons.mail_outline,
//                                   controller: _email,
//                                   keyboard: TextInputType.emailAddress,
//                                   validator: (v) =>
//                                       !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
//                                               .hasMatch((v ?? '').trim())
//                                           ? 'اكتب بريدًا إلكترونيًا صحيحًا'
//                                           : null,
//                                 ),
//                                 const SizedBox(height: 14),
//                                 _field(
//                                   'كلمة المرور',
//                                   '8 أحرف على الأقل',
//                                   Icons.lock_outline,
//                                   controller: _password,
//                                   obscure: hidePassword,
//                                   suffix: IconButton(
//                                     onPressed: () => setState(
//                                       () => hidePassword = !hidePassword,
//                                     ),
//                                     icon: Icon(
//                                       hidePassword
//                                           ? Icons.visibility_off_outlined
//                                           : Icons.visibility_outlined,
//                                       color: AppColors.muted,
//                                     ),
//                                   ),
//                                   validator: (v) {
//                                     final p = v ?? '';
//                                     if (p.isEmpty) {
//                                       return 'اكتب كلمة المرور';
//                                     }
//                                     if (isRegister &&
//                                         (p.length < 8 ||
//                                             p.length > 72 ||
//                                             !RegExp(r'[A-Z]').hasMatch(p) ||
//                                             !RegExp(r'[a-z]').hasMatch(p) ||
//                                             !RegExp(r'[0-9]').hasMatch(p))) {
//                                       return '8 أحرف على الأقل، وبها حرف كبير وصغير ورقم';
//                                     }
//                                     return null;
//                                   },
//                                 ),
//                                 AnimatedSize(
//                                   duration: const Duration(milliseconds: 420),
//                                   curve: Curves.easeInOutCubic,
//                                   child: AnimatedSwitcher(
//                                     duration: const Duration(milliseconds: 300),
//                                     child: isRegister
//                                         ? Padding(
//                                             key: const ValueKey(
//                                                 'register-phone'),
//                                             padding:
//                                                 const EdgeInsets.only(top: 14),
//                                             child: _field(
//                                               'رقم الطوارئ',
//                                               '+201001234567',
//                                               Icons.phone_outlined,
//                                               controller: _phone,
//                                               keyboard: TextInputType.phone,
//                                               validator: (v) => !RegExp(
//                                                           r'^\+[1-9]\d{7,14}$')
//                                                       .hasMatch(
//                                                           (v ?? '').trim())
//                                                   ? 'اكتب الرقم بصيغة دولية مثل +201001234567'
//                                                   : null,
//                                             ),
//                                           )
//                                         : const SizedBox(
//                                             key: ValueKey('login-phone'),
//                                           ),
//                                   ),
//                                 ),
//                                 if (!isRegister)
//                                   Align(
//                                     alignment: Alignment.centerRight,
//                                     child: TextButton(
//                                       onPressed: () => _notice(
//                                         'استعادة كلمة المرور غير متاحة في الباك حاليًا',
//                                       ),
//                                       child: Text(
//                                         'نسيت كلمة المرور؟',
//                                         style: TextStyle(
//                                           color: AppColors.gold,
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 const SizedBox(height: 18),
//                                 SizedBox(
//                                   height: 52,
//                                   child: FilledButton(
//                                     onPressed: busy ? null : _submit,
//                                     style: FilledButton.styleFrom(
//                                       backgroundColor: AppColors.gold,
//                                       foregroundColor: Colors.white,
//                                       shape: RoundedRectangleBorder(
//                                         borderRadius: BorderRadius.circular(26),
//                                       ),
//                                     ),
//                                     child: Text(
//                                       busy
//                                           ? 'جارٍ الاتصال...'
//                                           : (isRegister
//                                               ? 'أنشئ مساحتي'
//                                               : 'افتح مساحتي'),
//                                       style: const TextStyle(
//                                         fontWeight: FontWeight.w800,
//                                         fontSize: 16,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(height: 16),
//                                 Text(
//                                   'بالمتابعة، أنت توافق على استخدام يونويا لمعلوماتك بعناية. بلا تشخيص، بلا أحكام.',
//                                   textAlign: TextAlign.center,
//                                   style: TextStyle(
//                                     color: AppColors.muted,
//                                     fontSize: 13,
//                                     height: 1.6,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       );

//   Widget _tab(String label, bool register) {
//     final selected = isRegister == register;
//     return Expanded(
//       child: GestureDetector(
//         onTap: () => setState(() => isRegister = register),
//         child: AnimatedContainer(
//           duration: const Duration(milliseconds: 380),
//           curve: Curves.easeOutCubic,
//           alignment: Alignment.center,
//           decoration: BoxDecoration(
//             color: selected ? AppColors.surface : Colors.transparent,
//             borderRadius: BorderRadius.circular(28),
//             boxShadow: selected
//                 ? [
//                     BoxShadow(
//                       color: AppColors.gold.withValues(alpha: .14),
//                       blurRadius: 16,
//                       spreadRadius: 1,
//                     ),
//                   ]
//                 : const [],
//           ),
//           child: AnimatedDefaultTextStyle(
//             duration: const Duration(milliseconds: 300),
//             style: TextStyle(
//               color: selected ? AppColors.gold : AppColors.muted,
//               fontWeight: FontWeight.bold,
//               fontSize: 16,
//             ),
//             child: Text(label),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _field(
//     String label,
//     String hint,
//     IconData icon, {
//     required TextEditingController controller,
//     TextInputType? keyboard,
//     bool obscure = false,
//     Widget? suffix,
//     String? Function(String?)? validator,
//   }) =>
//       Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           Text(
//             label,
//             textAlign: TextAlign.right,
//             style: TextStyle(
//               color: AppColors.cream,
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           SizedBox(height: 8),
//           TextFormField(
//             controller: controller,
//             keyboardType: keyboard,
//             obscureText: obscure,
//             textAlign: TextAlign.right,
//             textInputAction: TextInputAction.done,
//             onFieldSubmitted: (_) => _submit(),
//             validator: validator,
//             decoration: InputDecoration(
//               hintText: hint,
//               hintStyle: TextStyle(color: AppColors.muted),
//               prefixIcon: Icon(icon, color: AppColors.muted),
//               suffixIcon: suffix,
//               filled: true,
//               fillColor: AppColors.surface,
//               contentPadding:
//                   EdgeInsets.symmetric(vertical: 18, horizontal: 20),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(40),
//                 borderSide: BorderSide(color: AppColors.border),
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(40),
//                 borderSide: BorderSide(color: AppColors.border),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(40),
//                 borderSide: BorderSide(color: AppColors.forest, width: 1.5),
//               ),
//               errorBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(22),
//                 borderSide: BorderSide(color: AppColors.coral),
//               ),
//               focusedErrorBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(22),
//                 borderSide: BorderSide(color: AppColors.coral),
//               ),
//             ),
//           ),
//         ],
//       );

//   void _notice(String message) => ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(message, textAlign: TextAlign.right),
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
// }

// ignore_for_file: prefer_const_constructors_in_immutables

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:async';

import 'package:google_sign_in/google_sign_in.dart';
import '../services/google_web_button.dart';

import '../data/auth_session.dart';
import '../data/eunoia_store.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/cinematic_background.dart';
import '../widgets/theme_toggle_button.dart';
import 'dashboard_screen.dart';
import 'desktop_home_screen.dart';
import 'mobile_home_screen.dart';
import 'web_home_screen.dart';

const _webGoogleClientId = '764395829073-t9jc81hna8hrocb2sc8f8hdvsvr1bp9f.apps.googleusercontent.com';
const _googleClientId = String.fromEnvironment(
  'GOOGLE_CLIENT_ID',
  defaultValue: _webGoogleClientId,
);
const _googleServerClientId = String.fromEnvironment(
  'GOOGLE_SERVER_CLIENT_ID',
  defaultValue: _webGoogleClientId,
);

class AuthScreen extends StatefulWidget {
  AuthScreen({super.key, this.startAsRegister = true});
  final bool startAsRegister;
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  final _service = AuthService();
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  StreamSubscription<GoogleSignInAuthenticationEvent>? _googleAuthSubscription;
  bool _googleInitialized = false;

  bool get _isWindows =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;

  Future<void> _initializeGoogleSignIn() async {
    if (_isWindows) return;
    try {
      await _googleSignIn.initialize(
        clientId: kIsWeb && _googleClientId.isNotEmpty ? _googleClientId : null,
        serverClientId: !kIsWeb && _googleServerClientId.isNotEmpty
            ? _googleServerClientId
            : null,
      );
      _googleAuthSubscription = _googleSignIn.authenticationEvents.listen(
        (event) {
          if (kIsWeb && event is GoogleSignInAuthenticationEventSignIn) {
            _handleGoogleAccount(event.user);
          }
        },
        onError: (_) {
          if (mounted) {
            setState(() => busy = false);
            _notice('تعذر تسجيل الدخول بجوجل. حاول مرة أخرى.');
          }
        },
      );
      if (mounted) setState(() => _googleInitialized = true);
    } catch (_) {
      if (mounted) _notice('تعذر تهيئة تسجيل الدخول بجوجل.');
    }
  }
  late bool isRegister;
  bool hidePassword = true;
  bool busy = false;

  void _navigateHome(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Widget homeScreen;
      if (kIsWeb) {
        homeScreen = const WebHomeScreen();
      } else if (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS) {
        homeScreen = const MobileHomeScreen();
      } else {
        homeScreen = const DesktopHomeScreen();
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => homeScreen),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    isRegister = widget.startAsRegister;
    _initializeGoogleSignIn();
  }

  @override
  void dispose() {
    _googleAuthSubscription?.cancel();
    super.dispose();
  }

  /// بيحفظ الجلسة ويفتح الداشبورد (مشترك بين الإيميل وجوجل).
  Future<void> _finishLogin(
    Map<String, dynamic> result,
    String email, {
    String? preferredName,
    String? phone,
  }) async {
    final user = Map<String, dynamic>.from(result['user'] as Map);
    final token = result['token'] as String;
    await AuthSession.save(email: email, token: token);
    var emergency = (phone ??
            user['emergencyPhone'] ??
            user['emergency_phone'] ??
            '')
        .toString()
        .trim();

    // حساب جوجل ممكن ما يكونش عنده رقم طوارئ، نسأله عليه مرة واحدة.
    if (emergency.isEmpty && mounted) {
      final entered = await _askEmergencyPhone();
      if (entered != null) {
        try {
          await _service.saveEmergencyPhone(
            token: token,
            emergencyPhone: entered,
          );
          emergency = entered;
        } catch (_) {
          _notice('تعذر حفظ رقم الطوارئ، تقدر تضيفه من الملف الشخصي.');
        }
      }
    }

    await EunoiaStore.instance.activateAccount(
      email,
      accountName: user['name']?.toString(),
      preferredName: preferredName,
      emergencyPhone: emergency,
    );

        if (preferredName != null && preferredName.isNotEmpty) {
      await EunoiaStore.instance.applyRegistration(
        preferredName: preferredName,
        phone: phone ?? '',
      );
    }
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => DashboardScreen()),
      (_) => false,
    );
  }

  Future<String?> _askEmergencyPhone() {
    final c = TextEditingController();
    String? error;
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('رقم الطوارئ'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('اكتب رقم شخص تثق فيه بصيغة دولية.'),
                const SizedBox(height: 12),
                TextField(
                  controller: c,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    hintText: '+201001234567',
                    errorText: error,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('لاحقًا'),
              ),
              FilledButton(
                onPressed: () {
                  final v = c.text.trim();
                  if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(v)) {
                    setLocal(() => error = 'اكتب الرقم مثل +201001234567');
                    return;
                  }
                  Navigator.pop(ctx, v);
                },
                child: const Text('حفظ'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || busy) return;
    setState(() => busy = true);
    try {
      final email = _email.text.trim().toLowerCase();
      final result = isRegister
          ? await _service.register(
              name: _name.text,
              email: email,
              password: _password.text,
              emergencyPhone: _phone.text,
            )
          : await _service.login(email: email, password: _password.text);
      await _finishLogin(
        result,
        email,
        preferredName: isRegister ? _name.text.trim() : null,
        phone: isRegister ? _phone.text.trim() : null,
      );
    } on AuthApiException catch (e) {
      final backendError =
          e.errors.isNotEmpty ? e.errors.first['message'] as String? : null;
      _notice(backendError ?? _translateError(e.message));
    } catch (_) {
      _notice('تعذر الاتصال بالباك. تأكد من تشغيله ومن عنوان IP الكمبيوتر.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _handleGoogleAccount(GoogleSignInAccount account) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        _notice('تعذر الحصول على رمز جوجل. راجع إعدادات Client ID.');
        return;
      }
      final result = await _service.googleLogin(idToken: idToken);
      final user = Map<String, dynamic>.from(result['user'] as Map);
      final email =
          (user['email'] ?? account.email).toString().trim().toLowerCase();
      await _finishLogin(result, email);
    } on AuthApiException catch (e) {
      final backendError =
          e.errors.isNotEmpty ? e.errors.first['message'] as String? : null;
      _notice(backendError ?? _translateError(e.message));
    } catch (_) {
      _notice('تعذر تسجيل الدخول بجوجل. حاول مرة أخرى.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _submitGoogle() async {
    if (_isWindows || busy || !_googleInitialized || kIsWeb) return;
    try {
      final account = await _googleSignIn.authenticate(
        scopeHint: const ['email', 'profile'],
      );
      await _handleGoogleAccount(account);
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled) {
        _notice('تعذر تسجيل الدخول بجوجل. حاول مرة أخرى.');
      }
    } catch (_) {
      _notice('تعذر تسجيل الدخول بجوجل. حاول مرة أخرى.');
    }
  }

  Widget _googleButton() {
    if (_isWindows) return const SizedBox.shrink();
    if (kIsWeb) return buildGoogleWebButton(dark: AppColors.darkMode);
    return SizedBox(
      height: 52,
      child: OutlinedButton.icon(
        onPressed: busy || !_googleInitialized ? null : _submitGoogle,
        icon: const Icon(Icons.g_mobiledata, size: 32),
        label: const Text('المتابعة بحساب جوجل'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.cream,
          side: BorderSide(color: AppColors.border),
          shape: const StadiumBorder(),
        ),
      ),
    );
  }
  String _translateError(String message) {
    if (message == 'Email already registered') {
      return 'البريد مسجل بالفعل. سجّل الدخول بدل إنشاء حساب جديد.';
    }
    if (message == 'Invalid email or password') {
      return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
    }
    if (message ==
        'Account exists. Sign in with your password to link Google securely later.') {
      return 'هذا البريد له حساب بالفعل. سجّل الدخول بكلمة المرور.';
    }
    return message;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        body: CinematicBackground(
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => _navigateHome(context),
                        icon: Icon(Icons.arrow_forward, color: AppColors.gold),
                      ),
                      BrandMark(
                        light: AppColors.darkMode,
                        compact: true,
                        arabic: true,
                      ),
                      const Spacer(),
                      ThemeToggleButton(compact: true),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
                          decoration: BoxDecoration(
                            color: AppColors.surface.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: AppColors.gold.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 420),
                                  switchInCurve: Curves.easeOutCubic,
                                  switchOutCurve: Curves.easeInCubic,
                                  transitionBuilder: (child, animation) =>
                                      FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0, .12),
                                        end: Offset.zero,
                                      ).animate(animation),
                                      child: child,
                                    ),
                                  ),
                                  child: Text(
                                    isRegister
                                        ? 'افسح مساحة لنفسك'
                                        : 'أهلًا بعودتك',
                                    key: ValueKey('auth-eyebrow-$isRegister'),
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      color: AppColors.coral,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 460),
                                  switchInCurve: Curves.easeOutCubic,
                                  switchOutCurve: Curves.easeInCubic,
                                  transitionBuilder: (child, animation) =>
                                      FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0, .12),
                                        end: Offset.zero,
                                      ).animate(animation),
                                      child: child,
                                    ),
                                  ),
                                  child: Text(
                                    isRegister
                                        ? 'ابدأ بهدوء.'
                                        : 'سعداء برؤيتك.',
                                    key: ValueKey('auth-title-$isRegister'),
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      color: AppColors.cream,
                                      fontSize: 36,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 420),
                                  transitionBuilder: (child, animation) =>
                                      FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  ),
                                  child: Text(
                                    isRegister
                                        ? 'بضع تفاصيل، ثم تصبح مساحتك الخاصة جاهزة.'
                                        : 'مساحتك الشخصية بانتظارك.',
                                    key: ValueKey('auth-copy-$isRegister'),
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 16,
                                      height: 1.6,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 22),
                                Container(
                                  height: 52,
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: AppColors.rail,
                                    borderRadius: BorderRadius.circular(28),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Row(
                                    children: [
                                      _tab('إنشاء حساب', true),
                                      _tab('تسجيل الدخول', false),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 420),
                                  curve: Curves.easeInOutCubic,
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 300),
                                    child: isRegister
                                        ? Padding(
                                            key:
                                                const ValueKey('register-name'),
                                            padding: const EdgeInsets.only(
                                              bottom: 14,
                                            ),
                                            child: _field(
                                              'اسمك',
                                              'بماذا نناديك؟',
                                              Icons.person_outline,
                                              controller: _name,
                                              validator: (v) => (v
                                                              ?.trim()
                                                              .length ??
                                                          0) <
                                                      2
                                                  ? 'اكتب اسمًا من حرفين على الأقل'
                                                  : null,
                                            ),
                                          )
                                        : const SizedBox(
                                            key: ValueKey('login-name'),
                                          ),
                                  ),
                                ),
                                _field(
                                  'البريد الإلكتروني',
                                  'you@example.com',
                                  Icons.mail_outline,
                                  controller: _email,
                                  keyboard: TextInputType.emailAddress,
                                  validator: (v) =>
                                      !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                              .hasMatch((v ?? '').trim())
                                          ? 'اكتب بريدًا إلكترونيًا صحيحًا'
                                          : null,
                                ),
                                const SizedBox(height: 14),
                                _field(
                                  'كلمة المرور',
                                  '8 أحرف على الأقل',
                                  Icons.lock_outline,
                                  controller: _password,
                                  obscure: hidePassword,
                                  suffix: IconButton(
                                    onPressed: () => setState(
                                      () => hidePassword = !hidePassword,
                                    ),
                                    icon: Icon(
                                      hidePassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                  validator: (v) {
                                    final p = v ?? '';
                                    if (p.isEmpty) {
                                      return 'اكتب كلمة المرور';
                                    }
                                    if (isRegister &&
                                        (p.length < 8 ||
                                            p.length > 72 ||
                                            !RegExp(r'[A-Z]').hasMatch(p) ||
                                            !RegExp(r'[a-z]').hasMatch(p) ||
                                            !RegExp(r'[0-9]').hasMatch(p))) {
                                      return '8 أحرف على الأقل، وبها حرف كبير وصغير ورقم';
                                    }
                                    return null;
                                  },
                                ),
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 420),
                                  curve: Curves.easeInOutCubic,
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 300),
                                    child: isRegister
                                        ? Padding(
                                            key: const ValueKey(
                                                'register-phone'),
                                            padding:
                                                const EdgeInsets.only(top: 14),
                                            child: _field(
                                              'رقم الطوارئ',
                                              '+201001234567',
                                              Icons.phone_outlined,
                                              controller: _phone,
                                              keyboard: TextInputType.phone,
                                              validator: (v) => !RegExp(
                                                          r'^\+[1-9]\d{7,14}$')
                                                      .hasMatch(
                                                          (v ?? '').trim())
                                                  ? 'اكتب الرقم بصيغة دولية مثل +201001234567'
                                                  : null,
                                            ),
                                          )
                                        : const SizedBox(
                                            key: ValueKey('login-phone'),
                                          ),
                                  ),
                                ),
                                if (!isRegister)
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: () => _notice(
                                        'استعادة كلمة المرور غير متاحة في الباك حاليًا',
                                      ),
                                      child: Text(
                                        'نسيت كلمة المرور؟',
                                        style: TextStyle(
                                          color: AppColors.gold,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 18),
                                SizedBox(
                                  height: 52,
                                  child: FilledButton(
                                    onPressed: busy ? null : _submit,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.gold,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(26),
                                      ),
                                    ),
                                    child: Text(
                                      busy
                                          ? 'جارٍ الاتصال...'
                                          : (isRegister
                                              ? 'أنشئ مساحتي'
                                              : 'افتح مساحتي'),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Divider(color: AppColors.border),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: Text(
                                        'أو',
                                        style:
                                            TextStyle(color: AppColors.muted),
                                      ),
                                    ),
                                    Expanded(
                                      child: Divider(color: AppColors.border),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                _googleButton(),
                                const SizedBox(height: 16),
                                Text(
                                  'بالمتابعة، أنت توافق على استخدام يونويا لمعلوماتك بعناية. بلا تشخيص، بلا أحكام.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 13,
                                    height: 1.6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _tab(String label, bool register) {
    final selected = isRegister == register;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => isRegister = register),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(28),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.gold.withValues(alpha: .14),
                      blurRadius: 16,
                      spreadRadius: 1,
                    ),
                  ]
                : const [],
          ),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 300),
            style: TextStyle(
              color: selected ? AppColors.gold : AppColors.muted,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }

  Widget _field(
    String label,
    String hint,
    IconData icon, {
    required TextEditingController controller,
    TextInputType? keyboard,
    bool obscure = false,
    Widget? suffix,
    String? Function(String?)? validator,
  }) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.cream,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: keyboard,
            obscureText: obscure,
            textAlign: TextAlign.right,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            validator: validator,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: AppColors.muted),
              prefixIcon: Icon(icon, color: AppColors.muted),
              suffixIcon: suffix,
              filled: true,
              fillColor: AppColors.surface,
              contentPadding:
                  EdgeInsets.symmetric(vertical: 18, horizontal: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(40),
                borderSide: BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(40),
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(40),
                borderSide: BorderSide(color: AppColors.forest, width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(22),
                borderSide: BorderSide(color: AppColors.coral),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(22),
                borderSide: BorderSide(color: AppColors.coral),
              ),
            ),
          ),
        ],
      );

  void _notice(String message) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message, textAlign: TextAlign.right),
          behavior: SnackBarBehavior.floating,
        ),
      );
}
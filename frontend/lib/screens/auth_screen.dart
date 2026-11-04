// ignore_for_file: prefer_const_constructors_in_immutables

import 'package:flutter/material.dart';
import '../data/auth_session.dart';
import '../data/eunoia_store.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/primary_button.dart';
import '../widgets/theme_toggle_button.dart';
import 'dashboard_screen.dart';

class AuthScreen extends StatefulWidget {
  AuthScreen({super.key});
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
  bool isRegister = true;
  bool hidePassword = true;
  bool busy = false;

  @override
  void dispose() {
    _name.dispose(); _email.dispose(); _password.dispose(); _phone.dispose();
    _service.close();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || busy) return;
    setState(() => busy = true);
    try {
      final email = _email.text.trim().toLowerCase();
      final result = isRegister
          ? await _service.register(name: _name.text, email: email, password: _password.text, emergencyPhone: _phone.text)
          : await _service.login(email: email, password: _password.text);
      final user = Map<String, dynamic>.from(result['user'] as Map);
      await AuthSession.save(email: email, token: result['token'] as String);
      await EunoiaStore.instance.activateAccount(email, accountName: user['name'] as String?);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => DashboardScreen()), (_) => false);
    } on AuthApiException catch (e) {
      final backendError = e.errors.isNotEmpty ? e.errors.first['message'] as String? : null;
      _notice(backendError ?? _translateError(e.message));
    } catch (_) {
      _notice('تعذر الاتصال بالباك. تأكدي من تشغيله ومن عنوان IP الكمبيوتر.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String _translateError(String message) {
    if (message == 'Email already registered') return 'البريد مسجل بالفعل. سجلي الدخول بدل إنشاء حساب جديد.';
    if (message == 'Invalid email or password') return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
    if (message == 'Account exists. Sign in with your password to link Google securely later.') return 'هذا البريد له حساب بالفعل. سجلي الدخول بكلمة المرور.';
    return message;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(child: SingleChildScrollView(child: Column(children: [
      Container(width: double.infinity, padding: EdgeInsets.fromLTRB(24, 20, 24, 28), decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.vertical(bottom: Radius.circular(38))), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [BrandMark(light: true, compact: true), ThemeToggleButton(compact: true)])),
      Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: 640), child: Padding(padding: EdgeInsets.fromLTRB(24, 32, 24, 24), child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(isRegister ? 'افسح مساحة لنفسك' : 'أهلًا بعودتك', textAlign: TextAlign.right, style: TextStyle(color: AppColors.coral, fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(height: 8), Text(isRegister ? 'ابدأ بلطف.' : 'سعداء برؤيتك.', textAlign: TextAlign.right, style: TextStyle(color: AppColors.cream, fontSize: 39, fontWeight: FontWeight.w700)),
        SizedBox(height: 8), Text(isRegister ? 'بضع تفاصيل، ثم تصبح مساحتك الخاصة جاهزة.' : 'مساحتك الشخصية بانتظارك.', textAlign: TextAlign.right, style: TextStyle(color: AppColors.muted, fontSize: 17)),
        SizedBox(height: 26),
        Container(height: 58, padding: EdgeInsets.all(5), decoration: BoxDecoration(color: AppColors.sand, borderRadius: BorderRadius.circular(32)), child: Row(children: [_tab('إنشاء حساب', true), _tab('تسجيل الدخول', false)])),
        SizedBox(height: 20),
        if (isRegister) ...[
          _field('اسمك', 'بماذا نناديك؟', Icons.person_outline, controller: _name, validator: (v) => (v?.trim().length ?? 0) < 2 ? 'اكتبي اسمًا من حرفين على الأقل' : null),
          SizedBox(height: 16),
        ],
        _field('البريد الإلكتروني', 'you@example.com', Icons.mail_outline, controller: _email, keyboard: TextInputType.emailAddress, validator: (v) => !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch((v ?? '').trim()) ? 'اكتبي بريدًا إلكترونيًا صحيحًا' : null),
        SizedBox(height: 16),
        _field('كلمة المرور', '8 أحرف على الأقل', Icons.lock_outline, controller: _password, obscure: hidePassword, suffix: IconButton(onPressed: () => setState(() => hidePassword = !hidePassword), icon: Icon(hidePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.muted)), validator: (v) {
          final p = v ?? '';
          if (p.isEmpty) return 'اكتبي كلمة المرور';
          if (isRegister && (p.length < 8 || p.length > 72 || !RegExp(r'[A-Z]').hasMatch(p) || !RegExp(r'[a-z]').hasMatch(p) || !RegExp(r'[0-9]').hasMatch(p))) return '8 أحرف على الأقل، وبها حرف كبير وصغير ورقم';
          return null;
        }),
        if (isRegister) ...[
          SizedBox(height: 16),
          _field('رقم الطوارئ', '+201001234567', Icons.phone_outlined, controller: _phone, keyboard: TextInputType.phone, validator: (v) => !RegExp(r'^\+[1-9]\d{7,14}$').hasMatch((v ?? '').trim()) ? 'اكتبي الرقم بصيغة دولية مثل +201001234567' : null),
        ],
        if (!isRegister) Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => _notice('استعادة كلمة المرور غير متاحة في الباك حاليًا'), child: Text('نسيت كلمة المرور؟', style: TextStyle(color: AppColors.forest, fontWeight: FontWeight.bold)))),
        SizedBox(height: 20),
        PrimaryButton(label: busy ? 'جارٍ الاتصال...' : (isRegister ? 'أنشئ مساحتي' : 'افتح مساحتي'), onPressed: busy ? () {} : _submit),
        SizedBox(height: 18),
        Text('بالمتابعة، أنت توافق على استخدام EUNOIA لمعلوماتك بعناية. بلا تشخيص، بلا أحكام.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 14, height: 1.6)),
      ]))))),
    ]))),
  );

  Widget _tab(String label, bool register) {
    final selected = isRegister == register;
    return Expanded(child: GestureDetector(onTap: () => setState(() => isRegister = register), child: Container(alignment: Alignment.center, decoration: BoxDecoration(color: selected ? AppColors.surface : Colors.transparent, borderRadius: BorderRadius.circular(28), boxShadow: selected ? [BoxShadow(color: Color(0x18000000), blurRadius: 8)] : null), child: Text(label, style: TextStyle(color: AppColors.cream, fontWeight: FontWeight.bold, fontSize: 16)))));
  }

  Widget _field(String label, String hint, IconData icon, {required TextEditingController controller, TextInputType? keyboard, bool obscure = false, Widget? suffix, String? Function(String?)? validator}) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Text(label, textAlign: TextAlign.right, style: TextStyle(color: AppColors.cream, fontSize: 16, fontWeight: FontWeight.bold)),
    SizedBox(height: 8), TextFormField(controller: controller, keyboardType: keyboard, obscureText: obscure, textAlign: TextAlign.right, validator: validator, decoration: InputDecoration(hintText: hint, hintStyle: TextStyle(color: AppColors.muted), prefixIcon: Icon(icon, color: AppColors.muted), suffixIcon: suffix, filled: true, fillColor: AppColors.surface, contentPadding: EdgeInsets.symmetric(vertical: 18, horizontal: 20), border: OutlineInputBorder(borderRadius: BorderRadius.circular(40), borderSide: BorderSide(color: AppColors.border)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(40), borderSide: BorderSide(color: AppColors.border)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(40), borderSide: BorderSide(color: AppColors.forest, width: 1.5)), errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide(color: AppColors.coral)), focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide(color: AppColors.coral))))
  ]);

  void _notice(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message, textAlign: TextAlign.right), behavior: SnackBarBehavior.floating));
}

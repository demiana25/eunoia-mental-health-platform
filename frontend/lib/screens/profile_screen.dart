// ignore_for_file: curly_braces_in_flow_control_structures, prefer_const_constructors_in_immutables

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/auth_session.dart';
import '../data/eunoia_store.dart';
import '../services/auth_service.dart';
import 'desktop_home_screen.dart';
import 'mobile_home_screen.dart';
import 'web_home_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';

class ProfileScreen extends StatefulWidget {
  ProfileScreen({super.key, this.onTab});
  final ValueChanged<int>? onTab;
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final store = EunoiaStore.instance;
  final _authService = AuthService();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  late final Future<String?> _emailFuture;
  String _lastStoreName = '';
  String _lastStorePhone = '';

  String _savedPhone() {
    final contact = store.contact.trim();
    if (contact.isNotEmpty) return contact;
    return (store.safety['people'] ?? '').trim();
  }

  @override
  void initState() {
    super.initState();
    _emailFuture = AuthSession.email;
    nameController.text = store.name;
    _lastStoreName = store.name;
    final phone = _savedPhone();
    phoneController.text = phone;
    _lastStorePhone = phone;
    store.addListener(_syncSavedProfile);
  }

  void _syncSavedProfile() {
    final savedName = store.name.trim();
    if (nameController.text.trim() == _lastStoreName.trim() &&
        savedName.isNotEmpty) {
      nameController.text = savedName;
    }
    _lastStoreName = store.name;

    final savedPhone = _savedPhone();
    if (phoneController.text.trim() == _lastStorePhone.trim() &&
        savedPhone.isNotEmpty) {
      phoneController.text = savedPhone;
    }
    _lastStorePhone = savedPhone;

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 768;

          return ListView(
            padding: EdgeInsets.fromLTRB(
              wide ? 45 : 18,
              wide ? 30 : 18,
              wide ? 45 : 18,
              90,
            ),
            children: [
              PageHeading(
                eyebrow: 'مساحتك وإعداداتك',
                title: 'ملفي الشخصي',
                subtitle: 'اختَر إيه اللي يخلي استخدامك ليونويا أريح وأأمن.',
              ),
              SizedBox(height: 20),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _profileDataCard()),
                    SizedBox(width: 18),
                    Expanded(child: _preferencesCard()),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _profileDataCard(),
                    SizedBox(height: 16),
                    _preferencesCard(),
                  ],
                ),
              SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: () => widget.onTab?.call(5),
                icon: Icon(Icons.favorite_border),
                label: Text('خطة الأمان الشخصية'),
              ),
              SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  await AuthSession.clear();

                  if (context.mounted) {
                    Widget targetScreen;

                    if (kIsWeb) {
                      targetScreen = const WebHomeScreen();
                    } else if (defaultTargetPlatform ==
                            TargetPlatform.android ||
                        defaultTargetPlatform == TargetPlatform.iOS) {
                      targetScreen = const MobileHomeScreen();
                    } else {
                      targetScreen = const DesktopHomeScreen();
                    }

                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => targetScreen),
                      (_) => false,
                    );
                  }
                },
                icon: Icon(Icons.logout),
                label: Text('تسجيل الخروج'),
              ),
              SizedBox(height: 22),
              Text(
                'أداة دعم وتأمل أولية، وليست تشخيصًا أو خدمة طوارئ.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, fontSize: 14),
              ),
              const SizedBox(height: 12),
              Text(
                'EUNOIA · مساحتك أهدى ليك',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.gold,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          );
        },
      );

  Widget _profileDataCard() => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 31,
                  backgroundColor: Color(0xFFE8E0F2),
                  child: Icon(
                    Icons.spa_rounded,
                    color: Color(0xFF75658F),
                    size: 30,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'أهلًا بيك${store.name.isEmpty ? '' : '، ${store.name}'}',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: AppColors.cream,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'عضو EUNOIA · بياناتك خاصة بيك',
                        textAlign: TextAlign.right,
                        style: TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, box) {
                final fields = <Widget>[
                  _profileField(
                    'الاسم اللي تحب نناديك بيه',
                    TextField(
                      controller: nameController,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      decoration: const InputDecoration(
                        hintText: 'اسمك أو اسم مستعار',
                      ),
                    ),
                  ),
                  _profileField(
                    'رقم الطوارئ',
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(
                        hintText: '+201001234567',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                  ),
                  _profileField(
                    'البريد الإلكتروني',
                    FutureBuilder<String?>(
                      future: _emailFuture,
                      builder: (context, snapshot) => TextField(
                        readOnly: true,
                        textAlign: TextAlign.right,
                        decoration: InputDecoration(
                          hintText: snapshot.data ?? 'البريد المرتبط بالحساب',
                          prefixIcon: const Icon(Icons.mail_outline),
                        ),
                      ),
                    ),
                  ),
                ];
                if (box.maxWidth < 600) {
                  return Column(
                    children: [
                      for (final field in fields)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: field,
                        ),
                    ],
                  );
                }
                return Wrap(
                  spacing: 14,
                  runSpacing: 12,
                  children: [
                    for (final field in fields)
                      SizedBox(width: (box.maxWidth - 14) / 2, child: field),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.start,
              children: [
                FilledButton.icon(
                  onPressed: _saveProfile,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('احفظ التعديلات'),
                ),
                OutlinedButton.icon(
                  onPressed: _showChangePasswordDialog,
                  icon: const Icon(Icons.lock_reset_rounded),
                  label: const Text('تغيير كلمة المرور'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'اسم مستعار مسموح. البيانات الشخصية محفوظة في حسابك على هذا الجهاز.',
              textAlign: TextAlign.right,
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ),
      );

  Future<void> _saveProfile() async {
    final trimmedName = nameController.text.trim();
    if (trimmedName.length < 2) {
      _notice('اكتب اسمًا من حرفين على الأقل.');
      return;
    }
    final trimmedPhone = phoneController.text.trim();
    if (trimmedPhone.isNotEmpty &&
        !RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(trimmedPhone)) {
      _notice('اكتب رقم الطوارئ بصيغة دولية مثل +201001234567.');
      return;
    }

    final previousPhone = _lastStorePhone.trim();
    store.name = trimmedName;
    store.contact = trimmedPhone;
    final currentPeople = (store.safety['people'] ?? '').trim();
    if (trimmedPhone.isNotEmpty &&
        (currentPeople.isEmpty || currentPeople == previousPhone)) {
      store.safety['people'] = trimmedPhone;
    }
    _lastStorePhone = trimmedPhone;
    await store.save();

    final token = await AuthSession.token;
    if (token != null && token.trim().isNotEmpty) {
      try {
        await _authService.updateProfile(token: token, name: trimmedName);
      } catch (_) {
        // الحفظ المحلي تم بالفعل.
      }
      if (trimmedPhone.isNotEmpty) {
        try {
          await _authService.saveEmergencyPhone(
            token: token,
            emergencyPhone: trimmedPhone,
          );
        } catch (_) {
          // الحفظ المحلي تم بالفعل.
        }
      }
    }

    _notice('تم حفظ التعديلات بنجاح.');
  }

  Future<void> _showChangePasswordDialog() async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => _ChangePasswordDialog(authService: _authService),
    );
    if (changed == true) {
      _notice('تم تغيير كلمة المرور بنجاح.');
    }
  }

  void _notice(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.right),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _profileField(String label, Widget field) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            textAlign: TextAlign.right,
            style: TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 5),
          field,
        ],
      );

  Widget _preferencesCard() => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'تفضيلاتك',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: AppColors.gold,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Material(
              color: AppColors.surface,
              child: SwitchListTile(
                title: Text('تذكير لطيف', textAlign: TextAlign.right),
                subtitle: Text(
                  'تذكير أسبوعي إنك تاخد لحظة لنفسك',
                  textAlign: TextAlign.right,
                ),
                value: store.reminders,
                onChanged: (v) async {
                  store.reminders = v;
                  await store.save();
                  setState(() {});
                },
              ),
            ),
            Material(
              color: AppColors.surface,
              child: SwitchListTile(
                title: Text('الوضع المريح', textAlign: TextAlign.right),
                subtitle: Text(
                  'ألوان داكنة أهدى للعين',
                  textAlign: TextAlign.right,
                ),
                value: store.dark,
                onChanged: (v) async {
                  store.dark = v;
                  await store.save();
                },
              ),
            ),
            Material(
              color: AppColors.surface,
              child: ListTile(
                title: Text('مسح بيانات النموذج', textAlign: TextAlign.right),
                subtitle: Text(
                  'حذفها من الجهاز الحالي',
                  textAlign: TextAlign.right,
                ),
                trailing: Icon(Icons.delete_outline, color: AppColors.coral),
                onTap: _confirmClearData,
              ),
            ),
          ],
        ),
      );

  Future<void> _confirmClearData() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('متأكد تمسح بياناتك؟'),
        content: Text('الحذف هيمسح اليوميات والتسجيلات وخطة الأمان من الجهاز.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('إلغاء')),
          FilledButton(
            onPressed: () async {
              await store.clear();
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                setState(() {
                  nameController.clear();
                  phoneController.clear();
                });
              }
            },
            child: Text('امسح البيانات'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    store.removeListener(_syncSavedProfile);
    nameController.dispose();
    phoneController.dispose();
    _authService.close();
    super.dispose();
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog({required this.authService});
  final AuthService authService;

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _hideCurrent = true;
  bool _hideNew = true;
  bool _hideConfirm = true;
  bool _busy = false;
  String? _errorText;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _busy) return;
    final token = await AuthSession.token;
    if (token == null || token.trim().isEmpty) {
      setState(() => _errorText = 'سجّل الدخول أولًا لتغيير كلمة المرور.');
      return;
    }
    setState(() {
      _busy = true;
      _errorText = null;
    });
    try {
      await widget.authService.changePassword(
        token: token,
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } on AuthApiException catch (e) {
      if (!mounted) return;
      final message = (e.statusCode == 404 || e.statusCode == 405)
          ? 'تغيير كلمة المرور غير مفعل في الخادم حاليًا.'
          : (e.errors.isNotEmpty
              ? (e.errors.first['message'] as String? ?? e.message)
              : _translateError(e.message));
      setState(() => _errorText = message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorText = 'تعذر الاتصال بالباك. تأكد من تشغيله.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _translateError(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('current') || lower.contains('invalid password')) {
      return 'كلمة المرور الحالية غير صحيحة.';
    }
    if (lower.contains('google')) {
      return 'هذا الحساب مسجل بجوجل ولا يملك كلمة مرور.';
    }
    return message;
  }

  Widget _field({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool obscure,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
  }) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.cream,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            obscureText: obscure,
            textAlign: TextAlign.right,
            validator: validator,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                onPressed: onToggle,
                icon: Icon(
                  obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.muted,
                ),
              ),
              filled: true,
              fillColor: AppColors.rail,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: AppColors.gold, width: 1.5),
              ),
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          backgroundColor: AppColors.surface,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: BorderSide(color: AppColors.gold.withValues(alpha: 0.35)),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor:
                              AppColors.gold.withValues(alpha: 0.14),
                          child: Icon(
                            Icons.lock_reset_rounded,
                            color: AppColors.gold,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'تغيير كلمة المرور',
                                style: TextStyle(
                                  color: AppColors.cream,
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '8 أحرف على الأقل تشمل حرفًا كبيرًا وصغيرًا ورقمًا.',
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _busy ? null : () => Navigator.pop(context),
                          icon: Icon(Icons.close, color: AppColors.muted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _field(
                      label: 'كلمة المرور الحالية',
                      hint: 'اكتب كلمة المرور الحالية',
                      controller: _currentController,
                      obscure: _hideCurrent,
                      onToggle: () =>
                          setState(() => _hideCurrent = !_hideCurrent),
                      validator: (v) => (v ?? '').isEmpty
                          ? 'اكتب كلمة المرور الحالية'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _field(
                      label: 'كلمة المرور الجديدة',
                      hint: '8 أحرف على الأقل',
                      controller: _newController,
                      obscure: _hideNew,
                      onToggle: () => setState(() => _hideNew = !_hideNew),
                      validator: (v) {
                        final p = v ?? '';
                        if (p.isEmpty) return 'اكتب كلمة المرور الجديدة';
                        if (p.length < 8 ||
                            p.length > 72 ||
                            !RegExp(r'[A-Z]').hasMatch(p) ||
                            !RegExp(r'[a-z]').hasMatch(p) ||
                            !RegExp(r'[0-9]').hasMatch(p)) {
                          return '8 أحرف على الأقل، وبها حرف كبير وصغير ورقم';
                        }
                        if (p == _currentController.text) {
                          return 'كلمة المرور الجديدة لازم تكون مختلفة عن الحالية';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    _field(
                      label: 'تأكيد كلمة المرور الجديدة',
                      hint: 'أعد كتابة كلمة المرور الجديدة',
                      controller: _confirmController,
                      obscure: _hideConfirm,
                      onToggle: () =>
                          setState(() => _hideConfirm = !_hideConfirm),
                      validator: (v) {
                        if ((v ?? '').isEmpty) {
                          return 'أكد كلمة المرور الجديدة';
                        }
                        if (v != _newController.text) {
                          return 'كلمتا المرور غير متطابقتين';
                        }
                        return null;
                      },
                    ),
                    if (_errorText != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.coral.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.coral.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          _errorText!,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: AppColors.coral,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed:
                              _busy ? null : () => Navigator.pop(context),
                          child: const Text('إلغاء'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: _busy ? null : _submit,
                          icon: _busy
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.check_rounded),
                          label: Text(
                            _busy ? 'جارٍ الحفظ...' : 'حفظ كلمة المرور',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

import 'package:flutter/material.dart';

import '../data/auth_session.dart';
import '../data/eunoia_store.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class SafetyScreen extends StatefulWidget {
  const SafetyScreen({super.key});
  @override
  State<SafetyScreen> createState() => _SafetyScreenState();
}

class _SafetyScreenState extends State<SafetyScreen> {
  final store = EunoiaStore.instance;
  final fields = const {
    'warning': ('علامات الإنذار', 'إيه العلامات اللي بتظهر عليك وقت الضغط؟'),
    'people': (
      'أشخاص موثوق فيهم',
      'اسم الشخص، صلتك بيه، ورقم التواصل أو البديل.',
    ),
    'help': ('طريقة طلب المساعدة', 'مكالمة، رسالة، أو طلب مساعدة من شخص قريب؟'),
    'safePlaces': ('أماكن آمنة', 'فين تقدر تروح لو احتجت تبعد عن موقف ضاغط؟'),
    'emergencyPlan': (
      'التصرف وقت الخطر',
      'مين هتتواصل معاه؟ خدمة طوارئ أو قسم طوارئ؟',
    ),
    'emergency': (
      'معلومات مهمة للطوارئ',
      'رقم الطوارئ المحلي أو معلومات صحية مهمة (اختياري).',
    ),
  };
  late final Map<String, TextEditingController> controllers = {
    for (final e in fields.entries)
      e.key: TextEditingController(
        text: (store.safety[e.key]?.trim().isNotEmpty ?? false)
            ? store.safety[e.key]!
            : (e.key == 'people' ? store.contact.trim() : ''),
      ),
  };

  @override
  void initState() {
    super.initState();
    store.addListener(_onStoreChanged);
  }

  void _onStoreChanged() {
    for (final entry in store.safety.entries) {
      final controller = controllers[entry.key];
      if (controller != null && controller.text.trim().isEmpty) {
        controller.text = entry.value;
      }
    }
    final peopleController = controllers['people'];
    if (peopleController != null &&
        peopleController.text.trim().isEmpty &&
        store.contact.trim().isNotEmpty) {
      peopleController.text = store.contact.trim();
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    store.removeListener(_onStoreChanged);
    for (final controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'اكتب خطواتك وقت الضغط',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: AppColors.gold,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'اكتب خطوات عملية ترجع لها. تقدر تعدلها في أي وقت.',
                    textAlign: TextAlign.right,
                    style: TextStyle(color: AppColors.muted, fontSize: 15),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.darkMode
                          ? const Color(0xFF392F2B)
                          : const Color(0xFFF3E8E4),
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      'لو في خطر فوري، أو مش قادر تحافظ على سلامتك، اتصل بالطوارئ المحلية أو توجه لأقرب قسم طوارئ وخلي شخص موثوق معاك. يونويا مش خدمة طوارئ.',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.55,
                        color: AppColors.darkMode
                            ? const Color(0xFFF3D9D1)
                            : const Color(0xFF573F38),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface2,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth >= 820
                                ? 3
                                : constraints.maxWidth >= 560
                                    ? 2
                                    : 1;
                            const spacing = 14.0;
                            final itemWidth = columns == 1
                                ? constraints.maxWidth
                                : (constraints.maxWidth -
                                        spacing * (columns - 1)) /
                                    columns;
                            return Wrap(
                              spacing: spacing,
                              runSpacing: 14,
                              children: [
                                for (final f in fields.entries)
                                  SizedBox(
                                    width: itemWidth,
                                    child: TextField(
                                      controller: controllers[f.key],
                                      minLines: 3,
                                      maxLines: 4,
                                      style: const TextStyle(fontSize: 15),
                                      textAlign: TextAlign.right,
                                      textDirection: TextDirection.rtl,
                                      decoration: InputDecoration(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 16,
                                        ),
                                        labelText: f.value.$1,
                                        labelStyle:
                                            const TextStyle(fontSize: 15),
                                        hintText: f.value.$2,
                                        hintStyle: TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 13,
                                        ),
                                        hintMaxLines: 3,
                                        alignLabelWithHint: true,
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(18),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 18),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton(
                            onPressed: _savePlan,
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 14,
                              ),
                            ),
                            child: const Text('احفظ الخطة'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'خطة الأمان محفوظة على هذا الجهاز فقط، وليست خدمة طوارئ.',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );

  Future<void> _savePlan() async {
    for (final e in controllers.entries) {
      store.safety[e.key] = e.value.text.trim();
    }
    final people = store.safety['people'] ?? '';
    if (people.isNotEmpty) {
      store.contact = people;
    }
    await store.save();

    // لو المستخدم كتب رقم بصيغة دولية، نحدّثه في السيرفر كمان.
    if (RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(people)) {
      final token = await AuthSession.token;
      if (token != null && token.trim().isNotEmpty) {
        final service = AuthService();
        try {
          await service.saveEmergencyPhone(
            token: token,
            emergencyPhone: people,
          );
        } catch (_) {
          // الحفظ المحلي تم بالفعل.
        } finally {
          service.close();
        }
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('خطة الأمان اتحفظت.')),
      );
    }
  }
}

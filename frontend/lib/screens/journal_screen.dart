


import 'package:flutter/material.dart';

import '../data/eunoia_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';
import 'assessment_screen.dart';

class JournalScreen extends StatefulWidget {
  JournalScreen({super.key, this.onTab});

  final ValueChanged<int>? onTab;

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final controller = TextEditingController();
  final selected = <String>{};

  final feelings = const [
    'قلق', 'حزن', 'ضغط', 'هدوء',
    'أمل', 'إرهاق', 'وحدة', 'امتنان'
  ];

  final store = EunoiaStore.instance;

  Future<void> saveEntry() async {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    store.entries.add({
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'text': text,
      'feelings': selected.toList(),
      'date': DateTime.now().toIso8601String(),
    });

    controller.clear();
    selected.clear();

    await store.save();

    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حفظ يوميتك بنجاح 🤍')),
      );
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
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
              eyebrow: 'كلماتك ومساحتك',
              title: 'يومياتي',
              subtitle:
                  'اكتب عن إحساسك اليوم أو الفترة اللي فاتت. اكتب اللي ييجي في بالك، حتى لو مش مرتب.',
            ),

            SizedBox(height: 22),

            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _editor()),
                  SizedBox(width: 18),
                  Expanded(child: _entries()),
                ],
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _editor(),
                  SizedBox(height: 18),
                  _entries(),
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _editor() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'إيه اللي شاغل بالك؟',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.gold,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 6),

          Text(
            'إيه اللي حصل؟ وإيه أكتر حاجة محتاجة اهتمام منك؟',
            textAlign: TextAlign.right,
            style: TextStyle(color: AppColors.muted),
          ),

          SizedBox(height: 14),

          TextField(
            controller: controller,
            maxLength: 1800,
            minLines: 5,
            maxLines: 8,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              hintText: 'أنا حاسس بـ... اليومين دول...',
              hintTextDirection: TextDirection.rtl,
              filled: true,
              fillColor: AppColors.rail,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),

          SizedBox(height: 8),

          Text(
            'اختَر إحساس أو أكتر (اختياري)',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.gold,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 8),

          Wrap(
            alignment: WrapAlignment.end,
            spacing: 4,
            runSpacing: 4,
            children: feelings.map((f) {
              return FilterChip(
                label: Text(f),
                selected: selected.contains(f),
                onSelected: (value) {
                  setState(() {
                    if (value) {
                      selected.add(f);
                    } else {
                      selected.remove(f);
                    }
                  });
                },
              );
            }).toList(),
          ),

          SizedBox(height: 16),

          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: saveEntry,
              child: Text('احفظ اليومية'),
            ),
          ),

          SizedBox(height: 12),

          Text(
            'اليوميات محفوظة على نفس الجهاز. مفيش تحليل نفسي فعلي للكلام هنا.',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 12,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _entries() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'ملاحظاتك الأخيرة · ${store.entries.length} يومية',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.gold,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 14),

          if (store.entries.isEmpty)
            Text(
              'لما تحفظ أول يومية، هتلاقيها هنا.',
              textAlign: TextAlign.right,
              style: TextStyle(color: AppColors.muted),
            )
          else
            ...store.entries.reversed.take(8).map((e) {
              final feelingsList = e['feelings'] as List? ?? [];

              return Container(
                margin: EdgeInsets.only(bottom: 10),
                padding: EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: AppColors.rail,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      e['text'] ?? '',
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        color: AppColors.cream,
                        height: 1.7,
                      ),
                    ),

                    if (feelingsList.isNotEmpty) ...[
                      SizedBox(height: 8),
                      Text(
                        feelingsList.join(' · '),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: AppColors.gold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),

          if (store.entries.isNotEmpty) ...[
            SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AssessmentScreen(),
                    ),
                  );
                },
                child: Text('ابدأ أسئلة المتابعة الاختيارية'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

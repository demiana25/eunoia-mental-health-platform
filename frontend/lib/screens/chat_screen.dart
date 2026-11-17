




import 'package:flutter/material.dart';

import '../data/eunoia_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scaffold.dart';

class ChatScreen extends StatefulWidget {
  ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final store = EunoiaStore.instance;
  final input = TextEditingController();
  final scroll = ScrollController();

  static const greeting =
      'أهلًا بيك في «احكي» 🤍\nأنا مساحة تجريبية أسمعك وأساعدك ترتب أفكارك. تحب تحكي لي إيه شاغل بالك؟';

  bool _containsArabic(String text) {
    return RegExp(r'[\u0600-\u06FF]').hasMatch(text);
  }

  Future<void> send() async {
    final text = input.text.trim();
    if (text.isEmpty) return;

    input.clear();

    setState(() {
      store.chat.add({
        'from': 'user',
        'text': text,
      });
    });

    final normalized = text
        .replaceAll(RegExp('[إأآ]'), 'ا')
        .replaceAll('ى', 'ي');

    String reply;

    if ([
      'انتحر',
      'أقتل نفسي',
      'اذي نفسي',
      'أؤذي نفسي',
      'مش عايز أعيش',
      'مش عايزة أعيش',
      'kill myself',
      'suicide',
      'end my life',
      'hurt myself',
    ].any(normalized.toLowerCase().contains)) {
      reply =
          'أنا آسف إنك بتمر بالوجع ده. سلامتك أهم حاجة دلوقتي. لو في خطر مباشر، ماتفضلش لوحدك: روح لشخص قريب أو لمكان آمن واتصل بالطوارئ المحلية فورًا. يونويا مش خدمة طوارئ.';

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text('خلّينا نركز على سلامتك'),
            content: Text(
              'لو في خطر فوري، اتصل بالطوارئ المحلية أو خلي حد قريب يفضل معاك. يونويا مش خدمة طوارئ.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('حاضر'),
              ),
            ],
          ),
        );
      });
    } else if (RegExp(
      r'نوم|مرهق|تعب|إرهاق|sleep|tired|exhausted',
      caseSensitive: false,
    ).hasMatch(text)) {
      reply =
          'واضح إن الراحة شاغلة بالك. إيه تغيير صغير ممكن يسهّل عليك الليلة؟';
    } else if (RegExp(
      r'شغل|دراسة|امتحان|جامعة|work|study|exam|university',
      caseSensitive: false,
    ).hasMatch(text)) {
      reply =
          'ضغط الشغل أو الدراسة ممكن يبقى تقيل. إيه أول خطوة صغيرة تقدر تعملها من غير ما تحل كل حاجة مرة واحدة؟';
    } else if (RegExp(
      r'قلق|خايف|توتر|anxiety|worried|stress|afraid',
      caseSensitive: false,
    ).hasMatch(text)) {
      reply =
          'القلق مرهق فعلًا. تحب نجرب نفس هادي سوا، ولا تفضل تكمل حكي؟';
    } else {
      reply =
          'شكرًا إنك حكيت لي. تحب تقول لي أكتر عن الجزء اللي مأثر عليك؟';
    }

    store.chat.add({
      'from': 'bot',
      'text': reply,
    });

    await store.save();

    if (mounted) {
      setState(() {});

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scroll.hasClients) {
          scroll.animateTo(
            scroll.position.maxScrollExtent,
            duration: Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: PageHeading(
              eyebrow: 'مساحة كلام من غير أحكام',
              title: 'احكي',
              subtitle: 'خد راحتك في الكلام. مش لازم ترتب أفكارك.',
            ),
          ),

          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 900),
                child: Container(
                  margin: EdgeInsets.fromLTRB(18, 8, 18, 18),
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.rail,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          'يونويا · مساعدة تجريبية · مش بديل عن مختص',
                          textAlign: TextAlign.right,
                          style: TextStyle(color: AppColors.gold),
                        ),
                      ),

                      Expanded(
                        child: ListView(
                          controller: scroll,
                          padding: EdgeInsets.symmetric(vertical: 12),
                          children: [
                            for (final m in (
                              store.chat.isEmpty
                                  ? [
                                      {
                                        'from': 'bot',
                                        'text': greeting,
                                      }
                                    ]
                                  : store.chat
                            ))
                              Align(
                                alignment: m['from'] == 'user'
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  margin: EdgeInsets.symmetric(vertical: 6),
                                  padding: EdgeInsets.all(14),
                                  constraints: BoxConstraints(maxWidth: 520),
                                  decoration: BoxDecoration(
                                    color: m['from'] == 'user'
                                        ? AppColors.gold
                                        : AppColors.surface2,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Directionality(
                                    textDirection: _containsArabic(
                                      m['text'] ?? '',
                                    )
                                        ? TextDirection.rtl
                                        : TextDirection.ltr,
                                    child: Text(
                                      m['text'] ?? '',
                                      textAlign: _containsArabic(
                                        m['text'] ?? '',
                                      )
                                          ? TextAlign.right
                                          : TextAlign.left,
                                      style: TextStyle(
                                        color: m['from'] == 'user'
                                            ? AppColors.forestDark
                                            : AppColors.cream,
                                        height: 1.6,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: input,
                              textAlign: TextAlign.right,
                              textDirection: TextDirection.rtl,
                              keyboardType: TextInputType.multiline,
                              minLines: 1,
                              maxLines: 4,
                              maxLength: 1000,
                              onSubmitted: (_) => send(),
                              decoration: InputDecoration(
                                counterText: '',
                                hintText: 'اكتب بالعربي أو English...',
                                hintTextDirection: TextDirection.rtl,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                            ),
                          ),

                          SizedBox(width: 8),

                          IconButton.filled(
                            onPressed: send,
                            icon: Icon(Icons.send),
                          ),
                        ],
                      ),

                      SizedBox(height: 8),

                      Text(
                        'ردود تجريبية جاهزة؛ الخدمة ليست متصلة فعليًا بـ NLP أو RAG. لا تكتب معلومات تعريفية حساسة.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

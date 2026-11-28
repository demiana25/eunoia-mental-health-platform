import 'package:flutter/material.dart';

import '../data/daily_messages.dart';
import '../data/eunoia_store.dart';
import '../theme/app_theme.dart';

class FavoriteMessagesScreen extends StatefulWidget {
  const FavoriteMessagesScreen({super.key});

  @override
  State<FavoriteMessagesScreen> createState() => _FavoriteMessagesScreenState();
}

class _FavoriteMessagesScreenState extends State<FavoriteMessagesScreen> {
  final _store = EunoiaStore.instance;

  @override
  Widget build(BuildContext context) {
    final favorites = _store.favoriteDailyMessages.toList()..sort();
    return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('رسائلك المفضلة',
              textAlign: TextAlign.right,
              style: TextStyle(
                  color: AppColors.gold,
                  fontSize: 25,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('الرسائل اللي حفظتها هتلاقيها هنا.',
              textAlign: TextAlign.right,
              style: TextStyle(color: AppColors.muted)),
          const SizedBox(height: 18),
          if (favorites.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Text('لسه ما حفظتش رسائل. اضغط على القلب في رسالة اليوم علشان تضيفها هنا.',
                  textAlign: TextAlign.right,
                  style: TextStyle(color: AppColors.muted, height: 1.7)),
            ),
          for (final index in favorites)
            if (index >= 0 && index < dailyMessages.length)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'إزالة من المفضلة',
                        onPressed: () async {
                          setState(() =>
                              _store.favoriteDailyMessages.remove(index));
                          await _store.save();
                        },
                        icon: Icon(Icons.favorite,
                            color: AppColors.coral),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(dailyMessages[index].text,
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                    color: AppColors.cream,
                                    fontWeight: FontWeight.bold,
                                    height: 1.6)),
                            const SizedBox(height: 4),
                            Text(dailyMessages[index].note,
                                textAlign: TextAlign.right,
                                style: TextStyle(color: AppColors.muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      );
  }
}

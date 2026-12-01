import 'package:flutter/material.dart';

import '../data/eunoia_store.dart';
import '../widgets/app_scaffold.dart';
import 'chat_screen.dart';
import 'favorite_messages_screen.dart';
import 'home_tab.dart';
import 'journal_screen.dart';
import 'profile_screen.dart';
import 'rating_screen.dart';
import 'safety_screen.dart';

/// بقى بس هيكل التنقل. الصفحة الرئيسية كلها اتنقلت لـ HomeTab،
/// وسؤال المزاج والرسالة اتنقلوا لـ widgets/mood_checkin.dart.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int index = 0;
  final store = EunoiaStore.instance;

  @override
  void initState() {
    super.initState();
    store.addListener(_refresh);
    store.load();
  }

  @override
  void dispose() {
    store.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _select(int i) => setState(() => index = i);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeTab(onSelect: _select),
      JournalScreen(onTab: _select),
      ChatScreen(),
      RatingScreen(),
      ProfileScreen(onTab: _select),
      const SafetyScreen(),
      const FavoriteMessagesScreen(),
    ];

    return AppScaffold(
      title: 'يونويا · مساحتك الآمنة',
      selectedIndex: index,
      fullWidth: index == 0, // الرئيسية بس بتاخد العرض كله
      onSelect: _select,
      child: pages[index],
    );
  }
}
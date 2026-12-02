import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/eunoia_store.dart';
import '../data/problem_logic.dart';
import '../theme/app_theme.dart';
import 'brand_mark.dart';
import 'cinematic_background.dart';
import 'theme_toggle_button.dart';

class AppTab {
  final IconData? icon;
  final String label;
  final String? image;

  const AppTab({this.icon, required this.label, this.image});
}

const appTabs = [
  AppTab(icon: Icons.home_outlined, label: 'الرئيسية'),
  AppTab(icon: Icons.edit_note, label: 'يومياتي'),
  AppTab(icon: Icons.eco_outlined, label: 'احكي'),
  AppTab(icon: Icons.donut_small, label: 'تقييمي'),
  AppTab(icon: Icons.person_outline, label: 'ملفي'),
];

class AppScaffold extends StatelessWidget {
  AppScaffold({
    super.key,
    required this.title,
    required this.selectedIndex,
    required this.onSelect,
    required this.child,
    this.fullWidth = false,
  });

  final String title;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final Widget child;
  final bool fullWidth;

  bool _isMobileDevice(BuildContext context) {
    if (kIsWeb) {
      return MediaQuery.of(context).size.width < 768;
    }
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  @override
  Widget build(BuildContext context) {
    if (_isMobileDevice(context)) {
      return _buildMobileScaffold(context);
    }
    return _buildDesktopScaffold(context);
  }

  // ================= MOBILE LAYOUT =================
  Widget _buildMobileScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.rail,
        elevation: 0,
        centerTitle: false,
        title: BrandMark(
          light: AppColors.darkMode,
          compact: true,
          arabic: true,
        ),
        actions: [
          if (selectedIndex == 6)
            IconButton(
              onPressed: () => onSelect(0),
              tooltip: 'الرئيسية',
              icon: Icon(Icons.arrow_back_rounded, color: AppColors.gold),
            ),
          _notificationButton(context),
          IconButton(
            onPressed: () => onSelect(6),
            icon: Icon(Icons.favorite_border, color: AppColors.gold),
            tooltip: 'رسائلي المفضلة',
          ),
          ThemeToggleButton(compact: true),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(top: false, child: CinematicBackground(child: child)),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.rail,
          border: Border(
            top: BorderSide(color: AppColors.border.withValues(alpha: .35)),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: selectedIndex >= appTabs.length ? 0 : selectedIndex,
          onTap: onSelect,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.rail,
          selectedItemColor: Colors.white,
          unselectedItemColor: AppColors.muted,
          selectedFontSize: 12,
          unselectedFontSize: 11,
          elevation: 0,
          items: [
            for (int i = 0; i < appTabs.length; i++)
              BottomNavigationBarItem(
                icon: appTabs[i].image != null
                    ? Image.asset(
                        appTabs[i].image!,
                        width: 22,
                        height: 22,
                        fit: BoxFit.contain,
                      )
                    : Icon(appTabs[i].icon!),
                activeIcon: appTabs[i].image != null
                    ? Image.asset(
                        appTabs[i].image!,
                        width: 24,
                        height: 24,
                        fit: BoxFit.contain,
                      )
                    : Icon(appTabs[i].icon!, color: Colors.white),
                label: appTabs[i].label,
              ),
          ],
        ),
      ),
    );
  }

  // ================= DESKTOP / WEB LAYOUT =================
  Widget _buildDesktopScaffold(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          const designWidth = 1180.0;
          final page = SizedBox(
            width: constraints.maxWidth < designWidth
                ? designWidth
                : constraints.maxWidth,
            height: constraints.maxHeight,
            child: Scaffold(
              backgroundColor: AppColors.background,
              body: SafeArea(
                child: Row(
                  children: [
                    _sidebar(context),
                    Expanded(
                      child: Column(
                        children: [
                          _desktopTopbar(context),
                          Expanded(child: _content()),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
          if (constraints.maxWidth >= designWidth) return page;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: page,
          );
        },
      );

  Widget _content() => CinematicBackground(
        child: fullWidth
            ? SizedBox.expand(child: child)
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1150),
                  child: SizedBox.expand(child: child),
                ),
              ),
      );

  Widget _desktopTopbar(BuildContext context) => Container(
        height: 70,
        padding: const EdgeInsets.symmetric(horizontal: 28),
        decoration: BoxDecoration(
          color: AppColors.background,
          border: Border(
            bottom: BorderSide(color: AppColors.border.withValues(alpha: .35)),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: TextStyle(color: AppColors.muted, fontSize: 12)),
            Text(_today(),
                style: TextStyle(color: AppColors.muted, fontSize: 12)),
            Row(
              children: [
                if (selectedIndex == 6)
                  IconButton(
                    onPressed: () => onSelect(0),
                    tooltip: 'الرئيسية',
                    icon: Icon(Icons.arrow_back_rounded, color: AppColors.gold),
                  ),
                _notificationButton(context),
                IconButton(
                  onPressed: () => onSelect(6),
                  icon: Icon(Icons.favorite_border, color: AppColors.gold),
                  tooltip: 'رسائلي المفضلة',
                ),
                ThemeToggleButton(),
                IconButton(
                  onPressed: () => _about(context),
                  icon: Icon(Icons.info_outline, color: AppColors.gold),
                  tooltip: 'عن يونويا',
                ),
              ],
            ),
          ],
        ),
      );

  Widget _notificationButton(BuildContext context) {
    final due = EunoiaStore.instance.problemPlans
        .where((problem) => ProblemLogic.isCheckinDue(problem))
        .toList();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: 'الإشعارات',
          onPressed: () => showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('متابعاتك'),
              content: due.isEmpty
                  ? const Text('مفيش متابعة مستحقة دلوقتي.')
                  : SizedBox(
                      width: 360,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 400),
                        child: ListView(
                          shrinkWrap: true,
                          children: [
                            for (final problem in due)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  Icons.notifications_active_outlined,
                                  color: AppColors.gold,
                                ),
                                title: Text(
                                  (problem['title'] ?? 'مشكلة').toString(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: const Text('موعد المتابعة اليوم'),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  onSelect(1);
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إغلاق'),
                ),
              ],
            ),
          ),
          icon: Icon(Icons.notifications_none_rounded, color: AppColors.gold),
        ),
        if (due.isNotEmpty)
          Positioned(
            top: 5,
            right: 5,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.coral,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${due.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _sidebar(BuildContext context) => Container(
        width: 255,
        height: double.infinity,
        padding: const EdgeInsets.fromLTRB(17, 22, 17, 18),
        decoration: BoxDecoration(
          color: AppColors.rail,
          border: Border(
            left: BorderSide(color: AppColors.border.withValues(alpha: .3)),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: BrandMark(
                light: AppColors.darkMode,
                compact: true,
                arabic: true,
              ),
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                'مساحتك الآمنة',
                style: TextStyle(color: AppColors.muted, fontSize: 11),
              ),
            ),
            const SizedBox(height: 8),
            for (int i = 0; i < appTabs.length; i++) _sideItem(i),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(19),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'افتكر دايمًا',
                    style: TextStyle(
                      color: AppColors.gold,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'يونويا مساحة مساندة، مش تشخيص ولا بديل عن المساعدة المتخصصة.',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 10,
                      height: 1.7,
                    ),
                  ),
                  TextButton(
                    onPressed: () => onSelect(5),
                    child: Text(
                      'افتح خطة الأمان ←',
                      style: TextStyle(color: AppColors.gold, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.coral,
                  child: Text(
                    _firstLetter(),
                    style: TextStyle(color: AppColors.forestDark),
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _profileName(),
                      style: TextStyle(
                        color: AppColors.cream,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'مساحتك الخاصة',
                      style: TextStyle(color: AppColors.muted, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );

  Widget _sideItem(int i) {
    final active = i == selectedIndex;
    final tab = appTabs[i];

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: active ? AppColors.gold : Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: () => onSelect(i),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                if (tab.image != null)
                  Image.asset(
                    tab.image!,
                    width: 24,
                    height: 24,
                    fit: BoxFit.contain,
                  )
                else
                  Icon(
                    tab.icon!,
                    color: active ? Colors.white : AppColors.muted,
                    size: 21,
                  ),
                const SizedBox(width: 12),
                Text(
                  tab.label,
                  style: TextStyle(
                    color: active ? Colors.white : AppColors.cream,
                    fontWeight: active ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _about(BuildContext context) => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('عن يونويا'),
          content: const Text(
            'يونويا مساحة للتأمل والدعم الذاتي. المحتوى والتمارين هنا نموذج أولي، وليست تشخيصًا أو علاجًا نفسيًا.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('تمام'),
            ),
          ],
        ),
      );

  String _today() {
    final days = [
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];
    final now = DateTime.now();
    return '${days[now.weekday - 1]}، ${now.day} ${now.month}';
  }

  String _profileName() => EunoiaStore.instance.name.trim().isEmpty
      ? 'مساحتك'
      : EunoiaStore.instance.name.trim();

  String _firstLetter() =>
      EunoiaStore.instance.name.isEmpty ? 'م' : EunoiaStore.instance.name[0];
}

class PageHeading extends StatelessWidget {
  PageHeading({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
  });

  final String eyebrow, title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            eyebrow,
            textAlign: TextAlign.right,
            style:
                TextStyle(color: AppColors.coral, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.gold,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              textAlign: TextAlign.right,
              style: TextStyle(color: AppColors.muted, height: 1.7),
            ),
        ],
      );
}

class AppCard extends StatelessWidget {
  AppCard({super.key, required this.child, Color? color}) : color = color;

  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color ?? AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.gold.withValues(alpha: .08),
              blurRadius: 20,
              spreadRadius: 1,
            ),
          ],
        ),
        child: child,
      );
}

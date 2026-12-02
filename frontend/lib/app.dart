import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'data/auth_session.dart';
import 'data/eunoia_store.dart';
import 'services/auth_service.dart';

import 'screens/dashboard_screen.dart';
import 'screens/desktop_home_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/web_home_screen.dart';

import 'theme/app_theme.dart';

class EunoiaApp extends StatefulWidget {
  const EunoiaApp({super.key});

  @override
  State<EunoiaApp> createState() => _EunoiaAppState();
}

class _EunoiaAppState extends State<EunoiaApp> {
  final store = EunoiaStore.instance;

  late final Future<Widget> _initialScreen = _resolveInitialScreen();

  // ================= PLATFORM DETECTION =================

  bool get _isMobile {
    return !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
  }

  bool get _isDesktop {
    return !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.macOS ||
            defaultTargetPlatform == TargetPlatform.linux);
  }

  // ================= INITIAL SCREEN =================

  Future<Widget> _resolveInitialScreen() async {
    await store.load();

    final email = await AuthSession.readEmail();

    // المستخدم مسجل الدخول
    if (email != null) {
      await store.activateAccount(email);
      unawaited(_syncSessionFromBackend(email));
      return DashboardScreen();
    }

    // المستخدم غير مسجل الدخول
    if (_isMobile) {
      // على الموبايل: شاشة البداية والـ onboarding ثم تسجيل الدخول
      return const SplashScreen();
    }

    if (kIsWeb) {
      return const WebHomeScreen();
    }

    if (_isDesktop) {
      return const DesktopHomeScreen();
    }

    return const WebHomeScreen();
  }

  Future<void> _syncSessionFromBackend(String email) async {
    final token = await AuthSession.token;
    if (token == null || token.trim().isEmpty) return;
    final service = AuthService();
    try {
      final result = await service.fetchMe(token: token);
      final rawUser = result['user'];
      if (rawUser is Map) {
        await store.syncFromBackend(
          Map<String, dynamic>.from(rawUser),
          email: email,
        );
      }
    } catch (_) {
      // Backend offline or /api/auth/me not enabled yet; keep local data.
    } finally {
      service.close();
    }
  }

  // ================= LIFECYCLE =================

  @override
  void initState() {
    super.initState();
    store.addListener(_refresh);
  }

  @override
  void dispose() {
    store.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    AppColors.darkMode = store.dark;

    return MaterialApp(
      title: 'EUNOIA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.current,
      home: FutureBuilder<Widget>(
        future: _initialScreen,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              backgroundColor: AppColors.background,
              body: Center(
                child: CircularProgressIndicator(
                  color: AppColors.gold,
                ),
              ),
            );
          }

          if (snapshot.hasError) {
            return Scaffold(
              backgroundColor: AppColors.background,
              body: Center(
                child: Text(
                  'حصل خطأ أثناء تشغيل التطبيق',
                  style: TextStyle(color: AppColors.cream),
                ),
              ),
            );
          }

          return snapshot.data ?? const WebHomeScreen();
        },
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}

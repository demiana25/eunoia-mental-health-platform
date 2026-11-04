import 'package:flutter/material.dart';
import 'data/auth_session.dart';
import 'data/eunoia_store.dart';
import 'screens/auth_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

class EunoiaApp extends StatefulWidget {
  const EunoiaApp({super.key});
  @override
  State<EunoiaApp> createState() => _EunoiaAppState();
}

class _EunoiaAppState extends State<EunoiaApp> {
  final store = EunoiaStore.instance;
  late final Future<Widget> _initialScreen = _resolveInitialScreen();

  Future<Widget> _resolveInitialScreen() async {
    final seenOnboarding = await AuthSession.hasSeenOnboarding;
    if (!seenOnboarding) return const SplashScreen();
    final email = await AuthSession.email;
    final token = await AuthSession.token;
    if (email != null && token != null) {
      await store.activateAccount(email);
      return DashboardScreen();
    }
    return AuthScreen();
  }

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

  void _refresh() { if (mounted) setState(() {}); }

  @override
  Widget build(BuildContext context) {
    AppColors.darkMode = store.dark;
    return MaterialApp(
      title: 'EUNOIA', debugShowCheckedModeBanner: false,
      theme: AppTheme.current,
      home: FutureBuilder<Widget>(
        future: _initialScreen,
        builder: (context, snapshot) => snapshot.data ?? const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child ?? const SizedBox.shrink()),
    );
  }
}

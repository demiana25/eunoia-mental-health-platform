import 'package:shared_preferences/shared_preferences.dart';

class AuthSession {
  static const _emailKey = 'eunoia-session-email';
  static const _tokenKey = 'eunoia-session-token';
  static const _onboardingKey = 'eunoia-onboarding-seen';

  static Future<bool> get hasSeenOnboarding async =>
      (await SharedPreferences.getInstance()).getBool(_onboardingKey) ?? false;

  static Future<void> markOnboardingSeen() async =>
      (await SharedPreferences.getInstance()).setBool(_onboardingKey, true);

  static Future<void> save({required String email, required String token}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_emailKey, email.trim().toLowerCase());
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> get email async =>
      (await SharedPreferences.getInstance()).getString(_emailKey);

  static Future<String?> get token async =>
      (await SharedPreferences.getInstance()).getString(_tokenKey);

  static Future<bool> get isLoggedIn async =>
      (await email) != null && (await token) != null;

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_emailKey);
    await prefs.remove(_tokenKey);
  }
}

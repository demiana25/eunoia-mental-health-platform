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

  /// Reload from the platform store before deciding the first screen. This
  /// avoids relying on a stale in-memory preferences cache after a fresh run.
  static Future<String?> readEmail() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final savedEmail = prefs.getString(_emailKey)?.trim();
    return savedEmail == null || savedEmail.isEmpty ? null : savedEmail;
  }

  // The saved account remains selected until the user explicitly logs out.
  // A missing/expired API token should not send him back through onboarding.
  static Future<bool> get isLoggedIn async => (await readEmail()) != null;

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_emailKey);
    await prefs.remove(_tokenKey);
  }
}

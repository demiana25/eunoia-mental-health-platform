import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EunoiaStore extends ChangeNotifier {
  EunoiaStore._();
  static final instance = EunoiaStore._();
  static const String _legacyKey = 'eunoia-ar-demo-v3';
  String? _accountKey;

  String name = '';
  String contact = '';
  bool reminders = false;
  bool dark = false;
  int breathSessions = 0;
  final List<Map<String, dynamic>> moods = [];
  final List<Map<String, dynamic>> entries = [];
  final List<Map<String, dynamic>> assessments = [];
  final List<Map<String, dynamic>> problemPlans = [];
  final List<Map<String, String>> chat = [];
  final List<Map<String, String>> chatSessions = [];
  final Map<String, String> safety = {};
  final Set<int> favoriteDailyMessages = {};
  Future<void> activateAccount(
    String email, {
    String? accountName,
    String? preferredName,
    String? emergencyPhone,
  }) async {
    _accountKey = 'eunoia-account-v1-${email.trim().toLowerCase()}';
    final prefs = await SharedPreferences.getInstance();
    final prefDark = prefs.getBool('eunoia_dark_mode');
    final raw = prefs.getString(_accountKey!);
    _reset();
    if (prefDark != null) dark = prefDark;
    if (raw != null) {
      _decode(raw);
    } else if (accountName != null && accountName.isNotEmpty) {
      name = accountName;
    } else {
      name = email.split('@').first;
    }
    final emailPrefix = email.trim().split('@').first;
    var changed = raw == null; // حساب جديد على الجهاز: نحفظ الاسم فورًا
    if ((name.trim().isEmpty || name.trim() == emailPrefix) &&
        (accountName?.trim().isNotEmpty ?? false)) {
      name = accountName!.trim();
      changed = true;
    }
    final savedName = preferredName?.trim();
    final hasPreferred = savedName != null && savedName.isNotEmpty;
    if (hasPreferred) name = savedName;

    var people = safety['people']?.trim() ?? '';
    if (people.startsWith('شخص الدعم للطوارئ:')) {
      people = people.replaceFirst('شخص الدعم للطوارئ:', '').trim();
      safety['people'] = people;
      changed = true;
    }

    // الرقم بيتحط بس لو الخانة فاضية، علشان ما نمسحش اللي انت كاتبه.
    final phone = emergencyPhone?.trim() ?? '';
    if (contact.trim().isEmpty && phone.isNotEmpty) {
      contact = phone;
      changed = true;
    } else if (contact.trim().isEmpty && people.isNotEmpty) {
      contact = people;
      changed = true;
    }
    if (people.isEmpty) {
      final fill = phone.isNotEmpty ? phone : contact.trim();
      if (fill.isNotEmpty) {
        safety['people'] = fill;
        changed = true;
      }
    }

    if (hasPreferred || changed) await save();
    notifyListeners();
  }

  /// بتتنادى وقت إنشاء الحساب بس: بتكتب الاسم والرقم فورًا وتحفظهم.
  Future<void> applyRegistration({
    required String preferredName,
    required String phone,
  }) async {
    final n = preferredName.trim();
    final p = phone.trim();
    if (n.isNotEmpty) name = n;
    if (p.isNotEmpty) {
      contact = p;
      safety['people'] = p;
    }
    await save();
  }

  Future<void> syncFromBackend(
    Map<String, dynamic> user, {
    String? email,
  }) async {
    var changed = false;
    final backendName = (user['name'] ?? '').toString().trim();
    final emailPrefix = (email ?? user['email'] ?? '').toString().trim().split('@').first;
    if (backendName.isNotEmpty &&
        (name.trim().isEmpty ||
            (emailPrefix.isNotEmpty && name.trim() == emailPrefix))) {
      name = backendName;
      changed = true;
    }
    final backendPhone =
        (user['emergencyPhone'] ?? user['emergency_phone'] ?? '').toString().trim();
    if (backendPhone.isNotEmpty) {
      if (contact.trim().isEmpty) {
        contact = backendPhone;
        changed = true;
      }
      if ((safety['people'] ?? '').trim().isEmpty) {
        safety['people'] = backendPhone;
        changed = true;
      }
    }
    if (changed) {
      await save();
    }
  }
  
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final prefDark = prefs.getBool('eunoia_dark_mode');
    if (prefDark != null) dark = prefDark;
    final raw = _accountKey == null ? null : prefs.getString(_accountKey!);
    if (raw != null) _decode(raw);
    notifyListeners();
  }

  void _decode(String raw) {
    try {
      final d = jsonDecode(raw) as Map<String, dynamic>;
      name = d['name'] ?? name;
      contact = d['contact'] ?? '';
      reminders = d['reminders'] ?? false;
      dark = d['dark'] ?? dark;
      breathSessions = d['breathSessions'] ?? 0;
      moods
        ..clear()
        ..addAll(List<Map<String, dynamic>>.from(d['moods'] ?? []));
      entries
        ..clear()
        ..addAll(List<Map<String, dynamic>>.from(d['entries'] ?? []));
      assessments
        ..clear()
        ..addAll(List<Map<String, dynamic>>.from(d['assessments'] ?? []));
      problemPlans
        ..clear()
        ..addAll(List<Map<String, dynamic>>.from(d['problemPlans'] ?? []));
      chat
        ..clear()
        ..addAll(List<Map<String, String>>.from(
            (d['chat'] ?? []).map((e) => Map<String, String>.from(e))));
      chatSessions
        ..clear()
        ..addAll(List<Map<String, String>>.from(
            (d['chatSessions'] ?? []).map((e) => Map<String, String>.from(e))));
      safety
        ..clear()
        ..addAll(Map<String, String>.from(d['safety'] ?? {}));
      favoriteDailyMessages
        ..clear()
        ..addAll((d['favoriteDailyMessages'] ?? const <dynamic>[])
            .map((value) => value as int));
    } catch (_) {
      _reset();
    }
  }

  void _reset() {
    name = '';
    contact = '';
    reminders = false;
    dark = false;
    breathSessions = 0;
    moods.clear();
    entries.clear();
    assessments.clear();
    problemPlans.clear();
    chat.clear();
    chatSessions.clear();
    safety.clear();
    favoriteDailyMessages.clear();
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('eunoia_dark_mode', dark);
    final key = _accountKey;
    if (key != null) {
      await prefs.setString(
          key,
          jsonEncode({
            'name': name,
            'contact': contact,
            'reminders': reminders,
            'dark': dark,
            'breathSessions': breathSessions,
            'moods': moods,
            'entries': entries,
            'assessments': assessments,
            'problemPlans': problemPlans,
            'chat': chat,
            'chatSessions': chatSessions,
            'safety': safety,
            'favoriteDailyMessages': favoriteDailyMessages.toList(),
          }));
    }
    notifyListeners();
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    final key = _accountKey;
    if (key != null) await prefs.remove(key);
    _reset();
    notifyListeners();
  }
}

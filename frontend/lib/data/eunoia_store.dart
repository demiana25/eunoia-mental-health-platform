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
  bool dark = true;
  int breathSessions = 0;
  final List<Map<String, dynamic>> moods = [];
  final List<Map<String, dynamic>> entries = [];
  final List<Map<String, dynamic>> assessments = [];
  final List<Map<String, String>> chat = [];
  final Map<String, String> safety = {};

  Future<void> activateAccount(String email, {String? accountName}) async {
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
    notifyListeners();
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
      moods..clear()..addAll(List<Map<String, dynamic>>.from(d['moods'] ?? []));
      entries..clear()..addAll(List<Map<String, dynamic>>.from(d['entries'] ?? []));
      assessments..clear()..addAll(List<Map<String, dynamic>>.from(d['assessments'] ?? []));
      chat..clear()..addAll(List<Map<String, String>>.from((d['chat'] ?? []).map((e) => Map<String, String>.from(e))));
      safety..clear()..addAll(Map<String, String>.from(d['safety'] ?? {}));
    } catch (_) {
      _reset();
    }
  }

  void _reset() {
    name = ''; contact = ''; reminders = false; dark = true; breathSessions = 0;
    moods.clear(); entries.clear(); assessments.clear(); chat.clear(); safety.clear();
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('eunoia_dark_mode', dark);
    final key = _accountKey;
    if (key != null) {
      await prefs.setString(key, jsonEncode({
        'name': name, 'contact': contact, 'reminders': reminders, 'dark': dark,
        'breathSessions': breathSessions, 'moods': moods, 'entries': entries,
        'assessments': assessments, 'chat': chat, 'safety': safety,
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

import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthApiException implements Exception {
  AuthApiException(this.message, {this.statusCode, this.errors = const []});
  final String message;
  final int? statusCode;
  final List<Map<String, dynamic>> errors;

  @override
  String toString() => message;
}

class AuthService {
  AuthService({Uri? baseUrl})
      : baseUrl = baseUrl ?? Uri.parse(const String.fromEnvironment(
          'API_BASE_URL',
          defaultValue: 'http://localhost:3000',
        ));

  /// For a physical device, use the computer's LAN IP. Android emulator uses    
  /// 10.0.2.2; iOS simulator can use localhost.
  final Uri baseUrl;
  final http.Client _client = http.Client();
  static const _requestTimeout = Duration(seconds: 15);

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String emergencyPhone,
  }) => _post('/api/auth/register', {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
        'emergencyPhone': emergencyPhone.trim(),
      });

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) => _post('/api/auth/login', {
        'email': email.trim(),
        'password': password,
      });

  Future<Map<String, dynamic>> googleLogin({required String idToken}) =>
      _post('/api/auth/google', {'idToken': idToken});

  Future<Map<String, dynamic>> fetchMe({required String token}) =>
      _request('GET', '/api/auth/me', null, token: token);

  Future<Map<String, dynamic>> updateProfile({
    required String token,
    required String name,
  }) => _patch('/api/auth/profile', {'name': name.trim()}, token: token);

  Future<Map<String, dynamic>> saveEmergencyPhone({
    required String token,
    required String emergencyPhone,
  }) => _patch('/api/auth/emergency-phone', {
        'emergencyPhone': emergencyPhone.trim(),
      }, token: token);

  Future<Map<String, dynamic>> changePassword({
    required String token,
    required String currentPassword,
    required String newPassword,
  }) => _patch('/api/auth/change-password', {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      }, token: token);

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) =>
      _request('POST', path, body);

  Future<Map<String, dynamic>> _patch(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) => _request('PATCH', path, body, token: token);

  Future<Map<String, dynamic>> _request(
    String method,
    String path,
    Map<String, dynamic>? body, {
    String? token,
  }) async {
    final request = http.Request(method, baseUrl.resolve(path));
    if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    if (token != null) request.headers['authorization'] = 'Bearer $token';

    final response = await _client.send(request).timeout(_requestTimeout);
    final raw = await response.stream.bytesToString().timeout(_requestTimeout);
    Map<String, dynamic> data;
    try {
      data = raw.isEmpty ? <String, dynamic>{} : jsonDecode(raw) as Map<String, dynamic>;
    } on FormatException {
      throw AuthApiException('استجابة غير مفهومة من الخادم', statusCode: response.statusCode);
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final rawErrors = data['errors'];
      final errors = rawErrors is List
          ? rawErrors.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
          : <Map<String, dynamic>>[];
      throw AuthApiException(
        data['message'] as String? ?? 'تعذر إكمال الطلب',
        statusCode: response.statusCode,
        errors: errors,
      );
    }
    return data;
  }

  void close() => _client.close();
}

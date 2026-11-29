import 'dart:convert';

import 'package:http/http.dart' as http;

class HttpProvider {
  static const String _apiVer = 'v1';
  static const String _urlAuth = 'seguridad/api-token-auth';
  static const String _urlLogout = 'mocking/logout';
  static const String _urlActivity = 'actividad';

  final String server;

  HttpProvider({required String server}) : server = normalizeServer(server);

  /// Acepta tanto `10.0.0.1` como `https://10.0.0.1/`.
  static String normalizeServer(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('El servidor no puede estar vacío.');
    }

    final withScheme = RegExp(r'^https?://', caseSensitive: false).hasMatch(trimmed)
        ? trimmed
        : 'https://$trimmed';

    if (withScheme.toLowerCase().startsWith('http://')) {
      throw ArgumentError('El servidor SIPAC debe usar HTTPS.');
    }

    return withScheme.replaceFirst(RegExp(r'/+$'), '');
  }

  //------------------------------- Login & Logout -------------------------------
  Future<http.Response> login(String user, String password) async {
    return http.post(
      Uri.parse('$server/$_apiVer/$_urlAuth/'),
      body: {
        'username': user,
        'password': base64.encode(utf8.encode(password)),
      },
    );
  }

  Future<http.Response> logout(String token) async {
    return http.post(
      Uri.parse('$server/$_apiVer/$_urlLogout/'),
      headers: {'AUTHORIZATION': 'Token $token'},
    );
  }

  //---------------------------------- Activity ----------------------------------
  Future<http.Response> getAllActivities(
    String token,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final uri = Uri.parse('$server/$_apiVer/$_urlActivity/').replace(
      queryParameters: {
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'limit': '10',
      },
    );

    return http.get(
      uri,
      headers: {'AUTHORIZATION': 'Token $token'},
    );
  }
}

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = 'https://x8ki-letl-twmt.n7.xano.io/api:8kvnoqaR';
  static const String loginPath = '/auth/login';
  static const String signupPath = '/auth/signup';
  static const String tokenKey = 'auth_token';

  final http.Client _client;

  AuthService({http.Client? client}) : _client = client ?? http.Client();

  Future<String> login(String email, String password) async {
    final uri = Uri.parse('$baseUrl$loginPath');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final token = payload['authToken'] as String? ?? payload['token'] as String?;

      if (token == null || token.isEmpty) {
        throw Exception('Token não encontrado na resposta de login.');
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(tokenKey, token);
      return token;
    }

    final errorBody = response.body.isNotEmpty ? response.body : 'Resposta vazia';
    throw Exception('Falha no login: ${response.statusCode} - $errorBody');
  }

  Future<String> signup(String email, String password) async {
    final uri = Uri.parse('$baseUrl$signupPath');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final token = payload['authToken'] as String? ?? payload['token'] as String?;

      if (token == null || token.isEmpty) {
        throw Exception('Token não encontrado na resposta de cadastro.');
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(tokenKey, token);
      return token;
    }

    final errorBody = response.body.isNotEmpty ? response.body : 'Resposta vazia';
    throw Exception('Falha no cadastro: ${response.statusCode} - $errorBody');
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }
}

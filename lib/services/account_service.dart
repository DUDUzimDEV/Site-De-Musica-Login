import 'dart:convert';

import 'package:http/http.dart' as http;

import 'auth_service.dart';

class AccountService {
  static const String baseUrl = 'https://x8ki-letl-twmt.n7.xano.io/api:8kvnoqaR';
  static const String detailsPath = '/auth/me';

  final http.Client _client;
  final AuthService _authService;

  AccountService({http.Client? client, AuthService? authService})
      : _client = client ?? http.Client(),
        _authService = authService ?? AuthService();

  Future<Map<String, dynamic>> getAccountDetails() async {
    final token = await _authService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Token de autenticação não encontrado. Faça login novamente.');
    }

    final uri = Uri.parse('$baseUrl$detailsPath');
    final response = await _client.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    final errorBody = response.body.isNotEmpty ? response.body : 'Resposta vazia';
    throw Exception('Falha ao carregar dados da conta: ${response.statusCode} - $errorBody');
  }
}

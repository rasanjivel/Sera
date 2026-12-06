import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class SeraSession {
  SeraSession._();
  static final SeraSession instance = SeraSession._();

  String? accessToken;
  Map<String, dynamic>? user;

  String get displayName {
    final name = user?['name']?.toString().trim() ?? '';
    return name.isEmpty ? 'Moi' : name;
  }

  void setSession({required String token, required Map<String, dynamic> user}) {
    accessToken = token;
    this.user = user;
  }

  void clear() {
    accessToken = null;
    user = null;
  }
}

class SeraAuthApi {
  const SeraAuthApi();

  String get baseUrl {
    const configuredUrl = String.fromEnvironment('SERA_API_BASE_URL');
    if (configuredUrl.isNotEmpty) {
      return configuredUrl.replaceAll(RegExp(r'/+$'), '');
    }
    if (kIsWeb) return 'http://localhost:8080';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone.isEmpty ? null : phone,
        'password': password,
        'acceptedTerms': true,
      }),
    );

    return _decode(response);
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    final data = _decode(response);
    final token = data['accessToken']?.toString();
    final user = data['user'];
    if (token != null && token.isNotEmpty && user is Map<String, dynamic>) {
      SeraSession.instance.setSession(token: token, user: user);
    }
    return data;
  }

  Future<void> logout() async {
    final token = SeraSession.instance.accessToken;
    try {
      await http.post(
        Uri.parse('$baseUrl/api/auth/logout'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'accessToken': token}),
      );
    } catch (_) {
    } finally {
      SeraSession.instance.clear();
    }
  }

  Future<Map<String, dynamic>> me() async {
    final token = SeraSession.instance.accessToken;
    final response = await http.get(
      Uri.parse('$baseUrl/api/auth/me'),
      headers: {
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return _decode(response);
  }

  Future<Map<String, dynamic>> forgotPassword({
    required String email,
    String? code,
    String? newPassword,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/forgot_password'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        if (code != null) 'code': code,
        if (newPassword != null) 'newPassword': newPassword,
      }),
    );
    return _decode(response);
  }

  Map<String, dynamic> _decode(http.Response response) {
    final body = jsonDecode(response.body);
    if (body is! Map<String, dynamic>) {
      throw const SeraApiException('Reponse API invalide.');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    final error = body['error'];
    if (error is Map<String, dynamic> && error['message'] is String) {
      throw SeraApiException(error['message'] as String);
    }

    throw const SeraApiException('Impossible de joindre le serveur.');
  }
}

class SeraApiException implements Exception {
  const SeraApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

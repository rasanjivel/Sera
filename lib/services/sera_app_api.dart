import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class SeraAppApi {
  const SeraAppApi();

  String get baseUrl {
    if (kIsWeb) return 'http://localhost:8080';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  Future<Map<String, dynamic>> favorites({int? featureId}) async {
    if (featureId == null) return _get('/api/favorites');
    return _post('/api/favorites', {'featureId': featureId});
  }

  Future<Map<String, dynamic>> settings({Map<String, dynamic>? values}) async {
    if (values == null) return _get('/api/settings');
    return _put('/api/settings', values);
  }

  Future<Map<String, dynamic>> contacts({
    String? id,
    String? name,
    String? phone,
  }) async {
    if (id != null) {
      return _delete('/api/contacts', {'id': id});
    }
    if (name != null) {
      return _post('/api/contacts', {'name': name, 'phone': phone ?? ''});
    }
    return _get('/api/contacts');
  }

  Future<Map<String, dynamic>> notifications({bool markRead = false}) async {
    if (markRead) return _put('/api/notifications', {});
    return _get('/api/notifications');
  }

  Future<Map<String, dynamic>> alerts({
    String? kind,
    String? language,
    String? phone,
    String? message,
  }) async {
    if (message == null) return _get('/api/alerts');
    return _post('/api/alerts', {
      'kind': kind ?? 'help',
      'language': language ?? 'mg',
      'phone': phone,
      'message': message,
    });
  }

  Future<Map<String, dynamic>> conversationMessages({
    String? text,
    String language = 'fr',
    bool spoken = false,
    bool clear = false,
  }) async {
    if (clear) return _delete('/api/conversations', null);
    if (text != null) {
      return _post('/api/conversations', {
        'text': text,
        'language': language,
        'spoken': spoken,
      });
    }
    return _get('/api/conversations');
  }

  Future<Map<String, dynamic>> subtitleSegments({
    String? text,
    String locale = 'fr_FR',
    bool clear = false,
  }) async {
    if (clear) return _delete('/api/subtitles', null);
    if (text != null) {
      return _post('/api/subtitles', {'text': text, 'locale': locale});
    }
    return _get('/api/subtitles');
  }

  Future<Map<String, dynamic>> signs({
    String? title,
    String language = 'LSF',
  }) async {
    if (title != null) {
      return _post('/api/signs', {
        'author': 'Moi',
        'title': title,
        'language': language,
      });
    }
    return _get('/api/signs');
  }

  Future<Map<String, dynamic>> signInteraction(
    String id,
    String action,
  ) async {
    return _post('/api/signs_interaction', {'id': id, 'action': action});
  }

  Future<Map<String, dynamic>> visualPhrases({
    String? query,
    String? category,
  }) async {
    var path = '/api/visual';
    final parameters = <String>[];
    if (query != null && query.isNotEmpty) {
      parameters.add('q=${Uri.encodeQueryComponent(query)}');
    }
    if (category != null && category != 'all') {
      parameters.add('category=${Uri.encodeQueryComponent(category)}');
    }
    if (parameters.isNotEmpty) path += '?${parameters.join('&')}';
    return _get(path);
  }

  Future<Map<String, dynamic>> visualSpeech(
      String text, String language) async {
    return _post('/api/visual', {'text': text, 'language': language});
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final response = await http.get(Uri.parse('$baseUrl$path'));
    return _decode(response);
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return _decode(response);
  }

  Future<Map<String, dynamic>> _put(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl$path'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return _decode(response);
  }

  Future<Map<String, dynamic>> _delete(
    String path,
    Map<String, dynamic>? body,
  ) async {
    final response = await http.delete(
      Uri.parse('$baseUrl$path'),
      headers: const {'Content-Type': 'application/json'},
      body: body == null ? null : jsonEncode(body),
    );
    return _decode(response);
  }

  Map<String, dynamic> _decode(http.Response response) {
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }
      if (decoded['error'] is String) {
        throw SeraAppApiException(decoded['error'] as String);
      }
    }
    throw const SeraAppApiException('Impossible de joindre le serveur.');
  }
}

class SeraAppApiException implements Exception {
  const SeraAppApiException(this.message);
  final String message;
}

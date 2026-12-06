import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class SeraAppApi {
  const SeraAppApi();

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

  Future<Map<String, dynamic>> about() => _get('/api/about');

  Future<Map<String, dynamic>> features() => _get('/api/features');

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
    bool updateDefaultPhone = false,
  }) async {
    if (updateDefaultPhone && phone != null) {
      return _put('/api/contacts', {'phone': phone});
    }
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

  Future<Map<String, dynamic>> notificationUpdate({
    required String id,
    required bool read,
  }) async {
    return _put('/api/notifications', {'id': id, 'read': read});
  }

  Future<Map<String, dynamic>> notificationDelete(String id) async {
    return _delete('/api/notifications', {'id': id});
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
    String language = 'mg',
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

  Future<Map<String, dynamic>> subtitleVideos({
    String? cat,
    String? query,
  }) async {
    var path = '/api/subtitles_videos';
    final params = <String>[];
    if (cat != null && cat.isNotEmpty) {
      params.add('cat=${Uri.encodeQueryComponent(cat)}');
    }
    if (query != null && query.isNotEmpty) {
      params.add('q=${Uri.encodeQueryComponent(query)}');
    }
    if (params.isNotEmpty) path += '?${params.join('&')}';
    return _get(path);
  }

  Future<Map<String, dynamic>> subtitleVideoView(String id) async {
    return _post('/api/subtitles_videos', {'id': id, 'action': 'view'});
  }

  Future<Map<String, dynamic>> subtitleSaved({String? id}) async {
    if (id == null) return _get('/api/subtitles_saved');
    return _post('/api/subtitles_saved', {'id': id});
  }

  Future<Map<String, dynamic>> signs({
    String? title,
    String language = 'LSF',
    String author = 'Moi',
    String? videoUrl,
    String? thumbnailUrl,
    String? query,
    bool refresh = false,
  }) async {
    if (title != null) {
      return _post('/api/signs', {
        'author': author,
        'title': title,
        'language': language,
        if (videoUrl != null && videoUrl.isNotEmpty) 'videoUrl': videoUrl,
        if (thumbnailUrl != null && thumbnailUrl.isNotEmpty)
          'thumbnailUrl': thumbnailUrl,
      });
    }
    var path = '/api/signs';
    final params = <String>[];
    if (query != null && query.isNotEmpty) {
      params.add('q=${Uri.encodeQueryComponent(query)}');
    }
    if (refresh) params.add('refresh=true');
    if (params.isNotEmpty) path += '?${params.join('&')}';
    return _get(path);
  }

  Future<Map<String, dynamic>> signUpload({
    required String filename,
    required String base64,
    String? thumbnailFilename,
    String? thumbnailBase64,
  }) async {
    final data = await _post('/api/sign_upload', {
      'filename': filename,
      'base64': base64,
      if (thumbnailFilename != null) 'thumbnailFilename': thumbnailFilename,
      if (thumbnailBase64 != null) 'thumbnailBase64': thumbnailBase64,
    });
    final videoUrl = data['videoUrl']?.toString();
    if (videoUrl != null && videoUrl.startsWith('/')) {
      data['videoUrl'] = '$baseUrl$videoUrl';
    }
    final thumbnailUrl = data['thumbnailUrl']?.toString();
    if (thumbnailUrl != null && thumbnailUrl.startsWith('/')) {
      data['thumbnailUrl'] = '$baseUrl$thumbnailUrl';
    }
    return data;
  }

  Future<Map<String, dynamic>> signInteraction(
    String id,
    String action,
  ) async {
    return _post('/api/signs_interaction', {'id': id, 'action': action});
  }

  Future<Map<String, dynamic>> signComments({
    required String postId,
    String? author,
    String? text,
  }) async {
    if (text != null) {
      return _post('/api/signs_comments', {
        'id': postId,
        if (author != null) 'author': author,
        'text': text,
      });
    }
    return _get('/api/signs_comments?id=${Uri.encodeQueryComponent(postId)}');
  }

  Future<Map<String, dynamic>> discoverVideos({
    String query = 'sign language',
    int limit = 8,
  }) async {
    return _get(
      '/api/videos_discover?q=${Uri.encodeQueryComponent(query)}&limit=$limit',
    );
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

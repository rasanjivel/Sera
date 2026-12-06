import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/app_state.dart';
import 'package:sera_api/http_helpers.dart';
import 'package:sera_api/videos/wikimedia_video_service.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) return optionsResponse();

  if (context.request.method == HttpMethod.get) {
    final q = normalizeFrench(
      (context.request.url.queryParameters['q'] ?? '').trim(),
    );
    final refresh = context.request.url.queryParameters['refresh'] == 'true';
    if (refresh) {
      final live = await appState.videoService.searchVideos(
        q.isEmpty ? 'Elix sign language' : q,
        limit: 4,
      );
      for (final item in live) {
        final videoUrl = item['videoUrl'] as String?;
        if (videoUrl == null) continue;
        final exists = appState.signPosts.any((p) => p['videoUrl'] == videoUrl);
        if (!exists) {
          appState.signPosts.add({
            'id': appState.createSignId(),
            'author': 'Wikimedia Commons',
            'title': item['title'] ?? 'Vidéo en langue des signes',
            'language': item['language'] ?? 'LSF',
            'views': 120,
            'likes': 14,
            'comments': 0,
            'shares': 3,
            'liked': false,
            'aiGenerated': false,
            'videoUrl': videoUrl,
            'thumbnailUrl': item['thumbnailUrl'],
            'colors': [0xFF9CC9E8, 0xFF6C8EDB],
          });
        }
      }
    }

    var posts = appState.signPosts;
    if (q.isNotEmpty) {
      posts = posts.where((p) {
        final title = normalizeFrench(p['title']?.toString() ?? '');
        final author = normalizeFrench(p['author']?.toString() ?? '');
        final lang = normalizeFrench(p['language']?.toString() ?? '');
        return title.contains(q) || author.contains(q) || lang.contains(q);
      }).toList();
    }
    return jsonOk({'posts': posts});
  }

  if (context.request.method == HttpMethod.post) {
    final body = await readJsonObject(context);
    if (body == null || body['title'] is! String) {
      return jsonError('title requis');
    }
    final title = (body['title'] as String).trim();
    if (title.isEmpty) return jsonError('title requis');

    final defaultVideo = WikimediaVideoService.fallbackVideos.first;
    final videoUrl = (body['videoUrl'] is String &&
            (body['videoUrl'] as String).trim().isNotEmpty)
        ? (body['videoUrl'] as String).trim()
        : defaultVideo['videoUrl'];
    final thumbnailUrl = (body['thumbnailUrl'] is String &&
            (body['thumbnailUrl'] as String).trim().isNotEmpty)
        ? (body['thumbnailUrl'] as String).trim()
        : defaultVideo['thumbnailUrl'];

    final post = <String, Object?>{
      'id': appState.createSignId(),
      'author': body['author'] is String &&
              (body['author'] as String).trim().isNotEmpty
          ? (body['author'] as String).trim()
          : 'Moi',
      'title': title,
      'language': body['language'] is String ? body['language'] : 'LSF',
      'views': 0,
      'likes': 0,
      'comments': 0,
      'shares': 0,
      'liked': false,
      'aiGenerated': false,
      'videoUrl': videoUrl,
      'thumbnailUrl': thumbnailUrl,
      'colors': [0xFFD6B3F0, 0xFF8FA8E8],
    };
    appState.signPosts.insert(0, post);
    appState.addNotification(
      kind: 'video',
      title: 'Nouvelle vidéo',
      message: '${post['author']} a publié : $title',
    );
    return jsonOk({'post': post}, statusCode: 201);
  }

  return methodNotAllowed(['GET', 'POST', 'OPTIONS']);
}

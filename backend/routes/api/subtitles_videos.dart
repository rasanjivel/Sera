import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/app_state.dart';
import 'package:sera_api/http_helpers.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) return optionsResponse();

  if (context.request.method == HttpMethod.get) {
    final cat = context.request.url.queryParameters['cat'] ?? 'Récentes';
    final q = normalizeFrench(
      (context.request.url.queryParameters['q'] ?? '').trim(),
    );

    var list = appState.subtitleVideos
        .map(
          (v) => {
            ...v,
            'thumbnailUrl': v['thumbnailUrl'] ?? v['imageUrl'],
            'saved': appState.savedSubtitleVideoIds.contains(v['id']),
          },
        )
        .toList();

    if (q.isNotEmpty) {
      list = list
          .where((v) => normalizeFrench(v['title']! as String).contains(q))
          .toList();
    } else if (cat == 'Récentes') {
      list.sort(
        (a, b) => (a['minutesAgo']! as int).compareTo(b['minutesAgo']! as int),
      );
    } else if (cat == 'Populaires') {
      list.sort((a, b) => (b['views']! as int).compareTo(a['views']! as int));
    } else if (cat == 'Enregistrées') {
      list = list.where((v) => v['saved'] == true).toList();
    } else {
      list = list.where((v) => v['cat'] == cat).toList();
    }

    return jsonOk({
      'videos': list,
      'savedIds': appState.savedSubtitleVideoIds.toList(),
    });
  }

  if (context.request.method == HttpMethod.post) {
    final body = await readJsonObject(context);
    if (body == null || body['id'] is! String) {
      return jsonError('id requis');
    }
    final id = body['id'] as String;
    final action = body['action'] is String ? body['action'] as String : 'view';
    for (final v in appState.subtitleVideos) {
      if (v['id'] == id) {
        if (action == 'view') {
          v['views'] = (v['views'] as int? ?? 0) + 1;
        }
        return jsonOk({
          'video': {
            ...v,
            'thumbnailUrl': v['thumbnailUrl'] ?? v['imageUrl'],
            'saved': appState.savedSubtitleVideoIds.contains(v['id']),
          },
        });
      }
    }
    return jsonError('Vidéo introuvable', statusCode: 404);
  }

  return methodNotAllowed(['GET', 'POST', 'OPTIONS']);
}

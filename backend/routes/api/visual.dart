import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/app_state.dart';
import 'package:sera_api/http_helpers.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) return optionsResponse();

  if (context.request.method == HttpMethod.get) {
    final category = context.request.url.queryParameters['category'];
    final query = normalizeFrench(
      (context.request.url.queryParameters['q'] ?? '').trim(),
    );
    var phrases = appState.visualPhrases;
    if (category != null && category != 'all') {
      phrases = phrases.where((p) => p['cat'] == category).toList();
    }
    if (query.isNotEmpty) {
      phrases = phrases.where((p) {
        final fr = normalizeFrench(p['fr']! as String);
        final mg = normalizeFrench(p['mg']! as String);
        return fr.contains(query) || mg.contains(query);
      }).toList();
    }
    return jsonOk({
      'categories': appState.visualCategories,
      'phrases': phrases,
    });
  }

  if (context.request.method == HttpMethod.post) {
    final body = await readJsonObject(context);
    if (body == null || body['text'] is! String) {
      return jsonError('text requis');
    }
    final lang = body['language'] is String ? body['language'] as String : 'fr';
    appState.speechEvents.add({
      'text': body['text'],
      'language': lang,
      'createdAt': DateTime.now().toIso8601String(),
    });
    return jsonOk(
      {
        'status': 'speaking',
        'text': body['text'],
        'language': lang,
      },
      statusCode: 202,
    );
  }

  return methodNotAllowed(['GET', 'POST', 'OPTIONS']);
}

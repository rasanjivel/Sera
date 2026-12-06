import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/app_state.dart';

const _cors = {
  'access-control-allow-origin': '*',
  'access-control-allow-headers': 'Content-Type',
  'access-control-allow-methods': 'GET, POST, OPTIONS',
};

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) {
    return Response(statusCode: 204, headers: _cors);
  }
  if (context.request.method == HttpMethod.get) {
    final category = context.request.url.queryParameters['category'];
    final query = (context.request.url.queryParameters['q'] ?? '')
        .toLowerCase();
    var phrases = appState.visualPhrases;
    if (category != null && category != 'all') {
      phrases = phrases.where((phrase) => phrase['cat'] == category).toList();
    }
    if (query.isNotEmpty) {
      phrases = phrases.where((phrase) {
        final fr = (phrase['fr'] as String).toLowerCase();
        final mg = (phrase['mg'] as String).toLowerCase();
        return fr.contains(query) || mg.contains(query);
      }).toList();
    }
    return Response.json(headers: _cors, body: {'phrases': phrases});
  }
  if (context.request.method == HttpMethod.post) {
    final body = await context.request.json();
    if (body is! Map || body['text'] is! String) {
      return Response.json(
        statusCode: 400,
        headers: _cors,
        body: {'error': 'text requis'},
      );
    }
    appState.speechEvents.add({
      'text': body['text'],
      'language': body['language'] is String ? body['language'] : 'fr',
      'createdAt': DateTime.now().toIso8601String(),
    });
    return Response.json(
      statusCode: 202,
      headers: _cors,
      body: {
        'status': 'speaking',
        'text': body['text'],
        'language': body['language'],
      },
    );
  }
  return Response(
    statusCode: 405,
    headers: {..._cors, 'allow': 'GET, POST, OPTIONS'},
  );
}

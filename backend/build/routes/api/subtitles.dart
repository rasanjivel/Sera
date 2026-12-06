import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/app_state.dart';

const _cors = {
  'access-control-allow-origin': '*',
  'access-control-allow-headers': 'Content-Type',
  'access-control-allow-methods': 'GET, POST, DELETE, OPTIONS',
};

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) {
    return Response(statusCode: 204, headers: _cors);
  }
  if (context.request.method == HttpMethod.get) {
    return Response.json(
      headers: _cors,
      body: {'segments': appState.subtitleSessions},
    );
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
    final segment = <String, Object?>{
      'id': appState.createSubtitleId(),
      'text': body['text'],
      'locale': body['locale'] is String ? body['locale'] : 'fr_FR',
      'createdAt': DateTime.now().toIso8601String(),
    };
    appState.subtitleSessions.add(segment);
    return Response.json(
      statusCode: 201,
      headers: _cors,
      body: {'segment': segment},
    );
  }
  if (context.request.method == HttpMethod.delete) {
    appState.subtitleSessions.clear();
    return Response.json(headers: _cors, body: {'segments': <Object?>[]});
  }
  return Response(
    statusCode: 405,
    headers: {..._cors, 'allow': 'GET, POST, DELETE, OPTIONS'},
  );
}

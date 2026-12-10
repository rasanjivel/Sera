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
      body: {'messages': appState.conversations},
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
    final message = <String, Object?>{
      'id': appState.createConversationId(),
      'text': body['text'],
      'spoken': body['spoken'] == true,
      'language': body['language'] is String ? body['language'] : 'fr',
      'createdAt': DateTime.now().toIso8601String(),
    };
    appState.conversations.add(message);
    return Response.json(
      statusCode: 201,
      headers: _cors,
      body: {'message': message},
    );
  }
  if (context.request.method == HttpMethod.delete) {
    appState.conversations.clear();
    return Response.json(headers: _cors, body: {'messages': <Object?>[]});
  }
  return Response(
    statusCode: 405,
    headers: {..._cors, 'allow': 'GET, POST, DELETE, OPTIONS'},
  );
}

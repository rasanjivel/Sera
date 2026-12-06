import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/app_state.dart';

const _cors = {'access-control-allow-origin': '*', 'access-control-allow-headers': 'Content-Type', 'access-control-allow-methods': 'GET, PUT, OPTIONS'};

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) return Response(statusCode: 204, headers: _cors);
  if (context.request.method == HttpMethod.get) return Response.json(headers: _cors, body: appState.settings);
  if (context.request.method == HttpMethod.put) {
    final body = await context.request.json();
    if (body is! Map) return Response.json(statusCode: 400, headers: _cors, body: {'error': 'Objet JSON requis'});
    for (final entry in body.entries) {
      appState.settings[entry.key.toString()] = entry.value;
    }
    return Response.json(headers: _cors, body: appState.settings);
  }
  return Response(statusCode: 405, headers: {..._cors, 'allow': 'GET, PUT, OPTIONS'});
}

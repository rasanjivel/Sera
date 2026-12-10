import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/app_state.dart';

const _cors = {'access-control-allow-origin': '*', 'access-control-allow-headers': 'Content-Type', 'access-control-allow-methods': 'GET, POST, OPTIONS'};

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) return Response(statusCode: 204, headers: _cors);
  if (context.request.method == HttpMethod.get) {
    return Response.json(headers: _cors, body: {'favorites': appState.favorites.toList()..sort()});
  }
  if (context.request.method == HttpMethod.post) {
    final body = await context.request.json();
    if (body is! Map || body['featureId'] is! int) {
      return Response.json(statusCode: 400, headers: _cors, body: {'error': 'featureId requis'});
    }
    final id = body['featureId'] as int;
    if (appState.favorites.contains(id)) {
      appState.favorites.remove(id);
    } else {
      appState.favorites.add(id);
    }
    return Response.json(headers: _cors, body: {'favorites': appState.favorites.toList()..sort(), 'active': appState.favorites.contains(id)});
  }
  return Response(statusCode: 405, headers: {..._cors, 'allow': 'GET, POST, OPTIONS'});
}

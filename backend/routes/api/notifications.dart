import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/app_state.dart';

const _cors = {'access-control-allow-origin': '*', 'access-control-allow-headers': 'Content-Type', 'access-control-allow-methods': 'GET, PUT, OPTIONS'};

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) return Response(statusCode: 204, headers: _cors);
  if (context.request.method == HttpMethod.get) {
    return Response.json(headers: _cors, body: {'notifications': appState.notifications});
  }
  if (context.request.method == HttpMethod.put) {
    for (final item in appState.notifications) {
      item['read'] = true;
    }
    return Response.json(headers: _cors, body: {'notifications': appState.notifications});
  }
  return Response(statusCode: 405, headers: {..._cors, 'allow': 'GET, PUT, OPTIONS'});
}

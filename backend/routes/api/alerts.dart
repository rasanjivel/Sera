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
    return Response.json(headers: _cors, body: {'alerts': appState.alerts});
  }
  if (context.request.method == HttpMethod.post) {
    final body = await context.request.json();
    if (body is! Map || body['message'] is! String) {
      return Response.json(
        statusCode: 400,
        headers: _cors,
        body: {'error': 'message requis'},
      );
    }
    final alert = <String, Object?>{
      'id': appState.createAlertId(),
      'kind': body['kind'] is String ? body['kind'] : 'help',
      'language': body['language'] is String ? body['language'] : 'mg',
      'phone': body['phone'],
      'message': body['message'],
      'createdAt': DateTime.now().toIso8601String(),
    };
    appState.alerts.insert(0, alert);
    return Response.json(
      statusCode: 201,
      headers: _cors,
      body: {'alert': alert},
    );
  }
  return Response(
    statusCode: 405,
    headers: {..._cors, 'allow': 'GET, POST, OPTIONS'},
  );
}

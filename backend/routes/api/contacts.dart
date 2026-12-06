import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/app_state.dart';

const _cors = {'access-control-allow-origin': '*', 'access-control-allow-headers': 'Content-Type', 'access-control-allow-methods': 'GET, POST, DELETE, OPTIONS'};

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) return Response(statusCode: 204, headers: _cors);
  if (context.request.method == HttpMethod.get) return Response.json(headers: _cors, body: {'contacts': appState.contacts});
  if (context.request.method == HttpMethod.post) {
    final body = await context.request.json();
    if (body is! Map || body['name'] is! String) return Response.json(statusCode: 400, headers: _cors, body: {'error': 'name requis'});
    final contact = {'id': 'contact-${appState.contacts.length + 1}', 'name': body['name'], 'phone': body['phone'] is String ? body['phone'] : ''};
    appState.contacts.add(contact);
    return Response.json(statusCode: 201, headers: _cors, body: {'contact': contact});
  }
  if (context.request.method == HttpMethod.delete) {
    final body = await context.request.json();
    appState.contacts.removeWhere((contact) => body is Map && contact['id'] == body['id']);
    return Response.json(headers: _cors, body: {'contacts': appState.contacts});
  }
  return Response(statusCode: 405, headers: {..._cors, 'allow': 'GET, POST, DELETE, OPTIONS'});
}

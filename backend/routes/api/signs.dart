import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/app_state.dart';

const _cors = {'access-control-allow-origin': '*', 'access-control-allow-headers': 'Content-Type', 'access-control-allow-methods': 'GET, POST, OPTIONS'};

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) return Response(statusCode: 204, headers: _cors);
  if (context.request.method == HttpMethod.get) {
    return Response.json(headers: _cors, body: {'posts': appState.signPosts});
  }
  if (context.request.method == HttpMethod.post) {
    final body = await context.request.json();
    if (body is! Map || body['title'] is! String) {
      return Response.json(statusCode: 400, headers: _cors, body: {'error': 'title requis'});
    }
    final post = <String, Object?>{
      'id': appState.createSignId(),
      'author': body['author'] is String ? body['author'] : 'Moi',
      'title': body['title'],
      'language': body['language'] is String ? body['language'] : 'LSF',
      'views': 0,
      'likes': 0,
      'comments': 0,
      'shares': 0,
      'liked': false,
      'aiGenerated': false,
    };
    appState.signPosts.insert(0, post);
    return Response.json(statusCode: 201, headers: _cors, body: {'post': post});
  }
  return Response(statusCode: 405, headers: {..._cors, 'allow': 'GET, POST, OPTIONS'});
}

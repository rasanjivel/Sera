import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/app_state.dart';

const _cors = {
  'access-control-allow-origin': '*',
  'access-control-allow-headers': 'Content-Type',
  'access-control-allow-methods': 'POST, OPTIONS',
};

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) {
    return Response(statusCode: 204, headers: _cors);
  }
  if (context.request.method != HttpMethod.post) {
    return Response(
      statusCode: 405,
      headers: {..._cors, 'allow': 'POST, OPTIONS'},
    );
  }
  final body = await context.request.json();
  if (body is! Map || body['id'] is! String || body['action'] is! String) {
    return Response.json(
      statusCode: 400,
      headers: _cors,
      body: {'error': 'id et action requis'},
    );
  }
  Map<String, Object?>? post;
  for (final item in appState.signPosts) {
    if (item['id'] == body['id']) {
      post = item;
      break;
    }
  }
  if (post == null) {
    return Response.json(
      statusCode: 404,
      headers: _cors,
      body: {'error': 'Publication introuvable'},
    );
  }
  switch (body['action']) {
    case 'like':
      final liked = !(post['liked'] as bool);
      post['liked'] = liked;
      post['likes'] = (post['likes'] as int) + (liked ? 1 : -1);
      break;
    case 'share':
      post['shares'] = (post['shares'] as int) + 1;
      break;
    case 'view':
      post['views'] = (post['views'] as int) + 1;
      break;
    default:
      break;
  }
  return Response.json(headers: _cors, body: {'post': post});
}

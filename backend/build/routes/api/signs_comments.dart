import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/app_state.dart';
import 'package:sera_api/http_helpers.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) return optionsResponse();

  if (context.request.method == HttpMethod.get) {
    final postId = context.request.url.queryParameters['id'] ?? '';
    if (postId.isEmpty) return jsonError('id requis');
    final comments = appState.signComments[postId] ?? const [];
    return jsonOk({'comments': comments});
  }

  if (context.request.method == HttpMethod.post) {
    final body = await readJsonObject(context);
    if (body == null ||
        body['id'] is! String ||
        body['text'] is! String ||
        (body['text'] as String).trim().isEmpty) {
      return jsonError('id et text requis');
    }
    final postId = body['id'] as String;
    final text = (body['text'] as String).trim();
    final author = body['author'] is String &&
            (body['author'] as String).trim().isNotEmpty
        ? (body['author'] as String).trim()
        : 'Moi';

    Map<String, Object?>? post;
    for (final item in appState.signPosts) {
      if (item['id'] == postId) {
        post = item;
        break;
      }
    }
    if (post == null) return jsonError('Publication introuvable', statusCode: 404);

    final comment = <String, Object?>{
      'id': appState.createCommentId(),
      'author': author,
      'text': text,
      'createdAt': DateTime.now().toIso8601String(),
    };
    final list = appState.signComments.putIfAbsent(postId, () => []);
    list.insert(0, comment);
    post['comments'] = (post['comments'] as int? ?? 0) + 1;

    return jsonOk(
      {'comment': comment, 'comments': list, 'post': post},
      statusCode: 201,
    );
  }

  return methodNotAllowed(['GET', 'POST', 'OPTIONS']);
}

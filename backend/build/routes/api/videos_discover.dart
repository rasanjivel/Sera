import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/app_state.dart';
import 'package:sera_api/http_helpers.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) return optionsResponse();
  if (context.request.method != HttpMethod.get) {
    return methodNotAllowed(['GET', 'OPTIONS']);
  }

  final q = (context.request.url.queryParameters['q'] ?? 'sign language').trim();
  final limit =
      int.tryParse(context.request.url.queryParameters['limit'] ?? '8') ?? 8;

  final videos = await appState.videoService.searchVideos(
    q.isEmpty ? 'sign language' : q,
    limit: limit.clamp(1, 20),
  );
  return jsonOk({'query': q, 'videos': videos});
}

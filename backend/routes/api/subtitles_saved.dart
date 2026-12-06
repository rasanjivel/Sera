import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/app_state.dart';
import 'package:sera_api/http_helpers.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) return optionsResponse();

  if (context.request.method == HttpMethod.get) {
    return jsonOk({'savedIds': appState.savedSubtitleVideoIds.toList()});
  }

  if (context.request.method == HttpMethod.post) {
    final body = await readJsonObject(context);
    if (body == null || body['id'] is! String) {
      return jsonError('id requis');
    }
    final id = body['id'] as String;
    if (!appState.savedSubtitleVideoIds.remove(id)) {
      appState.savedSubtitleVideoIds.add(id);
    }
    return jsonOk({
      'savedIds': appState.savedSubtitleVideoIds.toList(),
      'saved': appState.savedSubtitleVideoIds.contains(id),
    });
  }

  return methodNotAllowed(['GET', 'POST', 'OPTIONS']);
}

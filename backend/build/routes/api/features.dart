import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/app_state.dart';
import 'package:sera_api/http_helpers.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) return optionsResponse();
  if (context.request.method != HttpMethod.get) {
    return methodNotAllowed(['GET', 'OPTIONS']);
  }
  return jsonOk({
    'favorites': appState.favorites.toList()..sort(),
    'unreadNotifications': appState.unreadNotificationsCount,
  });
}

import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/app_state.dart';
import 'package:sera_api/http_helpers.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) return optionsResponse();

  if (context.request.method == HttpMethod.get) {
    return jsonOk({
      'notifications': appState.notifications,
      'unreadCount': appState.unreadNotificationsCount,
    });
  }

  if (context.request.method == HttpMethod.put) {
    final body = await readJsonObject(context);
    if (body != null && body['id'] is String) {
      for (final item in appState.notifications) {
        if (item['id'] == body['id']) {
          item['read'] = body['read'] is bool
              ? body['read']
              : !(item['read']! as bool);
          break;
        }
      }
    } else {
      for (final item in appState.notifications) {
        item['read'] = true;
      }
    }
    return jsonOk({
      'notifications': appState.notifications,
      'unreadCount': appState.unreadNotificationsCount,
    });
  }

  if (context.request.method == HttpMethod.delete) {
    final body = await readJsonObject(context);
    if (body != null && body['id'] is String) {
      appState.notifications.removeWhere((item) => item['id'] == body['id']);
    }
    return jsonOk({
      'notifications': appState.notifications,
      'unreadCount': appState.unreadNotificationsCount,
    });
  }

  return methodNotAllowed(['GET', 'PUT', 'DELETE', 'OPTIONS']);
}

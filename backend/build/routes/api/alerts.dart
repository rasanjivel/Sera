import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/app_state.dart';
import 'package:sera_api/http_helpers.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) return optionsResponse();

  if (context.request.method == HttpMethod.get) {
    var defaultPhone =
        (appState.settings['emergencyContactPhone'] as String? ?? '').trim();
    if (defaultPhone.isEmpty) {
      for (final c in appState.contacts) {
        final phone = (c['phone'] as String? ?? '').trim();
        if (phone.isNotEmpty) {
          defaultPhone = phone;
          break;
        }
      }
    }
    return jsonOk({
      'alerts': appState.alerts,
      'templates': appState.alertTemplates,
      'defaultPhone': defaultPhone.isEmpty ? null : defaultPhone,
    });
  }

  if (context.request.method == HttpMethod.post) {
    final body = await readJsonObject(context);
    if (body == null || body['message'] is! String) {
      return jsonError('message requis');
    }
    final phone = body['phone'] is String ? (body['phone'] as String).trim() : null;
    if (phone != null && phone.isNotEmpty) {
      appState.settings['emergencyContactPhone'] = phone;
      if (appState.contacts.isNotEmpty &&
          (appState.contacts.first['phone'] as String? ?? '').isEmpty) {
        appState.contacts.first['phone'] = phone;
      }
    }
    final kind = body['kind'] is String ? body['kind'] as String : 'help';
    final alert = <String, Object?>{
      'id': appState.createAlertId(),
      'kind': kind,
      'language': body['language'] is String ? body['language'] : 'mg',
      'phone': phone,
      'message': body['message'],
      'createdAt': DateTime.now().toIso8601String(),
    };
    appState.alerts.insert(0, alert);
    appState.addNotification(
      kind: 'vibration',
      title: 'Alerte envoyée : $kind',
      message: body['message'] as String,
    );
    return jsonOk({'alert': alert}, statusCode: 201);
  }

  return methodNotAllowed(['GET', 'POST', 'OPTIONS']);
}

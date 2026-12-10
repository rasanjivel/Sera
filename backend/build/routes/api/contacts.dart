import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/app_state.dart';
import 'package:sera_api/http_helpers.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) return optionsResponse();

  if (context.request.method == HttpMethod.get) {
    return jsonOk({'contacts': appState.contacts});
  }

  if (context.request.method == HttpMethod.post) {
    final body = await readJsonObject(context);
    if (body == null || body['name'] is! String) {
      return jsonError('name requis');
    }
    final name = (body['name'] as String).trim();
    if (name.isEmpty) return jsonError('name requis');
    final phone = body['phone'] is String ? (body['phone'] as String).trim() : '';
    final contact = <String, Object?>{
      'id': appState.createContactId(),
      'name': name,
      'phone': phone,
    };
    appState.contacts.add(contact);
    if (phone.isNotEmpty) {
      appState.settings['emergencyContactPhone'] = phone;
    }
    return jsonOk({'contact': contact, 'contacts': appState.contacts}, statusCode: 201);
  }

  if (context.request.method == HttpMethod.put) {
    final body = await readJsonObject(context);
    if (body == null || body['phone'] is! String) {
      return jsonError('phone requis');
    }
    final phone = (body['phone'] as String).trim();
    appState.settings['emergencyContactPhone'] = phone;
    if (appState.contacts.isNotEmpty) {
      appState.contacts.first['phone'] = phone;
    } else {
      appState.contacts.add({
        'id': appState.createContactId(),
        'name': 'Famille',
        'phone': phone,
      });
    }
    return jsonOk({
      'contacts': appState.contacts,
      'defaultPhone': phone,
    });
  }

  if (context.request.method == HttpMethod.delete) {
    final body = await readJsonObject(context);
    if (body == null || body['id'] is! String) {
      return jsonError('id requis');
    }
    appState.contacts.removeWhere((c) => c['id'] == body['id']);
    return jsonOk({'contacts': appState.contacts});
  }

  return methodNotAllowed(['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS']);
}

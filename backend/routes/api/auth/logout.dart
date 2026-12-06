import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/auth/auth_service.dart';
import 'package:sera_api/http_helpers.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) return optionsResponse();
  if (context.request.method != HttpMethod.post) {
    return methodNotAllowed(['POST', 'OPTIONS']);
  }

  final authHeader = context.request.headers['authorization'];
  var token = authHeader;
  if (token == null || token.isEmpty) {
    final body = await readJsonObject(context);
    if (body != null && body['accessToken'] is String) {
      token = body['accessToken'] as String;
    }
  }
  authService.logout(token);
  return jsonOk({'loggedOut': true});
}

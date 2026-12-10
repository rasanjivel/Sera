import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/auth/auth_service.dart';
import 'package:sera_api/http_helpers.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) return optionsResponse();
  if (context.request.method != HttpMethod.get) {
    return methodNotAllowed(['GET', 'OPTIONS']);
  }

  final authHeader = context.request.headers['authorization'];
  final user = authService.userFromToken(authHeader);
  if (user == null) {
    return jsonError('Non authentifié.', statusCode: 401, code: 'unauthorized');
  }
  return jsonOk({'user': user.toJson()});
}

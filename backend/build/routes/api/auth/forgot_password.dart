import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/auth/auth_service.dart';
import 'package:sera_api/http_helpers.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) return optionsResponse();
  if (context.request.method != HttpMethod.post) {
    return methodNotAllowed(['POST', 'OPTIONS']);
  }

  final body = await readJsonObject(context);
  if (body == null) {
    return jsonError(
      'The request body must be a JSON object.',
      code: 'invalid_json',
    );
  }

  try {
    final email = body['email'] is String ? body['email'] as String : '';
    final code = body['code'] is String ? body['code'] as String : null;
    final newPassword =
        body['newPassword'] is String ? body['newPassword'] as String : null;

    if (code != null && newPassword != null) {
      authService.confirmPasswordReset(
        email: email,
        code: code,
        newPassword: newPassword,
      );
      return jsonOk({
        'reset': true,
        'message': 'Voaova soa aman-tsara ny teny miafinao.',
      });
    }

    final result = authService.requestPasswordReset(email);
    return jsonOk(result);
  } on AuthException catch (error) {
    return jsonError(
      error.message,
      statusCode: error.statusCode,
      code: error.code,
    );
  }
}

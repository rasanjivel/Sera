import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/auth/auth_service.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method.toUpperCase() != 'POST') {
    return Response(statusCode: 405, headers: const {'allow': 'POST'});
  }

  try {
    final body = await context.request.json();
    if (body is! Map) {
      return Response.json(
        statusCode: 400,
        body: {
          'error': {
            'code': 'invalid_json',
            'message': 'The request body must be a JSON object.',
          },
        },
      );
    }

    final session = authService.login(
      email: body['email'] is String ? body['email'] as String : '',
      password: body['password'] is String ? body['password'] as String : '',
    );

    return Response.json(body: session.toJson());
  } on AuthException catch (error) {
    return Response.json(
      statusCode: error.statusCode,
      body: {
        'error': {'code': error.code, 'message': error.message},
      },
    );
  } on FormatException {
    return Response.json(
      statusCode: 400,
      body: {
        'error': {
          'code': 'invalid_json',
          'message': 'The request body must be valid JSON.',
        },
      },
    );
  }
}

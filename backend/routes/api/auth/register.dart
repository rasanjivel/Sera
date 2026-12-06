import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/auth/auth_service.dart';

const _corsHeaders = {
  'access-control-allow-origin': '*',
  'access-control-allow-headers': 'Content-Type, Authorization',
  'access-control-allow-methods': 'POST, OPTIONS',
};

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) {
    return Response(statusCode: 204, headers: _corsHeaders);
  }
  if (context.request.method != HttpMethod.post) {
    return Response(
      statusCode: 405,
      headers: {..._corsHeaders, 'allow': 'POST'},
    );
  }

  try {
    final body = await context.request.json();
    if (body is! Map) {
      return Response.json(
        statusCode: 400,
        headers: _corsHeaders,
        body: {
          'error': {
            'code': 'invalid_json',
            'message': 'The request body must be a JSON object.',
          },
        },
      );
    }

    final user = authService.register(
      name: body['name'] is String ? body['name'] as String : '',
      email: body['email'] is String ? body['email'] as String : '',
      phone: body['phone'] is String ? body['phone'] as String : null,
      password: body['password'] is String ? body['password'] as String : '',
      acceptedTerms: body['acceptedTerms'] == true,
    );

    return Response.json(
      statusCode: 201,
      headers: _corsHeaders,
      body: {'user': user.toJson()},
    );
  } on AuthException catch (error) {
    return Response.json(
      statusCode: error.statusCode,
      headers: _corsHeaders,
      body: {
        'error': {'code': error.code, 'message': error.message},
      },
    );
  } on FormatException {
    return Response.json(
      statusCode: 400,
      headers: _corsHeaders,
      body: {
        'error': {
          'code': 'invalid_json',
          'message': 'The request body must be valid JSON.',
        },
      },
    );
  }
}

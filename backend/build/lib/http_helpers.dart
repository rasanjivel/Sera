import 'package:dart_frog/dart_frog.dart';

const Map<String, String> corsHeaders = {
  'access-control-allow-origin': '*',
  'access-control-allow-headers': 'Content-Type, Authorization',
  'access-control-allow-methods': 'GET, POST, PUT, DELETE, OPTIONS',
};

Response optionsResponse() => Response(statusCode: 204, headers: corsHeaders);

Response methodNotAllowed(List<String> allowed) => Response(
      statusCode: 405,
      headers: {...corsHeaders, 'allow': allowed.join(', ')},
    );

Response jsonOk(Object body, {int statusCode = 200}) =>
    Response.json(statusCode: statusCode, headers: corsHeaders, body: body);

Response jsonError(
  String message, {
  int statusCode = 400,
  String? code,
}) {
  return Response.json(
    statusCode: statusCode,
    headers: corsHeaders,
    body: code == null
        ? {'error': message}
        : {
            'error': {'code': code, 'message': message},
          },
  );
}

Future<Map<String, dynamic>?> readJsonObject(RequestContext context) async {
  try {
    final decoded = await context.request.json();
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) {
      return decoded.map((k, v) => MapEntry(k.toString(), v));
    }
    return null;
  } catch (_) {
    return null;
  }
}

String normalizeFrench(String input) {
  const from = 'àâäéèêëîïôöùûüç';
  const to = 'aaaeeeeiioouuuc';
  var result = input.toLowerCase();
  for (var i = 0; i < from.length; i++) {
    result = result.replaceAll(from[i], to[i]);
  }
  return result;
}

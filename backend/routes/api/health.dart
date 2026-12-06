import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/http_helpers.dart';

Response onRequest(RequestContext context) {
  if (context.request.method == HttpMethod.options) return optionsResponse();
  return jsonOk({'status': 'ok'});
}

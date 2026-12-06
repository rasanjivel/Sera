import 'dart:convert';
import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:sera_api/http_helpers.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method == HttpMethod.options) return optionsResponse();

  if (context.request.method == HttpMethod.get) {
    final filename =
        context.request.url.queryParameters['filename']?.trim() ?? '';
    if (filename.isEmpty) return jsonError('filename requis');

    final safeName = filename.replaceAll(RegExp('[^a-zA-Z0-9._-]'), '_');
    final file = File('${Directory.current.path}/uploads/$safeName');
    if (!file.existsSync()) {
      return jsonError('Vidéo introuvable', statusCode: 404);
    }

    final bytes = await file.readAsBytes();
    final mime = _mimeType(safeName);
    return Response.bytes(
      body: bytes,
      headers: {
        'content-type': mime,
        'cache-control': 'public, max-age=86400',
      },
    );
  }

  if (context.request.method == HttpMethod.post) {
    final body = await readJsonObject(context);
    if (body == null ||
        body['base64'] is! String ||
        body['filename'] is! String) {
      return jsonError('base64 et filename requis');
    }

    final originalName = (body['filename'] as String).trim();
    final extension = originalName.contains('.')
        ? originalName.substring(originalName.lastIndexOf('.')).toLowerCase()
        : '.mp4';
    if (!{
      '.mp4',
      '.webm',
      '.mov',
      '.m4v',
      '.ogg',
      '.ogv',
    }.contains(extension)) {
      return jsonError('Format vidéo non pris en charge');
    }

    final bytes = base64Decode(body['base64'] as String);
    if (bytes.isEmpty || bytes.length > 30 * 1024 * 1024) {
      return jsonError('La vidéo est vide ou dépasse 30 Mo');
    }

    final directory = Directory('${Directory.current.path}/uploads');
    await directory.create(recursive: true);
    final timestamp = DateTime.now().microsecondsSinceEpoch;
    final filename = 'sign-$timestamp$extension';
    await File('${directory.path}/$filename').writeAsBytes(bytes);

    String? thumbnailUrl;
    final thumbnailName = body['thumbnailFilename'];
    final thumbnailBase64 = body['thumbnailBase64'];
    if (thumbnailName is String && thumbnailBase64 is String) {
      final thumbnailExtension = thumbnailName.toLowerCase().contains('.png')
          ? '.png'
          : thumbnailName.toLowerCase().contains('.webp')
          ? '.webp'
          : thumbnailName.toLowerCase().contains('.jpeg')
          ? '.jpeg'
          : '.jpg';
      final thumbnailFilename = 'thumb-$timestamp$thumbnailExtension';
      final thumbnailBytes = base64Decode(thumbnailBase64);
      if (thumbnailBytes.isNotEmpty &&
          thumbnailBytes.length <= 10 * 1024 * 1024) {
        await File('${directory.path}/$thumbnailFilename')
            .writeAsBytes(thumbnailBytes);
        thumbnailUrl =
            '/api/sign_upload?filename=${Uri.encodeQueryComponent(thumbnailFilename)}';
      }
    }

    return jsonOk({
      'videoUrl':
          '/api/sign_upload?filename=${Uri.encodeQueryComponent(filename)}',
      'thumbnailUrl': thumbnailUrl,
      'filename': filename,
    }, statusCode: 201);
  }

  return methodNotAllowed(['GET', 'POST', 'OPTIONS']);
}

String _mimeType(String filename) {
  final lower = filename.toLowerCase();
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.webp')) return 'image/webp';
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
  if (lower.endsWith('.webm')) return 'video/webm';
  if (lower.endsWith('.ogv') || lower.endsWith('.ogg')) return 'video/ogg';
  if (lower.endsWith('.mov')) return 'video/quicktime';
  return 'video/mp4';
}

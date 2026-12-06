// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, implicit_dynamic_list_literal

import 'dart:io';

import 'package:dart_frog/dart_frog.dart';


import '../routes/index.dart' as index;
import '../routes/api/visual.dart' as api_visual;
import '../routes/api/videos_discover.dart' as api_videos_discover;
import '../routes/api/subtitles_videos.dart' as api_subtitles_videos;
import '../routes/api/subtitles_saved.dart' as api_subtitles_saved;
import '../routes/api/subtitles.dart' as api_subtitles;
import '../routes/api/signs_interaction.dart' as api_signs_interaction;
import '../routes/api/signs_comments.dart' as api_signs_comments;
import '../routes/api/signs.dart' as api_signs;
import '../routes/api/sign_upload.dart' as api_sign_upload;
import '../routes/api/settings.dart' as api_settings;
import '../routes/api/notifications.dart' as api_notifications;
import '../routes/api/health.dart' as api_health;
import '../routes/api/features.dart' as api_features;
import '../routes/api/favorites.dart' as api_favorites;
import '../routes/api/conversations.dart' as api_conversations;
import '../routes/api/contacts.dart' as api_contacts;
import '../routes/api/alerts.dart' as api_alerts;
import '../routes/api/about.dart' as api_about;
import '../routes/api/auth/register.dart' as api_auth_register;
import '../routes/api/auth/me.dart' as api_auth_me;
import '../routes/api/auth/logout.dart' as api_auth_logout;
import '../routes/api/auth/login.dart' as api_auth_login;
import '../routes/api/auth/forgot_password.dart' as api_auth_forgot_password;


void main() async {
  final address = InternetAddress.tryParse('') ?? InternetAddress.anyIPv6;
  final port = int.tryParse(Platform.environment['PORT'] ?? '8080') ?? 8080;
  hotReload(() => createServer(address, port));
}

Future<HttpServer> createServer(InternetAddress address, int port) {
  final handler = Cascade().add(buildRootHandler()).handler;
  return serve(handler, address, port);
}

Handler buildRootHandler() {
  final pipeline = const Pipeline();
  final router = Router()
    ..mount('/api/auth', (context) => buildApiAuthHandler()(context))
    ..mount('/api', (context) => buildApiHandler()(context))
    ..mount('/', (context) => buildHandler()(context));
  return pipeline.addHandler(router);
}

Handler buildApiAuthHandler() {
  final pipeline = const Pipeline();
  final router = Router()
    ..all('/forgot_password', (context) => api_auth_forgot_password.onRequest(context,))..all('/login', (context) => api_auth_login.onRequest(context,))..all('/logout', (context) => api_auth_logout.onRequest(context,))..all('/me', (context) => api_auth_me.onRequest(context,))..all('/register', (context) => api_auth_register.onRequest(context,));
  return pipeline.addHandler(router);
}

Handler buildApiHandler() {
  final pipeline = const Pipeline();
  final router = Router()
    ..all('/about', (context) => api_about.onRequest(context,))..all('/alerts', (context) => api_alerts.onRequest(context,))..all('/contacts', (context) => api_contacts.onRequest(context,))..all('/conversations', (context) => api_conversations.onRequest(context,))..all('/favorites', (context) => api_favorites.onRequest(context,))..all('/features', (context) => api_features.onRequest(context,))..all('/health', (context) => api_health.onRequest(context,))..all('/notifications', (context) => api_notifications.onRequest(context,))..all('/settings', (context) => api_settings.onRequest(context,))..all('/sign_upload', (context) => api_sign_upload.onRequest(context,))..all('/signs', (context) => api_signs.onRequest(context,))..all('/signs_comments', (context) => api_signs_comments.onRequest(context,))..all('/signs_interaction', (context) => api_signs_interaction.onRequest(context,))..all('/subtitles', (context) => api_subtitles.onRequest(context,))..all('/subtitles_saved', (context) => api_subtitles_saved.onRequest(context,))..all('/subtitles_videos', (context) => api_subtitles_videos.onRequest(context,))..all('/videos_discover', (context) => api_videos_discover.onRequest(context,))..all('/visual', (context) => api_visual.onRequest(context,));
  return pipeline.addHandler(router);
}

Handler buildHandler() {
  final pipeline = const Pipeline();
  final router = Router()
    ..all('/', (context) => index.onRequest(context,));
  return pipeline.addHandler(router);
}


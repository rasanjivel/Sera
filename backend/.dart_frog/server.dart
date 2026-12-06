// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, implicit_dynamic_list_literal

import 'dart:io';

import 'package:dart_frog/dart_frog.dart';


import '../routes/index.dart' as index;
import '../routes/api/visual.dart' as api_visual;
import '../routes/api/subtitles.dart' as api_subtitles;
import '../routes/api/signs_interaction.dart' as api_signs_interaction;
import '../routes/api/signs.dart' as api_signs;
import '../routes/api/settings.dart' as api_settings;
import '../routes/api/notifications.dart' as api_notifications;
import '../routes/api/health.dart' as api_health;
import '../routes/api/favorites.dart' as api_favorites;
import '../routes/api/conversations.dart' as api_conversations;
import '../routes/api/contacts.dart' as api_contacts;
import '../routes/api/alerts.dart' as api_alerts;
import '../routes/api/auth/register.dart' as api_auth_register;
import '../routes/api/auth/login.dart' as api_auth_login;


void main() async {
  final address = InternetAddress.tryParse('0.0.0.0') ?? InternetAddress.anyIPv6;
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
    ..all('/login', (context) => api_auth_login.onRequest(context,))..all('/register', (context) => api_auth_register.onRequest(context,));
  return pipeline.addHandler(router);
}

Handler buildApiHandler() {
  final pipeline = const Pipeline();
  final router = Router()
    ..all('/alerts', (context) => api_alerts.onRequest(context,))..all('/contacts', (context) => api_contacts.onRequest(context,))..all('/conversations', (context) => api_conversations.onRequest(context,))..all('/favorites', (context) => api_favorites.onRequest(context,))..all('/health', (context) => api_health.onRequest(context,))..all('/notifications', (context) => api_notifications.onRequest(context,))..all('/settings', (context) => api_settings.onRequest(context,))..all('/signs', (context) => api_signs.onRequest(context,))..all('/signs_interaction', (context) => api_signs_interaction.onRequest(context,))..all('/subtitles', (context) => api_subtitles.onRequest(context,))..all('/visual', (context) => api_visual.onRequest(context,));
  return pipeline.addHandler(router);
}

Handler buildHandler() {
  final pipeline = const Pipeline();
  final router = Router()
    ..all('/', (context) => index.onRequest(context,));
  return pipeline.addHandler(router);
}


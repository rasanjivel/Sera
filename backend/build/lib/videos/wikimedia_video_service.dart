import 'dart:convert';
import 'dart:io';

/// Fetches real sign-language and accessibility videos from Wikimedia Commons.
final class WikimediaVideoService {
  WikimediaVideoService();

  static const _userAgent = 'SeraApp/1.0 (https://sera.mg)';
  static const _cacheTtl = Duration(minutes: 20);

  final Map<String, _CacheEntry> _cache = {};

  Future<List<Map<String, Object?>>> searchVideos(
    String query, {
    int limit = 8,
  }) async {
    final normalized = query.trim().isEmpty ? 'sign language' : query.trim();
    final key = '$normalized|$limit';
    final cached = _cache[key];
    if (cached != null &&
        DateTime.now().difference(cached.fetchedAt) < _cacheTtl) {
      return cached.items;
    }

    final uri = Uri.https('commons.wikimedia.org', '/w/api.php', {
      'action': 'query',
      'generator': 'search',
      'gsrsearch': '$normalized filetype:video',
      'gsrnamespace': '6',
      'gsrlimit': '$limit',
      'prop': 'imageinfo',
      'iiprop': 'url|mime|size',
      'iiurlwidth': '640',
      'format': 'json',
    });

    final results = await _fetchPages(uri);
    if (results.isNotEmpty) {
      _cache[key] = _CacheEntry(results, DateTime.now());
      return results;
    }
    return fallbackVideos
        .where((v) =>
            v['title'].toString().toLowerCase().contains(normalized.toLowerCase()) ||
            v['language'].toString().toLowerCase().contains(normalized.toLowerCase()) ||
            normalized == 'sign language')
        .take(limit)
        .toList();
  }

  Future<List<Map<String, Object?>>> fetchCategory(
    String categoryTitle, {
    int limit = 8,
  }) async {
    final key = 'cat:$categoryTitle|$limit';
    final cached = _cache[key];
    if (cached != null &&
        DateTime.now().difference(cached.fetchedAt) < _cacheTtl) {
      return cached.items;
    }

    final uri = Uri.https('commons.wikimedia.org', '/w/api.php', {
      'action': 'query',
      'generator': 'categorymembers',
      'gcmtitle': categoryTitle,
      'gcmtype': 'file',
      'gcmlimit': '$limit',
      'prop': 'imageinfo',
      'iiprop': 'url|mime|size',
      'iiurlwidth': '640',
      'format': 'json',
    });

    final results = await _fetchPages(uri);
    if (results.isNotEmpty) {
      _cache[key] = _CacheEntry(results, DateTime.now());
    }
    return results;
  }

  Future<List<Map<String, Object?>>> _fetchPages(Uri uri) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.userAgentHeader, _userAgent);
      final response = await request.close().timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return const [];
      final raw = await utf8.decodeStream(response);
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return const [];
      final query = decoded['query'];
      if (query is! Map<String, dynamic>) return const [];
      final pages = query['pages'];
      if (pages is! Map<String, dynamic>) return const [];

      final out = <Map<String, Object?>>[];
      for (final entry in pages.values) {
        if (entry is! Map<String, dynamic>) continue;
        final infoList = entry['imageinfo'];
        if (infoList is! List || infoList.isEmpty) continue;
        final info = infoList.first;
        if (info is! Map<String, dynamic>) continue;
        final mime = info['mime']?.toString() ?? '';
        if (!mime.startsWith('video/')) continue;
        final rawUrl = info['url']?.toString();
        if (rawUrl == null || rawUrl.isEmpty) continue;
        final videoUrl = rawUrl.split('?').first;
        final thumbUrl = info['thumburl']?.toString().split('?').first;
        final rawTitle = (entry['title']?.toString() ?? 'Vidéo')
            .replaceFirst('File:', '')
            .replaceAll(RegExp(r'\.(webm|mp4|ogv|mpg)$', caseSensitive: false), '')
            .replaceAll('_', ' ');
        final durationSec = (info['duration'] as num?)?.toDouble() ?? 30.0;
        out.add({
          'title': rawTitle,
          'videoUrl': videoUrl,
          'thumbnailUrl': thumbUrl,
          'mime': mime,
          'durationSeconds': durationSec.round(),
          'duration': _formatDuration(durationSec),
          'sourceUrl': info['descriptionurl']?.toString(),
          'language': _inferLanguage(rawTitle),
        });
      }
      return out;
    } catch (_) {
      return const [];
    } finally {
      client.close(force: true);
    }
  }

  static String _formatDuration(double seconds) {
    final total = seconds.round().clamp(1, 36000);
    final mins = total ~/ 60;
    final secs = total % 60;
    return '$mins:${secs.toString().padLeft(2, '0')}';
  }

  static String _inferLanguage(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('elix') || lower.contains('lsf') || lower.contains('french')) {
      return 'LSF';
    }
    if (lower.contains('asl') || lower.contains('american')) return 'ASL';
    if (lower.contains('bsl') || lower.contains('british')) return 'BSL';
    return 'LSM';
  }

  static const List<Map<String, Object?>> fallbackVideos = [
    {
      'title': 'Bonjour en langue des signes (Elix LSF)',
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/5/5e/Bonjour_Nm_1_1_1_-_Elix.webm',
      'thumbnailUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5e/Bonjour_Nm_1_1_1_-_Elix.webm/500px-Bonjour_Nm_1_1_1_-_Elix.webm.jpg',
      'duration': '0:03',
      'durationSeconds': 3,
      'language': 'LSF',
    },
    {
      'title': 'Alphabet en langue des signes (GSL)',
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/d/d8/Alphabets_-_Ghanaian_Sign_Language.webm',
      'thumbnailUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d8/Alphabets_-_Ghanaian_Sign_Language.webm/960px-Alphabets_-_Ghanaian_Sign_Language.webm.jpg',
      'duration': '0:51',
      'durationSeconds': 51,
      'language': 'ASL',
    },
    {
      'title': 'Alphabet dactylologique complet (TSL)',
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/d/d1/Alphabets_-_Tanzanian_Sign_Language_-_TSL.webm',
      'thumbnailUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d1/Alphabets_-_Tanzanian_Sign_Language_-_TSL.webm/960px-Alphabets_-_Tanzanian_Sign_Language_-_TSL.webm.jpg',
      'duration': '1:24',
      'durationSeconds': 84,
      'language': 'LSF',
    },
    {
      'title': 'Sécurité orages pour la communauté sourde',
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/e/ee/Lightning_Safety_for_the_Deaf_and_Hard_of_Hearing_Community.webm',
      'thumbnailUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ee/Lightning_Safety_for_the_Deaf_and_Hard_of_Hearing_Community.webm/960px-Lightning_Safety_for_the_Deaf_and_Hard_of_Hearing_Community.webm.jpg',
      'duration': '1:16',
      'durationSeconds': 76,
      'language': 'ASL',
    },
    {
      'title': 'Langue des signes espagnole — Mónica (Wikitongues)',
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/d/d4/WIKITONGUES-_M%C3%B3nica_signing_Spanish_Sign_Language.webm',
      'thumbnailUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d4/WIKITONGUES-_M%C3%B3nica_signing_Spanish_Sign_Language.webm/960px-WIKITONGUES-_M%C3%B3nica_signing_Spanish_Sign_Language.webm.jpg',
      'duration': '0:33',
      'durationSeconds': 33,
      'language': 'LSM',
    },
    {
      'title': 'Langue des signes néerlandaise — Sofie (Wikitongues)',
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/0/0e/WIKITONGUES-_Sofie_signing_Dutch_Sign_Language.webm',
      'thumbnailUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0e/WIKITONGUES-_Sofie_signing_Dutch_Sign_Language.webm/960px-WIKITONGUES-_Sofie_signing_Dutch_Sign_Language.webm.jpg',
      'duration': '1:00',
      'durationSeconds': 60,
      'language': 'LSF',
    },
  ];
}

final class _CacheEntry {
  const _CacheEntry(this.items, this.fetchedAt);
  final List<Map<String, Object?>> items;
  final DateTime fetchedAt;
}

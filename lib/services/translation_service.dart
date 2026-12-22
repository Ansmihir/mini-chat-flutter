import 'dart:convert';

import 'package:http/http.dart' as http;

/// Translates newly sent English messages into Telugu using the free,
/// key-less MyMemory API (CORS-friendly for Flutter Web / Chrome).
class TranslationService {
  TranslationService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  final Map<String, String> _cache = {};

  /// Returns a Telugu translation for [text], or `null` if offline, rate-limited,
  /// or unable to parse a valid translation response.
  Future<String?> translateToTelugu(String text) async {
    final normalized = text.trim();
    if (normalized.isEmpty) {
      return null;
    }

    final cached = _cache[normalized];
    if (cached != null) {
      return cached;
    }

    final uri = Uri.https('api.mymemory.translated.net', '/get', {
      'q': normalized,
      'langpair': 'en|te',
    });

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        return null;
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }

      if (decoded['quotaFinished'] == true) {
        return null;
      }

      final apiStatus = decoded['responseStatus']?.toString();
      if (apiStatus != '200') {
        return null;
      }

      final responseData = decoded['responseData'];
      if (responseData is! Map<String, dynamic>) {
        return null;
      }

      final rawTranslated = responseData['translatedText'];
      if (rawTranslated is! String) {
        return null;
      }

      final translated = _decodeBasicEntities(rawTranslated).trim();
      if (translated.isEmpty) {
        return null;
      }

      _cache[normalized] = translated;
      return translated;
    } catch (_) {
      return null;
    }
  }

  String _decodeBasicEntities(String input) {
    return input
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'");
  }

  void dispose() {
    _client.close();
  }
}

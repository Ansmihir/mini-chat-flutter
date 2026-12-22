import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mini_chat/services/translation_service.dart';

void main() {
  test('parses MyMemory Telugu translation and caches repeated text', () async {
    var callCount = 0;
    final mockClient = MockClient((request) async {
      callCount++;
      expect(request.url.host, 'api.mymemory.translated.net');
      expect(request.url.queryParameters['q'], 'Good evening');
      expect(request.url.queryParameters['langpair'], 'en|te');

      return http.Response.bytes(
        utf8.encode(
          jsonEncode({
            'responseStatus': 200,
            'quotaFinished': false,
            'responseData': {'translatedText': 'శుభ సాయంత్రం'},
          }),
        ),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final service = TranslationService(client: mockClient);
    addTearDown(service.dispose);

    expect(await service.translateToTelugu('Good evening'), 'శుభ సాయంత్రం');
    expect(await service.translateToTelugu('Good evening'), 'శుభ సాయంత్రం');
    expect(callCount, 1);
  });

  test(
    'returns null on HTTP errors, quota exhaustion, or empty input',
    () async {
      final quotaClient = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'responseStatus': 200,
            'quotaFinished': true,
            'responseData': {'translatedText': 'limit reached'},
          }),
          200,
        );
      });

      final quotaService = TranslationService(client: quotaClient);
      addTearDown(quotaService.dispose);

      expect(await quotaService.translateToTelugu('   '), isNull);
      expect(await quotaService.translateToTelugu('Hello'), isNull);

      final errorClient = MockClient((_) async => http.Response('error', 500));
      final errorService = TranslationService(client: errorClient);
      addTearDown(errorService.dispose);

      expect(await errorService.translateToTelugu('Hello'), isNull);
    },
  );
}

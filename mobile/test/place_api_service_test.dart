import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tasc_travel/services/place_api_service.dart';

void main() {
  test(
    'requests the agreed endpoint and preserves Vietnamese UTF-8 names',
    () async {
      final service = PlaceApiService(
        baseUri: Uri.parse('http://localhost:8080'),
        client: MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.path, '/api/places/getAllPlace');
          return http.Response.bytes(
            utf8.encode(
              jsonEncode([
                {
                  'id': 1,
                  'name': 'Hội An',
                  'imageUrl': '/images/hoi-an.jpg',
                  'rating': 4,
                },
              ]),
            ),
            200,
          );
        }),
      );
      addTearDown(service.close);

      final places = await service.getAllPlace();
      expect(places.single.name, 'Hội An');
      expect(places.single.rating, 4.0);
      expect(
        service.imageUrl(places.single),
        'http://localhost:8080/images/hoi-an.jpg',
      );
    },
  );

  test(
    'empty response remains empty instead of using mock destinations',
    () async {
      final service = PlaceApiService(
        client: MockClient((_) async => http.Response('[]', 200)),
      );
      addTearDown(service.close);
      expect(await service.getAllPlace(), isEmpty);
    },
  );

  for (final response in [
    http.Response('Server failure', 503),
    http.Response('{"places": []}', 200),
    http.Response('[{"id": "bad"}]', 200),
    http.Response('not json', 200),
  ]) {
    test(
      'converts HTTP ${response.statusCode} / invalid data to a user-facing error: ${response.body}',
      () async {
        final service = PlaceApiService(
          client: MockClient((_) async => response),
        );
        addTearDown(service.close);
        await expectLater(
          service.getAllPlace(),
          throwsA(isA<PlaceApiException>()),
        );
      },
    );
  }

  test('connection failure produces a retryable error', () async {
    final service = PlaceApiService(
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    addTearDown(service.close);
    await expectLater(service.getAllPlace(), throwsA(isA<PlaceApiException>()));
  });
}

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config/api_config.dart';
import '../models/place.dart';

class PlaceApiException implements Exception {
  const PlaceApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class PlaceApiService {
  PlaceApiService({http.Client? client, Uri? baseUri})
    : _client = client ?? http.Client(),
      _baseUri = baseUri ?? ApiConfig.baseUri;

  final http.Client _client;
  final Uri _baseUri;

  Future<List<Place>> getAllPlace() async {
    try {
      final response = await _client
          .get(
            _baseUri.resolve('/api/places/getAllPlace'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw const PlaceApiException(
          'We could not load destinations. Please try again.',
        );
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! List) {
        throw const FormatException('Expected a destination list.');
      }
      return decoded
          .map((item) {
            if (item is! Map<String, dynamic>) {
              throw const FormatException('Invalid destination.');
            }
            return Place.fromJson(item);
          })
          .toList(growable: false);
    } on TimeoutException {
      throw const PlaceApiException(
        'The connection took too long. Please try again.',
      );
    } on http.ClientException {
      throw const PlaceApiException(
        'Cannot connect. Check your connection and try again.',
      );
    } on FormatException {
      throw const PlaceApiException(
        'Destination data is unavailable. Please try again.',
      );
    }
  }

  String imageUrl(Place place) => _baseUri.resolve(place.imageUrl).toString();

  void close() => _client.close();
}

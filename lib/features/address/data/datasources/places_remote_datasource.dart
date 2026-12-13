import 'package:taksh_e_commerce/core/constants/api_constants.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/network/api_client.dart';
import 'package:taksh_e_commerce/features/address/domain/entities/location.dart';
import 'package:taksh_e_commerce/features/address/domain/entities/place_suggestion.dart';

/// Google Places type-ahead (autocomplete + details) for the address search.
///
/// The app never talks to Google and holds no Google Places key: it asks the Taksh
/// backend (`/places/autocomplete`, `/places/details`), which keeps the key in its
/// `.env` and calls Google. A failure (backend down, Places not configured, quota)
/// throws, and the map screen then falls back to the geocoding search as before.
class PlacesRemoteDataSource {
  final ApiClient? _clientOverride;

  PlacesRemoteDataSource({ApiClient? client}) : _clientOverride = client;

  ApiClient get _client => _clientOverride ?? getIt<ApiClient>();

  /// The backend decides whether Places is available; an unavailable answer is an
  /// error that the caller already handles by using the geocoding search.
  bool get isConfigured => true;

  Map<String, dynamic> _data(dynamic body) {
    if (body is! Map || body['success'] != true || body['data'] is! Map) {
      throw StateError('Places: unexpected response');
    }
    return Map<String, dynamic>.from(body['data'] as Map);
  }

  /// Suggestions for [query] (India), biased to a point when one is known.
  Future<List<PlaceSuggestion>> autocomplete(
    String query, {
    required String sessionToken,
    double? biasLatitude,
    double? biasLongitude,
  }) async {
    final response = await _client.get(
      ApiConstants.placesAutocomplete,
      queryParameters: {
        'q': query,
        if (sessionToken.isNotEmpty) 'session': sessionToken,
        if (biasLatitude != null && biasLongitude != null) ...{
          'lat': biasLatitude,
          'lng': biasLongitude,
        },
      },
    );
    final data = _data(response.data);
    return ((data['suggestions'] as List?) ?? const [])
        .whereType<Map>()
        .map((p) {
          final placeId = '${p['place_id'] ?? ''}';
          final main = '${p['main_text'] ?? ''}';
          return PlaceSuggestion(
            placeId: placeId,
            mainText: main,
            secondaryText: '${p['secondary_text'] ?? ''}',
          );
        })
        .where((s) => s.placeId.isNotEmpty && s.placeId != 'null')
        .toList();
  }

  /// Exact coordinates and address parts of a picked suggestion.
  Future<Location> details(
    PlaceSuggestion suggestion, {
    required String sessionToken,
  }) async {
    final response = await _client.get(
      ApiConstants.placesDetails,
      queryParameters: {
        'place_id': suggestion.placeId,
        if (sessionToken.isNotEmpty) 'session': sessionToken,
      },
    );
    final data = _data(response.data);
    final lat = (data['latitude'] as num).toDouble();
    final lng = (data['longitude'] as num).toDouble();

    String? part(String key) {
      final v = data[key];
      return v == null || '$v'.isEmpty ? null : '$v';
    }

    final formatted = '${data['formatted_address'] ?? ''}'.trim();
    final name = suggestion.mainText.trim();
    final address = formatted.isEmpty
        ? [name, suggestion.secondaryText].where((e) => e.isNotEmpty).join(', ')
        : (name.isNotEmpty && !formatted.toLowerCase().contains(name.toLowerCase())
            ? '$name, $formatted'
            : formatted);

    return Location(
      latitude: lat,
      longitude: lng,
      formattedAddress: address,
      street: part('street'),
      city: part('city'),
      state: part('state'),
      country: part('country'),
      postalCode: part('postal_code'),
    );
  }
}

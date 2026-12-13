import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:taksh_e_commerce/core/network/api_client.dart';
import 'package:taksh_e_commerce/features/address/data/datasources/places_remote_datasource.dart';
import 'package:taksh_e_commerce/features/address/domain/entities/place_suggestion.dart';

class _FakeClient extends Mock implements ApiClient {
  String? lastPath;
  Map<String, dynamic>? lastQuery;
  Object? body;
  Object? error;

  @override
  Future<Response> get(String path, {Map<String, dynamic>? queryParameters, Options? options}) async {
    lastPath = path;
    lastQuery = queryParameters;
    if (error != null) throw error!;
    return Response(requestOptions: RequestOptions(path: path), data: body, statusCode: 200);
  }
}

void main() {
  late _FakeClient client;
  late PlacesRemoteDataSource places;

  setUp(() {
    client = _FakeClient();
    places = PlacesRemoteDataSource(client: client);
  });

  test('autocomplete asks the backend (never Google) and maps the suggestions', () async {
    client.body = {
      'success': true,
      'data': {
        'suggestions': [
          {'place_id': 'p1', 'main_text': 'Alpha Mall', 'secondary_text': 'Ahmedabad'},
          {'place_id': '', 'main_text': 'no id', 'secondary_text': ''},
        ],
      },
    };

    final out = await places.autocomplete('alp', sessionToken: 'tok', biasLatitude: 23.0, biasLongitude: 72.5);

    expect(client.lastPath, '/places/autocomplete');
    expect(client.lastQuery, {'q': 'alp', 'session': 'tok', 'lat': 23.0, 'lng': 72.5});
    expect(client.lastQuery!.containsKey('key'), isFalse);
    expect(out, const [PlaceSuggestion(placeId: 'p1', mainText: 'Alpha Mall', secondaryText: 'Ahmedabad')]);
  });

  test('autocomplete leaves out the bias and an empty session', () async {
    client.body = {'success': true, 'data': {'suggestions': []}};

    expect(await places.autocomplete('alp', sessionToken: ''), isEmpty);
    expect(client.lastQuery, {'q': 'alp'});
  });

  test('details builds the Location and puts the picked name in front of the address', () async {
    client.body = {
      'success': true,
      'data': {
        'latitude': 23.03,
        'longitude': 72.5,
        'formatted_address': 'SG Highway, Ahmedabad 380015, India',
        'street': 'SG Highway',
        'city': 'Ahmedabad',
        'state': 'Gujarat',
        'country': 'India',
        'postal_code': '380015',
      },
    };

    final loc = await places.details(
      const PlaceSuggestion(placeId: 'p1', mainText: 'Alpha Mall', secondaryText: 'Ahmedabad'),
      sessionToken: 'tok',
    );

    expect(client.lastPath, '/places/details');
    expect(client.lastQuery, {'place_id': 'p1', 'session': 'tok'});
    expect(loc.latitude, 23.03);
    expect(loc.longitude, 72.5);
    expect(loc.formattedAddress, 'Alpha Mall, SG Highway, Ahmedabad 380015, India');
    expect(loc.city, 'Ahmedabad');
    expect(loc.postalCode, '380015');
  });

  test('details keeps missing parts null so the map can reverse-geocode them', () async {
    client.body = {
      'success': true,
      'data': {'latitude': 21.1, 'longitude': 72.8, 'formatted_address': '', 'city': null, 'postal_code': ''},
    };

    final loc = await places.details(
      const PlaceSuggestion(placeId: 'p1', mainText: 'Cafe', secondaryText: 'Surat'),
      sessionToken: '',
    );

    expect(loc.formattedAddress, 'Cafe, Surat');
    expect(loc.city, isNull);
    expect(loc.postalCode, isNull);
  });

  test('a backend failure or an odd body throws, so the screen falls back to geocoding', () async {
    client.error = DioException(requestOptions: RequestOptions(path: '/places/autocomplete'));
    expect(() => places.autocomplete('alp', sessionToken: 't'), throwsA(isA<DioException>()));

    client.error = null;
    client.body = {'success': false, 'message': 'Address search is not available right now.'};
    expect(() => places.autocomplete('alp', sessionToken: 't'), throwsA(isA<StateError>()));
    expect(
      () => places.details(const PlaceSuggestion(placeId: 'p', mainText: 'x'), sessionToken: 't'),
      throwsA(isA<StateError>()),
    );
  });
}

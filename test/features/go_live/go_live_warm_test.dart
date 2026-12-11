import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taksh_e_commerce/core/network/api_client.dart';
import 'package:taksh_e_commerce/core/utils/secure_store.dart';
import 'package:taksh_e_commerce/features/go_live/data/go_live_api.dart';

class _SecureStore extends Mock implements SecureStore {}

/// Answers Go Live requests from a table and records them.
class _FakeAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  final Map<String, dynamic> Function(RequestOptions) answer;

  _FakeAdapter(this.answer);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(answer(options)),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _ok(Map<String, dynamic> data) =>
    {'success': true, 'message': 'ok', 'data': data};

/// Listed cards ask their products' Go Live answers in one batch, so the "+" tap is answered
/// from the cache. Only "available" answers are kept; the others are asked at the tap.
void main() {
  late _FakeAdapter adapter;
  late GoLiveApi api;

  setUp(() {
    final store = _SecureStore();
    when(() => store.getToken()).thenAnswer((_) async => null);
    final client = ApiClient(baseUrl: 'https://example.test/api', secureStore: store);
    adapter = _FakeAdapter((o) {
      if (o.method == 'POST' && o.path == '/go-live/products') {
        return _ok({
          'pincode': '380001',
          'all_available': false,
          'lines': [
            {'product_id': 1, 'available': true, 'code': null, 'message': '', 'go_live_enforced': true, 'delivery_type': 'normal'},
            {'product_id': 2, 'available': false, 'code': 'vendor_not_selling_here', 'message': 'batch msg', 'go_live_enforced': true, 'delivery_type': 'normal'},
          ],
        });
      }
      final id = int.parse(o.path.split('/').last);
      return _ok({
        'product_id': id,
        'pincode': '380001',
        'available': false,
        'code': 'vendor_not_selling_here',
        'message': 'single msg',
        'go_live_enforced': true,
        'delivery_type': 'normal',
      });
    });
    client.dio.httpClientAdapter = adapter;
    api = GoLiveApi(client);
  });

  test('a single check finishes (it used to wait for itself forever)', () async {
    final answer = await api
        .checkProduct(7, pincode: '380001')
        .timeout(const Duration(seconds: 5));

    expect(answer.available, isFalse);
    expect(answer.message, 'single msg');

    // Asked again within the cache time: no second request.
    await api.checkProduct(7, pincode: '380001').timeout(const Duration(seconds: 5));
    expect(adapter.requests, hasLength(1));
  });

  test('a warmed available product is answered without a request', () async {
    await api.warmProducts([1, 2], pincode: '380001');
    expect(adapter.requests, hasLength(1));

    final answer = await api.checkProduct(1, pincode: '380001');

    expect(answer.available, isTrue);
    expect(answer.productId, 1);
    expect(answer.pincode, '380001');
    expect(adapter.requests, hasLength(1), reason: 'served from the cache');
  });

  test('a not available product is still asked on its own (same message as before)', () async {
    await api.warmProducts([1, 2], pincode: '380001');

    final answer = await api.checkProduct(2, pincode: '380001');

    expect(answer.available, isFalse);
    expect(answer.message, 'single msg');
    expect(adapter.requests, hasLength(2));
  });

  test('a tap during the batch waits for it instead of sending its own request', () async {
    final warming = api.warmProducts([1], pincode: '380001');
    final answer = await api.checkProduct(1, pincode: '380001');
    await warming;

    expect(answer.available, isTrue);
    expect(adapter.requests, hasLength(1));
  });

  test('another pincode is not answered from the warm cache', () async {
    await api.warmProducts([1], pincode: '380001');

    await api.checkProduct(1, pincode: '400001');

    expect(adapter.requests, hasLength(2));
  });

  test('products already answered are not asked again', () async {
    await api.warmProducts([1], pincode: '380001');
    await api.warmProducts([1], pincode: '380001');

    expect(adapter.requests, hasLength(1));
  });
}

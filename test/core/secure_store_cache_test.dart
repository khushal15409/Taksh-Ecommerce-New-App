import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taksh_e_commerce/core/utils/secure_store.dart';

class _Storage extends Mock implements FlutterSecureStorage {}

/// The token is read from the keystore once and then served from memory (every API request
/// reads it); saving or clearing it updates that copy.
void main() {
  late _Storage storage;
  late SecureStoreImpl store;

  setUp(() {
    SecureStoreImpl.resetMemoryForTesting();
    storage = _Storage();
    store = SecureStoreImpl(storage: storage);
    when(() => storage.read(key: any(named: 'key'))).thenAnswer((_) async => 'abc');
    when(() => storage.write(key: any(named: 'key'), value: any(named: 'value')))
        .thenAnswer((_) async {});
    when(() => storage.delete(key: any(named: 'key'))).thenAnswer((_) async {});
  });

  test('reads the keystore once', () async {
    expect(await store.getToken(), 'abc');
    expect(await store.getToken(), 'abc');
    expect(await SecureStoreImpl(storage: storage).getToken(), 'abc');
    verify(() => storage.read(key: 'auth_token')).called(1);
  });

  test('save and clear update the copy', () async {
    await store.saveToken('new');
    expect(await store.getToken(), 'new');
    await store.clearToken();
    expect(await store.getToken(), isNull);
    verifyNever(() => storage.read(key: 'auth_token'));
  });

  test('a failed read is not remembered', () async {
    var calls = 0;
    when(() => storage.read(key: any(named: 'key'))).thenAnswer((_) async {
      calls++;
      if (calls == 1) throw Exception('keystore');
      return 'abc';
    });

    await expectLater(store.getToken(), throwsException);
    expect(await store.getToken(), 'abc');
  });

  test('guest token is kept apart from the auth token', () async {
    await store.saveGuestToken('guest');
    expect(await store.getGuestToken(), 'guest');
    expect(await store.getToken(), 'abc');
  });
}

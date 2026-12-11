import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taksh_e_commerce/features/address/domain/entities/address.dart';
import 'package:taksh_e_commerce/features/address/domain/entities/address_type.dart';
import 'package:taksh_e_commerce/features/address/domain/entities/location.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_bloc.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_event.dart';
import 'package:taksh_e_commerce/features/address/presentation/bloc/address_state.dart';
import 'package:taksh_e_commerce/features/auth/domain/entities/user.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_event.dart';
import 'package:taksh_e_commerce/features/auth/presentation/bloc/auth_state.dart';
import 'package:taksh_e_commerce/features/common_home/domain/entities/common_catalog.dart';
import 'package:taksh_e_commerce/features/common_home/presentation/catalog_location.dart';
import 'package:taksh_e_commerce/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:taksh_e_commerce/features/splash/presentation/cubit/splash_state.dart';

class _MockAuth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockAddress extends MockBloc<AddressEvent, AddressState> implements AddressBloc {}

class _MockSplash extends MockCubit<SplashState> implements SplashCubit {}

Address _address(String id, double lat, double lng, String pin) => Address(
      id: id,
      userId: '1',
      type: AddressType.home,
      recipientName: 'A',
      recipientPhone: '9999999999',
      location: Location(latitude: lat, longitude: lng, city: 'City', postalCode: pin),
      addressLine1: 'Line 1',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

void main() {
  late _MockAuth auth;
  late _MockAddress addresses;
  late _MockSplash splash;
  late StreamController<AddressState> addressStream;

  setUpAll(() => registerFallbackValue(const LoadAddressesEvent()));

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    auth = _MockAuth();
    addresses = _MockAddress();
    splash = _MockSplash();
    addressStream = StreamController<AddressState>.broadcast();
    when(() => auth.state).thenReturn(const Authenticated(User(id: 1, mobile: '9999999999', isVerified: true)));
    when(() => auth.stream).thenAnswer((_) => const Stream.empty());
    when(() => splash.state).thenReturn(const SplashInitial());
    when(() => splash.stream).thenAnswer((_) => const Stream.empty());
    when(() => splash.currentLocation).thenReturn(null);
    when(() => splash.hasLocationPermission).thenReturn(false);
    when(() => addresses.stream).thenAnswer((_) => addressStream.stream);
  });

  tearDown(() => addressStream.close());

  Future<List<CatalogLocation>> pump(WidgetTester tester) async {
    final seen = <CatalogLocation>[];
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<AddressBloc>.value(value: addresses),
        BlocProvider<SplashCubit>.value(value: splash),
      ],
      child: CatalogLocationListener(onChanged: seen.add, child: const SizedBox()),
    ));
    await tester.pump();
    return seen;
  }

  testWidgets('waits while the addresses load, then gives the selected one', (tester) async {
    when(() => addresses.state).thenReturn(const AddressLoading());
    final seen = await pump(tester);
    expect(seen, isEmpty);

    final surat = _address('1', 21.17, 72.83, '395003');
    final loaded = AddressesLoaded(addresses: [surat], selectedAddress: surat);
    when(() => addresses.state).thenReturn(loaded);
    addressStream.add(loaded);
    await tester.pump();

    expect(seen.last, const CatalogLocation(latitude: 21.17, longitude: 72.83, pincode: '395003'));
  });

  testWidgets('another selected address gives the new place', (tester) async {
    final surat = _address('1', 21.17, 72.83, '395003');
    final ahmedabad = _address('2', 23.03, 72.58, '380015');
    when(() => addresses.state).thenReturn(AddressesLoaded(addresses: [surat, ahmedabad], selectedAddress: surat));
    final seen = await pump(tester);
    expect(seen.last.pincode, '395003');

    final next = AddressesLoaded(addresses: [surat, ahmedabad], selectedAddress: ahmedabad);
    when(() => addresses.state).thenReturn(next);
    addressStream.add(next);
    await tester.pump();

    expect(seen.last, const CatalogLocation(latitude: 23.03, longitude: 72.58, pincode: '380015'));
  });

  testWidgets('asks for the addresses when nobody did yet', (tester) async {
    when(() => addresses.state).thenReturn(const AddressInitial());
    final seen = await pump(tester);
    expect(seen, isEmpty);
    verify(() => addresses.add(const LoadAddressesEvent())).called(1);
  });

  testWidgets('works on a screen without the location blocs', (tester) async {
    final seen = <CatalogLocation>[];
    await tester.pumpWidget(CatalogLocationListener(onChanged: seen.add, child: const SizedBox()));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(seen, isEmpty);
  });
}

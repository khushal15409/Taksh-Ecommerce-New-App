import 'package:flutter_test/flutter_test.dart';
import 'package:taksh_e_commerce/features/go_live/domain/go_live_models.dart';

void main() {
  group('GoLiveAnswer', () {
    test('reads the fields of one verdict', () {
      final a = GoLiveAnswer.fromJson({
        'product_id': 12,
        'pincode': '380002',
        'available': false,
        'code': 'vendor_not_selling_here',
        'message': 'This shop does not sell at 380002.',
        'go_live_enforced': true,
        'delivery_type': 'normal',
      });
      expect(a.available, false);
      expect(a.productId, 12);
      expect(a.isLocationProblem, true);
      expect(a.goLiveEnforced, true);
    });

    test('an unreadable `available` is NOT available', () {
      expect(GoLiveAnswer.fromJson({}).available, false);
      expect(GoLiveAnswer.fromJson({'available': 'maybe'}).available, false);
    });

    test('"product_unavailable" is not a location problem', () {
      final a = GoLiveAnswer.fromJson({'available': false, 'code': 'product_unavailable'});
      expect(a.isLocationProblem, false);
    });
  });

  group('PincodeStatus', () {
    test('Standard and Quick are separate and use `available`, not `live`', () {
      final s = PincodeStatus.fromJson({
        'pincode': '380001',
        'standard': {'live': false, 'available': true, 'message': 'ok', 'delivery_type': 'normal'},
        'quick': {'live': true, 'available': false, 'code': 'pincode_not_live', 'delivery_type': '30_min'},
      });
      expect(s.standard.available, true);
      expect(s.quick.available, false);
      expect(s.quick.isQuick, true);
    });
  });

  group('GoLiveLines', () {
    final json = {
      'pincode': '380001',
      'all_available': false,
      'lines': [
        {'product_variant_id': 21, 'product_id': 12, 'available': true, 'cart_item_id': 5},
        {'product_variant_id': 22, 'product_id': 13, 'available': false, 'code': 'product_unavailable', 'cart_item_id': 6},
      ],
    };

    test('maps answers to the right variant / product / cart item', () {
      final l = GoLiveLines.fromJson(json);
      expect(l.forVariant(21)!.available, true);
      expect(l.forVariant(22)!.available, false);
      expect(l.forProduct(13)!.cartItemId, 6);
      expect(l.forCartItem(5)!.variantId, 21);
      expect(l.unavailable.length, 1);
    });

    test('partial availability blocks checkout', () {
      expect(GoLiveLines.fromJson(json).blocksCheckout, true);
    });

    test('an empty list is an empty cart, not "something is available"', () {
      final l = GoLiveLines.fromJson({'all_available': true, 'lines': []});
      expect(l.isEmpty, true);
      expect(l.blocksCheckout, false);
    });

    test('a line that is unavailable blocks even when all_available is wrong', () {
      final l = GoLiveLines.fromJson({
        'all_available': true,
        'lines': [
          {'available': false},
        ],
      });
      expect(l.blocksCheckout, true);
    });

    test('an older backend (not deployed) never blocks', () {
      expect(const GoLiveLines.notDeployed().blocksCheckout, false);
      expect(const GoLiveAnswer.notDeployed().available, true);
    });
  });

  group('GoLivePincodePage', () {
    test('handles a null area, pagination and an empty list', () {
      final p = GoLivePincodePage.fromJson({
        'go_live_enforced': true,
        'delivery_type': 'normal',
        'pincodes': [
          {'pincode': '380001', 'area': 'Navrangpura'},
          {'pincode': '380002', 'area': null},
        ],
        'pagination': {'current_page': 1, 'last_page': 2, 'per_page': 20, 'total': 21},
      });
      expect(p.pincodes.length, 2);
      expect(p.pincodes[1].area, isNull);
      expect(p.hasMore, true);

      final empty = GoLivePincodePage.fromJson({'pincodes': []});
      expect(empty.pincodes, isEmpty);
      expect(empty.hasMore, false);
      expect(empty.goLiveEnforced, false);
    });
  });
}

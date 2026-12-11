import 'package:flutter_test/flutter_test.dart';
import 'package:taksh_e_commerce/features/shops/data/shops_api.dart';

void main() {
  test('shop details read the About block', () {
    final shop = Shop.fromJson({
      'id': 3,
      'name': 'Fresh Mart',
      'phone': '9876543210',
      'about': {
        'business_name': 'Fresh Mart Retail Pvt Ltd',
        'owner_name': 'Ramesh Patel',
        'city': 'Surat',
        'state': 'Gujarat',
        'pincode': '395003',
        'categories': ['Grocery', ' ', 'Snacks'],
        'gst_number': '24ABCDE1234F1Z5',
        'fssai_number': '10720012000123',
        'verified': true,
        'member_since': '2026-03-15',
      },
    });

    final about = shop.about!;
    expect(about.businessName, 'Fresh Mart Retail Pvt Ltd');
    expect(about.ownerName, 'Ramesh Patel');
    expect(about.area, 'Surat, Gujarat - 395003');
    expect(about.categories, ['Grocery', 'Snacks']);
    expect(about.gstNumber, '24ABCDE1234F1Z5');
    expect(about.fssaiNumber, '10720012000123');
    expect(about.verified, isTrue);
    expect(about.memberSince, DateTime(2026, 3, 15));
  });

  test('list cards and older servers have no About block', () {
    final shop = Shop.fromJson({'id': 3, 'name': 'Fresh Mart'});
    expect(shop.about, isNull);
  });

  test('area works with only some of its parts', () {
    expect(const ShopAbout(city: 'Surat').area, 'Surat');
    expect(const ShopAbout(pincode: '395003').area, '395003');
    expect(const ShopAbout().area, isNull);
  });
}

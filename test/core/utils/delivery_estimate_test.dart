import 'package:flutter_test/flutter_test.dart';
import 'package:taksh_e_commerce/core/utils/delivery_estimate.dart';

void main() {
  // IST = UTC+5:30, so 12:00 UTC is 17:30 IST and 12:30 UTC is 18:00 IST.
  test('before 6 PM IST: tomorrow to the day after', () {
    final e = DeliveryEstimate.compute(now: DateTime.utc(2026, 12, 1, 12, 0));
    expect(e.afterCutoff, false);
    expect(e.earliest, DateTime.utc(2026, 12, 2));
    expect(e.latest, DateTime.utc(2026, 12, 3));
  });

  test('from 6 PM IST: one day later', () {
    final e = DeliveryEstimate.compute(now: DateTime.utc(2026, 12, 1, 12, 30));
    expect(e.afterCutoff, true);
    expect(e.earliest, DateTime.utc(2026, 12, 3));
    expect(e.latest, DateTime.utc(2026, 12, 4));
  });

  test('the Indian date is used, not the UTC one', () {
    // 20:00 UTC on 31 Dec is already 1:30 IST on 1 Jan.
    final e = DeliveryEstimate.compute(now: DateTime.utc(2026, 12, 31, 20, 0));
    expect(e.earliest, DateTime.utc(2027, 1, 2));
  });
}

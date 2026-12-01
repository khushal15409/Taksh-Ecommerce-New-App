import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// When will a Standard order arrive? Worked out from the time it is viewed or
/// placed, in Indian time (the shop's day), not the phone's time zone.
///
/// * before the cut-off (6 PM): tomorrow or the day after
/// * at or after the cut-off:   the day after tomorrow, or the one after that
class DeliveryEstimate {
  /// Orders seen at or after this hour (IST, 24h) count as tomorrow's orders.
  static const int cutoffHour = 18;

  /// Days after the order day for the earliest and the latest arrival.
  static const int minDays = 1;
  static const int maxDays = 2;

  final DateTime earliest;
  final DateTime latest;
  final bool afterCutoff;

  const DeliveryEstimate._(this.earliest, this.latest, this.afterCutoff);

  /// [now] is only for tests; it is read as an instant and shown in IST.
  factory DeliveryEstimate.compute({DateTime? now}) {
    final ist = (now ?? DateTime.now())
        .toUtc()
        .add(const Duration(hours: 5, minutes: 30));
    final after = ist.hour >= cutoffHour;
    final today = DateTime.utc(ist.year, ist.month, ist.day);
    final shift = after ? 1 : 0;
    return DeliveryEstimate._(
      today.add(Duration(days: minDays + shift)),
      today.add(Duration(days: maxDays + shift)),
      after,
    );
  }

  /// "Tomorrow", "Day after tomorrow" or "Wed, 3 Dec".
  String label(DateTime day, DateTime today) {
    final diff = day.difference(today).inDays;
    if (diff == 1) return 'Tomorrow';
    return DateFormat('EEE, d MMM').format(day);
  }

  /// e.g. "Tomorrow – Wed, 3 Dec" or "Wed, 3 Dec – Thu, 4 Dec".
  String get rangeText {
    final ist = DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30));
    final today = DateTime.utc(ist.year, ist.month, ist.day);
    return '${label(earliest, today)} – ${DateFormat('EEE, d MMM').format(latest)}';
  }
}

/// Delivery day card for Standard delivery. Quick (30 min) products do not use it.
class DeliveryEstimateBanner extends StatelessWidget {
  /// Smaller one-line version for the cart and the order review.
  final bool compact;
  const DeliveryEstimateBanner({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final e = DeliveryEstimate.compute();
    const green = Color(0xFF1B5E20);
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: compact ? 6 : 0, bottom: compact ? 2 : 0),
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: compact ? 7 : 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFA5D6A7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.local_shipping_rounded, size: 18, color: green),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Estimated delivery',
                  style: TextStyle(fontSize: 11, color: Colors.black54),
                ),
                const SizedBox(height: 2),
                Text(
                  e.rangeText,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: green,
                  ),
                ),
                if (!compact) ...[
                  const SizedBox(height: 2),
                  Text(
                    e.afterCutoff
                        ? 'Ordered after 6 PM, so it ships the next day.'
                        : 'Order before 6 PM for the fastest delivery.',
                    style: const TextStyle(fontSize: 10.5, color: Colors.black54),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

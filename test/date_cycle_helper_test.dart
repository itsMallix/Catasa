import 'package:flutter_catasa/core/utils/date_cycle_helper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DateCycleHelper', () {
    test('dailyKey pads year, month, and day accurately', () {
      expect(DateCycleHelper.dailyKey(DateTime(2026, 2, 5, 23, 59)), '2026-02-05');
      expect(DateCycleHelper.dailyKey(DateTime(2026, 12, 21, 0, 0)), '2026-12-21');
    });

    test('clamps payday day 31 safely in February (non-leap and leap year)', () {
      // Non-leap year Feb 2026 (28 days)
      final nonLeap = DateCycleHelper.monthlyCycle(
        DateTime(2026, 2, 28),
        paydayDay: 31,
      );
      expect(nonLeap.start, DateTime(2026, 2, 28));
      expect(nonLeap.end.year, 2026);
      expect(nonLeap.end.month, 3);
      expect(nonLeap.end.day, 30);

      // Leap year Feb 2024 (29 days)
      final leap = DateCycleHelper.monthlyCycle(
        DateTime(2024, 2, 29),
        paydayDay: 31,
      );
      expect(leap.start, DateTime(2024, 2, 29));
      expect(leap.end.month, 3);
      expect(leap.end.day, 30);
    });

    test('payday 25 spans from previous month 25th to current month 24th', () {
      final cycle = DateCycleHelper.monthlyCycle(
        DateTime(2026, 12, 21),
        paydayDay: 25,
      );
      expect(cycle.start, DateTime(2026, 11, 25));
      expect(cycle.end.year, 2026);
      expect(cycle.end.month, 12);
      expect(cycle.end.day, 24);
      expect(cycle.key, '2026-11');
    });

    test('payday 25 rolls cleanly across year boundary (Dec 26 -> Jan 24)', () {
      final cycle = DateCycleHelper.monthlyCycle(
        DateTime(2027, 1, 10),
        paydayDay: 25,
      );
      expect(cycle.start, DateTime(2026, 12, 25));
      expect(cycle.end.year, 2027);
      expect(cycle.end.month, 1);
      expect(cycle.end.day, 24);
      expect(cycle.key, '2026-12');
    });

    test('weekly cycle aligns to configured weekStartDay', () {
      // Dec 21, 2026 is a Monday
      final startMon = DateCycleHelper.startOfWeek(
        DateTime(2026, 12, 23),
        weekStartDay: DateTime.monday,
      );
      expect(startMon, DateTime(2026, 12, 21));

      final startSun = DateCycleHelper.startOfWeek(
        DateTime(2026, 12, 23),
        weekStartDay: DateTime.sunday,
      );
      expect(startSun, DateTime(2026, 12, 20));
    });
  });
}

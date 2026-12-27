import 'package:flutter_test/flutter_test.dart';
import 'package:kira/core/services/hijri_date.dart';

void main() {
  tearDown(() => HijriDate.adjust = 0);

  test('events of a year fall on their Hijri days, in order', () {
    for (final adjust in [-1, 0, 1]) {
      HijriDate.adjust = adjust;
      final events = HijriDate.events(DateTime(2026, 12, 27), DateTime(2027, 12, 31));
      expect({for (final (_, e) in events) e}, HijriEvent.values.toSet());
      for (final (i, (day, e)) in events.indexed) {
        final h = HijriDate.fromGregorian(day);
        expect((h.month, h.day), (e.month, e.day));
        if (i > 0) expect(day.isAfter(events[i - 1].$1), isTrue);
      }
    }
  });

  test('both ends of the span count', () {
    final day = HijriDate.monthOf(1448, 9).$1;
    expect(HijriDate.events(day, day), [(day, HijriEvent.ramadan)]);
  });
}

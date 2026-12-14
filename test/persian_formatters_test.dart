import 'package:flutter_test/flutter_test.dart';
import 'package:atmos/core/utils/persian_formatters.dart';

void main() {
  group('PersianDigits', () {
    test('formats integers with Persian digits and a proper minus', () {
      expect(PersianDigits.from(1234), '۱۲۳۴');
      expect(PersianDigits.from(-5), '−۵');
      expect(PersianDigits.two(5), '۰۵');
    });

    test('formats weather values and missing values', () {
      expect(PersianDigits.temperature(-3.4), '−۳°');
      expect(PersianDigits.temperature(12.6), '۱۳°');
      expect(PersianDigits.temperature(null), '—');
      expect(PersianDigits.percent(58), '۵۸٪');
      expect(PersianDigits.wind(3.5), '۳٫۵ km/h');
      expect(PersianDigits.uv(2.7), '۲٫۷');
      expect(PersianDigits.uv(null), '—');
      expect(PersianDigits.distance(48260), '۴۸٫۳ km');
      expect(PersianDigits.distance(850), '۸۵۰ m');
      expect(PersianDigits.pressure(1017.4), '۱۰۱۷ hPa');
      expect(PersianDigits.distance(null), '—');
      expect(PersianDigits.clock(DateTime(2026, 12, 13, 17, 5)), '۱۷:۰۵');
    });
  });

  group('JalaliDate', () {
    test('converts Gregorian dates to Solar Hijri', () {
      final date = JalaliDate.fromGregorian(DateTime(2026, 3, 21));
      expect(date.year, 1405);
      expect(date.month, 1);
      expect(date.day, 1);
      expect(date.format(withYear: true), '۱ فروردین ۱۴۰۵');
    });

    test('weekday index starts at Saturday', () {
      expect(JalaliDate.weekdayIndex(DateTime(2026, 12, 12)), 0);
      expect(JalaliDate.weekdayIndex(DateTime(2026, 12, 13)), 1);
      expect(JalaliDate.weekdayNames[1], 'یکشنبه');
    });
  });
}

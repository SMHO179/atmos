abstract final class PersianDigits {
  static const String _digits = '۰۱۲۳۴۵۶۷۸۹';
  static const String _decimalSeparator = '٫';

  static String from(int value) {
    final sign = value < 0 ? '−' : '';
    return '$sign${value.abs().toString().replaceAllMapped(RegExp(r'[0-9]'), (match) => _digits[int.parse(match.group(0)!)])}';
  }

  static String two(int value) => from(value).padLeft(2, _digits[0]);

  static String decimal(double value, {int fractionDigits = 1}) {
    return value
        .toStringAsFixed(fractionDigits)
        .replaceAll('.', _decimalSeparator)
        .replaceAllMapped(
          RegExp(r'[0-9]'),
          (match) => _digits[int.parse(match.group(0)!)],
        );
  }

  static String temperature(num? value) {
    if (value == null || !value.isFinite) return '—';
    return '${from(value.round())}°';
  }

  static String percent(num? value) {
    if (value == null || !value.isFinite) return '—';
    return '${from(value.round())}٪';
  }

  static String uv(double? value) {
    if (value == null || !value.isFinite || value < 0) return '—';
    return decimal(value, fractionDigits: value < 10 ? 1 : 0);
  }

  static String wind(double? value) {
    if (value == null || !value.isFinite || value < 0) return '—';
    return '${decimal(value)} km/h';
  }

  static String distance(double? meters) {
    if (meters == null || !meters.isFinite || meters < 0) return '—';
    if (meters >= 1000) return '${decimal(meters / 1000)} km';
    return '${from(meters.round())} m';
  }

  static String pressure(double? hPa) {
    if (hPa == null || !hPa.isFinite || hPa < 0) return '—';
    return '${from(hPa.round())} hPa';
  }

  static String clock(DateTime time) => '${two(time.hour)}:${two(time.minute)}';
}

class JalaliDate {
  const JalaliDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  static const List<String> monthNames = <String>[
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  static const List<String> weekdayNames = <String>[
    'شنبه',
    'یکشنبه',
    'دوشنبه',
    'سهشنبه',
    'چهارشنبه',
    'پنجشنبه',
    'جمعه',
  ];

  static int weekdayIndex(DateTime date) => (date.weekday + 1) % 7;

  static JalaliDate fromGregorian(DateTime date) =>
      _dayToJalali(_gregorianToDay(date.year, date.month, date.day));

  String format({bool withYear = false}) {
    final dayText = PersianDigits.from(day);
    if (!withYear) return '$dayText ${monthNames[month - 1]}';
    return '$dayText ${monthNames[month - 1]} ${PersianDigits.from(year)}';
  }

  static const List<int> _breaks = <int>[
    -61,
    9,
    38,
    199,
    426,
    686,
    756,
    818,
    1111,
    1181,
    1210,
    1635,
    2060,
    2097,
    2192,
    2262,
    2324,
    2394,
    2456,
    3178,
  ];

  static int _div(int a, int b) => (a / b).truncate();
  static int _mod(int a, int b) => a - _div(a, b) * b;

  static _JalCalCore _jalCalCore(int jy) {
    var leapJ = -14;
    var jp = _breaks[0];
    var jm = 0;
    var jump = 0;

    for (var i = 1; i < _breaks.length; i++) {
      jm = _breaks[i];
      jump = jm - jp;
      if (jy < jm) break;
      leapJ += _div(jump, 33) * 8 + _div(_mod(jump, 33), 4);
      jp = jm;
    }

    final n = jy - jp;
    leapJ += _div(n, 33) * 8 + _div(_mod(n, 33) + 3, 4);
    if (_mod(jump, 33) == 4 && jump - n == 4) leapJ += 1;

    final gy = jy + 621;
    final leapG = _div(gy, 4) - _div((_div(gy, 100) + 1) * 3, 4) - 150;
    final march = 20 + leapJ - leapG;
    return _JalCalCore(gy, march, _leapFromCycle(jump, n));
  }

  static int _leapFromCycle(int jump, int n) {
    var adjusted = n;
    if (jump - n < 6) {
      adjusted = n - jump + _div(jump + 4, 33) * 33;
    }
    var leap = _mod(_mod(adjusted + 1, 33) - 1, 4);
    if (leap == -1) leap = 4;
    return leap;
  }

  static int _gregorianToDay(int gy, int gm, int gd) {
    var d =
        _div((gy + _div(gm - 8, 6) + 100100) * 1461, 4) +
        _div(153 * _mod(gm + 9, 12) + 2, 5) +
        gd -
        34840408;
    d -= _div(_div(gy + 100100 + _div(gm - 8, 6), 100) * 3, 4) - 752;
    return d;
  }

  static (int, int, int) _dayToGregorian(int jdn) {
    var j = 4 * jdn + 139361631;
    j += _div(_div(4 * jdn + 183187720, 146097) * 3, 4) * 4 - 3908;
    final i = _div(_mod(j, 1461), 4) * 5 + 308;
    final gd = _div(_mod(i, 153), 5) + 1;
    final gm = _mod(_div(i, 153), 12) + 1;
    final gy = _div(j, 1461) - 100100 + _div(8 - gm, 6);
    return (gy, gm, gd);
  }

  static JalaliDate _dayToJalali(int jdn) {
    final gregorian = _dayToGregorian(jdn);
    var jy = gregorian.$1 - 621;
    final core = _jalCalCore(jy);
    final firstDay = _gregorianToDay(core.gy, 3, core.march);
    var k = jdn - firstDay;

    if (k >= 0) {
      if (k <= 185) {
        return JalaliDate(jy, 1 + _div(k, 31), _mod(k, 31) + 1);
      }
      k -= 186;
    } else {
      jy -= 1;
      k += 179;
      if (core.leap == 1) k += 1;
    }
    return JalaliDate(jy, 7 + _div(k, 30), _mod(k, 30) + 1);
  }
}

class _JalCalCore {
  const _JalCalCore(this.gy, this.march, this.leap);

  final int gy;
  final int march;
  final int leap;
}

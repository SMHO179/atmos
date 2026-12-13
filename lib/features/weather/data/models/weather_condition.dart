/// دستهبندی بصری وضعیت هوا؛ برای انتخاب آیکون در لایهٔ نمایش.
enum WeatherVisual {
  clear,
  partlyCloudy,
  cloudy,
  fog,
  drizzle,
  rain,
  snow,
  showers,
  thunderstorm,
  unknown,
}

/// ترجمهٔ کدهای WMO Open-Meteo به متن فارسی.
class WeatherCondition {
  const WeatherCondition(this.label, this.visual);

  final String label;
  final WeatherVisual visual;

  static const WeatherCondition unknown = WeatherCondition(
    'وضعیت نامشخص',
    WeatherVisual.unknown,
  );

  static WeatherCondition fromCode(int? code) {
    return switch (code) {
      0 => const WeatherCondition('آسمان صاف', WeatherVisual.clear),
      1 => const WeatherCondition('عمدتاً صاف', WeatherVisual.partlyCloudy),
      2 => const WeatherCondition('نیمهابری', WeatherVisual.partlyCloudy),
      3 => const WeatherCondition('ابری', WeatherVisual.cloudy),
      45 => const WeatherCondition('مهآلود', WeatherVisual.fog),
      48 => const WeatherCondition('مه یخزده', WeatherVisual.fog),
      51 => const WeatherCondition('نمنم باران', WeatherVisual.drizzle),
      53 => const WeatherCondition('نمنم باران', WeatherVisual.drizzle),
      55 => const WeatherCondition('نمنم باران شدید', WeatherVisual.drizzle),
      56 => const WeatherCondition('باران یخزده', WeatherVisual.drizzle),
      57 => const WeatherCondition('باران یخزده شدید', WeatherVisual.drizzle),
      61 => const WeatherCondition('باران سبک', WeatherVisual.rain),
      63 => const WeatherCondition('باران متوسط', WeatherVisual.rain),
      65 => const WeatherCondition('باران شدید', WeatherVisual.rain),
      66 => const WeatherCondition('باران یخزده', WeatherVisual.rain),
      67 => const WeatherCondition('باران یخزده شدید', WeatherVisual.rain),
      71 => const WeatherCondition('برف سبک', WeatherVisual.snow),
      73 => const WeatherCondition('برف متوسط', WeatherVisual.snow),
      75 => const WeatherCondition('برف شدید', WeatherVisual.snow),
      77 => const WeatherCondition('دانههای برف', WeatherVisual.snow),
      80 => const WeatherCondition('رگبار سبک', WeatherVisual.showers),
      81 => const WeatherCondition('رگبار متوسط', WeatherVisual.showers),
      82 => const WeatherCondition('رگبار شدید', WeatherVisual.showers),
      85 => const WeatherCondition('رگبار برف', WeatherVisual.snow),
      86 => const WeatherCondition('رگبار برف شدید', WeatherVisual.snow),
      95 => const WeatherCondition('رعد و برق', WeatherVisual.thunderstorm),
      96 => const WeatherCondition(
        'رعد و برق همراه تگرگ',
        WeatherVisual.thunderstorm,
      ),
      99 => const WeatherCondition(
        'رعد و برق شدید همراه تگرگ',
        WeatherVisual.thunderstorm,
      ),
      _ => unknown,
    };
  }
}

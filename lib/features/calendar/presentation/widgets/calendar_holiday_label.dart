import 'package:lunar/lunar.dart';

enum CalendarHolidayLabelKind { festival, restDay, makeUpWorkday }

class CalendarHolidayLabel {
  const CalendarHolidayLabel(this.text, this.kind);

  final String text;
  final CalendarHolidayLabelKind kind;

  // The lunar package recomputes solar terms on every lookup (~10ms for a
  // 42-day month grid even when warm), and the answer depends only on the
  // date, so labels are memoized for the grid's repeated rebuilds.
  static final _cache = <(int, String), CalendarHolidayLabel?>{};
  static const _cacheLimit = 512;

  static CalendarHolidayLabel? resolve({
    required DateTime date,
    required String localeTag,
  }) {
    final key = (date.year * 10000 + date.month * 100 + date.day, localeTag);
    if (_cache.containsKey(key)) return _cache[key];
    if (_cache.length >= _cacheLimit) _cache.clear();
    return _cache[key] = _resolve(date: date, localeTag: localeTag);
  }

  static CalendarHolidayLabel? _resolve({
    required DateTime date,
    required String localeTag,
  }) {
    final normalizedTag = localeTag.replaceAll('_', '-').toLowerCase();
    final parts = normalizedTag.split('-');
    final languageCode = parts.isNotEmpty ? parts.first : '';
    final countryCode = parts.length >= 2 ? parts.last : '';

    if (languageCode == 'zh') {
      return _zhCn(date);
    }

    if (languageCode == 'en' && (countryCode.isEmpty || countryCode == 'us')) {
      return _enUs(date);
    }

    return null;
  }

  static CalendarHolidayLabel? _zhCn(DateTime date) {
    final holiday = HolidayUtil.getHolidayByYmd(
      date.year,
      date.month,
      date.day,
    );
    if (holiday != null) {
      if (holiday.isWork()) {
        return const CalendarHolidayLabel(
          '班',
          CalendarHolidayLabelKind.makeUpWorkday,
        );
      }

      if (holiday.getTarget() == _formatDate(date)) {
        return CalendarHolidayLabel(
          _shortenHolidayName(holiday.getName()),
          CalendarHolidayLabelKind.festival,
        );
      }

      return const CalendarHolidayLabel(
        '休',
        CalendarHolidayLabelKind.restDay,
      );
    }

    final solarFestivals =
        Solar.fromYmd(date.year, date.month, date.day).getFestivals();
    if (solarFestivals.isNotEmpty) {
      return CalendarHolidayLabel(
        _shortenHolidayName(solarFestivals.first),
        CalendarHolidayLabelKind.festival,
      );
    }

    final lunarFestivals = Lunar.fromDate(date).getFestivals();
    if (lunarFestivals.isNotEmpty) {
      return CalendarHolidayLabel(
        _shortenHolidayName(lunarFestivals.first),
        CalendarHolidayLabelKind.festival,
      );
    }

    return null;
  }

  static CalendarHolidayLabel? _enUs(DateTime date) {
    final text = switch ((date.month, date.day)) {
      (1, 1) => 'New Year',
      (7, 4) => 'Independence',
      (11, 11) => 'Veterans',
      (12, 25) => 'Christmas',
      _ => null,
    };
    return text == null
        ? null
        : CalendarHolidayLabel(text, CalendarHolidayLabelKind.festival);
  }

  static String _formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static String _shortenHolidayName(String name) {
    return switch (name) {
      '元旦节' => '元旦',
      '清明节' => '清明',
      '劳动节' => '劳动',
      '端午节' => '端午',
      '中秋节' => '中秋',
      '国庆节' => '国庆',
      '国庆中秋' => '国庆',
      '万圣节前夜' => '万圣节',
      _ => name,
    };
  }
}

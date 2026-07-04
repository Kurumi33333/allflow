class CalendarHolidayLabel {
  const CalendarHolidayLabel._();

  static String? resolve({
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

  static String? _zhCn(DateTime date) {
    return switch ((date.month, date.day)) {
      (1, 1) => '元旦',
      (5, 1) => '劳动',
      (10, 1) => '国庆',
      _ => null,
    };
  }

  static String? _enUs(DateTime date) {
    return switch ((date.month, date.day)) {
      (1, 1) => 'New Year',
      (7, 4) => 'Independence',
      (11, 11) => 'Veterans',
      (12, 25) => 'Christmas',
      _ => null,
    };
  }
}

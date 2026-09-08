/// Korean date labels built without `intl` locale data, so they work in any
/// entry point (app or widget tests) without `initializeDateFormatting`.
library;

const List<String> _weekdays = <String>[
  '월요일',
  '화요일',
  '수요일',
  '목요일',
  '금요일',
  '토요일',
  '일요일',
];

/// e.g. `2026년 9월`
String koreanMonthYear(DateTime date) => '${date.year}년 ${date.month}월';

/// e.g. `2026년 9월 5일 토요일`
String koreanFullDate(DateTime date) =>
    '${date.year}년 ${date.month}월 ${date.day}일 ${_weekdays[date.weekday - 1]}';

/// e.g. `9월 5일 토요일`
String koreanMonthDay(DateTime date) =>
    '${date.month}월 ${date.day}일 ${_weekdays[date.weekday - 1]}';

/// e.g. `오전` / `오후`
String koreanAmPm(DateTime date) => date.hour < 12 ? '오전' : '오후';

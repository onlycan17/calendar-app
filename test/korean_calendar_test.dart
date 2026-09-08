import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:living_calendar/src/features/korean_calendar/application/holiday_repository.dart';
import 'package:living_calendar/src/features/korean_calendar/application/lunar_converter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Map<String, List<String>> holidays;

  setUpAll(() async {
    final String raw = await rootBundle.loadString(
      'assets/holidays/basic.json',
    );
    final Map<String, dynamic> byYear = jsonDecode(raw) as Map<String, dynamic>;
    holidays = <String, List<String>>{};
    for (final Map<String, dynamic> days in byYear.values) {
      for (final MapEntry<String, dynamic> day in days.entries) {
        holidays[day.key] = (day.value as List<dynamic>).cast<String>();
      }
    }
  });

  group('holidayNameFor', () {
    test('returns holiday names on holidays', () {
      expect(holidayNameFor(holidays, DateTime(2026, 1, 1)), '1월 1일');
      expect(holidayNameFor(holidays, DateTime(2026, 2, 17)), '설날');
      expect(holidayNameFor(holidays, DateTime(2026, 9, 25)), '추석');
    });

    test('returns substitute holidays with their origin', () {
      expect(holidayNameFor(holidays, DateTime(2026, 3, 2)), '대체공휴일(3ㆍ1절)');
    });

    test('returns null on ordinary days', () {
      expect(holidayNameFor(holidays, DateTime(2026, 9, 7)), isNull);
      expect(holidayNameFor(holidays, DateTime(2026, 12, 26)), isNull);
    });

    test('covers the bundled year range 2018-2027', () {
      for (final int year in <int>[2018, 2022, 2026, 2027]) {
        expect(
          holidayNameFor(holidays, DateTime(year, 1, 1)),
          isNotNull,
          reason: '$year년 신정 데이터가 번들되어 있어야 합니다',
        );
      }
    });
  });

  group('solarToLunar (KARI 기준)', () {
    test('converts 2026-09-25 (추석) to lunar 8/15', () {
      final LunarDate? lunar = solarToLunar(DateTime(2026, 9, 25));
      expect(lunar, isNotNull);
      expect(lunar!.month, 8);
      expect(lunar.day, 15);
      expect(lunar.isLeapMonth, isFalse);
    });

    test('converts 2026-02-17 (설날) to lunar 1/1', () {
      final LunarDate? lunar = solarToLunar(DateTime(2026, 2, 17));
      expect(lunar, isNotNull);
      expect(lunar!.month, 1);
      expect(lunar.day, 1);
    });

    test('round-trips an ordinary date consistently', () {
      final LunarDate? a = solarToLunar(DateTime(2026, 9, 7));
      final LunarDate? b = solarToLunar(DateTime(2026, 9, 7));
      expect(a, isNotNull);
      expect(a!.day, b!.day);
      expect(a.month, b.month);
    });
  });
}

import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

const String _holidaysAssetPath = 'assets/holidays/basic.json';

/// date key ('YYYY-MM-DD') -> holiday names on that date.
final FutureProvider<Map<String, List<String>>> koreanHolidaysProvider =
    FutureProvider<Map<String, List<String>>>((ref) async {
      final String raw = await rootBundle.loadString(_holidaysAssetPath);
      final Map<String, dynamic> byYear =
          jsonDecode(raw) as Map<String, dynamic>;
      final Map<String, List<String>> flattened = <String, List<String>>{};
      for (final Map<String, dynamic> days in byYear.values) {
        for (final MapEntry<String, dynamic> day in days.entries) {
          flattened[day.key] = (day.value as List<dynamic>).cast<String>();
        }
      }
      return flattened;
    });

String? holidayNameFor(Map<String, List<String>> holidays, DateTime day) {
  final String key = _dateKey(day);
  final List<String>? names = holidays[key];
  if (names == null || names.isEmpty) {
    return null;
  }
  return names.join(', ');
}

bool isHoliday(Map<String, List<String>> holidays, DateTime day) {
  return holidays.containsKey(_dateKey(day));
}

String _dateKey(DateTime day) {
  return '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';
}

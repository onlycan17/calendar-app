import 'package:klc/klc.dart';

class LunarDate {
  const LunarDate({
    required this.year,
    required this.month,
    required this.day,
    required this.isLeapMonth,
  });

  final int year;
  final int month;
  final int day;
  final bool isLeapMonth;
}

/// 한국천문연구원(KARI) 기준 음력 변환 (klc 패키지 래퍼).
///
/// klc는 글로벌 상태를 사용하는 함수형 API이므로 호출은 단일 스레드 가정하에
/// 이 클래스로만 접근한다.
LunarDate? solarToLunar(DateTime solar) {
  try {
    final bool ok = setSolarDate(solar.year, solar.month, solar.day);
    if (!ok) {
      return null;
    }
    final String iso = getLunarIsoFormat();
    final String datePart = iso.split(' ').first;
    final List<String> parts = datePart.split('-');
    if (parts.length != 3) {
      return null;
    }
    return LunarDate(
      year: int.parse(parts[0]),
      month: int.parse(parts[1]),
      day: int.parse(parts[2]),
      isLeapMonth: iso.contains('Intercalation'),
    );
  } catch (_) {
    return null;
  }
}

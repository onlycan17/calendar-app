# 설계: 한국 공휴일·음력 표시

## 개요
Calendar Frame의 날짜 타일에 한국 공휴일(대체공휴일 포함)과 음력 날짜를 표시하고,
공휴일 날짜는 일요일처럼 붉게 강조한다. DayEventsSheet 헤더에도 공휴일 명칭을 표시한다.

## 데이터 소스
### 공휴일
- [holidays-kr](https://github.com/hyunbinseo/holidays-kr) (MIT) — 우주항공청 월력요항 기반,
  대체공휴일·선거일 포함.
- `assets/holidays/basic.json` 번들 (2018–2027, 약 7KB). 구조: `{연도: {"YYYY-MM-DD": [명칭...]}}`
- 연도 갱신: 저장소에서 basic.json을 다시 내려받아 에셋 교체 (연 1회).

### 음력
- [klc](https://pub.dev/packages/klc) 0.1.0 (MIT) — 한국천문연구원(KARI) 기준 음력 변환,
  순수 Dart 오프라인, 1391–2050 지원. 글로벌 함수 API(`setSolarDate`/`getLunarIsoFormat`)를
  서비스 클래스로 감싸 사용.

## 표시 규칙
- 날짜 타일: 공휴일이면 날짜 숫자를 붉게(일요일색), 타일 하단에 공휴일 명칭을 8px 붉은 텍스트로
  표시(FittedBox로 축소). 음력 일(1–30)은 날짜 옆 작은 회색 숫자. 이전/다음 달 타일에는 표시하지 않음.
- DayEventsSheet: 헤더에 "M월 d일 (공휴일명)" 형태로 표시.
- 설정 토글 없음 — 항상 표시 (달력의 기본 기대치).

## 파일 변경 목록
| 파일 | 변경 |
|---|---|
| `pubspec.yaml` | klc 의존성, assets/holidays 추가 |
| `assets/holidays/basic.json` | 신규 에셋 |
| `lib/src/features/korean_calendar/application/holiday_repository.dart` | 신규 — 공휴일 로드·조회 |
| `lib/src/features/korean_calendar/application/lunar_converter.dart` | 신규 — klc 래퍼 |
| `lib/src/features/ambient_display/presentation/views/calendar_day_tile.dart` | 공휴일·음력 표시 |
| `lib/src/features/ambient_display/presentation/views/calendar_frame_view.dart` | 월 단위 음력 계산, 데이터 전달 |
| `lib/src/features/ambient_display/presentation/ambient_home_screen.dart` | 공휴일 맵 프로바이더 연결, 시트 전달 |
| `lib/src/features/ambient_display/presentation/sheets/day_events_sheet.dart` | 헤더 공휴일 표시 |
| `test/` | 공휴일 조회·음력 변환·타일 렌더 단위 테스트 |

## 범위 밖 (v1에서 제외)
- 음력 일정(생일 등) 자동 등록, 절기 표시, 2028년 이후 데이터 갱신 자동화

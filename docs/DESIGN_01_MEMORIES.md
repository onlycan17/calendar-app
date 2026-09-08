# 설계: 그날의 추억 (Memories Backdrop)

## 개요
지난 3년간 "오늘"과 같은 날짜에 찍은 사진을 배경 슬라이드 맨 앞에 우선 노출하는 기능.
사진 원본 복사 없이 photo_manager 식별자만 사용하는 기존 원칙을 유지한다.

## 동작 흐름
1. `memoryAssetsProvider(dateKey)` — 오늘 날짜(yyyy-MM-dd) 기준으로
   작년~3년 전 각 연도에 대해 `PhotoManager.getAssetListRange` + `createTimeCond`로
   당일(00:00~23:59:59.999) 찍힌 사진을 연도당 최대 12장씩 조회한다.
2. 조회 결과를 최신순으로 병합(최대 36장)하고, 중복은 제거한다.
3. `settings.showMemories == true`이고 결과가 있으면
   `적용된 배경 목록 = [추억 사진..., 기존 슬라이드 사진...]`로 재구성한다.
4. 현재 표시 중 사진이 추억 사진이면 StatusStrip에 "그날의 추억 N장" 배지를 표시한다.
5. 설정 시트에 토글("그날의 추억 배경")을 제공한다. 기본값 ON.

## 날짜 처리 (윤년)
2월 29일인 해의 경우 존재하지 않는 2월 29일 조회를 피하기 위해
연도별 조회 시작일을 해당 연도의 실제 말일로 클램프한다(2/29 → 2/28).
`memoryDateRanges()` 순수 함수로 분리해 단위 테스트한다.

## 데이터 변경
- `AmbientSettings`에 `showMemories` (기본 true) 추가
- `SettingsEntries`에 `show_memories` 컬럼 추가, Drift schemaVersion 3 → 4
  (`from < 4`일 때 addColumn 마이그레이션)

## 파일 변경 목록
| 파일 | 변경 |
|---|---|
| `lib/src/features/ambient_display/domain/ambient_settings.dart` | showMemories 추가 |
| `lib/src/data/app_database.dart` | 컬럼 + 마이그레이션 v4 |
| `lib/src/features/media_library/application/media_library_controller.dart` | memoryDateRanges, memoryAssetsProvider |
| `lib/src/features/settings/application/settings_controller.dart` | setShowMemories |
| `lib/src/features/ambient_display/presentation/ambient_home_screen.dart` | 배경 목록 재구성, StatusStrip 연동 |
| `lib/src/features/ambient_display/presentation/widgets/status_strip.dart` | 추억 배지 |
| `lib/src/features/ambient_display/presentation/sheets/settings_sheet.dart` | 토글 |
| `test/domain_models_test.dart` | 기본값·날짜 범위 테스트 |

## 범위 밖 (v1에서 제외)
- Memory Timeline 뷰에 추억 사진 삽입
- 추억 사진 별도 앨범 뷰 / 히스토리 탐색
- 3년 이전 조회 (연도당 12장, 총 36장 상한)

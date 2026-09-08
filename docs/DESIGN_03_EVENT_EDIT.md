# 설계: 일정 편집·삭제 및 임시 일정 재전송

## 개요
DayEventsSheet의 각 일정 행에 편집·삭제 동작을 추가하고, 오프라인으로 보관된
임시 일정(대기)을 재전송하거나 폐기할 수 있게 한다.

## 동작 정의
| 대상 | 편집 | 삭제 |
|---|---|---|
| Google 동기화 일정 | `updateEvent`: 기존 일정을 조회해 메모 병합 후 `events.update` → 재동기화 | `deleteEvent`: `events.delete` → 재동기화 |
| 임시 일정(대기, `pending-*`) | 편집 없음 — 재전송으로 대체 | 로컬 행 삭제 + 실패 기록 정리 |
| 임시 일정(대기) | `retryPendingEvent`: 새 내용으로 재전송, 성공 시 대기 행·실패 기록 삭제, 실패 시 대기 유지 | 위와 동일 |

- 삭제는 되돌릴 수 없으므로 확인 다이얼로그를 거친다.
- createEvent는 `Future<bool>`을 반환하도록 변경하고, 원격 전송 로직을
  `_insertDraftRemotely`로 추출해 재전송 시 중복 대기 행이 생기지 않게 한다.

## UI
- DayEventsSheet 각 일정 행 우측에 아이콘 버튼:
  - 대기 일정: 재전송(refresh), 삭제(delete_outline), '대기' 칩 유지
  - 일반 일정: 편집(edit_outlined), 삭제(delete_outline)
- 편집은 기존 AmbientCreateEventSheet를 재사용 — `initialEvent` 파라미터로
  제목·시작/종료를 미리 채우고 헤더는 '일정 수정', 제출 시 updateEvent 호출.
- 삭제 확인: `showDialog` ('삭제' / '취소').
- 상태 메시지는 기존 StatusStrip 경로 재사용 ('일정이 수정/삭제되었습니다' 등).

## 파일 변경 목록
| 파일 | 변경 |
|---|---|
| `lib/src/data/app_database.dart` | deleteEventCacheEntry, deleteFailedDrafts 추가 |
| `lib/src/features/calendar_sync/application/calendar_sync_controller.dart` | createEvent bool화 + _insertDraftRemotely 추출, updateEvent, retryPendingEvent, deleteEvent |
| `.../sheets/create_event_sheet.dart` | 편집 모드(initialEvent) |
| `.../sheets/day_events_sheet.dart` | 행 액션 버튼 + 확인 다이얼로그 콜백 |
| `.../ambient_home_screen.dart` | 콜백 연결 |
| `test/db_event_cleanup_test.dart` | DB 삭제 메서드 단위 테스트 |
| `test/day_events_sheet_test.dart` | 행 액션 렌더 위젯 테스트 |

## 범위 밖 (v1에서 제외)
- 임시 일정 내용 자체의 수정(삭제 후 재생성으로 대체), 일정 반복 규칙 편집,
  다른 캘린더 지정, 실패 기록 목록 화면

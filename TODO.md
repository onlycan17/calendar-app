## 현재 작업
(없음 — 신규 기능 3건 완료. 다음 기능 기획 시 추가)

## 완료
- [x] 지브리 스타일 배경 조사 및 최적의 URL 확보
- [x] Ken Burns 효과(확대/축소 및 이동) 애니메이션 적용
- [x] BackdropFilter를 이용한 실전 Glassmorphism UI 구현
- [x] 앱 인터랙티브 및 세련된 디자인 개편을 위한 기술 분석 및 세부 구현 계획 수립
- [x] 안드로이드 에뮬레이터 환경 실행 및 모바일 오버플로우/인터랙션 이슈 진단 완료
- [x] [1단계] 공통 UI 컴포넌트(GlassPanel, InteractiveSpringTap, TopBar, StatusStrip) 모듈화 및 모바일 반응형 오버플로우 완벽 해결
- [x] [2단계] 메인 뷰(CalendarFrameView 월간 탐색/날짜선택, CalendarDayTile, AmbientClockView, MemoryTimelineView) 인터랙션 고도화
- [x] [3단계] 모달 시트(DayEventsSheet, CreateEventSheet, TemplateStoreSheet, PhotoPickerSheet, SettingsSheet) 세련된 글래스 디자인 적용
- [x] [4단계] 백드롭 위젯(photo, video, sunset_field) 분리 및 ambient_home_screen.dart 경량화(385줄, backdrops/로 완전 이관)
- [x] [5단계] 단위 테스트(test/domain_models_test.dart 16건) + 통합 테스트(integration_test/mode_switch_test.dart — 모바일·태블릿 에뮬레이터에서 세 모드 전환 검증 통과)
- [x] [기능1] 그날의 추억 — 지난 3년간 오늘 찍은 사진을 배경 우선 재생, 설정 토글, StatusStrip 배지 (docs/DESIGN_01_MEMORIES.md)
- [x] [기능2] 공휴일·음력 표시 — holidays-kr 데이터 번들 + klc 음력 변환, 달력 타일·일정 시트 반영 (docs/DESIGN_02_HOLIDAYS_LUNAR.md)
- [x] [기능3] 일정 편집·삭제·임시 일정 재전송 — Google 일정 update/delete, 편집 모드 시트, 삭제 확인 다이얼로그 (docs/DESIGN_03_EVENT_EDIT.md)
- [x] [개선] 실행 테스트 기반 UI 개선 — 모드 칩 터치 영역 48dp 확대, 템플릿 카드 Semantics 라벨, 음력 표시 임계값 30dp 완화, StatusStrip 최대폭 760dp, 일정 시트 제목 autofocus, 대형 화면 콜드 스타트 백화면 케이스 기록(README)

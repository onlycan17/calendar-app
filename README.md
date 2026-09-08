# Living Calendar

사진 슬라이드쇼를 중심에 두고 시계와 달력을 얹어 보여주는 Flutter 앱입니다. 폰과 태블릿에서 모두 쓰는 것을 목표로 하며, 첫 MVP는 갤러리 앨범 선택, 감성 시계/달력/타임라인 화면, Google Calendar 일정 조회와 일정 추가를 포함합니다.

## 주요 기능

- `Ambient Clock`: 전체 화면 사진 위에 큰 시계와 오늘의 일정을 표시합니다.
- `Calendar Frame`: 월간 달력을 유리판처럼 겹쳐 보여주고 날짜별 일정 점을 표시합니다.
- `Memory Timeline`: 오늘의 시간대를 아침/낮/저녁/밤 흐름으로 보여줍니다.
- `그날의 추억`: 지난 3년간 오늘과 같은 날에 찍은 사진을 배경 슬라이드 맨 앞에서 우선 재생합니다 (설정에서 끌 수 있음).
- `공휴일·음력`: 달력에 한국 공휴일(대체공휴일 포함)을 붉게 표시하고 음력 날짜를 함께 보여줍니다. 공휴일 데이터는 `assets/holidays/basic.json`(2018–2027, 출처: [holidays-kr](https://github.com/hyunbinseo/holidays-kr))으로 번들되며 음력은 `klc`(한국천문연구원 기준)로 변환합니다.
- `일정 편집·삭제`: 일정 시트에서 Google 캘린더 일정을 수정·삭제할 수 있고, 오프라인으로 보관된 임시 일정은 재전송하거나 폐기할 수 있습니다.
- 갤러리 접근은 `photo_manager`로 처리하며 원본 사진을 복사하지 않고 앨범/사진 식별자만 사용합니다.
- Google Calendar 연동은 `google_sign_in`, `extension_google_sign_in_as_googleapis_auth`, `googleapis`로 처리합니다.
- 네트워크 오류로 일정 추가가 실패하면 로컬 캐시에 임시 일정과 실패 기록을 저장합니다.
- 템플릿 스토어는 `assets/videos`에 들어간 MP4 템플릿을 상품 카드로 보여주고, 선택한 상품을 전체 화면 배경으로 적용합니다.

## 애니메이션 템플릿 방식

현재 앱은 MP4 에셋을 Flutter asset으로 번들에 포함하고 `video_player`로 반복 재생합니다. 사진 템플릿을 고르면 기존처럼 갤러리 사진을 사용하고, MP4 템플릿을 고르면 선택한 상품 영상이 배경을 대체합니다. 배경 영상은 음소거와 반복 재생을 기본으로 사용합니다.

## 실행

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

검증 명령:

```bash
dart format lib test
flutter analyze
flutter test
flutter build apk --debug
```

## Google Calendar 설정

앱은 `https://www.googleapis.com/auth/calendar.events` 범위를 사용합니다. 이 범위는 사용자의 일정을 읽고 새 일정을 추가하는 데 필요합니다.

현재 구성 상태 (2026-09-05 기준):

- Google Cloud 프로젝트: `living-calendar-507623` (표시 이름 living-calendar, 소유 계정 onlycan17@gmail.com, 프로젝트 번호 924827582221)
- Google Calendar API 사용 설정 완료
- OAuth 동의 화면: 외부 사용자 / **테스트 중** 상태, 테스트 사용자 `onlycan17@gmail.com`, `mkael0316@gmail.com` 등록됨
- OAuth 클라이언트: `living-calendar-android`(패키지 `ai.ojinseog.living_calendar` + 디버그 SHA-1), `living-calendar-web`
- 웹 클라이언트 ID는 `lib/src/core/google_oauth.dart`의 `serverClientId`로 주입되며, 빌드 시 `--dart-define=GOOGLE_SERVER_CLIENT_ID=...`로 덮어쓸 수 있습니다.

개발 중 참고사항:

- 테스트 중 상태에서는 등록한 테스트 사용자 계정만 로그인할 수 있습니다. 새 계정으로 테스트하려면 콘솔 **Google 인증 플랫폼 → 대상 → 테스트 사용자**에 추가하세요.
- 동의 화면의 "OAuth 구성 미완료" 경고는 앱 아이콘·개인정보 처리방침 등 프로덕션 게시 요건 관련이며, 테스트 중 로그인에는 영향이 없습니다.
- iOS 배포 시점에 iOS OAuth 클라이언트 생성 후 `initialize(clientId: ...)` 추가와 Info.plist(`GIDClientID`, `CFBundleURLTypes`) 설정이 필요합니다.
- 릴리스 빌드는 서명 키의 SHA-1이 다르므로, 릴리스 SHA-1을 Android 클라이언트에 추가 등록해야 합니다.
- 대형 화면 에뮬레이터(2560×1600)에서 신규 설치 직후 첫 실행이 흰 화면(스플래시)에 머무는 현상이 관찰됨. Impeller 셰이더 워밍업 추정 — 앱을 한 번 다시 실행하거나 `flutter run`으로 1회 구동하면 이후 콜드 스타트도 정상. 저사양 실기기에서 재현 여부 확인 필요.

## 권한과 개인정보

- Android: `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, `READ_MEDIA_VISUAL_USER_SELECTED`, 하위 버전용 `READ_EXTERNAL_STORAGE`를 선언합니다.
- iOS: `NSPhotoLibraryUsageDescription`을 선언합니다.
- 사진 원본은 앱 저장소에 복사하지 않습니다. 썸네일은 표시를 위해 OS/플러그인 캐시를 사용할 수 있습니다.
- Calendar 토큰이나 비밀 키는 소스 코드에 하드코딩하지 않습니다. Google OAuth 설정은 플랫폼 설정과 콘솔에서 관리합니다.

## 구조

- `lib/src/features/ambient_display`: 시계, 달력, 타임라인 UI
- `lib/src/features/media_library`: 갤러리 권한, 앨범 선택, 썸네일 로딩, 그날의 추억 조회
- `lib/src/features/calendar_sync`: Google 로그인, 일정 동기화, 추가/수정/삭제, 임시 일정 재전송
- `lib/src/features/korean_calendar`: 공휴일 조회, 음력 변환
- `lib/src/features/settings`: 표시 모드, 슬라이드 간격, 화면 유지, 추억 표시 설정
- `lib/src/data`: Drift 기반 로컬 캐시
- `docs/`: 기능별 설계 문서
- `integration_test/`: 에뮬레이터 통합 테스트 (`flutter test integration_test -d <기기>`)

# Living Calendar

사진 슬라이드쇼를 중심에 두고 시계와 달력을 얹어 보여주는 Flutter 앱입니다. 폰과 태블릿에서 모두 쓰는 것을 목표로 하며, 첫 MVP는 갤러리 앨범 선택, 감성 시계/달력/타임라인 화면, Google Calendar 일정 조회와 일정 추가를 포함합니다.

## 주요 기능

- `Ambient Clock`: 전체 화면 사진 위에 큰 시계와 오늘의 일정을 표시합니다.
- `Calendar Frame`: 월간 달력을 유리판처럼 겹쳐 보여주고 날짜별 일정 점을 표시합니다.
- `Memory Timeline`: 오늘의 시간대를 아침/낮/저녁/밤 흐름으로 보여줍니다.
- 갤러리 접근은 `photo_manager`로 처리하며 원본 사진을 복사하지 않고 앨범/사진 식별자만 사용합니다.
- Google Calendar 연동은 `google_sign_in`, `extension_google_sign_in_as_googleapis_auth`, `googleapis`로 처리합니다.
- 네트워크 오류로 일정 추가가 실패하면 로컬 캐시에 임시 일정과 실패 기록을 저장합니다.
- 템플릿 스토어의 `Sunset Field`는 MP4/GIF 파일이 아니라 `CustomPainter` 기반 절차적 2D 루프입니다. 앱 용량을 줄이고 화면 비율에 맞춰 선명하게 그리기 위해 이 방식을 기본으로 사용합니다.

## 애니메이션 템플릿 방식

MP4나 GIF를 만들어 반복 재생하는 방식도 가능합니다. 다만 배경 템플릿처럼 오래 켜두는 화면에서는 파일 용량, 디코딩 배터리 사용량, 해상도별 품질 저하가 생길 수 있습니다. 현재 앱은 `CustomPainter`로 하늘, 노을, 구름, 들판을 실시간으로 그려 부드럽게 반복합니다. 이후 영상 기반 템플릿이 필요하면 `video_player` 또는 Lottie/Rive를 별도 템플릿 타입으로 추가하는 구조가 적합합니다.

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

1. Google Cloud Console에서 프로젝트를 만들고 Google Calendar API를 활성화합니다.
2. Android OAuth 클라이언트에는 앱 패키지명과 SHA-1 인증서 지문을 등록합니다.
3. iOS OAuth 클라이언트에는 Bundle ID를 등록합니다.
4. 실제 배포 전 OAuth 동의 화면에 앱 이름, 개인정보 처리방침, Calendar 권한 사용 목적을 명확히 작성합니다.
5. 플랫폼별 Google Sign-In 설정 파일이 필요한 경우 Android/iOS 프로젝트에 추가합니다.

## 권한과 개인정보

- Android: `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, `READ_MEDIA_VISUAL_USER_SELECTED`, 하위 버전용 `READ_EXTERNAL_STORAGE`를 선언합니다.
- iOS: `NSPhotoLibraryUsageDescription`을 선언합니다.
- 사진 원본은 앱 저장소에 복사하지 않습니다. 썸네일은 표시를 위해 OS/플러그인 캐시를 사용할 수 있습니다.
- Calendar 토큰이나 비밀 키는 소스 코드에 하드코딩하지 않습니다. Google OAuth 설정은 플랫폼 설정과 콘솔에서 관리합니다.

## 구조

- `lib/src/features/ambient_display`: 시계, 달력, 타임라인 UI
- `lib/src/features/media_library`: 갤러리 권한, 앨범 선택, 썸네일 로딩
- `lib/src/features/calendar_sync`: Google 로그인, 일정 동기화, 일정 추가
- `lib/src/features/settings`: 표시 모드, 슬라이드 간격, 화면 유지 설정
- `lib/src/data`: Drift 기반 로컬 캐시

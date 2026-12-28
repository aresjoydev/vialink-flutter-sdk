## 3.2.22

- iOS: UIScene 구조의 앱이 꺼진 상태에서 링크로 켜질 때 `onDeepLink` 가 오지 않던 문제 수정
  - 최신 Flutter 는 앱을 UIScene 구조로 자동 전환합니다. 이제 플러그인이 scene 이벤트를 직접 받으므로 `SceneDelegate` 에 코드를 넣지 않아도 됩니다.
  - 이미 `SceneDelegate` 에서 `handleUniversalLink` / `handleURL` 을 부르고 있어도 콜백은 한 번만 호출됩니다.
- `onDeepLink` · `onDeferredDeepLink` 를 늦게 등록하면 그 전에 도착한 결과가 사라지던 문제 수정 (iOS · Android 공통)
  - 마지막 결과를 보관했다가 콜백을 등록할 때 한 번 전달합니다. 놓친 결과를 `getDeepLinkData()` 로 직접 조회해 화면을 옮기던 앱은 이동이 두 번 되지 않는지 확인하세요.
- Dart API 변경 없음.

## 3.2.21

- iOS: 앱 첫 실행 때 네트워크가 막혀 있으면 디퍼드 딥링크를 잃던 문제 수정 (네이티브 SDK 3.3.3)
  - 중국 본토 판매 아이폰의 무선 데이터 권한 팝업, 비행기 모드 등이 해당합니다. 연결되는 즉시 다시 매칭하고, 연결 전에 앱이 종료되면 다음 실행에서 이어서 시도합니다.
  - 이 경우 `onDeferredDeepLink` 가 두 번 호출될 수 있습니다: 5초 뒤 오류로 한 번, 이후 매칭에 성공하면 `data` 와 함께 한 번 더.
- Dart API 변경 없음. Android 동작 변경 없음.

## 3.2.20

- 링크 경로 값을 두 칸까지 지원 (`/{slug}/{code}/{값1}/{값2}`) — 네이티브 SDK Android 3.2.27, iOS 3.3.2
  - `DeepLinkData.dynamicValues` 추가: 칸별 배열(`['PARTNER_001', 'USER_001']`). 값이 없으면 null 입니다.
  - `params['_dynamic']` 은 이어 붙인 문자열(`'PARTNER_001/USER_001'`)입니다. 한 칸일 때는 이전과 같습니다.
- 앱이 링크로 바로 열리면 URL 전체를 서버에 보내 링크 코드와 값을 나눕니다. 커스텀 도메인 링크(`/{code}/{값1}/{값2}`)도 같은 방식으로 처리합니다.

## 3.2.19

- Android: 값이 붙은 링크(`/{slug}/{code}/{값}`)로 앱이 열릴 때 `onDeepLink` 가 오지 않던 문제 수정 (네이티브 SDK 3.2.26)
  - 마지막 경로 구간(값)을 링크 코드로 조회해 실패하던 문제입니다. 이제 값은 `params['_dynamic']`, 쿼리는 `params['_query']`(JSON 문자열)로 전달되어 디퍼드 딥링크와 같은 모양입니다.
  - 서버가 만든 커스텀 스킴 URL(`{scheme}://{slug}/{code}?fp=…`)도 해석합니다.
- Android: Play 스토어를 거친 설치는 설치 리퍼러의 클릭 토큰으로 디퍼드 매칭
  - 클릭과 첫 실행 사이에 IP 가 바뀌어도(와이파이 ↔ LTE) 매칭됩니다. 리퍼러를 읽지 못하면 기존처럼 IP·OS 정보로 매칭합니다.
- Android: Windows 에서 앱 빌드가 `Cannot convert URI … to a file` 로 실패하던 문제 수정
  - 번들 AAR 저장소 주소를 `"file://" + 경로` 문자열 대신 `File.toURI()` 로 만듭니다.
- iOS: 값이 붙은 링크에서 `onDeepLink` 가 오지 않던 문제 수정 (네이티브 SDK 3.3.1) — Android 와 같은 규칙으로 `_dynamic`·`_query` 를 전달합니다.
- Dart API 변경 없음.

## 3.2.18

- Android: Built-in Kotlin 으로 마이그레이션
  - 플러그인이 Kotlin Gradle Plugin(KGP, `kotlin-android`)을 더 이상 직접 적용하지 않습니다.
  - AGP 9 앱에서 표시되던 `Your app uses the following plugins that apply Kotlin Gradle Plugin (KGP)` 경고가 사라지고, `android.builtInKotlin=true` 앱에서도 빌드됩니다.
- Android: `compileSdk` 34 → 36
  - 번들 AAR 이 `minCompileSdk=36` 을 요구해 AGP 9 앱에서 `:vialink_flutter_plugin:checkDebugAarMetadata` 단계에서 빌드가 실패하던 문제를 수정했습니다.
- Android: 플러그인 모듈의 Kotlin 증분 컴파일 비활성화 (앱 모듈 설정에는 영향 없음)
  - 플러그인 업그레이드로 pub 캐시 경로가 바뀌면 증분 컴파일이 출력 클래스를 비워 `GeneratedPluginRegistrant` 에서 `cannot find symbol: ViaLinkFlutterPlugin` 이 발생하고, `flutter clean` 전까지 복구되지 않던 문제를 예방합니다.
- 최소 지원 버전 상향: Flutter 3.44 / Dart 3.12
  - Flutter 3.44 미만 프로젝트는 기존 3.2.17 이 그대로 해석되므로 영향이 없습니다.
- Dart API 변경 없음.

## 3.2.17

- pub.dev 메타데이터 정리
  - `repository`·`issue_tracker` 를 공개 GitHub 저장소(aresjoydev/vialink-flutter-sdk)로 지정
  - `homepage` 를 ViaLink 링크로 변경
  - 코드·Dart API 변경 없음.

## 3.2.16

- iOS 네이티브 바이너리를 ViaLinkCore v3.3.0 으로 업데이트
  - 개인정보 매니페스트(`PrivacyInfo.xcprivacy`) 포함 — 앱 아카이브 시 개인정보 보고서에 SDK 항목이 자동 반영됩니다.
  - Dart API 변경 없음.
- 라이선스를 MIT 에서 전용 라이선스(ViaLink 이용약관 적용)로 변경

## 3.2.15

- Flutter 플러그인 업데이트 (기능 개선 및 버그 수정)

## 3.2.14

- 디퍼드 매칭 fire-once 적용 — iOS(v3.0.18)·Android(v3.2.25) 네이티브 바이너리 업데이트
  - 디퍼드 매칭(`/v1/deferred-match`)을 기기당 1회만 호출하도록 보장(첫 실행 시 네트워크 호출 전 동기 기록). 신형 OS의 공격적 프로세스 종료로 인한 재호출/할당량 소모 제거.
  - 4xx/429 응답은 재시도하지 않음.
  - Dart API 변경 없음(네이티브 동작 개선).

## 3.2.12

- iOS SDK v3.0.17 바이너리 업데이트

## 3.2.11

- iOS SDK v3.0.16 바이너리 업데이트

## 3.2.10

- iOS SDK v3.0.16 바이너리 업데이트

## 3.2.9

- Flutter 플러그인 업데이트 (기능 개선 및 버그 수정)

## 3.2.8

- iOS SDK v3.0.15 바이너리 업데이트

## 3.2.7

- iOS SDK v3.0.14 dedup 보정 — `flushPendingDeepLinks` 재처리 경로가 dedup 에 잘못 막혀 cold start 시 콜백이 발사되지 않던 문제 fix
- 3.2.6 은 dedup 도입은 됐으나 flush 차단 버그가 있어 cold start 시나리오에서 onDeepLink 미발사 → 3.2.7 로 교체 권장

## 3.2.6

- iOS SDK v3.0.14 바이너리 업데이트 — SceneDelegate 환경 중복 dispatch 차단

## 3.2.5

- iOS SDK v3.0.13 바이너리 업데이트

## 3.2.4

- iOS SDK v3.0.12 바이너리 업데이트

## 3.2.3

- iOS SDK v3.0.11 바이너리 업데이트
- Android SDK v3.2.18 바이너리 업데이트

## 3.2.2

- Flutter 플러그인 업데이트 (기능 개선 및 버그 수정)

## 3.2.1

- Flutter 플러그인 업데이트 (기능 개선 및 버그 수정)

## 2.0.3

- Flutter 플러그인 업데이트 (기능 개선 및 버그 수정)

## 2.0.2

- Flutter 플러그인 업데이트 (기능 개선 및 버그 수정)

## 2.0.1

- iOS SDK v3.0.10 바이너리 업데이트

## 2.0.0

### ⚠️ Breaking Change: 네이티브 SDK 기반 브릿지 플러그인으로 전면 재설계

- **아키텍처 전환**: Dart 비즈니스 로직 → 네이티브 SDK(AAR/XCFramework) 브릿지
- **Pigeon 도입**: Flutter ↔ Native 통신을 타입-안전 코드 생성으로 처리
- **패키지명 변경**: `vialink_flutter_sdk` → `vialink_flutter_plugin`
- **콜백 분리**: `onDeepLink` / `onDeferredDeepLink` 완전 분리 (Android SDK v3.2.x 아키텍처 동기화)
- **Pending Cache**: 콜백 미등록 시 네이티브에서 결과 캐시 → 등록 시 즉시 flush
- **Pull API 추가**: `getDeepLinkData()`, `getDeferredLinkData()`, `awaitDeepLinkData()`, `awaitDeferredLinkData()`
- **결제 추적**: `trackPayment()` API 추가 (POST /v1/payments/initiated)
- **링크 생성 확장**: `createLink()`에 OG 메타, 채널, 태그 등 전체 옵션 지원
- **의존성 제거**: `http`, `shared_preferences`, `device_info_plus`, `app_links` 모두 제거

### 삭제된 클래스 (네이티브에 위임)
- `NetworkClient`, `DeepLinkHandler`, `DeferredMatcher`
- `EventTracker`, `DeviceInfoCollector`, `ViaLinkStorage`
- `DeviceInfoData`, `EventPayload`

## 1.0.5

- 딥링크 자동 수신 추가 (app_links) — 콜드 스타트 + 실행 중 수신 모두 자동 처리
- 개발자가 handleUri()를 수동 호출할 필요 없음
- URL 파싱을 /{slug}/{code} 형식으로 변경 (구형 /c/{code} 제거)
- app_links 의존성 추가

## 1.0.4

- Android 디퍼드 딥링킹 핑거프린트 불일치 수정 (Platform.operatingSystemVersion → device_info_plus)
- Android에서 빌드번호 대신 실제 OS 버전(Build.VERSION.RELEASE) 사용
- device_info_plus 의존성 추가
- 디바이스 모델명을 실제 기기 모델로 변경

## 1.0.3

- API 기본 도메인을 실제 프로덕션 URL로 변경 (your-domain.com -> vialink.memi.me)
- User-Agent 버전 업데이트 (1.0.0 -> 1.0.2)

## 1.0.2

- README.md Usage 섹션을 docs 페이지와 동기화
- .pubignore 추가 (빌드 캐시 제외)

## 1.0.1

- DeepLinkHandler: GET /api/links/by-code/ -> POST /v1/resolve 변경
- NetworkClient.createLink: 요청 필드명 deeplink_path/deeplink_data로 통일
- README.md 업데이트 (pub.dev 랜딩 페이지 반영)
- LICENSE MIT 라이선스 적용

## 1.0.0

- 초기 릴리스
- 딥링크 라우팅 (App Links / Universal Links)
- 디퍼드 딥링킹 (fingerprint 매칭)
- 이벤트 추적 (배치 전송)
- 링크 생성 API
- POST /v1/resolve 딥링크 조회 지원

# 통합 강의 P0 · Flutter 적용과 PC·모바일 검사

2026-12-24 KST · [시험별 계획](../../plans/2026-12-23-slide-exams.md) · [통합 시안](../2026-12-23-slide-lecture-review/integrated.md) · [강의 정의](../../../flutter_app/lib/data/slide_lesson.dart) · [화면](../../../flutter_app/lib/pages/slide_lesson_page.dart)

**SAA·CLF·DVA에서 한 절씩, 총 3개 주제를 Flutter에 적용했다.** 각 강의는 6개 장면이다. 개발 빌드와 Google Play 내부 테스트 코드 6에서 볼 수 있다. 운영 웹과 앱의 기본 공개 설정은 유지했다. 1월 Google Play 출시 조건에는 포함하지 않는다.

이 기록은 코드 6 기준이다. 이후 추가한 [P1 강의 87개와 피드백 버전 표기 수정](../2026-12-24-slide-p1/README.md)과 [SAA·CLF·DVA·MLA 64편](../2026-12-24-slide-all/README.md)은 로컬 소스에만 적용했다.

| 시험과 주제 | 학습 문서와 절 | 단계 | 마무리 | 기존 승인 오디오 |
|---|---|---:|---|---|
| SAA-C03 · Alias와 CNAME | [saa-t3-7](../../../flutter_app/assets/content/saa/saa-t3-7.md) · `alias-vs-cname` | 18 | `saa-t3-7-q2` | `64aca139` · 약 5분 45초부터 |
| CLF-C02 · 탄력성·고가용성·민첩성 | [clf-t1-1](../../../flutter_app/assets/content/clf/t1-1.md) · `ha-elasticity` | 15 | `clf-t1-1-q3` | `f2433088` · 약 5분 10초부터 |
| DVA-C03 · 동기와 비동기 | [dva-t1-1](../../../flutter_app/assets/content/dva/dva-t1-1.md) · `sync-async` | 13 | 문서 복습 | 없음 |

## 실행과 복귀

```powershell
Set-Location flutter_app
flutter run -d chrome --dart-define=slide_lecture=true --dart-define=audio_lecture=true
```

학습 문서 상단의 **슬라이드 강의** 또는 해당 절 제목 옆 강의 아이콘을 누른다. 뒤로 가면 읽던 위치가 유지된다. 직접 주소로 열었다면 뒤로 갈 때 해당 절이 헤더 아래에 보인다. 테스트 서버 주소 뒤에 아래 경로를 붙인다.

```text
/#/cert/SAA-C03/study/saa-t3-7/slides/alias-vs-cname?v=1&at=alias-vs-cname
/#/cert/CLF-C02/study/clf-t1-1/slides/ha-elasticity?v=1&at=ha-elasticity
/#/cert/DVA-C03/study/dva-t1-1/slides/sync-async?v=1&at=sync-async
```

- `slide_lecture` 기본값은 디버그·테스트에서 켜짐, 프로필·릴리스에서 꺼짐이다. 끄면 두 진입점이 사라진다. 비활성·미지원 절·다른 판본의 주소는 해당 문서로, 없는 문서는 기존 라우터 정책에 따라 홈으로 보낸다.
- PC에서는 문장 탐색·조건 실험·문서 오디오 중 하나를 옆에 연다. 좁거나 낮은 화면에서는 도구를 닫으면 이전 단계로 돌아간다. 검색할 때 표의 내용도 찾는다. 좌우 방향키로 이동하고 Esc로 도구를 닫는다.
- 자동 넘김은 6초마다 한 단계씩 진행하며 도구를 열거나 앱을 벗어나거나 마지막 확인·복습에 도달하면 멈춘다. 표시한 문장과 선택한 답은 강의를 닫으면 사라진다. 모의고사 점수와 오답 기록에는 쓰지 않는다.
- 시험·문서·절과 일치하는 검증 문항만 사용한다. 선택 전에는 해설로 진행할 수 없다. 로드 실패 시 복습과 다시 시도를 제공한다. 문항이 없는 DVA는 문항 파일을 요청하지 않는다.

## 오디오의 범위와 주의 사항

[오디오 도구](../../../flutter_app/lib/widgets/slide_audio.dart)는 기존 승인 문서의 전역 플레이리스트를 공유한다. 장면과 오디오 재생 위치는 독립적이다. 다른 강의를 듣고 있으면 사용자가 이 문서 재생을 선택할 때만 전환한다. 이 절부터 듣기는 현재 트랙의 승인 메타와 문서 ID, 음원 키, 절, 실제 재생 길이를 확인한 뒤 제공한다. 시작 시각은 메타의 절 비율에 재생 길이를 곱한 추정치다.

SAA의 표와 확인 문제 해설을 [AWS 레코드 비교](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/resource-record-sets-choosing-alias-non-alias.html)와 [Route 53 요금표](https://aws.amazon.com/route53/pricing/)에 맞췄다. 대상 이름이 유지되면 IP 변경만으로 CNAME을 고칠 필요가 없다. 이 예제의 무료 쿼리는 ALB를 직접 가리키는 A/AAAA Alias에 해당한다. 기존 대본에 남은 다른 표현은 오디오 도구에서 보완했다.

두 로컬 MP3의 해시 앞 8자리는 각각 `893d30a8`, `5f51e3a8`로 위 승인 키와 다르다. 앱은 기존 R2 승인 주소를 사용한다. 로컬 파일·대본·승인 상태는 바꾸지 않았다. 절 이동은 재생 위치로 확인했고 음성 전체의 내용과 문장별 타이밍은 별도 청취 검수 대상이다.

## 검사 결과

| 대상 | 실행 및 결과 |
|---|---|
| 정적 분석과 빌드 | Flutter 3.47.2에서 분석 경고·오류 없음. 슬라이드와 문서 오디오를 켠 별도 Web 릴리스 빌드 성공 |
| 전체 회귀 | 5,238건 통과. 기본 설정에서 생략되는 오디오 경로 1건은 두 기능을 켠 검사에서 통과 |
| [강의·경로](../../../flutter_app/test/slide_lesson_test.dart)와 [재생](../../../flutter_app/test/slide_audio_test.dart) | 두 기능을 켜고 기존 오디오 경로 및 릴리스 플래그 검사 포함 36건 통과. 슬라이드 비활성 설정에서 27건 통과. 전체 회귀와 중복되므로 합산하지 않는다 |
| Flutter 위젯 | 1366×820, 390×844, 320×568, 844×390에서 세 시험의 검색·표시·조건 변경·오답·정답 또는 복습·재시작 확인. 320×568에서 글자 150%로 자동 진행과 마지막 정지 확인 |
| Flutter Web · Chromium | 1366×820 PC, 390×844 및 320×568 터치 에뮬레이션에서 3개 주제씩 총 9회. 직접 진입 → 장면 이동 → 조건 실험 → 해당 절 복귀 확인. SAA·CLF는 승인 음원으로 직접 이동하고 재생 시계가 복귀 뒤에도 전진했다. DVA는 문항·음원 요청 0건 |
| Android 앱 · API 36 | x86_64 디버그 APK를 별도 Pixel 6 에뮬레이터에 설치했다. SAA와 CLF의 문서 오디오에서 해당 절을 재생하고 복귀한 뒤 재생 위치를 확인했다. 시스템 미디어 세션은 제목·재생 상태를 제공하며 절 이동 시각은 앱 내 플레이어에서 확인했다. |
| HTML 시안 회귀 | SAA 해설 반영 후 생성 데이터 일치 검사 및 9개 주제 × 10개 크기, 1,360개 상태 재검사 통과 |

브라우저에서 직접 주소로 강의를 열면 뒤의 문서가 보이기 전에 스크롤을 시도해 상단에 남았다. 문서가 보이는 첫 프레임에 한 번만 이동하게 수정하고 세 시험별 회귀 검사를 추가했다. PC에서 검색을 닫은 뒤 방향키가 작동하지 않던 문제도 강의로 초점을 복원해 해결했다.

[PC 조건 실험](saa-t3-7-1366-lab.png) · [작은 화면](saa-t3-7-320-start.png) · [SAA 절 재생](saa-t3-7-390-playing.png) · [SAA 문서 복귀](saa-t3-7-390-return.png) · [CLF PC 재생](clf-t1-1-1366-playing.png) · [CLF 문서 복귀](clf-t1-1-390-return.png) · [DVA 조건 실험](dva-t1-1-390-lab.png) · [DVA 문서 복귀](dva-t1-1-390-return.png)

Android에서 DVA 강의 주소로 처음 시작할 때 문항을 기다리지 않고 화면이 먼저 그려져, 창의 너비가 0인 순간에 목차 버튼 폭을 음수로 계산했다. 너비가 확정될 때까지 그리기를 미루고 열 수를 제한했다. 실패를 재현한 테스트가 통과하고 수정한 APK에서 13단계의 채점 없는 마무리와 ‘동기와 비동기’ 절 복귀를 확인했다.

[Android SAA 재생](slide-android-saa.png) · [문서로 돌아온 뒤](slide-android-after.png) · [Android CLF 재생](slide-android-clf.png) · [Android DVA 마무리](slide-android-dva.png)

## Android 내부 테스트

2026-12-24 10:41 KST에 Google Play 내부 테스트로 `1.0.0+6`을 출시했다. Play Console에서 **내부 테스터에게 제공됨**을 확인했다. 지원이 중단된 기기는 없었다. 비공개 테스트(Alpha)의 공개된 코드 5와 임시 버전, 프로덕션, 테스터 목록은 변경하지 않았다. 무선 디버깅으로 확인한 Galaxy Z Fold6의 업데이트 전 기준값은 Google Play 설치본 `1.0.0+5`다.

| 항목 | 확인 결과 |
|---|---|
| 업로드한 번들 | `flutter_app/build/internal-testing/aws-docs-1.0.0-6-internal.aab` · 69,105,042바이트 · 업로드 키 서명 검증 통과 |
| SHA-256 | `D8A8182407878C2115F31073301E0F3B1386B5347BC1FF3B636B20B26B5000E8` |
| 매니페스트 | `kr.ai.leva.awsdocs` · 버전 이름 `1.0.0` · 코드 6 · 최소 SDK 24 · 대상 SDK 36 |
| 자동 검사 | 업로드 전 95건 통과. 버전 표기를 맞춘 뒤 아래 7개 파일에서 Android 미디어 서비스·릴리스 구성·슬라이드·오디오 연동 75건을 재검사했다. 모두 통과했고 기존 회귀와 중복되므로 합산하지 않는다. |

빌드할 때 버전 코드를 인자로 지정하고 슬라이드와 문서 오디오를 함께 켰다. 출시 후 `pubspec.yaml`의 버전도 `1.0.0+6`으로 맞췄다. 운영 웹과 일반 Android 릴리스의 기능 설정은 유지했다. 새 번들을 올릴 때는 코드 6을 재사용하지 않는다.

**Fold6 화면 크기 보조 검사**에서 무선 디버깅으로 측정한 커버 화면 968×2376px, 420dpi, 글자 배율 1.0을 Flutter 위젯 테스트에 적용했다. 세로와 가로로 세 강의의 문장 탐색·조건 실험·채점 또는 복습을 검사해 6건이 통과했다. 처음에는 기본 테스트 디렉터리 밖에서 한국어 어절 줄바꿈이 켜져 정답 문구의 단순 문자열 비교가 4건 실패했다. 선택한 답과 채점 상태를 확인하고 렌더링된 문구에서 어절 결합 문자(`U+2060`)만 제외해 원문과 대조했다. 이 검사는 기기의 실제 앱 실행, 음원 재생이나 접고 펴는 동작을 검증하지 않는다.

### Galaxy Z Fold6 실기기 결과

12월 24일 10:44 KST에 무선 ADB로 `versionCode=6`, `versionName=1.0.0`, `installerPackageName=com.android.vending`을 확인했다. 기기는 SM-F956N, Android API 37, arm64-v8a이며 커버 화면 세로 상태에서 검사했다. 각 강의 경로로 앱을 새로 시작해 첫 단계에서 문장을 표시한 뒤 문장 탐색에서 표시 수 1을 확인했다. 세 강의 모두 조건 실험에서 두 번째 조건을 선택하고 판단 근거를 펼친 뒤 기존 단계로 돌아왔다.

| 강의 | 확인 문제와 마무리 | 문서 복귀와 재생 |
|---|---|---|
| SAA-C03 · 18단계 | Alias 레코드를 선택해 정답과 Zone Apex 해설을 확인했다. | ‘이 절부터 듣기’로 5분 47초 재생 중인 상태를 확인했다. ‘Alias vs CNAME’ 절로 돌아오자 5분 53초까지 진행됐다. 문서에서 강의를 다시 열면 표시했던 문장이 초기화됐다. |
| CLF-C02 · 15단계 | 탄력성을 선택해 정답을 확인하고 정리 단계에 도달했다. | 5분 12초부터 재생 중인 상태를 확인했다. ‘고가용성 · 탄력성 · 민첩성’ 절로 복귀했을 때 5분 17초까지 진행됐다. |
| DVA-C03 · 13단계 | 오디오·확인 문제 없이 문서 복습 안내가 표시됐다. | ‘동기와 비동기’ 절 복귀 후 강의를 다시 열었다. 6초 자동 넘김으로 2단계에 도달했고, 정지 후 7초 동안 그대로 유지됐다. Android 뒤로 가기로 같은 절에 복귀했다. |

**미해결 문제 · 재생 중 바로 정지하면 알림이 간헐적으로 남는다.** SAA에서 재생하면서 문서로 돌아온 뒤 구름사다리의 미디어 세션에 정지 명령을 보냈다. 재생 상태가 `NONE`으로 바뀌고 포그라운드 서비스가 해제됐지만 해당 패키지의 알림 ID 1124 한 건이 후속 조회에서도 남았다. SAA 재검사와 CLF에서는 바로 정지해도 알림이 사라졌다. SAA·CLF 모두 일시정지 후 정지하면 알림이 0건이었다. 검사 종료 시 재생과 알림은 모두 정리됐다.

[알림 잔류 문제의 재현 절차와 비교 결과](../2026-12-24-android-stop-notification.md)를 별도로 기록했다. 시스템 알림창의 터치 동작, 잠금화면과 실제 음성 내용은 별도 검사가 필요하다. 오디오 시각은 앱에 표시된 값이다.

## 재현 명령

`flutter_app`에서 실행한다. 브라우저 검사는 아래 빌드 결과를 로컬 정적 서버로 열고 위 세 경로를 사용한다. 승인된 오디오를 재생하려면 네트워크가 필요하다.

```powershell
flutter analyze --no-pub
flutter test --no-pub -r expanded
flutter test --no-pub --dart-define=slide_lecture=true --dart-define=audio_lecture=true test/slide_lesson_test.dart test/slide_audio_test.dart test/audio_route_identity_test.dart test/release_flag_sync_test.dart
flutter test --no-pub --dart-define=slide_lecture=true --dart-define=audio_lecture=true test/android_release_config_test.dart test/android_audio_service_manifest_test.dart test/slide_lesson_test.dart test/audio_route_identity_test.dart test/slide_audio_test.dart test/release_flag_sync_test.dart test/audio_controller_test.dart
flutter test --no-pub --dart-define=slide_lecture=false test/slide_lesson_test.dart
flutter build web --release --no-pub --no-web-resources-cdn --no-wasm-dry-run --output=build/slides-web --dart-define=slide_lecture=true --dart-define=audio_lecture=true
flutter build apk --debug --no-pub --target-platform android-x64 --dart-define=slide_lecture=true --dart-define=audio_lecture=true
flutter build appbundle --release --no-pub --build-name=1.0.0 --build-number=6 --dart-define=slide_lecture=true --dart-define=audio_lecture=true
```

**공개 전 남은 확인**은 정지 후 알림 잔류 문제, Android 실기기의 한글 조합·화면 낭독·회전·접기와 펼치기·잠금화면·백그라운드 복귀, 모바일 Safari 검사, 기존 SAA 대본 교정 후 청취, 전용 대본 및 음성 검수다.

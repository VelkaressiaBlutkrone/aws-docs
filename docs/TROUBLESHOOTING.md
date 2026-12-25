# AWS Docs Roadmap 트러블슈팅

작성 2026-06-22 · 갱신 2026-12-25 · [작업 인계](../HANDOFF.md) · [진행 목록](../WORKLIST.md)

개발, 빌드, 배포, 모바일 확인 중 반복해서 발생한 문제와 재검사 방법을 정리한다.

## 빠른 진단 순서

1. 현재 브랜치와 추적 상태를 먼저 확인한다.

   ```powershell
   git branch --show-current
   git status --short --branch --untracked-files=all
   ```

2. Flutter 앱 작업은 항상 `flutter_app/`에서 실행한다.

   ```powershell
   cd D:\workspace\awc-docs\flutter_app
   flutter analyze
   flutter test
   ```

3. GitHub Pages용 빌드는 PowerShell에서 실행한다.

   ```powershell
   cd D:\workspace\awc-docs\flutter_app
   flutter build web --release --base-href /aws-docs/ --dart-define=audio_lecture=true
   ```

4. 로컬 모바일 프리뷰는 Pages 배포 조건과 다르다. PWA 설치성은 최종적으로 배포 HTTPS URL에서 확인한다.

## Git과 작업 문서

### HEAD 또는 브랜치가 예상과 다름

증상:

- 작업 중 브랜치가 바뀌어 있거나, 커밋 직전 의도와 다른 브랜치에 있다.
- 공유 워킹트리에서 다른 작업의 흔적이 보인다.

조치:

```powershell
git branch --show-current
git status --short --branch --untracked-files=all
git log --oneline -5
```

- 커밋 직전에는 반드시 현재 브랜치를 다시 확인한다.
- 관련 없는 untracked 파일은 함께 staging하지 않는다.
- 이 레포의 일반 흐름은 `feat/*`에서 작업하고 `develop`으로 PR, `main` 배포다. `main` 직접 작업은 피한다.

### Git 경고: `.config/git/ignore` 접근 거부

증상:

```text
warning: unable to access '<사용자 홈>/.config/git/ignore': Permission denied
```

판정:

- 레포 내부 변경이나 커밋 실패 원인이 아니라 사용자 홈 전역 Git ignore 접근 경고다.
- `git status`, `git diff`, `git add`, `git commit` 자체가 정상 동작하면 작업은 계속해도 된다.

조치:

- 필요하면 사용자 홈의 `$HOME\.config\git\ignore` 권한을 확인한다.
- 레포 작업 중에는 경고를 이유로 추적 파일을 되돌리지 않는다.

### 음성 파일이 수백 개 변경된 것으로 보일 때

- 기존 문서 오디오의 `script.json`과 `audio_meta.json`은 Git에서 관리한다. 승인 상태와 배포 키를 임의로 바꾸지 않는다.
- 슬라이드 검수용 대본, `audio/catalog.json`, 강의별 `track.json`·`measurements.json`과 [검사표](audits/2026-12-24-slide-p2/voice-results.csv)는 소스와 함께 관리한다. 메타데이터 반영과 공개 승인은 별도다.
- 새 녹음은 [제외 목록](audits/2026-12-24-slide-p2/audio/.gitignore)에 따라 보관한다. WAV·MP3·생성 상태 파일·원본 폴더·청취실·압축본을 강제로 추가하지 않는다. 개인 설정과 서명 파일도 제외한다.
- 저장소 루트에서 아래 두 번째 명령의 출력이 있으면 해당 파일을 검토한다.

```powershell
git diff --cached --stat
git diff --cached --name-only | Select-String '(/masters/|\.(wav|mp3|dat|zip|jks|keystore|aab|apk)$|/audio/index\.html$|settings\.local\.json$)'
```

## Flutter 분석과 테스트

### 정적 분석과 회귀 테스트

Flutter 3.47.2로 [현재 검증 명령](../README.md#개발)을 실행한다. 기본 테스트, 오디오 활성화, 슬라이드 비활성화 결과를 구분한다. PowerShell에서는 로그를 파일로 보낸 직후 `$LASTEXITCODE`를 저장한 뒤 마지막 줄을 확인한다.

### 문항 파일을 불러오지 못할 때

1. 자격증이 준비 중이라면 콘텐츠 인덱스의 정책과 도메인별 등록 수량을 확인한다. 문항이 없는 문서는 요청 대상에서 빠진다.
2. 누락 안내가 나오면 다시 시도한다. 계속되면 배포한 파일 경로와 JSON의 자격증·Task·도메인·검증 문항 수가 인덱스와 맞는지 확인한다. 하나라도 맞지 않으면 해당 파일을 제외한다.
3. 실제 배정량이 부족할 때는 새 시험을 시작할 수 없다. 기존 시험은 저장한 문항으로 이어서 풀 수 있다. 오답노트와 리포트는 모든 파일이 복구된 뒤 다시 열어 본다.
4. 재현에는 `flutter test test/question_banks_test.dart test/cert_exam_restore_test.dart`를 사용한다. 저장된 응시 기록을 지울 필요는 없다.

### PowerShell 프로필 경고

증상:

```text
Set-PSReadLineOption: ... The handle is invalid.
```

판정:

- 명령 실행 후 PowerShell 프로필에서 출력되는 환경 잡음이다.
- Flutter, Git 명령의 exit code와 본문 결과가 더 중요하다.

조치:

- 실제 명령이 성공했으면 무시해도 된다.
- 반복 출력이 거슬리면 PowerShell 프로필에서 PSReadLine 설정을 조건부로 감싼다.

## 빌드와 배포

### Git Bash에서 `--base-href /aws-docs/`가 깨짐

증상:

- Git Bash 또는 MSYS 계열 셸에서 `/aws-docs/`가 Windows 경로처럼 변환된다.
- GitHub Pages 빌드가 잘못된 base href를 갖는다.

조치:

```powershell
cd D:\workspace\awc-docs\flutter_app
flutter build web --release --base-href /aws-docs/
```

- Windows에서는 Pages 배포 빌드를 PowerShell에서 실행한다.
- 로컬 루트 프리뷰는 별도로 `--base-href /`를 쓴다.

### 로컬 프리뷰와 Pages 배포 URL이 다름

GitHub Pages:

```text
https://velkaressiablutkrone.github.io/aws-docs/
base href: /aws-docs/
```

로컬 루트 프리뷰:

```powershell
flutter build web --release --base-href /
```

주의:

- 로컬 프리뷰에서 잘 보인 라우트가 Pages에서도 보이려면 `/aws-docs/` base href로 다시 확인해야 한다.
- 이 앱은 `go_router` 해시 라우팅을 사용하므로 딥링크는 `/#/...` 형태를 기준으로 본다.

### main 병합 뒤 이전 화면이 남을 때

저장소 루트에서 원격 main과 배포된 커밋을 대조한다. [배포 워크플로](../.github/workflows/pages.yml)가 끝나기 전에는 이전 버전이 보일 수 있다.

```powershell
git fetch origin main
git rev-parse origin/main
Invoke-RestMethod 'https://velkaressiablutkrone.github.io/aws-docs/version.json' | Select-Object commit, builtAt, runId
```

값이 다르면 해당 커밋의 Pages 빌드와 배포 작업을 확인한다. 일치하면 새 브라우저 프로필에서 다시 열어 캐시 영향을 구분한다. Play 설치본은 별도 출시 이력을 확인한다.

## 슬라이드 강의와 검수 음성

### 학습 문서에서 슬라이드 버튼이 보이지 않음

[기능 설정](../flutter_app/lib/data/slide_lesson.dart)의 기본값은 디버그 모드에서만 켜진다. 현재 Pages는 `audio_lecture=true`로 문서 오디오를 제공한다. 내부 검토용 릴리스에서 슬라이드와 문서 오디오를 둘 다 확인하려면 `--dart-define=slide_lecture=true --dart-define=audio_lecture=true`를 사용한다. Play 코드 6은 SAA·CLF·DVA 한 절씩만 포함한다.

### 검수 음성이 없거나 자동 넘김으로 바뀜

1. [강의별 검사표](audits/2026-12-24-slide-p2/voice-results.csv)의 신규 153편과 [시범본](audits/2026-12-24-slide-p2/audio/track.json) 1편을 구분한다. 새 체크아웃에는 실제 음원이 없다. 원본이 있는 작업 공간에서 [재현 절차](audits/2026-12-24-slide-p2/voice-results.md#같은-작업-공간에서-재현)를 따른다.
2. [검수 로더](../flutter_app/lib/data/slide_narration.dart)는 `localhost`, `127.0.0.1`, `::1`에서만 검수 목록을 읽는다. LAN 주소나 운영 도메인에서는 미승인 음성이 노출되지 않는다. 기기 확인을 위해 공개 승인 목록을 수정하지 않는다.
3. 빌드의 `slide_voice_catalog`에 넣은 SHA-256과 실제 목록, 구간표, MP3를 순서대로 대조한다. JSON을 편집기로 다시 저장할 때 줄바꿈이나 인코딩이 바뀌어도 해시가 달라진다. [줄바꿈 설정](audits/2026-12-24-slide-p2/audio/.gitattributes)을 유지한다.
4. [재생기](../flutter_app/lib/data/slide_playback.dart)는 실제 길이와 구간표가 150ms 넘게 다르면 동기 재생을 중지한다. 원본을 확인한 뒤 구간을 다시 측정하고 대본 내보내기, 검수 빌드와 음원 복사를 순서대로 반복한다. 기존 문서 오디오의 절별 추정 시각은 사용하지 않는다.

### 발음이나 슬라이드 전환이 어색함

- 청취실에서 ‘발음 확인할 강의만’을 누르면 [우선 검토 13구간](audits/2026-12-24-slide-p2/voice-results.md#우선-청취할-구간)으로 이동할 수 있다. 음성 인식은 영문 약어와 한글 발음을 다르게 기록할 수 있다. 해당 구간의 소리와 대본을 함께 확인한다.
- `check-N`은 N단계의 측정값을 확인하라는 표시다. 호흡을 다음 발화로 잘못 잡았는지 듣고, 편집 후 새 WAV·MP3·구간표와 화면 검사 결과를 함께 갱신한다. 중단 후에는 기존 녹음과 일치하는 원본부터 복구한다.
- 고배속 검사에서 짧은 단계가 누락되면 `$env:REVIEW_RATE='3'`, `$env:REVIEW_RESUME='0'`으로 해당 강의만 다시 실행한다. 예를 들어 `flutter_app`에서 검수 웹을 준비한 뒤 `node ../docs/audits/2026-12-24-slide-p2/catalog.test.cjs playwright clf-t3-5`를 실행한다. 단일 검사에서는 `$env:REVIEW_ALL='0'`을 사용한다. 앱 코드가 달라졌다면 기존 성공 결과도 재사용하지 않는다.

### Android에서 정지 뒤 알림이 남음

Fold6의 코드 6에서 재생 중 바로 정지한 뒤 알림 ID 1124가 간헐적으로 남았다. 미디어 세션과 포그라운드 서비스는 종료됐다. 일시정지 후 정지한 검사에서는 알림이 사라졌다. 실기기 재개 시 [재현 절차](audits/2026-12-24-android-stop-notification.md)대로 두 경로의 알림창과 시스템 상태를 함께 기록한다. 브라우저 검사로 이 문제를 종료 처리하지 않는다.

## 문서 오디오

### 오디오 UI가 기본 빌드에 보이지 않음

판정:

- 의도된 동작이다.
- 오디오 기능은 `audio_lecture` dart-define 뒤에 있다.

로컬 오디오 확인 빌드:

```powershell
cd D:\workspace\awc-docs\flutter_app
flutter build web --release --dart-define=audio_lecture=true --base-href /
```

주의:

- 실제 MP3는 검수 전이면 source asset으로 커밋하지 않는다.
- 필요할 때만 `build/web/assets/audio/...` 아래에 복사해 프리뷰한다.

### `play()`가 기기에서만 실패하거나 `NotAllowedError`가 남

원인 후보:

- 사용자 탭 이벤트와 실제 `audio.play()` 사이에 `await`가 끼어 user activation을 잃었다.

조치:

- 버튼 핸들러에서 `controller.play()`가 동기적으로 호출되는지 확인한다.
- asset 확인, 메타 로드, analytics 같은 비동기 작업은 `play()` 앞에 두지 않는다.
- Web DOM 코드는 `package:web` 경계 파일에만 둔다. VM 테스트가 직접 import하면 안 된다.

### Media Session 또는 잠금화면 컨트롤만 불안정

판정:

- 재생 자체와 Media Session 제어는 분리해서 본다.
- Android에서 재생 위치가 이어지면 핵심 재생 상태는 보존된 것으로 볼 수 있다.

조치:

- `AudioController` 상태 변화와 `MediaSessionBinder`의 action handler 연결을 확인한다.
- 터치 판정이 특정 휴대폰 잠금화면에서만 불안정하면 기기/OS UI 이슈로 기록하고, 다른 기기 또는 배포 PWA에서 재검증한다.

### Range 또는 MIME이 맞는지 확인해야 함

공개 승인된 강의의 R2 URL을 사용한다. 아래 예시는 `develop`의 CLF 첫 강의 기준이다. 재합성 브랜치의 해시와 공개본 해시가 다르므로 현재 배포된 버전의 메타데이터로 검사한다.

```powershell
cd D:\workspace\awc-docs\flutter_app
$meta = Get-Content -Raw assets/audio/clf/clf-t1-1/audio_meta.json | ConvertFrom-Json
$sha = $meta.audio.sha256
$url = "https://aws-audio.leva.ai.kr/clf/clf-t1-1/$($sha.Substring(0,8))/lecture.mp3"
py tool/check_audio_range.py $url --expect-sha256 $sha
```

통과 기준:

- HEAD가 2xx 또는 3xx다.
- `Content-Type`이 `audio/mpeg`다.
- `Accept-Ranges: bytes`가 있다.
- `Range: bytes=0-1` 요청이 `206`과 `Content-Range`를 돌려준다.
- 캐시 validator가 있다.
- 기대 SHA-256을 넣은 경우 실제 파일 해시가 일치한다.

## TTS와 메타 생성

### Python 실행기가 없거나 `py`가 동작하지 않음

증상:

- Windows `py` 런처가 없다.
- `python`이 Microsoft Store alias로 연결된다.

조치:

- 설치된 Python의 실제 경로를 확인한다. uv로 관리하는 환경이라면 아래 명령을 쓴다.

```powershell
Get-Command python, py, uv -ErrorAction SilentlyContinue
$py = uv python find --offline 3.13
& $py --version
```

- `boto3`가 필요한 Polly 합성은 boto3가 설치된 Python 환경에서 실행한다.
- `--self-test`와 `resync --dry-run`으로 실제 합성 없이 문제를 좁힌다.
- 시스템 `python`이 정상 등록되어 있으면 아래 예시의 `$py` 대신 `python`을 써도 된다.

### 문서 오디오의 원문과 대본이 달라졌을 때

기존에 안내한 `--meta-only`는 현재 도구에서 지원하지 않는다. 아래 명령은 원문과 대본의 차이를 파일 변경 없이 확인한다. 문서 오디오의 장 정보만 갱신하려면 `chapters --help`를 확인하고 메타데이터 사본에서 먼저 실행한다. 이 절차로 MP3나 슬라이드 구간표가 갱신되지는 않는다.

```powershell
cd D:\workspace\awc-docs\flutter_app
$py = uv python find --offline 3.13
& $py tool/gen_lecture_audio.py --self-test
& $py tool/gen_lecture_audio.py resync --script assets/audio/clf/clf-t1-1/script.json --md assets/content/clf/t1-1.md --dry-run
& $py tool/gen_lecture_audio.py chapters --help
```

주의:

- `audio_meta.json`의 `source.sha256`이 현재 문서와 다르면 오디오가 stale이다.
- `containerChecks.ok=false`면 ID3 또는 컨테이너 문제부터 고친다.
- `reviewStatus=needs_human_review`는 공개 승인 상태가 아니다.

## 로컬 모바일 확인

### PC에서는 열리는데 휴대폰에서 접속 안 됨

원인 후보:

- 서버가 `127.0.0.1`에만 바인딩되어 있다.
- Windows 방화벽 인바운드가 막고 있다.
- 휴대폰과 PC가 같은 네트워크가 아니다.

진단:

```powershell
ipconfig
netstat -ano | Select-String ':8125'
Test-NetConnection 127.0.0.1 -Port 8125
```

조치:

- 서버는 `0.0.0.0:8125`로 연다.
- 일반 웹 화면은 `http://<PC의 LAN 주소>:8125/#/cert/CLF-C02/study/clf-t1-1`에서 확인한다. 미승인 음원이 포함된 검수 빌드는 LAN에 열지 않는다.
- `http://127.0.0.1:8125/`는 휴대폰 자기 자신을 가리킨다. Android에서 PC localhost를 쓰려면 `adb reverse`가 필요하다.

### Windows 방화벽 때문에 LAN 접속이 막힘

임시 허용 규칙:

```powershell
New-NetFirewallRule `
  -DisplayName "AWC Docs Android Audio Preview 8125 TEMP" `
  -Direction Inbound `
  -Action Allow `
  -Protocol TCP `
  -LocalPort 8125 `
  -RemoteAddress LocalSubnet
```

정리:

```powershell
Remove-NetFirewallRule -DisplayName "AWC Docs Android Audio Preview 8125 TEMP"
```

주의:

- 이 규칙은 로컬 Android 프리뷰용 임시 규칙이다.
- 서버를 끈 뒤에도 방화벽 규칙은 별도로 제거해야 한다.

### HTTPS로 접속하면 안전하지 않다는 경고가 뜸

판정:

- 자체 서명 인증서는 Android Chrome/PWA 설치 검증에 안정적이지 않다.
- Windows에서 되더라도 Android 신뢰 저장소와 Chrome 정책에서 막힐 수 있다.

조치:

- 로컬 LAN에서는 HTTP 탭 재생 확인까지만 신뢰한다.
- PWA 설치, standalone 실행, 보안 컨텍스트 의존 기능은 배포 HTTPS URL에서 확인한다.

### "앱 설치" 또는 "홈 화면에 추가"가 보이지 않음

판정:

- 배포 버전에서 설치가 되는데 로컬 LAN에서만 안 되면 앱 구조보다 origin/secure context 조건 문제일 가능성이 높다.

조치:

- 최종 PWA 설치성은 `https://velkaressiablutkrone.github.io/aws-docs/`에서 확인한다.
- 로컬 LAN 결과는 `blocked-local`로 기록한다.
- Android Chrome 플래그 `unsafely-treat-insecure-origin-as-secure`는 보조 수단일 뿐, 게이트 통과 근거로 삼지 않는다.

## 브라우저 자동화와 네트워크 도구

### Playwright 또는 브라우저 플러그인이 바로 안 됨

증상:

- 로컬 번들 Playwright가 `playwright-core`를 찾지 못한다.
- 브라우저 플러그인이 현재 세션에 노출되지 않는다.

조치:

- 브라우저 자동화가 막히면 Flutter 테스트, 직접 HTTP probe, 모바일 수동 확인으로 우회한다.
- 자동화 도구 문제를 제품 결함으로 기록하지 않는다.

### `Get-NetIPAddress`가 거부됨

증상:

- 네트워크 인터페이스 조회가 권한 문제로 실패한다.

조치:

```powershell
ipconfig
```

- IPv4 주소만 필요하면 `ipconfig`가 충분하다.

## 작업 종료 체크리스트

- `git status --short --branch --untracked-files=all`로 의도한 파일만 변경됐는지 확인한다.
- 문서 전용 변경은 `git diff --check`를 통과시킨다.
- 로컬 서버가 있으면 중지한다.
- 임시 방화벽 규칙이 있으면 제거한다.
- 검수용 음원·생성 상태 파일·개인 설정이 스테이징되지 않았는지 확인한다.
- 원격과 로컬 작업 브랜치의 커밋이 같은지 확인하고, develop과 main에 모두 병합된 작업 브랜치만 정리한다.

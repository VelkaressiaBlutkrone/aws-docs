# CLAUDE.md — AWS Docs Roadmap

AWS 자격증을 한국어로, 이해 중심으로 공부하는 통합 학습 로드맵 + 모의고사 정적 사이트.
Flutter Web (Dart) + go_router(해시 라우팅), GitHub Pages 배포. 한국어 콘텐츠.

## 🚫 절대 조건 — 모든 작업에 예외 없이 적용

아래 규칙들은 이 레포의 **어떤 작업에도 우선하는 최상위 규칙**이다. 개별 지시가 이를 명시적으로 면제하지 않는 한 항상 따른다.

### 1. 추측·예상 금지
- 코드·설정·동작·의존성을 **추측하지 않는다.** 모르면 파일을 읽고 명령을 실행해 사실을 확인한 뒤 행동한다.
- "아마 ~일 것이다", "보통 ~하다" 같은 가정에 기반한 변경·답변·커밋을 금지한다.
- 확인이 불가능하면 진행을 멈추고 묻는다. 모르는 것을 아는 척하지 않는다.

### 2. 테스트 코드 우선 (Test-First)
- 모든 기능 추가·수정은 **실패하는 테스트를 먼저 작성**하고, 그 테스트를 통과시키는 최소 구현을 작성한다.
- 테스트 없는 구현 변경을 금지한다. 변경 후에는 반드시 테스트를 실행해 통과를 **눈으로 확인**한다.
- 구체적 테스트·검증 명령은 아래 "빌드·테스트" 절을 따른다.

### 3. 문제 발생 시 코드 분석 우선
- 버그·테스트 실패·예상 밖 동작이 생기면 **추측으로 고치지 않는다.** 먼저 관련 코드·로그·스택트레이스를 읽어 근본 원인을 규명한다.
- 증상만 덮는 임시방편(땜질)을 금지한다. 원인을 설명할 수 있을 때만 수정한다.

### 4. 서브에이전트 작업 범위 강제 (Scope Lock)
- 서브에이전트(Task/Agent)에 작업을 위임할 때는 **수행할 작업의 경계를 명시적으로 못박는다.** 지시문에 "이 작업만 수행하고, 끝나면 보고 후 정지하라. 다른 Task로 진행하거나 명세에 없는 코드를 임의 구현하지 말라"를 항상 포함한다.
- 서브에이전트는 **부여된 단일 Task의 명세만** 구현한다. 플랜의 다음 단계로 넘어가거나, 제공되지 않은 스펙을 추측·즉흥(improvise)하는 것을 **금지**한다. 명세가 부족하면 멈추고 `NEEDS_CONTEXT`로 보고한다.
- 위임 결과는 **항상 컨트롤러가 직접 검증**한다(커밋 로그·파일 구조·테스트). 서브에이전트의 완료 보고를 그대로 신뢰하지 않는다.
- 범위를 벗어난 산출물이 발견되면 수용하지 말고, 미푸시 상태라면 정상 지점으로 reset 후 플랜대로 재구현한다.

### 5. 공유 워킹트리 git 안전 — 커밋 전 브랜치 검증
- 이 레포는 **여러 Claude 세션·서브에이전트가 같은 워킹트리·같은 git HEAD를 공유**한다. 다른 세션/에이전트가 브랜치를 전환하면 내 커밋이 **엉뚱한 브랜치로 샌다**(실제 사고 2026-06-20: WORKLIST 부기 커밋이 동시 세션의 다른 브랜치 위에 안착, cherry-pick으로 복구).
- **커밋 직전 항상** `git branch --show-current`로 의도한 브랜치인지 확인하고 커밋한다. `git checkout -b` 직후라도 편집~커밋 사이에 HEAD가 바뀌었을 수 있다: **checkout → 검증 → 편집 → 재검증 → 커밋.**
- 다른 세션/에이전트의 브랜치는 **강제 이동(`git branch -f`)·reset 금지**(상대 작업 손실; auto-mode classifier도 차단). 내 오커밋은 의도 브랜치로 `git cherry-pick`해 복구하고, 상대 브랜치 정리는 그 세션이 멈춘 것을 확인한 뒤에만(또는 그 세션에서 직접). 상대의 미커밋 untracked 파일은 checkout/reset에도 보존된다. 배경·복구 절차는 메모리 `subagent-git-branch-pollution`.

### 6. 작업 절차 규율
- **계획 우선:** 수정 착수 전에는 읽기 전용 분석만 하고, **수정 대상 파일 목록 + 변경 계획**을 제시해 승인을 받는다. 승인 전 편집 도구를 쓰지 않는다.
- **원인 먼저:** 버그·테스트 실패·예상 밖 동작을 다룰 때는 곧바로 수정하지 말고 원인부터 규명한다. 수정은 원인 보고 후 별도 단계로 진행한다(절대 조건 3 보강).
- **최소 단위:** 큰 변경을 한 번에 하지 않는다. 최소 단위로 쪼개고, 각 수정 뒤 실행할 테스트·검증 명령을 함께 제안한다.
- **단계 요약:** 각 단계가 끝나면 결과를 요약한다.
- **도구 실패 처리:** 도구·명령이 실패하면 **같은 호출을 2회 이상 반복하지 않는다.** 우회하지 말고 [오류 메시지 / 실패한 명령 / 추정 원인 / 다음 대안]을 먼저 보고한다.
- **쓰기 도구는 순차:** 파일을 바꾸는 도구(Edit·Write·Bash 실행)는 한 번에 하나씩 순차로 호출한다. 읽기·검색(Read·Grep·Glob)의 병렬 호출은 허용한다.

## 빌드·테스트

모든 명령은 **`flutter_app/` 디렉터리** 기준이다(레포 루트 바로 아래). 절대 조건 2(Test-First)·3(원인 규명)은 이 절의 명령으로 검증한다.

```sh
cd flutter_app
flutter pub get                 # 의존성 설치(최초·pubspec 변경 시)
flutter test                    # 전체 테스트. 현재 기준선은 아래 표기 참조
flutter test --dart-define=audio_lecture=true test/audio_route_identity_test.dart
flutter analyze                 # 정적 분석 — 0건이 게이트
```

- **테스트 기준선** — 2026-12-24 전체 6,376건 통과, 오디오 플래그 전용 1건은 별도 실행해 통과. [153편 음성·화면 검사](docs/audits/2026-12-24-slide-p2/voice-results.md) · [P2 판본과 음성](docs/audits/2026-12-24-slide-p2/README.md) · [전체 154편 검증 결과](docs/audits/2026-12-24-slide-all/README.md) · [P1 87편 검증 결과](docs/audits/2026-12-24-slide-p1/README.md) · [P0 내부 테스트](docs/audits/2026-12-24-slide-flutter/README.md) · [12월 23일 코드·문서 대조](docs/audits/2026-12-23-code-docs-review.md) · [과거 기록과 날짜별 색인](docs/audits/2026-12-23-test-history.md)
- **테스트 게이트:** 변경 후 `flutter test`가 전부 통과해야 한다. 단일 파일은 `flutter test test/<파일>.dart`. 새 기능·수정은 실패 테스트 선작성(절대 조건 2).
- **분석 게이트:** `flutter analyze` **경고·에러 0건**. 새 항목이 보이면 머지 금지.
- **웹 빌드(배포 산출물 검증):** `flutter build web --release --base-href /aws-docs/` — base-href는 GitHub Pages 경로라서 필수. **Git Bash에서 실행 금지**(MSYS가 `/aws-docs/`를 경로로 변형) — PowerShell로 실행한다([[flutter-build-web-powershell]]).
- **스플래시 검증(선택):** `node tool/verify_splash.mjs [--skip-build] [--throttle <ms>] [--theme dark]` — 보고서·스크린샷은 `build/verify_splash/`. gstack browse 데몬 필요. Flutter 마이너 업그레이드 시 1회 실행 권장.
- **오디오 발행 게이트:** 강의 mp3는 번들이 아니라 R2(`https://aws-audio.leva.ai.kr`, 불변 키 `{family}/{taskId}/{sha8}/lecture.mp3`)에서 서빙된다. 승인 문서 추가·재합성 후 `py tool/publish_audio.py <docId> --verify`, 릴리스 전 `py tool/publish_audio.py --verify-all`이 전수 PASS여야 한다(wrangler 로그인 필요). 설계: `docs/superpowers/specs/2026-09-03-audio-r2-hosting-design.md`.
- **보안 규칙 테스트(선택):** `cd tool/firestore_rules_test && npm ci && npm test` — Firestore 에뮬레이터(Java 필요)로 레포 루트 `firestore.rules`를 검증한다. 규칙·테스트가 바뀌는 PR에서는 `firestore-rules` 워크플로가 자동으로 돈다(필수 체크 아님). **콘솔에 배포된 실제 규칙과 맞추는 것은 사용자 작업이다.** 참고: Flutter 전용 툴링은 `flutter_app/tool/`, 레포 수준 툴링은 루트 `tool/`이다.
- **node 도구 테스트:** `cd flutter_app && node tool/review.test.mjs` · `node tool/prescreen.test.mjs`(node:test 내장 러너 — 파일을 직접 실행하면 되고 실패 시 exit 1이다. 2026-10-30 실측). 검수 도구(`review.mjs`·`prescreen.mjs`)를 바꾸거나 `CERTS`·`flipAllowlist`를 손대면 돌린다. ⚠️ **2026-10-30부터 CI(`test` 체크)가 `tool/*.test.mjs`를 글롭으로 돌린다** — 그 전에는 CI에 없어서 레드가 조용히 남았다(#285 교훈 10).
- **CI·배포:** `develop`·`main` 대상 PR마다 `.github/workflows/ci.yml`이 `node 도구 테스트 → pub get → analyze → test → test(릴리스 dart-define)`를 돌린다(마지막 단계는 `pages.yml`이 켜는 `audio_lecture`로 대상 파일만 돌린다 — `release_flag_sync_test.dart`가 동기를 지킨다) — 머지 전 녹색 필수. node 단계는 Flutter 앞에 둬서 1초 만에 레드가 나게 했고, 체크 이름은 브랜치 보호의 필수 체크라 `test` 하나를 유지한다(새 job으로 쪼개면 필수 목록에 없어 게이트가 안 된다). `main` 푸시 시 `pages.yml`이 `pub get → build web → version.json 기록 → GitHub Pages 배포`를 자동 수행한다. 라이브 커밋은 `https://velkaressiablutkrone.github.io/aws-docs/version.json`의 `commit`으로 확인한다. 브랜치 전략상 `main`에는 PR 머지로만 들어간다.
- **Flutter 버전 고정:** 두 워크플로 모두 `flutter-version: 3.47.2`. 로컬도 같은 버전을 쓴다(SDK 디렉터리에서 `git checkout <버전>`). 올릴 땐 두 파일을 한 PR에서 바꾸고 같은 PR에서 `verify_splash`·전체 테스트를 돌린다.

## Design System
시각/UI 결정을 하기 전에 **항상 `DESIGN.md`를 먼저 읽으세요.**
폰트(Pretendard + JetBrains Mono), 색(액센트 = verified 틸 `#0E8175`, 라이트 기본 + 다크),
간격(8px 베이스), 레이아웃, 모션, 그리고 "정직함의 시각화" 브랜드 규칙이 모두 거기 정의돼 있습니다.
명시적 사용자 승인 없이 벗어나지 마세요. QA/리뷰 시 DESIGN.md와 어긋나는 코드를 플래그하세요.

핵심 원칙: "파는 곳이 아니라 공부하는 곳처럼." 반(反)마케팅 에디토리얼 — 보라 그라데이션,
스톡 사진, 3단 아이콘 그리드, 그라데이션 CTA 같은 AI 슬롭 금지. 절제가 곧 브랜드.

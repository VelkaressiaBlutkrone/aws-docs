# 구름사다리 — AWS 자격증 학습과 모의고사

AWS 자격증을 한국어로 공부하는 Flutter 앱입니다. 학습 문서에서 판단 기준을 익히고, 모의고사에서 틀린 문항은 해설과 관련 문단으로 돌아가 복습할 수 있습니다. 웹은 GitHub Pages에 배포하며 Android도 같은 코드로 빌드합니다.

[웹에서 학습하기](https://velkaressiablutkrone.github.io/aws-docs/) · [진행 중인 작업](WORKLIST.md) · [2026-12-23 코드·문서 검토](docs/audits/2026-12-23-code-docs-review.md)

> 비공식 학습 사이트입니다. 응시 전 반드시 AWS 공식 시험 가이드를 단일 진실 공급원으로 확인하세요.

## 구성

- **자격증 맵** — 입문~전문 단계별 12개 자격증, 목표별 추천 순서, 자격증별 학습 로드맵
- **공식 시험 가이드 본문** — 도메인·Task·세부 항목을 한국어로 (12개 자격증, 런타임 로드)
- **한국어 학습 요약본** — 자격증별 우선 학습 포인트·시험 범위 밖 항목·활용법
- **학습 콘텐츠** — 2026-12-23 기준 9개 자격증의 학습 문서 154편을 제공합니다. 이 중 8개 자격증에 검증 문항 2,288개가 있습니다.

  | 자격증 | 학습문서 | 문항 | 공개(검수 통과) | 모의고사 |
  |---|---|---|---|---|
  | CLF-C02 | 19 | 301 | 301 | ✅ 개방 |
  | SAA-C03 | 24 | 360 | 360 | ✅ 개방 |
  | SOA-C03 | 20 | 300 | 300 | ✅ 개방 |
  | DEA-C01 | 17 | 256 | 256 | ✅ 개방 |
  | MLA-C01 | 12 | 321 | 321 | ✅ 개방 |
  | SCS-C03 | 16 | 240 | 240 | ✅ 개방 |
  | AIF-C01 | 14 | 210 | 210 | ✅ 개방 |
  | AIP-C01 | 20 | 300 | 300 | ✅ 개방 |
  | DVA-C03 | 12 | 0 | 0 | 문항 준비 중 |

  통합 모의고사는 도메인별 검증 문항이 배정량을 충족하면 열립니다. 연습 세트는 AIP-C01이 75문항, 나머지 개방 자격증은 65문항입니다.
- **문서 탐색** — 자격증 상세에서 도메인별로 열어 본 문서를 확인합니다. 문서 안에서는 목차로 원하는 절에 이동하고 끝에서 이전·다음 문서를 열 수 있습니다. 열람 표시는 본문을 연 기록입니다.
- **로딩 오류** — 문항 파일이 빠지면 실제로 읽은 문항으로 도메인별 수량을 확인합니다. 수량이 부족하면 다시 시도하거나 저장된 시험을 이어서 풀 수 있습니다.
- **출제 방식** — 선택지 순서를 응시마다 셔플하고(정답 위치 쏠림 방지), Task 연습/시험은 풀에서 5문항을 무작위 차출해 매번 다른 조합을 낸다
- **학습 일정과 오디오** — 여러 일정을 만들고 진행 상황을 확인합니다. 공개 승인된 오디오 강의는 CLF-C02 19편, SAA-C03 20편입니다.
- **반응형** — 데스크톱은 상단 메뉴, 모바일(폭 768px 미만)은 햄버거 드롭다운

### 학습 루프

로그인 없이 학습할 수 있습니다. 기록은 웹에서는 브라우저에, Android에서는 앱 전용 공간에 저장됩니다. Google 계정으로 로그인하면 Firebase를 통해 응시·열람·일정 기록을 동기화합니다. 진행 중인 시험은 해당 기기에서 이어 풉니다. 의견 전송과 문항 오류 신고에는 로그인이 필요합니다. [개인정보처리방침](flutter_app/web/privacy.html)과 [계정 삭제 안내](flutter_app/web/delete-account.html)를 참고하세요.

- **오답노트** — 틀린 문항만 모아 다시 풀기 (`/cert/:code/review`)
- **약점 리포트** — Task별 정답률 (`/cert/:code/report`)
- **학습 진행률** — 문서 열람률 · 최고 정답률 · 마지막 응시일
- **약점 집중 모의고사** — 통합 모의고사가 열린 자격증에서 복습을 제외한 응시가 3회 쌓이면 자주 틀린 Task를 가중 출제합니다. (`/cert/:code/exam/weak`)

## 기술 스택

- **Flutter (Dart)** — 앱 코드는 `flutter_app/`, 웹 라우팅은 `go_router` 해시 전략
- **디자인 시스템** — `DESIGN.md`가 단일 진실 공급원, `flutter_app/lib/theme/app_theme.dart`가 구현
  (Pretendard + JetBrains Mono, 액센트 = verified 틸 `#0E8175`, 라이트 기본 + 다크)
- **자격증 데이터** — `flutter_app/lib/data/site_data.dart`
- **공식 시험 가이드** — `flutter_app/assets/exam_guides/{code}.json` (런타임 로드)
- **학습 콘텐츠 인덱스** — `flutter_app/lib/data/content_index.dart` + `assets/content/{cert}/`
- **상태 저장** — `local_kv`와 플랫폼별 저장소, 선택적 동기화는 `lib/data/cloud/`

## 디렉터리

```
flutter_app/
  lib/
    app_router.dart        # go_router 라우트 정의 (해시 라우팅)
    data/                  # 자격증/콘텐츠 데이터 + 학습 루프 엔진
                           #   site_data, content_index, history_store,
                           #   wrong_answer_index, task_score_report,
                           #   study_progress, weighted_exam, mock_exam …
    models/                # Certification, ExamGuide, Question, ExamSession …
    pages/                 # Home, CertDetail, StudyDoc, Quiz, Exam,
                           #   CertExam, Review, Report, Plan, Audio, Notices, Feedback
    content/               # markdown_parser, study_markdown_view, quiz_widgets
    theme/                 # app_theme (DESIGN.md 구현), theme_scope
  assets/
    exam_guides/           # 12개 자격증 공식 가이드 JSON
    content/{cert}/        # 학습문서(.md) + 문항(.questions.json)
                           #   clf, saa, soa, dea, mla, scs, aif, aip, dva(문서만)
    audio/                 # 강의 대본과 메타데이터. 공개 MP3는 R2에서 제공
    exam_summaries.json    # 한국어 학습 요약본
    fonts/                 # Pretendard, JetBrains Mono
  test/                    # 콘텐츠·학습 동작·동기화·플랫폼 회귀 테스트
DESIGN.md                  # 디자인 시스템 (시각 결정 전 필독)
docs/                      # 설계 스펙·플랜·핸드오프·트러블슈팅
```

## 개발

```bash
cd flutter_app
flutter pub get --enforce-lockfile
flutter run -d chrome --dart-define=audio_lecture=true
```

CI는 Flutter 3.47.2를 사용합니다. 개발 모드에서 [슬라이드 강의 154편](docs/audits/2026-12-24-slide-all/README.md)을 확인할 수 있습니다. Pages 배포에서는 문서 오디오만 켭니다. [슬라이드 전용 음성](docs/audits/2026-12-24-slide-p2/voice-results.md)은 로컬 검수 중이며 음원은 저장소에 포함하지 않습니다.

```bash
cd flutter_app
node tool/prescreen.test.mjs
node tool/review.test.mjs
node tool/splash.test.mjs
flutter analyze
flutter test
flutter test --dart-define=audio_lecture=true test/audio_route_identity_test.dart test/slide_lesson_test.dart test/slide_audio_test.dart
flutter test --dart-define=slide_lecture=false test/slide_lesson_test.dart --name "진입하고 돌아갈 때|직접 주소에서|문서 상단|잘못된 판본"
```

[트러블슈팅](docs/TROUBLESHOOTING.md)에서 빌드, 배포, 모바일 확인과 음성 검수 문제를 진단할 수 있습니다.

## 빌드

> Windows에서는 `--base-href` 경로가 Git Bash(MSYS) 경로 변환으로 깨질 수 있으므로 **PowerShell에서 실행**하세요.

```bash
cd flutter_app
flutter build web --release --base-href /aws-docs/ --dart-define=audio_lecture=true
```

산출물: `flutter_app/build/web`

Android 릴리스는 서명 설정 후 `flutter_app/`에서 `pwsh -File tool/build_android_release.ps1`로 빌드합니다. [제품화 로드맵](docs/plans/2026-11-18-productization-roadmap.md)에 테스트 단계와 확인 기준이 있습니다.

## 배포

GitHub Pages 프로젝트 페이지 기준으로 자동 배포됩니다.

- Repository: `https://github.com/VelkaressiaBlutkrone/aws-docs`
- Pages URL: `https://velkaressiablutkrone.github.io/aws-docs/`
- Base href: `/aws-docs/`
- Workflow: `.github/workflows/pages.yml` (Flutter web 빌드 → Pages 배포)

저장소 Settings → Pages에서 Source를 **GitHub Actions**로 설정한 뒤 `main` 브랜치에 push하면 자동 배포됩니다.

## 콘텐츠 추가

새 학습 문서/문항을 추가할 때는 `flutter_app/lib/data/content_index.dart`에 `ContentEntry`를 한 줄 등록합니다.
문항은 `verified: false`로 작성합니다. 사람이 공식 출처와 정답·해설을 검수한 뒤에만 공개합니다. 문항의 `section`과 본문 제목 앵커, 인덱스의 `questionCount`, [검수 원장](docs/review-ledger)을 함께 확인하세요. [검수 도구](flutter_app/tool/review.mjs)와 [원장 테스트](flutter_app/test/review_ledger_test.dart), [README 대조 테스트](flutter_app/test/public_content_test.dart)에 세부 규칙이 있습니다.

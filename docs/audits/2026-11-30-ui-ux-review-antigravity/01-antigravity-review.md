# 1. 총평

「구름사다리」는 **"조용한 레퍼런스"**(`DESIGN.md`)라는 방향성을 실제 제품에 드물게 잘 구현했습니다. 웜 페이퍼(`#FBFAF8`)와 절제된 틸(`#0E8175`), `Pretendard` 어절 단위 줄바꿈(`keep-all`), 검증 문항·시험 수명(`MLA-C02 전환 예정` 등)의 정직한 표기, 다크 모드 표면 재설계, 그리고 `TouchTarget`·`FocusRing`·`contrast_scan` 같은 테스트 가드 체계는 수준이 매우 높습니다.
다만 **데이터 손실·과업 이탈을 부르는 P0 결함 4건**(미답 시험 무확인 즉시 제출, 학습 일정 무확인 즉시 삭제, 일정 `재분배`의 `id` 누락 저장 실패, `/audio`·`/notices`·`/feedback`의 뒤로가기 부재)이 라이브 코드에 남아 있습니다.
정보 구조 면에서는 **홈의 자격증 5중 반복**과 **자격증 상세(`/cert/:code`)에 통합 모의고사·오디오 진입점이 빠지고 24개 문서 아래에 도구가 파묻힌 구조**가 복귀·시험 직전 학습자의 핵심 동선을 크게 늘립니다.
또한 모바일 학습문서 표 우측 잘림, 모바일 퀴즈/시험 헤더 제목 실종(`IAM — ... /`), 모바일 아젠다 진행률 `진...` 절단, 후발 페이지 4종의 데스크톱 1,440px 전폭 붕괴, `surface2` 위 대비 미달 3건, 해요체 혼용 8곳을 정리하면 제품 완성도가 한 단계 도약합니다.
아래 리뷰는 스크린샷 116장과 `flutter_app/lib` 소스 전체를 대조한 결과이며, 캡처가 없는 로그인·실재생·다크 일부 상태는 **「미확인」**으로 구분했습니다.

---

# 2. 정보 구조와 핵심 여정

## 현재 정보 구조 진단
현재 라우트(`app_router.dart:28-186`)는 `/cert/:code` 아래에 `study/:taskId`(→`quiz`/`exam`), `exam`, `exam/weak`, `review`, `report`, `plan`, `audio`가 모두 매달린 **자격증 중심 허브 구조**입니다. 그러나 실제 화면 진입점은 거꾸로 **홈에 기능별(단계·추천 순서·로드맵·학습 문서·모의고사·일정)로 흩어져 있고**, 정작 자격증 허브(`/cert/:code`)에는 `exam`과 `audio` 진입점이 빠져 있어(`learning_content_section.dart:113-282`) 사용자가 자격증 안에서 완결된 학습 루프를 돌지 못합니다.

## 페르소나별 핵심 여정 분석

### 1) 첫 방문자 — 목표: *나에게 맞는 자격증을 고르고 첫 학습 문서를 열어 연습 5문항을 푼다*
- **도달 단계 수:** 최소 **4~6단계** + 장거리 스크롤 3회(권장: **3단계**)
  1. 홈 진입(`d-empty-home-1.png`, `m-empty-home-1.png`) → 주 CTA **`추천 순서 보기`** 탭 → `추천 순서` 섹션(`d-home-4.png`)으로 스크롤.
  2. **막힘 ① (`AG-11b`):** `추천 순서` 6개 카드(`paths_section.dart:23-42`)와 그 아래 `로드맵` 12개 카드(`roadmap_section.dart:31-62`)가 **모두 클릭 불가한 정적 텍스트**입니다. 사용자는 다시 위로 스크롤하거나 아래 `상세 학습 문서`까지 내려가야 합니다.
  3. **막힘 ② (`AG-11b`):** `Foundational` / `Associate` 카드의 링크 문구가 **`공식 가이드 보기 →`**(`levels_section.dart:84`, `d-home-2.png`)여서 외부 AWS 공식 문서로 나가는 링크로 오인합니다.
  4. `/cert/SAA-C03` 진입(`d-empty-cert-1.png`, `m-empty-cert-1.png`) → **막힘 ③ (`AG-05`):** 정적 `한국어 학습 요약본`이 데스크톱 1화면·모바일 1.5화면을 가득 채워 첫 학습 문서조차 스크롤 전에는 보이지 않습니다.
  5. `Task saa.t1.1` 탭 → 학습 문서 진입(`d-study-1.png`) → 끝까지 스크롤 → `연습 문제 풀기 (15문항)` 탭(`d-study-end.png`) → **막힘 ④ (`AG-08`, `AG-16`):** 실제로는 `1 / 5`만 출제되고(`d-quiz-1.png`), 5문항 완료 후 결과 화면(`quiz_page.dart:193-218`)에 `학습문서로`/`다음 Task`/`다시 풀기` 버튼이 전혀 없습니다.

### 2) 복귀 학습자 — 목표: *오늘 일정 항목을 확인하고 이어서 학습·복습하거나 오디오를 듣는다*
- **도달 단계 수:**
  - 오늘 일정 항목 열기: **3단계** — 홈 due 배너(`일정 보기 →`, `d-home-1.png`) → **막힘 ① (`AG-23a`):** 일정이 1개뿐인데도 `PlanListView`(`d-plan-1.png`)에서 카드를 한 번 더 눌러야 아젠다(`d-plan-agenda-1.png`)에 도달합니다.
  - 이어서 읽을 학습문서 찾기: **3단계 + 탐색 마찰** — 홈 첫 화면에 "학습 중인 SAA-C03" 카드가 없고(`AG-11a`), `/cert/SAA-C03`에 들어가도 24개 카드에 `열람 완료` 표식이 없어(`d-cert-2.png`, `learning_content_section.dart:52-97`) 내가 어디까지 읽었는지 알 수 없습니다(`AG-19`).
  - 오디오 강의 듣기: 홈 헤더 `오디오` 탭 → **막힘 ② (`AG-04`):** `home_page.dart:277`이 `context.go('/audio')`를 호출해 `/audio`(`d-audio-1.png`, `m-audio-1.png`)에서 뒤로가기(`‹`)가 사라져 홈으로 돌아갈 수 없습니다.

### 3) 시험 직전 학습자 — 목표: *통합·약점 모의고사를 풀고, 오답노트와 약점 리포트로 취약 개념을 집중 보강한다*
- **도달 단계 수:**
  - 자격증 상세 → 통합 모의고사: **도달 불가(`AG-05`)** — `/cert/SAA-C03`에 통합 모의고사 진입점이 아예 없어 홈으로 나간 뒤 `모의고사` 섹션(`d-home-end3.png`)까지 스크롤해야 합니다.
  - 자격증 상세 → 오답노트 / 약점 리포트 / 약점 모의고사: **2단계 + 2,600px 이상 스크롤(`AG-05`)** — 24개 학습문서 카드를 전부 지나야 맨 아래에서 발견됩니다(`learning_content_section.dart:152-282`).
  - 모의고사 진행 중: **치명적 막힘(`AG-01`)** — 상시 노출된 우상단 `[✓ 제출]`을 실수로 한 번 누르면 미답이 남아 있어도 확인 없이 즉시 `0 / 65` 제출됩니다(`d-submit-dialog.png`, `m-submit-dialog.png`).
  - 약점 리포트 확인: **막힘(`AG-10`)** — 정작 약점(67%)인 Task가 `미응시` 3개 아래에 묻혀 모바일 첫 화면에서 잘리고(`m-report-1.png`), 오답노트에는 `전체 오답 한 번에 복습` 기능이 없어 Task마다 따로 들어가야 합니다(`d-review-1.png`).

---

# 3. 화면별 리뷰

## 3.1 홈 (`/`)
- **목적:** 첫 방문자에게 서비스 가치와 자격증 선택 경로를 제시하고, 복귀 학습자를 진행 중 학습·일정·시험으로 최단 경로 연결합니다.
- **관찰:**
  - `d-home-1.png`, `t-home-1.png`, `m-home-1.png`: 히어로 배지+제목+설명 아래 `추천 순서 보기`·`모의고사 구성` 버튼이 데스크톱(1,132px)·태블릿(772px)에서도 전폭 2단으로 늘어납니다. 그 아래 due 배너(`오늘 학습할 항목 1개 · 지난 일정 1개`), 외부 AWS 링크 칩 3개(`SourcesRow`), 이후 12개 자격증이 `단계`→`추천 순서`→`로드맵`→`상세 학습 문서`→`모의고사`(+잠긴 약점 행 7줄)→`학습 일정` 순으로 5회 반복됩니다(`d-home-2.png`~`d-home-end.png`).
  - `d-empty-home-1.png`, `m-empty-home-1.png`: 첫 방문 시 due 배너만 빠지고 동일한 긴 히어로+외부 링크가 첫 화면 전체를 차지합니다. `ResumeExamSection`과 `_noticeBanner` 실제 렌더는 **「미확인」**(캡처 없음, 소스는 `home_page.dart:212-250,316-322` 확인).
- **문제:**
  1. **`AG-18` 히어로 버튼 전폭 팽창 & 그리드 우측 빈 띠:** `HomeButton`(`home_bits.dart:157-166`)의 `Container(alignment: Alignment.center)`가 폭 제한 없이 `maxWidth`를 먹어 `Wrap` 안에서도 1,132px 전폭이 됩니다. `_CertCard`(`levels_section.dart:53`, `width: 320`)와 `ContentCertCard`(`content_cert_card.dart:36`, `width: 380`)가 고정 폭이라 데스크톱 1,132px 내부에서 각각 140px·356px의 불규칙한 우측 여백을 만들고, 같은 행 카드 높이도 제각각입니다(`d-home-2.png`, `d-home-end4.png`).
  2. **`AG-11a` 복귀 학습자 진입 부재 & 5중 반복:** 이미 학습 중인 SAA-C03이 있는데도 첫 화면에 "학습 중인 자격증" 진입 카드가 없고, `ExamsSection`(`exams_section.dart:59-117`)이 미응시 7개 자격증의 잠긴 약점 행(`0/3`)까지 전부 펼쳐 모바일 2화면(`m-home-end4.png`, `m-home-end3.png`)을 소모합니다.
  3. **`AG-11b` 클릭 불가 추천 순서·로드맵 & 오인 CTA:** `PathsSection`·`RoadmapSection` 카드에 `FocusTap`이 없어 막다른 길이고, `_CertCard`의 `공식 가이드 보기 →`는 내부 라우트(`/cert/:code`)인데 외부 공식 문서처럼 읽힙니다.
  4. **`AG-04` 헤더 `오디오` 스택 교체:** `home_page.dart:277`의 `'오디오': () => context.go('/audio')`가 뒤로가기 스택을 지웁니다.
  5. **`AG-29` 푸터 개발자 어휘·해요체:** `footer_section.dart:21`의 `'단일 진실 공급원으로 확인하세요.'`는 `DESIGN.md:179-180` 보이스 규칙 두 가지를 동시에 위반합니다.
- **데스크톱 vs 모바일 차이:** 모바일(`m-home-1.png`, `m-home-2.png`)에서는 외부 출처 칩 3개가 세로로 3줄(약 150px)을 차지해 첫 화면에 자격증 카드가 한 장도 보이지 않고, `_CertCard(width: 320)`가 342px 내부 폭보다 22px 좁아 우측이 살짝 비며, due 배너의 `지난 일정 1개`가 `지난 일정\n1개`로 외톨이 줄바꿈됩니다(`AG-33`).
- **개선:**
  - `home_bits.dart:157-165` `HomeButton`: `alignment: Alignment.center`를 제거하고 `IntrinsicWidth` 또는 `Row(mainAxisSize: MainAxisSize.min)` + `Padding(horizontal: Gap.xl)`(최소 높이 44dp, 데스크톱 인라인 배치·모바일 `<480px`에서만 전폭)로 수정합니다.
  - `home_page.dart:310-331`: 학습 이력(`ViewedDocsStore` / `HistoryStore` / `StudyPlanStore`)이 있는 자격증이 1개 이상이면 히어로 패딩을 `top: Gap.xl, bottom: Gap.lg`로 축소하고, due 배너 바로 아래에 **「학습 중인 자격증」 카드 스트립**(열람 `N/M` · `모의고사 →` · `일정 →` · `오답노트 →` 바로가기)을 배치합니다.
  - `levels_section.dart:27-88` & `content_cert_card.dart:36`: 고정 `width: 320` / `380` `Wrap`을 `LayoutBuilder` 기반 **반응형 균등 컬럼**(≥1024px 3열, 640~1023px 2열, <640px 1열 전폭, 행 단위 `IntrinsicHeight`)으로 교체하고, `_CertCard`에 검증 문항 수·열람 진도를 통합 표기하며 CTA를 **`학습 시작 →`**(열람 이력 있으면 **`이어서 학습 →`**, 준비 중이면 **`시험 가이드 보기 →`**)으로 변경합니다.
  - `exams_section.dart:59-117`: 잠긴 약점 모의고사(`!unlocked`)는 홈에서 7줄 개별 나열 대신 해금된 항목만 행으로 표시하고, 미해금 시 1줄 요약(`약점 집중 모의고사는 자격증별 3회 응시 후 열립니다`)으로 압축합니다.
  - `paths_section.dart:23-42`: 각 경로의 자격증 이름을 탭 가능한 칩(`FocusTap` → `context.push('/cert/$code')`)으로 전환합니다.
  - `home_page.dart:277`: `context.go('/audio')` → `context.push('/audio')`로 변경하고, `SourcesRow`는 푸터 바로 위로 내려 첫 화면 탐색을 방해하지 않게 합니다.
  - `footer_section.dart:21`: `'비공식 학습 사이트 · 응시 전 반드시 AWS 공식 시험 가이드에서 최신 출제 범위를 확인하시기 바랍니다.'`로 수정합니다.

---

## 3.2 자격증 상세 (`/cert/:code`)
- **목적:** 선택한 자격증의 시험 구조(합격선·도메인)를 파악하고, 학습문서·모의고사·오답노트·약점 리포트·일정·오디오로 이동하는 중심 허브입니다.
- **관찰:**
  - `d-cert-1.png`, `t-cert-1.png`, `m-cert-1.png`: 상단 `Associate` + 제목 + 설명 + `FactPill` 4개 아래에 `한국어 학습 요약본`(`SummaryBlock`)이 데스크톱 1화면 전체·모바일 1.5화면을 점유합니다. `d-cert-life-1.png`, `m-cert-life-1.png`(MLA-C01)의 `MLA-C02 전환 예정` 배너는 정보 계층과 톤이 매우 적절합니다.
  - `d-cert-2.png`~`d-cert-4.png`: `학습 콘텐츠 · 검증 문항` 아래 진행률 배너(`문서 열람 2/24 · 최고 정답률 87% · 마지막 응시 2026-11-29`)와 24개 Task 카드가 `Task saa.t1.1` 형태로 평면 나열됩니다.
  - `d-cert-end2.png`, `d-cert-end.png`: 하단에 공식 시험 가이드 4개 도메인 아코디언(`도메인 1` 펼침, `2~4` 접힘)과 평문 `출처: https://...`가 위치합니다.
- **문제:**
  1. **`AG-05` 핵심 도구 2종 누락 + 4종 매몰:** `learning_content_section.dart:113-282`에 **통합 모의고사(`/cert/:code/exam`)**와 **오디오 강의(`/cert/:code/audio`)** 진입 카드가 **아예 없습니다**. 존재하는 4개 도구(`학습 일정`, `약점 리포트`, `약점 집중 모의고사`, `오답노트`)도 24개 Task 카드 맨 아래(데스크톱 >2,600px, 모바일 >3,500px)에 매몰되어 있습니다.
  2. **`AG-19` `Task saa.t1.1` 슬러그 노출·열람 상태 부재·Task 수 괴리:** `learning_content_section.dart:72`가 `e.taskId.replaceAll('clf-t', '').replaceAll('-', '.')`로 CLF 접두사만 제거해 SAA 외 7개 자격증이 전부 `Task saa.t1.1`처럼 노출됩니다. 또한 상단 필은 `Task 14`, 진행 배너는 `2/24`인데 24개 문서가 14개 공식 Task를 세분화했다는 설명이 없고, 어느 2개를 열람했는지 카드에 표시되지 않습니다(`ViewedDocsStore` 미전달).
  3. **`AG-14` 폭 불일치:** `cert_detail_page.dart:141`이 토큰에 없는 `maxWidth: 900`을 하드코딩해 `AppHeaderShell(1180px)`과 좌우 축이 약 140px 어긋납니다(`d-cert-1.png`).
  4. **`AG-29`, `AG-32`:** `summary_section.dart:57`에 해요체(`확인하세요.`), `official_guide_section.dart:40-47`의 출처 URL 클릭 불가, 모바일 헤더(`m-cert-1.png`)가 `CodePill(SAA-C03)` 뒤에 `AWS Certified S...`로 잘려 자격증명이 식별되지 않습니다.
- **데스크톱 vs 모바일 차이:** 모바일(`m-cert-1.png`, `m-cert-2.png`)에서는 `SummaryBlock`만으로 첫 1.5화면이 끝나고, Task 카드가 좌측 3줄 제목 + 우측 `학습문서 →`로 압박되며, 헤더가 `AWS Certified S...`로 절단됩니다.
- **개선:**
  - `cert_detail_page.dart:141`: `maxWidth: 900` → `Layout.measure`(1080px) 또는 `Layout.content`(1180px)로 통일하고, `AppHeader.document` 제목은 모바일·좁은 폭에서 `cert.title.replaceFirst('AWS Certified ', '')`을 사용합니다(`AG-32`).
  - `cert_detail_page.dart:152-166`: `CertHeaderSection` + `ResumeExamSection` 바로 아래(요약본 위!)에 **2×3(모바일 2×3 컴팩트 타일) 「학습 도구 허브」**를 신설합니다: ① **통합 모의고사**(`/exam`, 준비 중이면 비활성+사유) ② **약점 집중 모의고사**(`/exam/weak`, 잠금 시 `N/3`) ③ **오답노트**(`/review`, 오답 N건 배지) ④ **약점 리포트**(`/report`) ⑤ **학습 일정**(`/plan`) ⑥ **오디오 강의**(`/audio`, 승인 오디오 보유 시 표시).
  - `summary_section.dart:10-64`: `SummaryBlock`은 `ExpansionTile`로 감싸 기본 접힘(첫 줄 `summary.purpose` 2줄 미리보기 + `시험 요약 펼치기`) 처리하거나, 열람/응시 기록(`progress.hasAny`)이 있는 복귀 사용자에게는 기본 접힘으로 전환합니다. 라인 57 문구를 `'비공식 학습 요약본 · 최신 세부 항목은 공식 안내서에서 확인하시기 바랍니다.'`로 수정합니다.
  - `learning_content_section.dart:72`: 정규식 `e.taskId.replaceFirst(RegExp(r'^[a-z]+-t'), '').replaceAll('-', '.')`로 교체해 `Task 1.1`로 정제하고, `Set<String> viewedTaskIds`를 전달받아 열람 완료 카드에 `AppBadge(label: '열람함', bg: c.accentWeak, fg: c.accentStrong)`을 표시하며 `entry.domain` 기준으로 도메인 헤더(`도메인 1 · 5개 문서`)를 묶습니다.
  - `official_guide_section.dart:40-47`: 평문 URL을 `FocusTap` + `TouchTarget` + `openLink(guide.sourceUrl)` 기반 `공식 Exam Guide 원문 보기 ↗` 칩으로 교체합니다.

---

## 3.3 학습 문서 (`/cert/:code/study/:taskId`)
- **목적:** AWS 개념의 "왜"를 책처럼 집중해 읽고, 학습 직후 연습 퀴즈나 Task 시험으로 이해를 검증합니다.
- **관찰:**
  - `d-study-1.png`~`d-study-4.png`, `t-study-1.png`: 검수 메타 칩 6개 + `IAM — 자격증명·권한·페더레이션` + 구분선 아래 동일한 제목이 한 번 더 나오고, 체크리스트·`🎯 왜 중요한가` 콜아웃·표·`🧠 원리` 인용 블록이 이어집니다.
  - `m-study-3.png`, `m-study-4.png`: 3열 용어 표의 우측 열(`한 줄 풀이`)이 390px 화면 우측 경계에서 글자 중간이 잘린 채 잘려 나갑니다.
  - `d-study-end2.png`, `d-study-end.png`: 참고 출처 목록 번호가 `1~4` 뒤 `1~10`으로 초기화되고, URL이 틸 색으로 그려지나 클릭되지 않으며, 하단에 `연습 문제 풀기 (15문항)`·`시험처럼 풀기 (15문항 · ~21분)` 전폭 버튼 2개가 놓입니다. 전 화면 하단에 `StudyAudioPlayer`가 상시 고정되어 있습니다.
  - `<details>`, `⚠️` 함정 콜아웃, 코드 블록, `_HeadingSeekButton` 실제 렌더는 **「미확인」**(소스로만 검토).
- **문제:**
  1. **`AG-06` 모바일 표 우측 잘림:** `study_markdown_view.dart:322-348`의 `const minCol = 140.0` 균등 폭이 3열=420px·4열=560px을 강제해 342px 모바일에서 우측 핵심 설명 열이 잘리며, `SingleChildScrollView`에 스크롤바·우측 페이드·가로 스크롤 안내가 전혀 없습니다.
  2. **`AG-12a` 거짓 어포던스 2종:** `study_markdown_view.dart:291-292`는 `s.url != null`에 색(`c.accent`)만 입히고 `TapGestureRecognizer`(`openLink(s.url!)`)를 연결하지 않아 모든 출처 링크가 죽어 있습니다. `study_markdown_view.dart:193-213` `MdChecklist`는 `Icons.check_box_outline_blank`를 액센트 색으로 그리지만 탭이 불가능합니다.
  3. **`AG-12b` 하단 오디오 바 상시 점유:** `study_doc_page.dart:181`이 오디오 승인 문서에 들어가자마자 재생 의사와 무관하게 `StudyAudioPlayer`(모바일 ~115px, 데스크톱 1,440px 전폭)를 상시 고정해 독서 뷰포트의 14%를 뺏습니다(`m-study-1.png`, `d-study-1.png`).
  4. **`AG-08` 하단 버튼 문항 수·시간 거짓 표기:** `study_doc_page.dart:338-362`가 `entry.questionCount`(15)와 CLF-C02 하드코딩 `90분`으로 `15문항 · ~21분`을 표시하지만, 실제 퀴즈/시험은 `taskSampleCount = 5`(`mock_exam.dart:69`)로 5문항·10분만 출제합니다.
  5. **`AG-20` 제목 3중 반복·산문 줄길이·내비게이션 부재:** `_DocHeader`(`study_doc_page.dart:284`)와 본문 첫 `MdHeading(level: 1)`이 제목을 중복 출력합니다. 긴 문서에 목차 점프·상단 퀴즈 이동·하단 `이전/다음 학습문서`가 없습니다. 또한 Decisions Log 2026-06-18의 `Layout.measure = 1080px`로 인해 표(`d-study-4.png`)는 쾌적하지만 산문·원리 박스(`d-study-3.png`)는 한 줄 75~85자로 눈 추적이 피로합니다.
  6. **`AG-28` 터치 타깃 미달:** `_HeadingSeekButton`(`study_doc_page.dart:303-327`)이 `28×28dp`로 `TouchTarget`이 누락되었습니다.
  7. **`AG-20`, `AG-29`:** `markdown_parser.dart:201`이 원문 번호를 버려 `1.`이 재시작되고(`d-study-end2.png`), 본문 정정 박스에 내부 용어 `보강(갭 배치 B11)`이 노출됩니다(`d-study-end.png`).
- **데스크톱 vs 모바일 차이:** 데스크톱(`d-study-2.png`)에서는 표가 1,080px 안에서 전부 보이지만 산문 행 폭이 과도하게 길고 하단 오디오 바가 1,440px로 찢어집니다. 모바일(`m-study-3.png`)에서는 표 우측 열이 잘리고 상·하단 고정 바가 화면의 20%를 차지합니다.
- **개선:**
  - `study_markdown_view.dart:300-351` `_table`: 좁은 폭(`<600px`)에서 2~3열 표는 **비율 컬럼 폭**(`columnWidths`: 짧은 첫 열 `FlexColumnWidth(0.9)`, 마지막 설명 열 `FlexColumnWidth(2.0)`)으로 342px 안에 맞추고, 4열 이상(최소폭 초과 시)은 **스택형 행 카드**(열 제목: 값 목록) 또는 상시 표시 `Scrollbar(thumbVisibility: true)` + 상단 안내(`좌우로 스크롤하여 표 전체를 확인할 수 있습니다`) + 우측 24px 페이드 마스크를 적용합니다.
  - `study_markdown_view.dart:274-298`: `s.url != null` 구간에 `WidgetSpan` 또는 `TapGestureRecognizer`로 `openLink(s.url!)`을 연결하고, 밑줄(`TextDecoration.underline`) + `↗`를 붙입니다. `MdChecklist`(`study_markdown_view.dart:193-213`)는 로컬 체크 상태(`Set<int>`)를 토글 가능하게 하거나, 읽기 전용이면 체크박스 대신 불릿/번호 아이콘으로 교체해 거짓 어포던스를 없앱니다.
  - `study_doc_page.dart:123-136,181` & `study_audio_player.dart`: 재생 전(`PlaybackState.idle`/`loading` 미재생)에는 하단 고정 바를 숨기고 `_DocHeader` 우측(또는 메타 행 아래)에 컴팩트한 **`🎧 오디오로 듣기`** 트리거 버튼(48dp `TouchTarget`)을 두며, 재생 시작 시에만 하단 `StudyAudioPlayer`(내부 `ConstrainedBox(maxWidth: Layout.measure)` + 닫기 `×` 버튼 포함)를 띄웁니다.
  - `study_doc_page.dart:335-364`: `final sampleN = min(entry.questionCount, taskSampleCount);`로 실제 출제 문항 수를 정직하게 표기(`연습 문제 풀기 ($sampleN문항 · 총 ${entry.questionCount}문항 중 추출)`)하고, `exam_guides/${entry.certCode}.json`의 `durationMinutes`로 실제 제한 시간을 계산합니다.
  - `study_doc_page.dart:212-238`: `doc.blocks` 첫 요소가 `MdHeading(level: 1)`이고 `doc.title`과 같으면 중복 렌더를 생략합니다. `_DocHeader` 아래에 접이식 `목차` + `연습 문제로 바로 가기` 칩을 두고, `_StartQuizButton` 아래에 `contentFor(entry.certCode)` 기준 **이전/다음 Task 학습문서 이동 행**을 추가합니다. `_HeadingSeekButton`(`study_doc_page.dart:311`)을 `TouchTarget`으로 감쌉니다.
  - `study_markdown_view.dart:114-157`: Decisions Log 2026-06-18(`Layout.measure = 1080`)을 표·코드 블록에만 유지하고, `MdParagraph`·`MdQuote`·`MdBullets`·`MdNumbered`·`MdChecklist`는 `ConstrainedBox(maxWidth: Layout.exam)`(768px)로 제한하는 블록별 측정 폭 분리를 제안합니다(§8 결정 항목).

---

## 3.4 연습 퀴즈 (`/cert/:code/study/:taskId/quiz`)
- **목적:** 학습 직후 5문항을 부담 없이 풀고, 문항마다 즉시 정답·오답 해설("왜 아닌가")을 확인합니다.
- **관찰:**
  - `d-quiz-1.png`, `d-quiz-answered-1.png`, `d-quiz-explain-1.png`, `m-quiz-1.png`, `m-quiz-answered-1.png`, `m-quiz-explain-1.png`, `m-dark-quiz-1.png`: 차분하고 집중도 높은 1문항 1화면 구조이며, 오답 시 `해설`(틸)과 `왜 아닌가`(빨강) 콜아웃 분리가 핵심 가치("이해 중심")를 아주 잘 드러냅니다.
- **문제:**
  1. **`AG-07` 모바일 헤더 제목 실종:** `m-quiz-1.png`, `m-quiz-answered-1.png`, `m-quiz-explain-1.png`, `m-dark-quiz-1.png` 전부 헤더가 `< IAM — 자격증명·권한·페더레이션 / 🌙`로 렌더링되어 현재 페이지 제목(`연습 문제`)이 0px로 증발했습니다(`app_header.dart:71-103,152-162`).
  2. **`AG-21` 세로 중앙 정렬로 인한 레이아웃 점프:** `quiz_page.dart:88`이 `Center`로 `QuizView`를 감싸서 풀이 전에는 상단에 ~200px 공백이 생겼다가(`m-quiz-answered-1.png`), `확인`을 눌러 해설이 나타나면 문제와 보기가 위로 ~180px 급격히 튀어 오릅니다(`m-quiz-explain-1.png`).
  3. **`AG-16` 보기 색 단독 의존 + 선택지 기호 부재 + 완료 후 막다른 화면:** `OptionTile`(`quiz_widgets.dart:28-76`)에 A/B/C/D 라벨과 채점 후 `✓`/`✗` 아이콘이 없어 적록 색약 사용자가 정답과 오답을 구분하기 어렵습니다(`d-quiz-explain-1.png`). 또한 `quiz_page.dart:193-218` 완료 화면에 `onOpenStudy`와 하단 액션(`새 5문항 다시 풀기`, `학습문서로 돌아가기`)이 전혀 없고, 해설 단계에서 즉시 `신고`하거나 관련 학습문서 섹션으로 이동할 수 없습니다.
- **데스크톱 vs 모바일 차이:** 데스크톱(`d-quiz-1.png`)은 헤더가 정상이고 좌우 여백이 넓은 대신 키보드 숫자키(1~4)/Enter 단축키가 미지원입니다. 모바일(`m-quiz-1.png`)은 헤더 제목이 증발하고 `확인` 후 상하 점프 체감이 훨씬 큽니다.
- **개선:**
  - `quiz_page.dart:88`: `Center(...)` → `Align(alignment: Alignment.topCenter, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: Layout.exam), ...))`로 변경해 상단 고정 위치를 유지하고 해설 펼침 시 레이아웃 점프를 제거합니다.
  - `quiz_widgets.dart:13-80` `OptionTile`: 좌측에 `A`~`D` 모노 배지(24×24dp, `Radii.sm`), 우측에 채점 상태 아이콘(`OptState.correct`→`Icons.check_circle_outline` `c.correct`, `OptState.wrong`→`Icons.cancel_outlined` `c.wrong`)을 추가합니다.
  - `quiz_page.dart:232`: `문항 1 / 5` 아래에 3px `LinearProgressIndicator(value: (_index + 1) / _qs.length, color: c.accent, backgroundColor: c.surface2)`를 추가합니다.
  - `quiz_page.dart:193-218`: 완료 화면 `ResultsView`에 `onOpenStudy`를 연결하고, 하단에 `다시 풀기(새 5문항)` `PrimaryButton` + `학습문서로 돌아가기` 보조 링크를 추가합니다.

---

## 3.5 Task 시험 (`/cert/:code/study/:taskId/exam`)
- **목적:** 단일 Task에서 차출한 5문항을 실제 시험과 동일한 시간 제한·플래그·제출 후 채점 흐름으로 점검합니다.
- **관찰:**
  - `d-texam-1.png`, `m-texam-1.png`: 타이머(`09:55`), 우측 `[✓ 제출]`, 데스크톱은 1~5 번호 칩 + `다음 미답`, 모바일은 접이식 요약 칩(`1 / 5 · 미답 5 ⌄`) + `다음 미답`을 표시합니다.
  - `d-submit-dialog.png`, `m-submit-dialog.png`: 미답 5개 상태에서 `[✓ 제출]`을 1회 누른 직후 확인 다이얼로그 없이 곧바로 결과 화면(`0 / 5 · 0%`)으로 전환되었습니다.
  - `d-result-1.png`~`d-result-3.png`, `m-result-1.png`~`m-result-3.png`: 결과 점수, 5개 오답 카드(`내 답 (미응답)` / `정답` / 해설 / 개념 칩 + `→ 학습문서` / `신고`), 하단 `PrescriptionHub`(`오답 복습`, `약점 집중 모의고사 →`, `약점 리포트 →`)가 표시됩니다.
- **문제:**
  1. **`AG-01` (P0) 미답 무확인 즉시 제출:** `exam_view.dart:204-208`이 `if (_flagged.isEmpty) { _submit(auto: false); return; }`으로 플래그만 검사하고 미답 개수(`_qs.length - _picked.length`)를 검사하지 않아, 단 한 번의 실수 탭으로 시험이 즉시 종료·채점·기록됩니다.
  2. **`AG-07` 모바일 헤더 제목 실종:** `m-texam-1.png`, `m-submit-dialog.png`, `m-result-1.png` 모두 `< IAM — 자격증명·권한·페더레이션 /`로 `시험 모드`가 사라졌습니다.
  3. **`AG-21` 세로 중앙 정렬 & `AG-31` 1번 문항 `플래그` 8px 들여쓰기:** `exam_page.dart:199` `Center` 때문에 상단 공백이 크고, `exam_view.dart:396-403`에서 `_index == 0`일 때도 `SizedBox(width: Gap.sm)`가 남아 `플래그` 버튼이 좌측 8px 어긋납니다(`d-texam-1.png`, `m-texam-1.png`).
  4. **`AG-29` 확인 다이얼로그·처방 허브 해요체 & `AG-28` `_HubLink` 44dp/FocusRing 누락:** `exam_view.dart:213-214`(`제출할까요?`), `prescription_hub.dart:66`(`좋아요.`), `prescription_hub.dart:90-119`(`TouchTarget`·`FocusRing` 누락).
- **데스크톱 vs 모바일 차이:** 모바일(`m-texam-1.png`)은 Decisions Log 2026-10-30에 따라 칩 그리드를 요약 칩으로 접어 지문 가독성을 지킨 점이 우수합니다. 다만 모바일에서 `제출` 버튼이 우상단 엄지/검지 오탭 영역에 있어 `AG-01` 위험이 데스크톱보다 훨씬 큽니다.
- **개선:**
  - `exam_view.dart:204-230` `_onSubmitPressed`: **항상 확인 다이얼로그**를 띄우고(미답·플래그 모두 요약: 예 `"답변 ${_picked.length}/${_qs.length}문항 · 미답 $unanswered개 · 플래그 ${_flagged.length}개입니다. 지금 제출하시겠습니까?"`, 제목 `"시험을 제출하시겠습니까?"`, 버튼 `계속 풀기` / `제출하기`), `reset_dialog.dart:34-39`와 동일한 `backgroundColor: c.surface`, `RoundedRectangleBorder(borderRadius: Radii.md, side: BorderSide(color: c.border))`를 적용합니다. 미답이 있는 경우 다이얼로그 안에 `미답 문항으로 이동` 보조 액션을 제공합니다.
  - `exam_view.dart:396-403`: `if (_index > 0) ...[SecondaryButton(...), const SizedBox(width: Gap.sm)],`으로 조건 안에 간격을 넣어 1번 문항 정렬을 맞춥니다.
  - `exam_page.dart:199`: `Center` → `Align(alignment: Alignment.topCenter, ...)`.
  - `prescription_hub.dart:66,90-119`: `'이번 회차 오답이 없습니다.'`로 합니다체 통일하고, `_HubLink`를 `TouchTarget` + `FocusRing`으로 감쌉니다.

---

## 3.6 통합 모의고사 — 시작 · 진행 · 결과 (`/cert/:code/exam`)
- **목적:** 공식 도메인 비중(D1 30 · D2 26 · D3 24 · D4 20%)으로 65문항·130분 실전 시험을 시뮬레이션하고 도메인별·문항별 복기를 제공합니다.
- **관찰:**
  - **시작**(`d-exam-1.png`, `m-exam-1.png`): 65문항 / 130분 / 720/1000(정답률과 다름) / `D1 30 · D2 26 · D3 24 · D4 20%` + `시작` 버튼. 세션 복원(`restorable != null`) 및 잠금(`capacityLocked`) 화면은 **「미확인」**(소스 `cert_exam_page.dart:422-529` 확인).
  - **진행**(`d-exam-running.png`, `m-exam-running.png`): 데스크톱은 65개 칩이 4줄(17×3+14)로 깔끔하게 배열되고, 모바일은 `1 / 65 · 미답 65 ⌄` + `다음 미답`으로 1줄 압축되어 지문이 첫 화면에 바로 보입니다.
  - **결과**: 통합 모의고사 65문항 결과(도메인별 정답률 `_DomainScoreSection`·필터 칩·정답 접힘 포함)는 **「미확인」**이며, 공통 `ResultsView`는 Task 시험 결과(`d-result-1.png`~`m-result-3.png`)와 소스(`quiz_widgets.dart:199-606`)로 확인했습니다.
- **문제:**
  1. **`AG-01` (P0) 진행 중 무확인 즉시 제출:** 130분·65문항 시험에서 `[✓ 제출]` 오탭 시 전체 시험이 즉시 종료됩니다(`exam_view.dart:204-208`).
  2. **`AG-15a` 시작 화면 `새로 시작` 무확인 세션 파기 + 접근성 누락:** `cert_exam_page.dart:499-516`에서 진행 중 세션이 있을 때 `새로 시작`을 누르면 확인 다이얼로그 없이 `_store.clearRun(_examId)`로 진행 중 65문항 세션을 덮어쓰며, `FocusRing`과 `TouchTarget`도 빠져 있습니다.
  3. **`AG-27` 시작 화면 정보·버튼 정돈:** `_weightLabel`(`cert_exam_page.dart:550-553`)이 `D1 30 · D2 26 · D3 24 · D4 20%`로 약어만 보여 주며(`d.domainNames`는 이미 135행에서 로드함!), 모바일 `시작` 버튼이 `width: 220` 좌측 정렬(`m-exam-1.png`)이라 어색합니다.
  4. **`AG-26` 결과 카드 공백 & 총점 색 & 상단 액션 부재:** `ResultCard`(`quiz_widgets.dart:485-553`)에서 `신고`가 별도 행 우측에 놓여 카드당 ~44px 빈 띠가 생기고(65문항 기준 ~2,860px), `오답 복습`·`약점 리포트`가 65장 맨 아래에만 있으며, 총점 `0 / 5 · 0%`에 `c.accent` 틸을 써서 0%도 강조색으로 보입니다(Decisions Log 2026-11-22 A1의 "합불 색 없음, 본문색 수치" 원칙과 불일치).
- **데스크톱 vs 모바일 차이:** 데스크톱(`d-exam-running.png`)은 65칩이 상시 노출되고 `다음 미답`이 별도 줄로 떨어져 총 5줄 헤더를 차지합니다. 모바일(`m-exam-running.png`)은 요약 칩+`다음 미답` 1줄이라 공간 효율이 훨씬 좋지만 `시작` 화면(`m-exam-1.png`)에서 `width: 220` 버튼이 애매한 반폭입니다.
- **개선:**
  - `cert_exam_page.dart:499-516`: `새로 시작`에 `TouchTarget` + `FocusRing`을 감싸고, 탭 시 `confirmReset` 스타일 확인 다이얼로그(`"진행 중인 모의고사를 버리고 새로 시작하시겠습니까?"`, `"현재까지 선택한 답과 남은 시간은 삭제됩니다."`)를 거칩니다.
  - `cert_exam_page.dart:481-524`: `d.domainNames`가 있으면 2줄 이하로 도메인별 비중(`도메인 1 보안 30% · 도메인 2 복원력 26% ...`)을 표기하고, 모바일(`<600px`)에서는 `시작`/`이어서 풀기` 버튼을 `width: double.infinity`로 전환합니다.
  - `quiz_widgets.dart:259-260`: 총점 색을 `c.text` + `fontFeatures: [FontFeature.tabularFigures()]`로 통일합니다(Decisions Log 2026-11-22 A1 정합).
  - `quiz_widgets.dart:485-501`: `_ConceptCue`와 `_ReportLink`를 단일 `Row`/`Wrap` 푸터 행(좌측 개념 칩+`→ 학습문서`, 우측 `신고`)으로 합쳐 카드 높이를 ~44px 줄이고, `exam_view.dart:437-478`에서 결과 상단 요약 바로 아래에도 컴팩트 `오답 복습`·`약점 리포트` 바로가기 행을 제공합니다.
  - `exam_view.dart:302-327`: 데스크톱(`!compact`)에서 `_jumpButtons()`를 상단 타이머/제출 행에 인라인 배치해 65칩 아래 52px를 절약합니다.

---

## 3.7 약점 모의고사 (`/cert/:code/exam/weak`)
- **목적:** 누적 오답이 많은 Task에 가중치를 두어 65문항 집중 모의고사를 출제합니다.
- **관찰:**
  - `d-weak-1.png`, `m-weak-1.png`: 통합 모의고사와 거의 동일한 시작 화면이며, `출제 방식`만 `약점 Task 가중(자주 틀린 Task 우선)`으로 바뀝니다. 잠금 화면(`attemptLocked`, `capacityLocked`) 실제 렌더는 **「미확인」**(소스 `cert_exam_page.dart:422-437` 확인).
- **문제:**
  1. **`AG-27` 출제 근거(약점 Task) 미공개:** `cert_exam_page.dart:144-153`에서 이미 `TaskScoreReport`와 `taskWeights`를 계산하고도 시작 화면(`d-weak-1.png`)에 어떤 Task가 집중 출제되는지 전혀 보여 주지 않습니다. "이해 중심·정직함" 브랜드에서 가중치 근거가 블랙박스로 남습니다.
  2. **`AG-01`, `AG-15a`, `AG-21`:** `CertExamPage`와 `ExamView`를 공유하므로 무확인 제출, `새로 시작` 무확인 파기, 세로 중앙 정렬 문제가 동일하게 발생합니다.
- **데스크톱 vs 모바일 차이:** 통합 모의고사 시작 화면과 동일합니다(`m-weak-1.png`의 좌측 반폭 `시작` 버튼, `d-weak-1.png`의 광활한 상하 여백).
- **개선:**
  - `cert_exam_page.dart:145-167,478-489`: `_MockLoad`에 상위 약점 Task 목록(`List<({String title, int ratePct})> topWeakTasks`, 최대 3건)을 담아 시작 화면 `출제 방식` 아래 `surface2` 요약 박스(`집중 출제 예정: 느슨한 결합 아키텍처(67%) 등`)로 투명하게 공개합니다.

---

## 3.8 오답노트 (`/cert/:code/review`)
- **목적:** 연습·시험에서 틀린 문항을 모아 서로 다른 회차에서 연속 2번 맞혀 졸업할 때까지 반복 복습합니다.
- **관찰:**
  - `d-review-1.png`, `m-review-1.png`: `IAM(오답 7)`, `다중 계정 보안(오답 2)`, `느슨한 결합 아키텍처(오답 5)` 3개 카드가 세로 중앙 정렬로 표시되고 각 카드 우측에 틸 채움 `복습 시작` 버튼이 있습니다.
  - `d-empty-review-1.png`, `m-empty-review-1.png`: 빈 상태(`아직 오답이 없습니다` + `모의고사 시작하기`)에서도 헤더 우측 휴지통 아이콘이 활성 노출됩니다. 복습 진행 중(`_runner`) 화면은 **「미확인」**(소스 `review_page.dart:161-180` 확인).
- **문제:**
  1. **`AG-15b` 빈 상태 삭제 버튼 노출 & 삭제 범위 누락 고지:** `review_page.dart:129-135`가 오답·응시 기록이 0건인 빈 상태에서도 휴지통 아이콘을 표시합니다. 또한 `review_page.dart:104-105`의 확인 다이얼로그는 `resetCert`가 실제로 지우는 **`학습 일정`과 `문서 열람 기록`**(`study_reset.dart:43-49`)을 안내 문구에서 누락했습니다.
  2. **`AG-22` 전체 오답 일괄 복습 부재 & 버튼 위계 중복:** 총 14문항 오답이 3개 Task에 흩어져 있는데 "전체 오답 14문항 한 번에 복습" CTA가 없고, 카드 3장 모두 강조색 `PrimaryButton`(`복습 시작`)을 반복 사용해 시각적 초점이 분산됩니다. 각 Task 카드에서 해당 `학습문서`로 바로 이동할 수도 없습니다.
  3. **`AG-21` 세로 중앙 정렬 & `AG-14` 폭 불일치:** `review_page.dart:190-192`가 `Center` + 하드코딩 `maxWidth: 720`(`Layout.exam = 768`과 불일치)을 사용합니다.
- **데스크톱 vs 모바일 차이:** 모바일(`m-review-1.png`)에서 우측 `width: 120` 버튼이 342px 카드의 35%를 차지해 좌측 제목이 3~4줄로 꺾입니다.
- **개선:**
  - `review_page.dart:129-135`: `hasAnyHistory`가 `false`이면 헤더 `actions`에서 휴지통 아이콘을 숨기고, `review_page.dart:104-105` 확인 문구에 **`·학습 일정·문서 열람 기록`**을 명시합니다.
  - `review_page.dart:190-265`: `Center`→`Align(alignment: Alignment.topCenter)`, `maxWidth: Layout.exam`(768px)으로 통일합니다. 목록 최상단에 총 오답 요약 + 단일 주 CTA **`전체 오답 $totalWrong문항 복습 시작`**(`PrimaryButton`)을 두고, 개별 Task 행은 아웃라인 `복습 →` + `학습문서` 보조 링크로 위계를 낮춥니다.

---

## 3.9 약점 리포트 (`/cert/:code/report`)
- **목적:** Task별 최신 정답률과 놓친 개념을 진단해 가장 시급한 약점 학습문서 섹션으로 즉시 안내합니다.
- **관찰:**
  - `d-report-1.png`~`d-report-3.png`, `t-report-1.png`, `m-report-1.png`~`m-report-3.png`, `m-dark-report-1.png`: 상단 요약(`전체 정답률 76% | 응시 34/45 문항`) 아래 24개 Task가 원본 순서대로 나열됩니다. 약점 카드(`느슨한 결합 아키텍처`, 67%)는 `wrongWeak` 배경에 `학습문서 →`와 놓친 개념 칩 3개를 보여 줍니다.
  - `d-empty-report-1.png`, `m-empty-report-1.png`: 빈 상태에도 헤더 휴지통 아이콘이 표시됩니다. 표본 부족(`잠정`) 카드 실제 렌더는 **「미확인」**(소스 `report_page.dart:212-254` 확인).
- **문제:**
  1. **`AG-10` 약점 Task 매몰 & `미응시` 21개 범람:** `report_page.dart:173`이 `r.tasks`를 정렬·필터 없이 그대로 출력해, 정작 **유일한 약점 Task(67%)가 3개의 `미응시` 카드 아래 6번째로 밀려 모바일 첫 화면(`m-report-1.png`, `m-dark-report-1.png`)에서 잘립니다**. 아래로는 `미응시` 18개가 3화면 내내 반복됩니다(`d-report-2.png`, `d-report-3.png`).
  2. **`AG-10` 요약 라벨 오기 (`응시 34/45 문항`):** `report_page.dart:200`이 `'응시 ${r.correctTotal}/${r.attemptedTotal} 문항'`을 출력합니다. `34`는 **정답 수**(`correctTotal`), `45`는 **응시 수**(`attemptedTotal`)인데 "응시 34/45"라고 적어 사용자가 "45문항 중 34문항만 풀었다"고 오독합니다.
  3. **`AG-15b`, `AG-28`:** 빈 상태 휴지통 노출 및 `학습 일정` 삭제 미고지(`report_page.dart:44-45,104-110`), `학습문서 →` 링크에 `FocusRing` 누락(`report_page.dart:260`), 약점 외(정답률 70%+·미응시) 카드에서 학습문서로 이동할 수 없음, 리포트 상단에 `약점 집중 모의고사` 처방 진입점 부재.
- **데스크톱 vs 모바일 차이:** 태블릿(`t-report-1.png`)과 데스크톱(`d-report-1.png`)은 6번째 약점 카드가 아슬아슬하게 첫 화면 하단에 걸치지만, 모바일(`m-report-1.png`)에서는 완전히 잘려 스크롤 전에는 약점이 없는 것처럼 보입니다.
- **개선:**
  - `report_page.dart:170-174`: 기본 정렬을 **약점(정답률 오름차순) → 잠정 → 양호(70%+) → 미응시**로 바꾸고, 필터 칩(`약점 N`, `응시 완료 M`, `전체 24`)을 추가하며 `미응시` 묶음은 기본 접힘(`미응시 21개 Task 펼치기`)으로 처리합니다.
  - `report_page.dart:200`: `'응시 ${r.correctTotal}/${r.attemptedTotal} 문항'` → **`'정답 ${r.correctTotal} / 응시 ${r.attemptedTotal}문항'`**으로 정정합니다.
  - `report_page.dart:171`: 요약 카드 아래에 `약점 집중 모의고사 시작 →`(해금 시) 또는 `오답노트 복습 →` 처방 바를 배치합니다. `report_page.dart:260` `학습문서 →`에 `InsetFocusRing`을 추가하고, 모든 Task 카드 제목/행에서도 학습문서로 진입할 수 있게 합니다.

---

## 3.10 학습 일정 — 목록 · 생성 · 상세 (`/cert/:code/plan`)
- **목적:** 시험일이나 목표 기간에 맞춰 학습문서·연습·모의고사를 날짜별로 배분하고 일일 체크리스트로 완주합니다.
- **관찰:**
  - **목록**(`d-plan-1.png`, `m-plan-1.png`, `m-dark-plan-1.png`, `d-empty-plan-1.png`, `m-empty-plan-1.png`): `SAA 집중 일정 (D-16 · 20%)` 카드 1개 + `+ 일정 추가` 아웃라인 버튼.
  - **생성**(`d-plan-create-1.png`, `m-plan-create-1.png`): `추천 자동 | 직접 만들기`, `시험일 기준 | 기간 기준`, `시작일`·`시험일`, `미리보기 · 총 53개 항목` + 빨간 경고 문구, `일정 저장`. `직접 만들기` 탭은 **「미확인」**(소스 `plan_create_form.dart:163-210` 확인).
  - **상세(아젠다)**(`d-plan-agenda-1.png`, `m-plan-agenda-1.png`): 상단 `D-16` + 진행률 + `[📅]`·`재분배`·`다시 만들기`·`[🗑]` + 진행바, 아래 날짜별 체크리스트(`2026-11-28` 밀림 빨강 카드, `2026-11-30 · 오늘`). 월 보기(`_monthView`) 실제 렌더는 **「미확인」**(소스 `plan_agenda.dart:433-517` 확인).
- **문제:**
  1. **`AG-02` (P0) 아젠다 무확인 즉시 삭제:** `plan_agenda.dart:183-192` → `plan_page.dart:65-72`가 휴지통 탭 한 번에 확인 다이얼로그 없이 일정과 체크 진행률을 영구 삭제합니다.
  2. **`AG-03` (P0) `재분배` 저장 실패 및 진행 키 오염:** `plan_agenda.dart:158-165`가 `StudyPlan(...)` 생성 시 `id: widget.plan.id`, `label: widget.plan.label`, `source`, `planType`, `taskIds`를 누락해 `id = ''`로 넘깁니다. `study_plan_store.dart:112`의 `j['id'] == plan.id`가 불일치해 저장이 전혀 되지 않고, 직후 체크 시 빈 `planId ''`로 기록됩니다.
  3. **`AG-09a` 모바일 `진...` 절단 & 데스크톱 우측 여백 붕괴:** `plan_agenda.dart:123-128`에 `Flexible`과 `const Spacer()`가 함께 들어가, 데스크톱(`d-plan-agenda-1.png`)에서는 우측에 ~110px 죽은 공간이 생기고 모바일(`m-plan-agenda-1.png`)에서는 `Spacer()`가 절반 폭을 빼앗아 `진행 2/10 (20%)`가 **`진...`** 한 글자로 잘립니다.
  4. **`AG-09b` 하위 화면 뒤로가기 이탈 & `다시 만들기` 중복 생성:** `plan_page.dart:78-118`이 단일 `Scaffold`에서 목록/상세/생성을 전환하면서 `PopScope`·목록 복귀 버튼·취소 버튼이 없어 `<`를 누르면 `/plan` 전체를 빠져나갑니다. `다시 만들기` 후 저장(`plan_page.dart:57-63`)은 기존 일정을 교체하지 않고 새 일정을 추가한 뒤 `_selected`를 이전 일정으로 유지합니다.
  5. **`AG-17` 대비 미달 2건:** `plan_create_form.dart:217,227`(`c.wrong` on `c.surface2` = 다크 4.40:1 AA 미달, `sync_entry.dart:100` 실측), `plan_agenda.dart:489,504` 월 보기 셀(`c.accent` on `c.surface2` = 라이트 4.21:1 AA 미달).
  6. **`AG-23` 시맨틱 충돌·미리보기 부실·하단 인셋 누락·불필요 경유:** 밀림 카드가 `wrong`/`wrongWeak`(빨강)을 써서 홈 배너(`warning`, Decisions Log 2026-06-30)와 충돌합니다(`plan_agenda.dart:375-421`). 일정이 1개뿐일 때도 목록 화면을 매번 거쳐야 하고, 아젠다 항목 행에 이동 화살표(`›`)가 없으며, `plan_agenda.dart:244`와 `plan_create_form.dart:117`에 `scrollBottomInset(context)`가 누락되었습니다. 생성 폼 `미리보기`는 항목 유형별 개수(문서·연습·모의고사)를 보여 주지 않고 `SegmentedButton`이 `Radii.full`입니다.
  7. **`AG-29`, `AG-30`:** 빈 목록이 `EmptyView`를 쓰지 않고 해요체(`만들어 보세요.`), 만료 배너(`연장하세요.`), 경고 문구(`줄이세요.`)가 해요체입니다.
- **데스크톱 vs 모바일 차이:** 모바일 아젠다(`m-plan-agenda-1.png`)에서 `진...` 절단이 치명적이며, 데스크톱 아젠다(`d-plan-agenda-1.png`)는 반대로 헤더 액션 우측에 110px 빈 띠가 남습니다.
- **개선:**
  - `plan_page.dart:65-72`: `_delete` 실행 전 `confirmReset(context, title: '학습 일정 삭제', message: '"${p.label}" 일정과 체크 기록이 모두 삭제됩니다.', confirmLabel: '삭제')`을 필수로 거칩니다.
  - `plan_agenda.dart:158-165`: `StudyPlan` 생성 시 `id: widget.plan.id`, `label: widget.plan.label`, `source: widget.plan.source`, `planType: widget.plan.planType`, `taskIds: widget.plan.taskIds`를 모두 보존합니다(또는 `StudyPlan.copyWith` 도입).
  - `plan_agenda.dart:117-194`: `const Spacer()`를 제거하고 `Flexible`을 `Expanded`로 교체합니다. `<480px` 폭에서는 `재분배`·`다시 만들기`·`일정 삭제`를 우측 `PopupMenuButton(Icons.more_horiz)`로 접어 `D-16  진행 2/10 (20%)  [📅] [⋯]` 1줄을 확보합니다.
  - `plan_page.dart:32,40,57-118`: `_plans.length == 1`이면 진입 시 곧장 `_selected = _plans.first`로 열고 헤더 우측에 `목록` 전환 버튼을 둡니다. `PopScope(canPop: !_creating && (_selected == null || _plans.length <= 1))`으로 하위 뷰 뒤로가기를 처리하고, `다시 만들기`는 `editingPlan`을 받아 교체 저장 후 새 일정 아젠다로 전환합니다.
  - `plan_agenda.dart:375-421,489-505,244`: 밀림 카드 색을 `c.warningWeak` / `c.warning` / `c.warningText`로 통일하고 행 우측에 `Icons.chevron_right`(16px, `c.textMuted`)를 추가하며, 월 보기 `c.accent`→`c.accentStrong`, `SliverPadding` 하단에 `scrollBottomInset(context)`를 적용합니다.
  - `plan_create_form.dart:117-231`: `ListView` 하단에 `scrollBottomInset(context)`, `_previewBox` 경고 색을 `c.warningText`, 문구를 `plan_scheduler.dart:129` `'기간을 늘리거나 항목을 줄이는 것을 권장합니다.'`로 바꾸고, 미리보기에 `문서 24 · 연습 24 · 모의고사 3 · 약점 1 · 점검 1` 요약을 추가합니다. `SegmentedButton`에 `shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.sm))`을 지정합니다.
  - `plan_list_view.dart:43-48`: 공용 `EmptyView(title: '아직 학습 일정이 없습니다', description: '시험일이나 학습 기간을 정하면 단계별 일정을 자동으로 배분합니다.')`로 교체합니다.

---

## 3.11 오디오 허브 (`/audio`)
- **목적:** 승인된 오디오 강의가 제공되는 자격증을 선택해 해당 자격증의 오디오 플레이리스트로 진입합니다.
- **관찰:**
  - `d-audio-1.png`, `m-audio-1.png`: 헤더에 `오디오 강의`와 다크 토글만 있고 뒤로가기 버튼이 없으며, `CLF-C02 · 강의 19개`, `SAA-C03 · 강의 20개` 카드 2장이 표시됩니다.
- **문제:**
  1. **`AG-04` (P0) 뒤로가기·홈 복귀 불가:** `app_router.dart:179`가 루트 형제 라우트이고 `home_page.dart:277`이 `context.go('/audio')`를 써서 **홈에서 정상 진입해도 `canPop == false`가 되어 앱 내 탈출 경로가 완전히 사라집니다**(`d-audio-1.png`, `m-audio-1.png`). 또한 `audio_hub_page.dart:31`도 `context.go('/cert/$code/audio')`를 써서 `/audio`로 되돌아올 수 없습니다.
  2. **`AG-14` 데스크톱 1,440px 전폭 확장 & `AG-24b` 글래스 미적용:** `audio_hub_page.dart:19-35`에 `ConstrainedBox`와 `extendBodyBehindAppBar: true`가 없어 1,180px 헤더와 카드 좌우 축이 어긋납니다.
  3. **`AG-34` 모바일 제목 절단 & 안내 부재:** `audio_hub_page.dart:81` `maxLines: 1` 때문에 모바일(`m-audio-1.png`)에서 `AWS Certified Solutions Architect...`로 등급이 잘리고, 나머지 자격증의 오디오 준비 상태 설명이 없습니다.
- **데스크톱 vs 모바일 차이:** 데스크톱(`d-audio-1.png`)은 1,408px 초광폭 카드로 우측 화살표가 1,350px 떨어져 있으며, 모바일(`m-audio-1.png`)은 카드 비율은 무난하나 제목이 잘립니다.
- **개선:**
  - `app_router.dart:151-185`: `/audio`, `/notices`, `/feedback`을 `'/'`의 하위 `routes:`로 이동하고, `home_page.dart:277`과 `audio_hub_page.dart:31`을 `context.push(...)`로 바꿉니다. 추가로 `AppHeader.document`에 `fallbackHomeRoute: '/'` 옵션을 두어 딥링크 단독 진입 시에도 `‹ 홈`이 항상 표시되게 합니다.
  - `audio_hub_page.dart:19-35`: `extendBodyBehindAppBar: true` + `Align(alignment: Alignment.topCenter, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: Layout.exam), ...))` + `headerScrollInset(context)`를 적용하고, 상단 한 줄 안내(`이동 중 복습할 수 있도록 청취 검수를 마친 요약 오디오 강의입니다.`)를 추가합니다. `AudioCertCard` 제목을 `maxLines: 2`로 완화합니다.

---

## 3.12 자격증 오디오 (`/cert/:code/audio`)
- **목적:** 한 자격증의 승인 오디오 강의 전체를 연속 재생하고, 필요한 강의의 학습문서로 이동합니다.
- **관찰:**
  - `d-certaudio-1.png`, `m-certaudio-1.png`: 헤더 `< SAA-C03  오디오 강의`, 1~12번 강의 행(`문서 보기` 우측 고정), 하단 `LectureTransportBar`(타임바, `|◀` `◀◀` `▶` `▶▶` `▶|`, 현재 트랙 제목 + 우측 `≡▶` 모드 토글). 실제 재생 중 상태·오류 상태·배경 재생은 **「미확인」**.
- **문제:**
  1. **`AG-13a` 트랜스포트 아이콘 관례 역전:** `lecture_transport_bar.dart:58-87`에서 `Icons.skip_previous`(`|◀`)가 "처음 강의(1번)", `Icons.fast_rewind`(`◀◀`)가 "이전 강의", `Icons.fast_forward`(`▶▶`)가 "다음 강의", `Icons.skip_next`(`▶|`)가 "마지막 강의(20번)"에 연결되어 표준 미디어 플레이어 멘탈 모델과 정면 충돌합니다.
  2. **`AG-13b` WCAG AA 대비 위반 & 모바일 제목 절단:** `cert_audio_page.dart:94,129`가 현재 트랙 행의 `c.surface2` 배경 위에 `c.accent` 텍스트를 써서 라이트 대비 4.21:1(AA 4.5 미달 — `DESIGN.md:99` 위반)입니다. 모바일(`m-certaudio-1.png`)에서는 `문서 보기`(~95px)와 `maxLines: 1` 때문에 11개 트랙 전부의 핵심 키워드가 잘립니다.
  3. **`AG-14`, `AG-24b` 전폭 확장 & 스택 교체:** 트랙 목록(`cert_audio_page.dart:57`)과 하단 `LectureTransportBar`(`lecture_transport_bar.dart:38`) 모두 `maxWidth` 제한이 없어 1,440px로 찢어지고(`d-certaudio-1.png`), `문서 보기`가 `context.go`(`cert_audio_page.dart:65`)를 호출해 문서에서 뒤로 가도 오디오 목록으로 못 돌아옵니다.
  4. **`AG-28`, `AG-29`, `AG-34`:** `_StepButton`(40dp)·`_ModeToggle`(38dp)·`문서 보기`(~40dp)에 `TouchTarget` 누락, `lecture_transport_bar.dart:24` 해요체(`들어 보세요.`), `cert_audio_page.dart:53` 잘못된 플랫폼 문구(`웹에서만 재생`), 트랙 길이·배속(1.0x/1.25x/1.5x) 미제공.
- **데스크톱 vs 모바일 차이:** 데스크톱(`d-certaudio-1.png`)은 제목과 `문서 보기` 사이가 1,100px 이상 벌어져 시선 추적이 끊기고, 모바일(`m-certaudio-1.png`)은 모든 트랙 제목이 1줄 절단됩니다.
- **개선:**
  - `lecture_transport_bar.dart:58-87`: `|◀`(`Icons.skip_previous`)→`이전 강의`(`playlist.prev`), `▶|`(`Icons.skip_next`)→`다음 강의`(`playlist.next`), 가운데 좌우 보조 버튼은 `Icons.replay_10`(−15초 탐색) / `Icons.forward_10`(+15초 탐색)으로 표준화하고, 모든 버튼(`_StepButton`, `_ModeToggle`)을 `TouchTarget`으로 감쌉니다. 라인 24를 `'재생을 마쳤습니다. 다음 강의를 재생할 수 있습니다.'`로 변경합니다.
  - `cert_audio_page.dart:45-166`: `extendBodyBehindAppBar: true`, 목록과 `LectureTransportBar` 내부 모두 `Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: Layout.measure)))`로 정렬합니다. 현재 트랙 제목 색을 `c.accent` → **`c.accentStrong`**으로 수정하고, 트랙 제목은 `maxLines: 2`, 모바일(`<600px`)에서 `문서 보기`는 아이콘 버튼(`Icons.description_outlined`, tooltip `'문서 보기'`, `TouchTarget(48dp)`)으로 축소해 제목 폭을 55px 이상 회복합니다. `context.go`→`context.push`, 라인 53 문구→`'현재 환경에서는 오디오 재생을 지원하지 않습니다.'`로 수정합니다.

---

## 3.13 공지 (`/notices`)
- **목적:** 콘텐츠 갱신·시험 개정·기능 변경 소식을 최신순으로 전달합니다.
- **관찰:**
  - `d-notices-1.png`, `m-notices-1.png`: 빈 상태(`아직 공지가 없습니다 / 새 공지가 올라오면 홈에서 알려\n드립니다.`)만 캡처되었습니다. 공지가 1건 이상인 목록(`NoticeCard` + `새 공지` 배지) 실제 렌더는 **「미확인」**(소스 `notices_page.dart:74-151` 확인).
- **문제:**
  1. **`AG-04` (P0) 뒤로가기·홈 복귀 불가:** 딥링크/직접 URL 진입 시(`d-notices-1.png`, `m-notices-1.png`) 헤더에 뒤로가기·홈 버튼이 없습니다(`app_router.dart:151-154` 루트 형제 라우트).
  2. **`AG-14` 공지 목록 전폭 확장 & `AG-24b` 글래스 미적용:** `notices_page.dart:55-82`에 `ConstrainedBox`와 `extendBodyBehindAppBar: true`가 없어 공지가 등록되면 데스크톱에서 1,408px 전폭으로 늘어납니다.
  3. **`AG-30`, `AG-33`:** `state_views.dart:110`의 `maxWidth: 240` 때문에 데스크톱(`d-notices-1.png`)에서도 `"알려\n드립니다."` 2어절 줄바꿈이 발생하고, `notices_page.dart:125`의 `새 공지` 배지가 `Radii.sm`이라 `DESIGN.md:123` `"칩/배지만 full"` 정책과 어긋납니다.
- **데스크톱 vs 모바일 차이:** 빈 상태 화면은 중앙 정렬로 유사하나, 공지 등록 후 데스크톱에서는 1,408px 초광폭 문장이 생깁니다.
- **개선:**
  - `app_router.dart:151-154`를 `'/'` 하위로 편입하고 `notices_page.dart:55-82`에 `extendBodyBehindAppBar: true` + `SelectionArea` + `Align(alignment: Alignment.topCenter, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: Layout.exam), ...))` + `headerScrollInset(context)`를 적용합니다. `notices_page.dart:125`는 `AppBadge(label: '새 공지', bg: c.accentWeak, fg: c.accentStrong)`(`Radii.full`)로 통일합니다.

---

## 3.14 의견 보내기 (`/feedback`)
- **목적:** 문항 오류·학습문서 오류·동작 이상·기능 제안을 접수하고 사용자가 보낸 이력을 확인합니다.
- **관찰:**
  - `d-feedback-1.png`, `m-feedback-1.png`: 비로그인 상태(`의견을 보내려면 Google 로그인이 필요합니다.` + 둥근 `Google로 로그인` 버튼). 로그인 후 작성 폼(`_KindPicker`, `TextField`, `내가 보낸 의견` 목록) 실제 렌더는 **「미확인」**(소스 `feedback_page.dart:201-410` 확인).
- **문제:**
  1. **`AG-04` (P0) 뒤로가기·홈 복귀 불가:** 직접 진입 시(`d-feedback-1.png`, `m-feedback-1.png`) 앱 내 복귀 경로가 없습니다(`app_router.dart:158-177`).
  2. **`AG-14` 데스크톱 1,408px 전폭 확장:** `feedback_page.dart:169`에 `ConstrainedBox`가 없어 안내 박스가 1,408px로 찢어지고, `Google로 로그인` 버튼이 `x=16px`에 붙어 1,180px 헤더(`x=155px`)와 어긋납니다(`d-feedback-1.png`).
  3. **`AG-25` 신고 맥락 미표시 & 버튼 반경·포커스 불일치:** 비로그인 사용자가 결과 카드 `신고`로 들어왔을 때 `feedback_page.dart:184-200`이 `widget.initialContext?.questionId`를 보여 주지 않아 신고 대상이 유지되는지 알 수 없습니다. `FilledButton`(`191`, `225`)이 기본 `Radii.full` 스타디움 모양이며 `FocusRing`이 누락되었습니다. `feedback_page.dart:18`의 `'그 밖'`은 부자연스럽습니다(`AG-29`).
- **데스크톱 vs 모바일 차이:** 모바일(`m-feedback-1.png`)은 폭이 자연스럽지만 데스크톱(`d-feedback-1.png`)은 전폭 확장으로 가장 크게 무너진 화면 중 하나입니다.
- **개선:**
  - `feedback_page.dart:166-174`: `extendBodyBehindAppBar: true` + `Align(alignment: Alignment.topCenter, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: Layout.exam), ...))` + `headerScrollInset(context)`를 적용합니다.
  - `feedback_page.dart:184-200`: `widget.initialContext?.questionId != null`이면 로그인 안내 카드 안에 `신고 대상 문항(${widget.initialContext!.questionId})은 로그인 후 자동으로 연결됩니다.`를 명시합니다.
  - `feedback_page.dart:191,225`: `FilledButton`을 공용 `PrimaryButton`(`Radii.sm` + `TouchTarget` + `InsetFocusRing`)으로 통일하고, 라인 18 `'그 밖'` → `'기타'`로 다듬습니다.

---

## 3.15 메뉴 / 설정 (`HomeHeader` 팝업 + `SyncEntry` 바텀시트)
- **목적:** 홈 내비게이션(모바일)과 공지·의견 보내기·기기 간 동기·개인정보처리방침·전체 초기화를 제공합니다.
- **관찰:**
  - `d-menu.png`: 데스크톱 `⚙` 아래에 `공지`, `의견 보내기`, `기기 간 동기`, `개인정보처리방침`, 구분선, 빨간 휴지통 `모든 학습 기록 초기화`가 열립니다.
  - `m-menu.png`: 모바일 `☰` 탭 시 홈 앵커 7개(아이콘 없음) + 설정 4개(아이콘 있음) + 빨간 휴지통 1개가 상단 헤더와 워드마크(`구름사다리`)를 덮으며 중앙 상단에 뜹니다.
  - `SyncEntry` 바텀시트 및 로그인 후 UI(동기 중/동기 오류/로그아웃/계정 삭제) 실제 렌더는 **「미확인」**(소스 `home_header.dart:358-390`, `sync_entry.dart:12-158` 확인).
- **문제:**
  1. **`AG-24a` `DESIGN.md` 헤더·팝업 규칙 4중 위반:**
     - `home_header.dart:318,461`: `모든 학습 기록 초기화` 아이콘에 `color: c.wrong`(빨강)을 상시 사용해 `DESIGN.md:129`("파괴적 액션은 muted 아이콘+확인 다이얼로그, wrong 색 상시 사용 금지")을 위반합니다.
     - `home_header.dart:213`: `_NavMenuButton`에 `position: PopupMenuPosition.under`가 빠져 모바일 팝업이 헤더와 로고를 덮습니다(`m-menu.png`).
     - `home_header.dart:400`: `_SettingsButton`에 `color: c.surface`, `surfaceTintColor: Colors.transparent`, `shape`와 텍스트 스타일이 빠져 모바일 메뉴와 시각이 불일치합니다(`d-menu.png`).
     - `home_header.dart:67-76` vs `92-98`: 모바일은 `[☰] [🌙]`, 데스크톱은 `[🌙] [⚙]`로 테마 토글 위치가 뒤바뀝니다(`app_header.dart:349` "항상 헤더 맨 끝" 규약과 충돌).
  2. **`AG-15b` 전체 초기화 문구 누락:** `home_page.dart:110-111`이 `resetAll()`로 함께 지워지는 **`학습 일정`**을 안내하지 않습니다.
  3. **`AG-23c`, `AG-28` `SyncEntry` 시트 하단 인셋·포커스 링 누락:** `home_header.dart:368-370` 바텀시트에 `SafeArea(top: false)`가 없어 Android 3버튼 바에 겹칠 위험이 있고, `sync_entry.dart:48,92,106` 버튼에 `FocusRing`이 없습니다.
- **데스크톱 vs 모바일 차이:** 데스크톱(`d-menu.png`)은 설정 5개만 깔끔하게 열리지만, 모바일(`m-menu.png`)은 12개 항목이 긴 드롭다운으로 상단 로고까지 가립니다.
- **개선:**
  - `home_header.dart:318,461`: `color: c.wrong` → `color: c.textMuted`.
  - `home_header.dart:213`: `position: PopupMenuPosition.under` 추가; `home_header.dart:400`에 `color: c.surface, surfaceTintColor: Colors.transparent, shape: RoundedRectangleBorder(side: BorderSide(color: c.border), borderRadius: BorderRadius.circular(Radii.md))` 및 14px `w600` 스타일 통일.
  - `home_header.dart:92-98`: 데스크톱 순서를 `[⚙ Settings] [Gap.xs] [🌙 ThemeToggleButton]`으로 맞춰 모바일·문서형 헤더와 동일하게 테마 토글을 항상 우측 끝에 고정합니다.
  - `home_header.dart:368`: `openSyncSheet` 내부를 `SafeArea(top: false, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), ...))`로 감싸고, `home_page.dart:110`에 `·학습 일정`을 추가합니다.

---

# 4. 공통 축 리뷰

## 4.1 반응형 · 폭 일관성
현재 `AppTheme`에 3개 폭 토큰(`Layout.content = 1180`, `Layout.measure = 1080`, `Layout.exam = 768`, `app_theme.dart:230-234`)이 정의되어 있으나, 실제 페이지는 **8가지 제각각의 폭**을 씁니다.

| 화면 | 현재 본문 `maxWidth` | 헤더 폭 | 문제 |
|---|---|---|---|
| 홈 | `Layout.content` (1180) | 1180 | 카드 고정 폭(320/380)으로 우측 140~356px 빈 띠(`d-home-2.png`, `d-home-end4.png`) |
| 자격증 상세 | 하드코딩 `900` (`cert_detail_page.dart:141`) | 1180 | 토큰 밖 수치 |
| 학습 문서 | `Layout.measure` (1080) | 1180 | 산문 75~85자 과다; 하단 오디오 바 1,440px 무제한 |
| 퀴즈·시험 | `Layout.exam` (768) | 1180 | `Center` 세로 중앙 정렬로 상단 공백·점프 |
| 모의고사 시작 | 하드코딩 `560` (`cert_exam_page.dart:459`) | 1180 | 토큰 밖 수치 + 세로 중앙 정렬 |
| 오답노트·리포트·일정 목록·아젠다 | 하드코딩 `720` (`review_page.dart:192` 등) | 1180 | `Layout.exam`(768)과 48px 어긋남 |
| 일정 생성 | 하드코딩 `640` (`plan_create_form.dart:115`) | 1180 | 토큰 밖 수치 |
| **오디오 허브·자격증 오디오·공지·의견** | **제한 없음 (1,440px)** | 1180 | 헤더와 완전 단절(`d-audio-1.png`, `d-certaudio-1.png`, `d-feedback-1.png`) |

- **개선:** 전 페이지를 `Layout` 3토큰(`content=1180` 홈/자격증 상세, `measure=1080` 학습문서·자격증 오디오, `exam=768` 퀴즈·시험·오답·리포트·일정·오디오 허브·공지·의견)으로 정리하고, 모든 목록/폼 페이지는 `Center` 대신 `Align(alignment: Alignment.topCenter)`로 통일합니다.

## 4.2 헤더 · 내비게이션
- **치명 결함 2건:**
  1. `app_header.dart:67-103,152-162` (`AG-07`): `TextPainter`에 `DefaultTextStyle.of(context).style.merge(style)`를 병합하지 않아 `Pretendard` 폭을 과소 측정하고, `sectionLabel`이 `Flexible` 없이 고정되어 모바일 퀴즈/시험/결과에서 페이지 제목이 증발하고 `/`만 남습니다. **해결:** `textW`에서 `DefaultTextStyle.of(context).style.merge(style)`와 `keepAll(s)`를 측정하고, `fixed`에 `titleLeading` 실측 폭을 포함하며, `title`이 최소 `min(titleW, titleMin)`을 확보하지 못하면 `showSection`을 강제 드롭합니다.
  2. `app_router.dart:151-185` + `home_page.dart:277` (`AG-04`): `/audio`, `/notices`, `/feedback`을 `'/'` 하위 라우트로 이동하고 `context.go`를 `context.push`로 교체합니다. 또한 `AppHeader.document`에서 `!canPop`일 때 홈 복귀 버튼(`‹ 홈` → `context.go('/')`)을 옵션(`showHomeWhenRoot: true`)으로 제공해 웹 딥링크 단독 접속에서도 탈출 경로를 보장합니다.
- **글래스 헤더 일관성(`AG-24b`):** `DESIGN.md:131`은 `plan`만 예외로 규정하나 `audio_hub_page.dart`, `cert_audio_page.dart`, `notices_page.dart`, `feedback_page.dart` 4곳에 `extendBodyBehindAppBar: true`와 `headerScrollInset`이 누락되었습니다.

## 4.3 타이포 위계
- **강점:** `Pretendard Variable` + `Wght` 1:1 매핑 규율(`app_theme.dart:244-250`), `keepAll` 어절 줄바꿈(`text.dart:78-122`) 덕분에 한글 조판이 전 화면에서 매우 정갈합니다.
- **개선점:**
  - `quiz_widgets.dart:259-260` 결과 총점(`0 / 5 · 0%`)과 `report_page.dart:238` 정답률 숫자에 `FontFeature.tabularFigures()`를 추가합니다(`DESIGN.md:31` 정합).
  - `study_doc_page.dart:284`와 본문 첫 H1 중복을 제거해 `headlineMedium(30px)` → `headlineSmall(24px, H2)` → `titleMedium(16px, H3)` 3단 위계를 또렷하게 복원합니다.
  - `home_header.dart:420-464` `_SettingsButton` 항목 텍스트에 14px `w600` 스타일을 명시해 모바일 메뉴(`home_header.dart:258`)와 통일합니다.

## 4.4 색 · 대비
- **강점:** `theme_contrast_test.dart`와 `accent_on_surface2_test.dart` 체계 덕분에 대부분의 텍스트 쌍이 WCAG AA 4.5:1을 충족합니다.
- **실제 위반 3건(`AG-17`, `AG-13b`) + 시맨틱 위반 2건:**
  1. `cert_audio_page.dart:94,129`: `c.surface2` 위 `c.accent` 텍스트(라이트 **4.21:1 < 4.5**) → **`c.accentStrong`**(5.65:1)으로 교체.
  2. `plan_agenda.dart:489,504`: 월 보기 오늘/시험 셀 `c.surface2` 위 `c.accent` 10px 텍스트(라이트 **4.21:1 < 4.5**) → **`c.accentStrong`**으로 교체.
  3. `plan_create_form.dart:217,227`: `_previewBox` `c.surface2` 위 `c.wrong` 텍스트(다크 **4.40:1 < 4.5**, `sync_entry.dart:100` 실측 근거) → **`c.warningText`**로 교체(의미상으로도 경고임).
  4. `plan_agenda.dart:375,378,421`: 밀림 카드에 `wrong`/`wrongWeak`(빨강) 사용 → Decisions Log 2026-06-30(`warning; 빨강은 압박이라 배제`)에 맞춰 `warningWeak`/`warning`/`warningText`로 통일.
  5. `home_header.dart:318,461`: 메뉴 내 `초기화` 아이콘 `c.wrong` 상시 사용 → `DESIGN.md:129`에 따라 `c.textMuted`로 교체.
  6. `quiz_widgets.dart:28-76`: 채점된 보기(`OptionTile`)가 색 단독으로 정답/오답을 구분(WCAG 1.4.1) → `✓`/`✗` 아이콘 병기(`AG-16`).

## 4.5 상태 (빈 · 로딩 · 오류)
- **강점:** `LoadingView`(150ms 유예 + 80ms 페이드인), `EmptyView`(아이콘 없음), `ErrorView`(다시 시도 + 홈으로 2경로) 설계가 매우 탄탄합니다(`state_views.dart:19-207`). 단, `LoadingView`와 `ErrorView`의 실제 렌더는 캡처가 없어 **「미확인」**입니다.
- **개선점(`AG-30`, `AG-15b`):**
  - `plan_list_view.dart:43-48` 빈 상태가 공용 `EmptyView`를 쓰지 않습니다 → `EmptyView`로 통합.
  - `state_views.dart:110,171`의 `description` `maxWidth: 240`이 너무 좁아 데스크톱에서 어색하게 끊깁니다(`d-notices-1.png`, `d-empty-report-1.png`) → **`maxWidth: 360`**으로 확대.
  - `review_page.dart:129`·`report_page.dart:104`: 데이터가 비어 있을 때 헤더의 `기록 초기화` 아이콘을 숨깁니다.
  - `app_router.dart:190-211` `_RouteErrorPage`: 공용 `EmptyView` 또는 `ErrorView` 어휘와 `AppHeader.document` 없이 맨몸 `Scaffold`로 그려집니다 → `AppHeader.document(title: '페이지 없음')` + `EmptyView` 스타일로 정합.

## 4.6 접근성 (키보드 · 스크린리더 · 터치 48dp)
- **강점:** `TouchTarget`, `FocusRing`/`InsetFocusRing`, `OptionTile`·`GridChip`의 `Semantics` 설계, `MediaQuery.disableAnimations` 존중, `keepAll`의 원문 `semanticsLabel` 보존(`text.dart:95,113`)은 매우 우수합니다. 실기 스크린리더·키보드 탐색 동작은 **「미확인」**이며 소스 기준으로 아래 누락을 확인했습니다(`AG-28`).
- **48dp `TouchTarget` 누락 6곳:**
  1. `study_doc_page.dart:303-327` `_HeadingSeekButton` (**28×28dp**)
  2. `prescription_hub.dart:90-119` `_HubLink` (**44dp**)
  3. `cert_exam_page.dart:499-516` `새로 시작` (**~36dp**)
  4. `cert_audio_page.dart:139-163` `문서 보기` (**~40dp**)
  5. `lecture_transport_bar.dart:142-220` `_ModeToggle` (**38dp**) · `_StepButton` (**40dp**)
  6. `plan_create_form.dart:174` `ChoiceChip` (기본 높이 ~32~40dp — `TouchTarget` 보강 권장)
- **키보드 `FocusRing` 누락 6곳:** `report_page.dart:260` (`학습문서 →`), `prescription_hub.dart:114` (`_HubLink`), `cert_exam_page.dart:499` (`새로 시작`), `plan_agenda.dart:131,144,174,185` (헤더 버튼 4개), `sync_entry.dart:48,92,106`, `feedback_page.dart:191,225`.
- **스크린리더 보강:** `ExamClock`(`exam_clock.dart:96-116`)에 `Semantics(label: '남은 시간 ${remaining ~/ 60}분 ${remaining % 60}초')`, `PlanAgenda` 밀림 행(`plan_agenda.dart:367-431`) 체크박스에 `Semantics(label: '${_title(it)} 완료 표시')`를 추가합니다.
- **시스템 바 인셋(`AG-23c`):** `plan_agenda.dart:244`, `plan_create_form.dart:117`, `home_header.dart:368`에 `scrollBottomInset` / `SafeArea(top: false)`를 추가합니다.

## 4.7 카피
- **합니다체 위반 8곳(`AG-29`, `DESIGN.md:179`):**
  - `footer_section.dart:21`: `확인하세요.` → `확인하시기 바랍니다.`
  - `summary_section.dart:57`: `확인하세요.` → `확인하시기 바랍니다.`
  - `exam_view.dart:213-214`: `제출할까요?` → `시험을 제출하시겠습니까?` / `그래도 제출하시겠습니까?`
  - `prescription_hub.dart:66`: `이번 회차 오답 없음 — 좋아요.` → `이번 회차 오답이 없습니다.`
  - `plan_list_view.dart:46`: `첫 일정을 만들어 보세요.` → `시험일이나 기간을 정해 첫 일정을 만들 수 있습니다.`
  - `plan_agenda.dart:261`: `기간을 연장하세요.` → `기간을 연장하시기 바랍니다.`
  - `plan_scheduler.dart:129`: `항목을 줄이세요.` → `항목을 줄이는 것을 권장합니다.`
  - `lecture_transport_bar.dart:24`: `다음 강의를 들어 보세요.` → `다음 강의를 재생할 수 있습니다.`
- **오해·개발자 어휘·사실 불일치 6곳:**
  - `footer_section.dart:21`: `단일 진실 공급원` → `최신 출제 범위`
  - `levels_section.dart:84`: `공식 가이드 보기 →` → `학습 시작 →` / `이어서 학습 →`
  - `report_page.dart:200`: `응시 34/45 문항` → `정답 34 / 응시 45문항`
  - `cert_audio_page.dart:53`: `오디오는 웹에서만 재생할 수 있습니다.` → `현재 환경에서는 오디오 재생을 지원하지 않습니다.`
  - `feedback_page.dart:18`: `그 밖` → `기타`
  - 학습 문서 본문 마크다운(`d-study-end.png`): `보강(갭 배치 B11)` → 내부 배치 코드 제거(`2026-10-30 보강:`)

## 4.8 다크 모드
- **관찰:** 모바일 다크 6화면(`m-dark-home-1.png`, `m-dark-cert-1.png`, `m-dark-study-1.png`, `m-dark-quiz-1.png`, `m-dark-report-1.png`, `m-dark-plan-1.png`)은 단순 반전이 아닌 3단 슬레이트 표면(`#14181F` / `#1B212B` / `#222A36`)과 채도 조정 액센트(`#3FB8AA`) 덕분에 눈부심이 없고 계층이 명료합니다. 데스크톱 다크 및 시험·오답·오디오·메뉴·생성폼 다크 화면은 캡처가 없어 **「미확인」**입니다.
- **소스에서 확인된 다크 전용 결함:**
  1. `plan_create_form.dart:217,227` (`AG-17`): `c.surface2(#222A36)` 위 `c.wrong(#E06A5C)` = **4.40:1 AA 미달** → `c.warningText(#D9A441)`으로 수정.
  2. `home_header.dart:400` (`AG-24a`): 데스크톱 `_SettingsButton` 팝업이 `color: c.surface`와 `surfaceTintColor: Colors.transparent`를 지정하지 않아 다크 모드에서 Material 3 기본 `surfaceTint` 색이 섞일 위험이 있습니다(실렌더 **「미확인」**) → 명시 지정 필요.
  3. `exam_view.dart:212` (`AG-01`): 제출 확인 `AlertDialog`에 `backgroundColor: c.surface`, `surfaceTintColor: Colors.transparent`가 누락되어 다크 모드에서 `reset_dialog.dart`와 톤이 어긋납니다(실렌더 **「미확인」**) → 동일 토큰 적용.

---

# 5. 문제 목록 표

| ID | 심각도 | 화면 | 문제 | 근거 | 개선 방법(파일·위젯·수치) | 작업량 | 확신도 |
|---|---|---|---|---|---|---|---|
| AG-01 | **P0** | Task 시험 / 통합·약점 모의고사 | 미답이 남아 있어도 플래그가 0개면 상시 `[✓ 제출]` 1회 탭으로 확인 없이 즉시 제출·채점·이력 저장됨 | `d-submit-dialog.png`, `m-submit-dialog.png`, `exam_view.dart:204-226` | `exam_view.dart` `_onSubmitPressed`: `_flagged.isEmpty` 조기 반환 제거, 항상 확인 `AlertDialog`(`c.surface`, `Radii.md`, `c.border`) 노출. 답변/미답/플래그 수 요약 + 미답 존재 시 `미답 문항으로 이동` 버튼 제공, 합니다체 통일 | S | 높음 |
| AG-02 | **P0** | 학습 일정 상세(아젠다) | 상단 휴지통(`일정 삭제`) 탭 시 확인 다이얼로그 없이 일정과 체크 진행률 즉시 영구 삭제 | `d-plan-agenda-1.png`, `plan_agenda.dart:183-192`, `plan_page.dart:65-72,98` | `plan_page.dart` `_delete`: 실행 전 `confirmReset(context, title: '학습 일정 삭제', message: '"${p.label}" 일정과 체크 기록이 모두 삭제됩니다.', confirmLabel: '삭제')` 호출 | S | 높음 |
| AG-03 | **P0** | 학습 일정 상세(아젠다) | `재분배` 시 새 `StudyPlan`에 `id`·`label`·`source`·`planType`·`taskIds` 누락(`id=''`) → 저장 실패 및 직후 체크 시 빈 키 기록으로 진행 유실 | `plan_agenda.dart:158-165`, `study_plan_store.dart:105-119`, `plan_page.dart:87-97` | `models/study_plan.dart`에 `copyWith({List<PlanItem>? items})` 추가 후 `plan_agenda.dart:158`에서 `widget.plan.copyWith(items: r.items)` 전달 | S | 높음 |
| AG-04 | **P0** | 오디오 허브 / 공지 / 의견 보내기 | 루트 형제 라우트 + 홈의 `context.go('/audio')`로 `canPop==false`가 되어 헤더 뒤로가기·홈 복귀 경로가 완전히 사라짐(막다른 화면) | `d-audio-1.png`, `m-audio-1.png`, `d-notices-1.png`, `d-feedback-1.png`, `app_router.dart:151-185`, `home_page.dart:277` | `app_router.dart`: `notices`·`feedback`·`audio`를 `'/'` 하위 `routes`로 이동. `home_page.dart:277`·`audio_hub_page.dart:31`을 `context.push`로 변경. `app_header.dart:138`에 `!canPop` 시 `‹ 홈`(`context.go('/')`) 폴백 버튼 추가 | S | 높음 |
| AG-05 | **P1** | 자격증 상세 | 통합 모의고사(`/exam`)·오디오(`/audio`) 진입점이 아예 없고, 일정·리포트·약점 모의고사·오답노트도 요약본(첫 1.5화면)과 24개 문서 아래에 매몰됨 | `d-cert-1.png`, `m-cert-1.png`, `cert_detail_page.dart:152-171`, `learning_content_section.dart:113-282` | `cert_detail_page.dart`: `CertHeaderSection` 바로 아래에 6종 액션 허브(`통합 모의고사`·`약점 모의고사`·`오답노트`·`약점 리포트`·`학습 일정`·`오디오 강의`) 신설. `summary_section.dart`는 접이식 `ExpansionTile`로 축소 | M | 높음 |
| AG-06 | **P1** | 학습 문서(모바일) | 마크다운 표가 `minCol=140.0` 균등 폭이라 390px에서 우측 핵심 열(`한 줄 풀이`)이 잘리고 가로 스크롤 단서가 전혀 없음 | `m-study-3.png`, `m-study-4.png`, `study_markdown_view.dart:320-349` | `study_markdown_view.dart` `_table`: `<600px`에서 2~3열은 가중 `FlexColumnWidth(0.85, 0.95, 2.0)`로 뷰포트 내 적합, 4열 이상은 스택형 카드 변환 또는 `Scrollbar(thumbVisibility: true)`+우측 24px 페이드+안내 라벨 | M | 높음 |
| AG-07 | **P1** | 헤더 공통(연습 퀴즈·Task 시험·결과, 모바일) | `AppHeader.document`가 `DefaultTextStyle` 없이 폭을 과소 측정하고 `sectionLabel`을 비유연 배치해 390px에서 제목(`연습 문제`·`시험 모드`)이 사라지고 `/`만 남음 | `m-quiz-1.png`, `m-texam-1.png`, `m-result-1.png`, `app_header.dart:67-103,146-164` | `app_header.dart`: `textW`에서 `DefaultTextStyle.of(context).style.merge(style)` + `keepAll(s)` 측정, `fixed`에 `titleLeading` 폭 가산, `sectionLabel`이 남을 경우 `Flexible(flex: 0)` 대신 제목 최소폭 보장 안 되면 드롭 강제 | S | 높음 |
| AG-08 | **P1** | 학습 문서 → 퀴즈/Task 시험 | 하단 버튼이 `15문항 · ~21분`(CLF 90분 하드코딩)을 약속하나 실제 진입 시 `taskSampleCount=5`(5문항·10분)만 출제 | `d-study-end.png`, `d-quiz-1.png`, `d-texam-1.png`, `study_doc_page.dart:338-362`, `mock_exam.dart:69` | `study_doc_page.dart` `_StartQuizButton`: `sampleN = min(entry.questionCount, taskSampleCount)` 및 해당 `certCode`의 `ExamOverview` 기반 실제 시간 계산 → `연습 문제 풀기 ($sampleN문항 · 총 ${entry.questionCount}문항 풀)` / `시험처럼 풀기 ($sampleN문항 · $mins분)` | S | 높음 |
| AG-09 | **P1** | 학습 일정(상세·생성·페이지 전환) | (a) `Flexible`+`Spacer` 충돌로 모바일 `진...` 절단·데스크톱 우측 110px 공백 (b) 생성/상세에서 `<` 누르면 `/plan` 전체 이탈 + `다시 만들기`가 중복 추가 후 구 일정 유지 | `m-plan-agenda-1.png`, `d-plan-agenda-1.png`, `plan_agenda.dart:117-194`, `plan_page.dart:57-118` | `plan_agenda.dart`: `Spacer()` 제거·`Expanded` 전환·`<480px`에서 `재분배/다시 만들기/삭제` 오버플로 메뉴화. `plan_page.dart`: `PopScope` 하위 뷰 복귀 처리 + `editingPlan` 교체 저장 후 `_selected` 갱신 | M | 높음 |
| AG-10 | **P1** | 약점 리포트 | 약점 Task(67%)가 `미응시` 3개 아래 6번째에 묻혀 모바일 첫 화면에서 잘리고 `미응시` 21개가 3화면 점유; 요약 `정답/응시`를 `응시 34/45`로 오기 | `d-report-1.png`, `m-report-1.png`, `d-report-2.png`, `report_page.dart:173,200` | `report_page.dart`: 약점(정답률 오름차순)→잠정→양호→미응시 정렬 + 필터 칩(`약점`/`응시 완료`/`전체`) + `미응시` 기본 접힘 + 상단 약점 모의고사 처방 링크 + 라인 200 `'정답 ${r.correctTotal} / 응시 ${r.attemptedTotal}문항'` 수정 | M | 높음 |
| AG-11 | **P1** | 홈 | (a) 복귀 학습자용 '학습 중인 자격증' 진입 부재 + 12개 자격증 5중 반복 + 잠긴 약점 행 7줄 (b) `추천 순서`·`로드맵` 카드 클릭 불가 + `_CertCard` `공식 가이드 보기 →` 오인 카피 | `d-home-1.png`, `d-home-2.png`, `d-home-4.png`, `d-home-end2.png`, `levels_section.dart:84`, `paths_section.dart:23-42` | `home_page.dart`: 학습 중 자격증 스트립 신설 + `SourcesRow` 푸터 위로 이동. `paths_section.dart`: 단계별 자격증 탭 칩화. `levels_section.dart:84`: `'학습 시작 →'`/`'이어서 학습 →'`. `exams_section.dart`: 미해금 약점 행 1줄 압축 | L | 높음 |
| AG-12 | **P1** | 학습 문서 | (a) 틸 URL이 클릭 불가 + 체크리스트가 탭 불가(거짓 어포던스) (b) 미재생 시에도 하단 오디오 바가 모바일 115px·데스크톱 1,440px 상시 점유 | `d-study-1.png`, `m-study-1.png`, `d-study-end2.png`, `study_markdown_view.dart:193-213,291`, `study_doc_page.dart:181` | `study_markdown_view.dart`: URL에 `TapGestureRecognizer`→`openLink`+밑줄+`↗`, 체크리스트 토글화(또는 불릿 전환). `study_doc_page.dart`: 미재생 시 상단 `🎧 오디오로 듣기` 트리거만 노출, 재생 시 하단 바(`maxWidth: Layout.measure`, 닫기 포함) 표시 | M | 높음 |
| AG-13 | **P1** | 자격증 오디오 | (a) `|◀`/`▶|`(처음/끝)와 `◀◀`/`▶▶`(이전/다음) 아이콘 관례 역전 (b) 현재 트랙 `c.accent` on `c.surface2`(4.21:1 AA 미달) + 모바일 제목 전원 1줄 절단 | `d-certaudio-1.png`, `m-certaudio-1.png`, `lecture_transport_bar.dart:58-87`, `cert_audio_page.dart:94,121-129` | `lecture_transport_bar.dart`: `skip_previous`/`skip_next`→이전/다음 트랙, 보조→±15초(`replay_10`/`forward_10`). `cert_audio_page.dart:129`: `c.accent`→`c.accentStrong`, `maxLines: 2`, `<600px`에서 `문서 보기` 아이콘 버튼화 | M | 높음 |
| AG-14 | **P1** | 오디오 허브·자격증 오디오·공지·의견·자격증 상세 | 본문 4종과 하단 오디오 바가 `ConstrainedBox` 없이 1,440px 전폭 확장(자격증 상세는 비토큰 `900px`)되어 1,180px 헤더와 축 붕괴 | `d-audio-1.png`, `d-certaudio-1.png`, `d-feedback-1.png`, `audio_hub_page.dart:22`, `feedback_page.dart:169` | 전 페이지 폭을 `Layout` 3토큰(`exam=768`: 오디오 허브·공지·의견·오답·리포트·일정, `measure=1080`: 자격증 상세·학습문서·자격증 오디오·오디오 바)으로 `Align(topCenter)`+`ConstrainedBox` 통일 | S | 높음 |
| AG-15 | **P1** | 통합·약점 모의고사 / 오답노트 / 리포트 / 홈 | (a) `새로 시작` 무확인 세션 파기 (b) `resetCert`/`resetAll`이 `학습 일정`까지 삭제하는데 다이얼로그에 미고지 + 빈 상태에서도 휴지통 노출 | `d-empty-review-1.png`, `d-empty-report-1.png`, `cert_exam_page.dart:499-516`, `study_reset.dart:43-67`, `review_page.dart:104,130` | `cert_exam_page.dart:500`: `새로 시작` 확인 다이얼로그 추가. `review_page.dart`·`report_page.dart`: 기록 0건 시 헤더 휴지통 숨김. 3곳 초기화 다이얼로그 문구에 `학습 일정·문서 열람 기록` 명시 | S | 높음 |
| AG-16 | **P1** | 연습 퀴즈 / 시험 보기 | `OptionTile` 정답/오답이 색에만 의존(WCAG 1.4.1 위반) + A~D 기호 부재; `QuizView` 완료 화면에 `onOpenStudy` 및 하단 재도전/복귀 CTA 없음 | `d-quiz-explain-1.png`, `quiz_widgets.dart:28-76`, `quiz_page.dart:193-218` | `quiz_widgets.dart` `OptionTile`: 좌측 `A~D` 24dp 배지 + 우측 `check_circle_outline`/`cancel_outlined` 아이콘 추가. `quiz_page.dart:198`: `onOpenStudy` 연결 + 하단 `다시 풀기`·`학습문서로` 버튼 추가 | S | 높음 |
| AG-17 | **P1** | 학습 일정(생성·월 보기) / 자격증 오디오 | `surface2` 위 대비 AA 4.5 미달 3곳(`plan_create_form` 다크 4.40:1, `plan_agenda` 월 보기 라이트 4.21:1, `cert_audio` 라이트 4.21:1) | `d-plan-create-1.png`, `plan_create_form.dart:217,227`, `plan_agenda.dart:489,504`, `sync_entry.dart:100` | `plan_create_form.dart:227` `c.wrong`→`c.warningText`, `plan_agenda.dart:504`·`cert_audio_page.dart:129` `c.accent`→`c.accentStrong`. `accent_on_surface2_test.dart`에 3화면 추가 | S | 높음 |
| AG-18 | **P2** | 홈 | `HomeButton` 전폭 1,132px 수직 스택 + `_CertCard(320)`/`ContentCertCard(380)` 고정 폭 `Wrap`으로 우측 140~356px 여백 및 행 높이 불균형 | `d-home-1.png`, `t-home-1.png`, `d-home-2.png`, `m-home-2.png`, `home_bits.dart:157-166` | `home_bits.dart:165`: `alignment` 제거해 데스크톱 인라인 버튼화. `levels_section.dart`·`content_cert_card.dart`: `LayoutBuilder` 3/2/1열 균등 폭 + 행 단위 `IntrinsicHeight` | M | 높음 |
| AG-19 | **P2** | 자격증 상세 | `Task saa.t1.1` 슬러그 노출(`clf-t`만 치환), 공식 `Task 14` vs 문서 `24개` 괴리 미설명, 개별 카드 `열람함` 배지 및 도메인 그룹핑 부재 | `d-cert-1.png`, `d-cert-2.png`, `learning_content_section.dart:52-97` | `learning_content_section.dart:72`: `RegExp(r'^[a-z]+-t')` 치환, `viewedTaskIds` 주입해 `열람함` 배지 표시, `entry.domain`별 섹션 헤더 추가 및 소제목에 `'공식 14개 Task를 24개 학습문서로 세분화했습니다.'` 표기 | S | 높음 |
| AG-20 | **P2** | 학습 문서 | 제목 3중 반복, 목차·상단 퀴즈 점프·하단 이전/다음 Task 이동 부재, 번호 목록 `1.` 초기화, 1,080px 산문 75~85자 과다 | `d-study-1.png`, `d-study-3.png`, `d-study-end2.png`, `study_doc_page.dart:215-236`, `markdown_parser.dart:201` | `study_doc_page.dart`: 첫 H1 중복 생략 + 접이식 목차·하단 이전/다음 문서 내비 추가. `markdown_parser.dart`: 시작 번호(`startNumber`) 보존. `study_markdown_view.dart`: 산문 블록 `maxWidth: Layout.exam`(768px) 분리(§8 결정) | M | 높음 |
| AG-21 | **P2** | 연습 퀴즈·시험·시작·오답노트 | `Center` 세로 중앙 정렬로 상단 200px+ 공백 및 퀴즈 `확인` 시 ~180px 수직 점프 발생 | `d-quiz-1.png`, `m-quiz-answered-1.png`, `m-quiz-explain-1.png`, `d-review-1.png`, `quiz_page.dart:88` | `quiz_page.dart:88`, `exam_page.dart:199`, `cert_exam_page.dart:255,366`, `review_page.dart:190`의 `Center`를 `Align(alignment: Alignment.topCenter)`로 교체 | S | 높음 |
| AG-22 | **P2** | 오답노트 | 총 오답 수 요약·`전체 오답 한 번에 복습` CTA 부재, 카드마다 Primary 버튼 중복, 모바일 버튼 폭 과다(120px)로 제목 4줄 꺾임 | `d-review-1.png`, `m-review-1.png`, `review_page.dart:183-265` | `review_page.dart`: 상단 단일 Primary `전체 오답 $n문항 복습 시작` 신설, 개별 Task 행은 아웃라인 `복습 →` 링크(약 72px) + `학습문서` 링크로 위계 분리 | M | 높음 |
| AG-23 | **P2** | 학습 일정(목록·생성·아젠다) / 동기 시트 | (a) 일정 1개도 목록 경유 (b) 밀림 카드 `wrong` 색 충돌 + `›` 이동 단서 없음 (c) 미리보기 내역 부실·`SegmentedButton` full 반경·`scrollBottomInset`/`SafeArea` 누락 | `d-plan-1.png`, `d-plan-agenda-1.png`, `d-plan-create-1.png`, `plan_agenda.dart:244,375`, `plan_create_form.dart:117,121`, `home_header.dart:369` | `plan_page.dart`: 1개 시 아젠다 직행. `plan_agenda.dart`: 밀림 `warningWeak`/`warningText` + `chevron_right` + `scrollBottomInset`. `plan_create_form.dart`: 유형별 개수 미리보기 + `Radii.sm` + `scrollBottomInset`. `home_header.dart:368`: `SafeArea(top: false)` | M | 높음 |
| AG-24 | **P2** | 메뉴/설정 & 후발 페이지 4종 헤더 | (a) 모바일 팝업이 로고 가림 + 데스크톱 팝업 토큰 누락 + `초기화` 빨간 아이콘(`DESIGN.md:129` 위반) + 테마 토글 위치 역전 (b) 4페이지 글래스 미적용 + 오디오→문서 `context.go` | `m-menu.png`, `d-menu.png`, `home_header.dart:67-98,213,318,400,461`, `cert_audio_page.dart:45,65` | `home_header.dart`: `PopupMenuPosition.under`·`c.surface`·`c.textMuted` 아이콘·테마 토글 항상 우측 끝. 4페이지 `extendBodyBehindAppBar: true` + `headerScrollInset`, `cert_audio_page.dart:65` `context.push` | S | 높음 |
| AG-25 | **P2** | 의견 보내기 | 비로그인 신고 진입 시 대상 문항 보존 안내 미표시, `FilledButton` 스타디움(`Radii.full`) 반경 불일치, `FocusRing` 미적용 | `d-feedback-1.png`, `m-feedback-1.png`, `feedback_page.dart:184-229` | `feedback_page.dart`: 비로그인 안내에 `initialContext?.questionId` 보존 문구 노출, `FilledButton`→`PrimaryButton`(`Radii.sm`+`TouchTarget`+`InsetFocusRing`) 교체 | S | 높음 |
| AG-26 | **P2** | 시험 결과 | `신고` 단독 줄 배치로 카드당 ~44px 공백(65문항 ~2,860px), 상단 빠른 복습 CTA 부재, 0% 총점에 `c.accent` 사용 | `d-result-1.png`, `d-result-3.png`, `quiz_widgets.dart:259-260,485-553` | `quiz_widgets.dart`: `_ConceptCue`+`_ReportLink` 1행 푸터 통합, 총점 색 `c.text`+`tabularFigures()`. `exam_view.dart`: 결과 상단 요약 아래 빠른 `오답 복습` 링크 배치 | S | 높음 |
| AG-27 | **P2** | 통합·약점 모의고사 시작 | 약점 모의고사 시작 시 상위 약점 Task 근거 미표시, 도메인 약어(`D1 30...`)만 노출, 모바일 `시작` 버튼 `width: 220` 반폭 | `d-exam-1.png`, `m-exam-1.png`, `d-weak-1.png`, `cert_exam_page.dart:481-524` | `cert_exam_page.dart`: 약점 모드 시 `topWeakTasks`(최대 3개) 요약 박스 표시, 통합 모드 `domainNames` 병기, `<600px` 버튼 전폭화 | S | 높음 |
| AG-28 | **P2** | 전 화면 접근성 | 48dp `TouchTarget` 누락 6곳(28~44dp) 및 `FocusRing` 누락 6곳 | `study_doc_page.dart:303`, `prescription_hub.dart:90`, `lecture_transport_bar.dart:142,179`, `cert_audio_page.dart:139`, `report_page.dart:260`, `sync_entry.dart:48` | §4.6 목록 6곳에 `TouchTarget(child: FocusRing(...))` 순서로 일괄 보강 + `touch_target_test.dart` 대상 추가 | M | 높음 |
| AG-29 | **P2** | 전 화면 카피 | 합니다체 위반 8곳 + 개발자/내부 어휘·사실 불일치 4곳(`단일 진실 공급원`, `웹에서만`, `갭 배치 B11`, `그 밖`) | `footer_section.dart:21`, `summary_section.dart:57`, `exam_view.dart:213`, `prescription_hub.dart:66`, `plan_list_view.dart:46`, `plan_agenda.dart:261`, `plan_scheduler.dart:129`, `lecture_transport_bar.dart:24`, `cert_audio_page.dart:53` | §4.7 제안 문구대로 전건 합니다체·사용자 어휘로 일괄 교정 | S | 높음 |
| AG-30 | **P2** | 빈 상태 공통 / 일정 목록 | `PlanListView` 빈 상태가 공용 `EmptyView` 미사용, `EmptyView`/`ErrorView` 설명 폭이 `240px`로 좁아 데스크톱 2어절 줄바꿈 | `d-empty-plan-1.png`, `d-notices-1.png`, `state_views.dart:110,171`, `plan_list_view.dart:43-48` | `state_views.dart:110,171` `maxWidth: 240`→`360`. `plan_list_view.dart:43-48`에 `EmptyView` 적용 | S | 높음 |
| AG-31 | **P3** | 시험 러너 | 1번 문항 하단 `플래그` 버튼이 `if (_index > 0)` 바깥의 `SizedBox(width: Gap.sm)` 때문에 좌측 8px 어긋남 | `d-texam-1.png`, `m-exam-running.png`, `exam_view.dart:396-403` | `exam_view.dart:396-402`: `const SizedBox(width: Gap.sm)`를 `if (_index > 0) ...[...]` 안으로 이동 | S | 높음 |
| AG-32 | **P3** | 자격증 상세 | 모바일 헤더가 `AWS Certified S...`로 절단 + 공식 가이드 하단 출처 URL이 비클릭 평문 | `m-cert-1.png`, `d-cert-end.png`, `cert_detail_page.dart:111`, `official_guide_section.dart:40-47` | `cert_detail_page.dart:111`: `<600px`에서 `'AWS Certified '` 접두사 생략. `official_guide_section.dart:40`: `FocusTap`+`openLink` 링크 칩화 | S | 높음 |
| AG-33 | **P3** | 홈 / 공지 / 결과 | 홈 due 배너 모바일 `지난 일정\n1개` 외톨이 줄바꿈, 공지 `새 공지` 배지 `Radii.sm`, 결과 총점 `tabularFigures` 누락 | `m-home-1.png`, `home_page.dart:187`, `notices_page.dart:125`, `quiz_widgets.dart:259` | `home_page.dart:187`: `'오늘 $today개 · 밀림 $overdue개'` 단축 또는 `Wrap` 배치. `notices_page.dart:125`: `AppBadge`(`Radii.full`) 교체. `quiz_widgets.dart:260`: `FontFeature.tabularFigures()` 추가 | S | 높음 |
| AG-34 | **P3** | 오디오 허브 / 자격증 오디오 | 오디오 허브 모바일 제목 1줄 절단·안내 부재, 자격증 오디오 트랙별 길이·배속(1.0x~1.5x)·청취 완료 표시 부재 | `m-audio-1.png`, `audio_hub_page.dart:80-82`, `cert_audio_page.dart:119-131` | `audio_hub_page.dart`: `maxLines: 2` + 상단 설명. `lecture_transport_bar.dart`: 배속 토글(`1.0x`→`1.25x`→`1.5x`) 추가(오디오 백엔드 배속 API 지원 여부는 **「미확인」**, 확인 후 적용) | M | 중간 |

---

# 6. 개선안 와이어프레임

## 6.1 홈 (`/`) — 복귀 학습자 허브 + 인라인 CTA + 균등 3열 그리드

### 데스크톱 (1440px, 본문 `Layout.content = 1180px`)
```text
+----------------------------------------------------------------------------------+
| [A] 구름사다리                      단계   추천 순서   오디오        [⚙]   [🌙]   |
+----------------------------------------------------------------------------------+
|  (복귀 학습자: 히어로 상하 패딩 축소, CTA 인라인 배치)                             |
|  [AWS 공식 시험 가이드 기준]                                                      |
|  클라우드 자격증, 이해하고 통과하기                                                |
|  덤프 암기가 아니라 "왜"를 가르치는 이해 중심 AWS 학습 사이트입니다.                |
|  [ 추천 순서 보기 ]   [ 모의고사 구성 ]                                           |
|                                                                                  |
|  +----------------------------------------------------------------------------+  |
|  | 📅 오늘 학습할 항목 1개 · 지난 일정 1개                      일정 보기 →     |  |
|  +----------------------------------------------------------------------------+  |
|                                                                                  |
|  학습 중인 자격증                                                       1개 진행 |
|  +----------------------------------------------------------------------------+  |
|  | [Associate] [SAA-C03]  AWS Certified Solutions Architect - Associate        |  |
|  | 열람 2/24 · 일정 D-16 (20%) · 오답 14문항                                    |  |
|  | [이어서 학습 →]   [통합 모의고사 →]   [약점 모의고사 →]   [오답노트 →]        |  |
|  +----------------------------------------------------------------------------+  |
|  ------------------------------------------------------------------------------  |
|  Associate 실무 기초~중급                                             5개 자격증 |
|  +---------------------+  +---------------------+  +---------------------+       |
|  | [Associate][SAA-C03]|  | [Associate][DVA-C02]|  | [Associate][SOA-C03]|       |
|  | Solutions Architect |  | [11월 30일까지 응시] |  | CloudOps Engineer   |       |
|  | 아키텍처 설계 기초   |  | Developer Associate |  | 인프라/운영 담당자   |       |
|  | [검증 360문항][2/24] |  | [준비 중]           |  | [검증 300문항]      |       |
|  | 이어서 학습 →       |  | 시험 가이드 보기 →  |  | 학습 시작 →         |       |
|  +---------------------+  +---------------------+  +---------------------+       |
|   (행 높이 동일 · 1180px 우측 끝까지 3열 균등 정렬)                                |
|  ------------------------------------------------------------------------------  |
|  추천 순서 (각 단계 칩 탭 → 해당 자격증 상세로 바로 이동)                          |
|  +---------------------+  +---------------------+  +---------------------+       |
|  | 처음 시작           |  | 개발자               |  | AI/ML               |       |
|  | [CLF-C02 →]         |  | [DVA-C02 →]         |  | [AIF-C01 →]         |       |
|  | [SAA-C03 →]         |  | [DOP-C02 →]         |  | [MLA-C01 →][AIP→]   |       |
|  +---------------------+  +---------------------+  +---------------------+       |
|  ------------------------------------------------------------------------------  |
|  공식 자료: [AWS Certification ↗]  [공식 시험 가이드(한국어) ↗]  [안내서 PDF ↗]  |
|  비공식 학습 사이트 · 응시 전 AWS 공식 시험 가이드에서 최신 범위를 확인하시기 바랍니다. |
+----------------------------------------------------------------------------------+
```

### 모바일 (390px)
```text
+-------------------------------------+
| [A] 구름사다리           [☰]   [🌙] |
+-------------------------------------+
| [AWS 공식 시험 가이드 기준]          |
| 클라우드 자격증,                     |
| 이해하고 통과하기                    |
|                                     |
| [        추천 순서 보기         ]   |
| [        모의고사 구성          ]   |
|                                     |
| +---------------------------------+ |
| | 📅 오늘 1개 · 밀림 1개  일정 →  | |
| +---------------------------------+ |
|                                     |
| 학습 중인 자격증                     |
| +---------------------------------+ |
| | [SAA-C03] Solutions Architect   | |
| | 열람 2/24 · D-16 · 오답 14      | |
| | [이어서 학습 →]  [모의고사 →]   | |
| | [약점 모의고사 →] [오답노트 →]  | |
| +---------------------------------+ |
| ----------------------------------- |
| Foundational 입문          2개 자격증|
| +---------------------------------+ |
| | [Foundational] [CLF-C02]        | |
| | AWS Certified Cloud Practitioner| |
| | [검증 301문항]                  | |
| | 학습 시작 →                     | |
| +---------------------------------+ |
|  (카드 폭 100% — 우측 22px 틈 제거)  |
+-------------------------------------+
```

---

## 6.2 자격증 상세 (`/cert/:code`) — 6종 액션 허브 최상단 승격 + 접이식 요약본

### 데스크톱 (1440px, 본문 `Layout.measure = 1080px`)
```text
+----------------------------------------------------------------------------------+
| ‹  [SAA-C03]  AWS Certified Solutions Architect - Associate                 [🌙] |
+----------------------------------------------------------------------------------+
|  Associate                                                                       |
|  AWS Certified Solutions Architect - Associate                                   |
|  [합격 720/1000]  [채점 50문항 (+비채점 15)]  [130분]  [도메인 4 · 공식 Task 14]   |
|                                                                                  |
|  +----------------------------------------------------------------------------+  |
|  | 문서 열람 2/24  |  최고 정답률 87%  |  마지막 응시 2026-11-29               |  |
|  +----------------------------------------------------------------------------+  |
|                                                                                  |
|  학습 도구 (24개 문서 위로 승격 — 통합 모의고사·오디오 포함 6종 완비)              |
|  +----------------------+  +----------------------+  +----------------------+    |
|  | 📝 통합 모의고사      |  | ⚡ 약점 집중 모의고사 |  | ↺ 오답노트 [14문항]  |    |
|  | 65문항 · 130분       |  | 자주 틀린 Task 가중   |  | 연속 2회 정답 졸업    |    |
|  | 시작 →               |  | 시작 →               |  | 복습 →               |    |
|  +----------------------+  +----------------------+  +----------------------+    |
|  +----------------------+  +----------------------+  +----------------------+    |
|  | 📊 약점 리포트        |  | 📅 학습 일정 [D-16]  |  | 🎧 오디오 강의       |    |
|  | Task별 정답률·개념    |  | 진행 20% · 오늘 1개  |  | 승인 강의 20개       |    |
|  | 리포트 →             |  | 일정 →               |  | 듣기 →               |    |
|  +----------------------+  +----------------------+  +----------------------+    |
|                                                                                  |
|  +----------------------------------------------------------------------------+  |
|  | 譯 한국어 학습 요약본 (Well-Architected 기반 설계 능력 검증...)   [펼치기 ⌄] |  |
|  +----------------------------------------------------------------------------+  |
|                                                                                  |
|  📖 학습 문서 · 검증 문항 (공식 14개 Task를 24개 학습문서로 세분화)                |
|  도메인 1 · 보안 아키텍처 설계 (30%)                                   5개 문서   |
|  +----------------------------------------------------------------------------+  |
|  | Task 1.1 · IAM — 자격증명·권한·페더레이션                     학습문서 →     |  |
|  | [✓ 열람함]  [검증 문항 15]  [오답 7]                                        |  |
|  +----------------------------------------------------------------------------+  |
+----------------------------------------------------------------------------------+
```

### 모바일 (390px)
```text
+-------------------------------------+
| ‹ [SAA-C03] Solutions Archi... [🌙] |
+-------------------------------------+
| Associate                           |
| AWS Certified Solutions             |
| Architect - Associate               |
| [720/1000] [50+15문항] [130분]      |
|                                     |
| +---------------------------------+ |
| | 열람 2/24 | 최고 87% | 11-29    | |
| +---------------------------------+ |
|                                     |
| +---------------+ +---------------+ |
| | 통합 모의고사 | | 약점 모의고사 | |
| | 65문항·130분→ | | 가중 출제 →   | |
| +---------------+ +---------------+ |
| +---------------+ +---------------+ |
| | 오답노트 (14) | | 약점 리포트   | |
| | 복습 →        | | Task 진단 →   | |
| +---------------+ +---------------+ |
| +---------------+ +---------------+ |
| | 학습 일정     | | 오디오 강의   | |
| | D-16 · 20% →  | | 강의 20개 →   | |
| +---------------+ +---------------+ |
|                                     |
| +---------------------------------+ |
| | 譯 한국어 학습 요약본  [펼치기⌄]| |
| +---------------------------------+ |
|                                     |
| 도메인 1 · 보안 아키텍처 설계 (30%)  |
| +---------------------------------+ |
| | Task 1.1 · IAM — 자격증명...  → | |
| | [✓ 열람함] [검증 15] [오답 7]   | |
| +---------------------------------+ |
+-------------------------------------+
```

---

## 6.3 학습 문서 (`/cert/:code/study/:taskId`) — 단일 제목 + 표 가독성 + 선택형 오디오 바

### 데스크톱 (1440px, 표/코드 `1080px` · 산문 `768px`)
```text
+----------------------------------------------------------------------------------+
| ‹ SAA-C03   학습 문서 / IAM — 자격증명·권한·페더레이션     ✓ 검증됨 · 2026-11-22 [🌙]|
+----------------------------------------------------------------------------------+
|  [✓ 검증됨] [도메인 1 · 보안 아키텍처 설계] [30%] [Task 1.1] [출처 11]            |
|  IAM — 자격증명·권한·페더레이션                     (중복 H1 제거 · 제목 1회만)   |
|                                                                                  |
|  [ 🎧 오디오로 듣기 ]   [ 📑 목차 ⌄ ]   [ 연습 문제 바로가기 (5문항) → ]          |
|  ------------------------------------------------------------------------------  |
|  +------------------------------------------------------+                        |
|  | (산문/콜아웃은 768px 측정 폭 유지 → 한 줄 45~55자)     |                        |
|  | 🎯 왜 중요한가                                        |                        |
|  | • 도메인 1(30%)은 SAA 시험에서 비중이 가장 높습니다.   |                        |
|  +------------------------------------------------------+                        |
|                                                                                  |
|  +----------------------------------------------------------------------------+  |
|  | (표·코드 블록은 1080px 유지 → 4열 비교표 가독성 보존)                        |  |
|  | 정책 유형            | 부착 대상       | 권한 부여 여부 | 주요 용도          |  |
|  | 아이덴티티 기반      | 사용자·그룹·역할 | 부여 O        | 일반 권한 설정     |  |
|  +----------------------------------------------------------------------------+  |
|  ...                                                                             |
|  [ 연습 문제 풀기 (5문항 · 총 15문항 풀) ]  [ 시험처럼 풀기 (5문항 · 10분) ]      |
|  ------------------------------------------------------------------------------  |
|  ← (이전 없음)                       다음 학습문서: Task 1.2 다중 계정 보안 →     |
+----------------------------------------------------------------------------------+
|  (하단 오디오 바는 [🎧 오디오로 듣기]를 눌렀을 때만 maxWidth: 1080으로 등장 + [×]) |
+----------------------------------------------------------------------------------+
```

### 모바일 (390px)
```text
+-------------------------------------+
| ‹ SAA-C03   IAM — 자격증명...  [🌙] |
+-------------------------------------+
| [✓ 검증됨] [도메인 1] [30%] [Task1.1]|
| IAM — 자격증명·권한·페더레이션      |
| [🎧 오디오 듣기] [📑 목차⌄] [퀴즈→] |
| ----------------------------------- |
| (미재생 시 하단 오디오 바 숨김 →     |
|  독서 뷰포트 +115px 확보!)          |
|                                     |
| 먼저 알아야 할 용어                  |
| +---------------------------------+ |
| | 용어   | 영문     | 한 줄 풀이  | |
| | 주체   | principal| IAM에서 요청| |
| |        |          | 을 보낼 수  | |
| |        |          | 있는 존재   | |
| | (가중폭 0.85:0.95:2.0 → 우측    | |
| |  잘림 0건! 4열 이상은 카드 스택) | |
| +---------------------------------+ |
| ...                                 |
| [ 연습 문제 풀기 (5문항 · 15풀)   ] |
| [ 시험처럼 풀기 (5문항 · 10분)    ] |
| 다음 문서: 다중 계정 보안 →          |
+-------------------------------------+
```

---

## 6.4 약점 리포트 (`/cert/:code/report`) — 약점 최우선 정렬 + 미응시 접힘 + 처방 바

### 데스크톱 (1440px, 본문 `Layout.exam = 768px`, `Align.topCenter`)
```text
+----------------------------------------------------------------------------------+
| ‹   SAA-C03 / 약점 리포트                                              [🗑] [🌙] |
+----------------------------------------------------------------------------------+
|                    약점 리포트                                                   |
|                    연습·시험의 문항별 최신 결과 기준(복습 제외). 5문항 미만은 잠정. |
|                                                                                  |
|                    +----------------------------------------------------------+  |
|                    | 전체 정답률  76%         정답 34 / 응시 45문항 (약점 1)   |  |
|                    +----------------------------------------------------------+  |
|                    | ⚡ 약점 Task 우선 출제 · 약점 집중 모의고사 시작 →         |  |
|                    +----------------------------------------------------------+  |
|                                                                                  |
|                    [ 약점 1 (선택) ]   [ 응시 완료 3 ]   [ 전체 24 ]              |
|                                                                                  |
|                    +----------------------------------------------------------+  |
|                    | 느슨한 결합 아키텍처 — SQS·SNS·EventBridge     정답률 67% |  |
|                    | 응시 15/15문항                                학습문서 →  |  |
|                    | 놓친 개념                                                 |  |
|                    | [개념 A →]  [개념 B →]  [개념 C →]                        |  |
|                    +----------------------------------------------------------+  |
|                                                                                  |
|                    양호 (70% 이상)                                               |
|                    +----------------------------------------------------------+  |
|                    | IAM — 자격증명·권한·페더레이션                 정답률 73% |  |
|                    | 응시 15/15문항                                학습문서 →  |  |
|                    +----------------------------------------------------------+  |
|                    +----------------------------------------------------------+  |
|                    | ▸ 미응시 21개 Task 펼치기                                 |  |
|                    +----------------------------------------------------------+  |
+----------------------------------------------------------------------------------+
```

### 모바일 (390px)
```text
+-------------------------------------+
| ‹  SAA-C03 / 약점 리포트  [🗑] [🌙] |
+-------------------------------------+
| 약점 리포트                          |
| +---------------------------------+ |
| | 전체 정답률 76%                 | |
| | 정답 34 / 응시 45문항 · 약점 1  | |
| +---------------------------------+ |
| | ⚡ 약점 집중 모의고사 시작 →     | |
| +---------------------------------+ |
|                                     |
| [약점 1]  [응시 완료 3]  [전체 24]  |
|                                     |
| +---------------------------------+ |
| | 느슨한 결합 아키텍처 — SQS·SNS  | |
| | 정답률 67% · 15/15   학습문서 → | |
| | 놓친 개념                       | |
| | [개념 A →]  [개념 B →]          | |
| +---------------------------------+ |
|                                     |
| +---------------------------------+ |
| | ▸ 미응시 21개 Task 펼치기       | |
| +---------------------------------+ |
|  (첫 화면에 약점 카드 즉시 노출!)    |
+-------------------------------------+
```

---

# 7. 실행 순서 (작은 PR 단위)

| PR | 목표 및 포함 ID | 변경 파일 | 검증 방법 | 회귀 위험 및 주의 |
|---|---|---|---|---|
| **PR 1: P0 데이터 손실·막다른 길 긴급 차단** | `AG-01`, `AG-02`, `AG-03`, `AG-04`, `AG-15` | `pages/exam/exam_view.dart`, `pages/cert_exam_page.dart`, `models/study_plan.dart`, `pages/plan/plan_agenda.dart`, `pages/plan_page.dart`, `app_router.dart`, `pages/home_page.dart`, `pages/audio_hub_page.dart`, `widgets/app_header.dart`, `pages/review_page.dart`, `pages/report_page.dart` | ① 미답 상태에서 `제출`→다이얼로그 출현·취소 시 세션 유지 위젯 테스트 ② `일정 삭제` 다이얼로그·`재분배` 후 스토어 재조회 ID/라벨 보존 단위 테스트 ③ `/audio`·`/notices`·`/feedback` 직접 진입 시 `‹ 홈` 동작 테스트 | `exam_view_test.dart`가 플래그 0개 즉시 제출을 단정할 수 있으므로 기존 테스트 기대치 함께 갱신 필요. `app_router.dart` 중첩 변경 시 딥링크 리다이렉트 테스트 재확인 |
| **PR 2: 헤더 붕괴·폭 통일·대비 AA·터치/포커스·카피 정합** | `AG-07`, `AG-14`, `AG-17`, `AG-24`, `AG-25`, `AG-28`, `AG-29`, `AG-30`, `AG-31`, `AG-33` | `widgets/app_header.dart`, `widgets/state_views.dart`, `pages/home/home_header.dart`, `pages/home/footer_section.dart`, `pages/cert_detail/summary_section.dart`, `pages/audio_hub_page.dart`, `pages/cert_audio_page.dart`, `pages/notices_page.dart`, `pages/feedback_page.dart`, `pages/plan/plan_create_form.dart`, `pages/plan/plan_agenda.dart`, `pages/plan/plan_list_view.dart`, `pages/plan_scheduler.dart`, `content/prescription_hub.dart`, `pages/study_doc_page.dart`, `widgets/lecture_transport_bar.dart`, `pages/sync_entry.dart` | ① 390px 모바일에서 퀴즈/시험 헤더 제목 가시성 테스트 ② `theme_contrast_test` + `accent_on_surface2_test`(오디오·일정 추가) ③ `touch_target_test` + `scroll_bottom_inset_test` ④ `korean_line_break_survey_test` 통과 | `AppHeader` `textW` 변경 시 기존 헤더 collapse 단위 테스트 경계 폭(1~4px) 변동 가능. `TouchTarget` 추가 시 인접 간격 토큰 쌍 조정 필수(`DESIGN.md:139`) |
| **PR 3: 학습 문서 모바일 표·링크·오디오 바·문항 수 정합** | `AG-06`, `AG-08`, `AG-12`, `AG-20` | `content/study_markdown_view.dart`, `content/markdown_parser.dart`, `pages/study_doc_page.dart`, `widgets/study_audio_player.dart` | ① 390px에서 3열/4열 표 우측 오버플로 0건 검증 ② 출처 URL 탭→`openLink` 호출 테스트 ③ 미재생 시 하단 바 높이 0·트리거 탭 시 노출 ④ SAA 문서 하단 `5문항 · 10분` 표기 검증 | `StudyDocPage` 오디오 자동 로드 시점(`openDoc`)이 트리거 탭으로 지연되면 재생 첫 응답이 약간 늦어질 수 있음 → `preload` 메타 유지하되 UI만 접는 방식 권장 |
| **PR 4: 자격증 상세 허브 승격 & 퀴즈·결과·리포트·오답노트 개선** | `AG-05`, `AG-10`, `AG-16`, `AG-19`, `AG-21`, `AG-22`, `AG-26`, `AG-27`, `AG-32` | `pages/cert_detail_page.dart`, `pages/cert_detail/learning_content_section.dart`, `pages/cert_detail/summary_section.dart`, `pages/cert_detail/official_guide_section.dart`, `content/quiz_widgets.dart`, `pages/quiz_page.dart`, `pages/report_page.dart`, `pages/review_page.dart`, `pages/cert_exam_page.dart` | ① `/cert/SAA-C03` 첫 화면에서 통합 모의고사·오디오·오답노트·리포트·일정 모두 스크롤 1회 내 접근 확인 ② `ReportPage` 390px 첫 뷰포트에 약점 카드 노출 ③ `OptionTile` 채점 아이콘+`exam_a11y_semantics_test` 통과 | `cert_detail_sections_test` 등 기존 섹션 순서 단정 테스트 수정 필요. `ResultsView` 총점 색·푸터 행 통합 시 스냅샷/골든 갱신 |
| **PR 5: 학습 일정 UX·오디오 플레이어 표준화** | `AG-09`, `AG-13`, `AG-23`, `AG-34` | `pages/plan_page.dart`, `pages/plan/plan_agenda.dart`, `pages/plan/plan_create_form.dart`, `pages/cert_audio_page.dart`, `widgets/lecture_transport_bar.dart` | ① 390px 아젠다 헤더 `진행 2/10 (20%)` 무절단 확인 ② 1개 일정 직행·`PopScope` 뒤로가기 ③ `skip_previous`→이전 트랙, ±15초 탐색 동작 테스트 | `PlanPage` `PopScope` 도입 시 Android 시스템 백과 헤더 `‹` 동작을 모두 테스트해야 함. `NestedScrollView` 내 `SliverAppBar` 높이(88px) 유지 확인 |
| **PR 6: 홈 정보 구조 압축 및 반응형 그리드 개편** | `AG-11`, `AG-18` | `pages/home_page.dart`, `pages/home/hero_section.dart`, `pages/home/home_bits.dart`, `pages/home/levels_section.dart`, `pages/home/paths_section.dart`, `pages/home/exams_section.dart`, `pages/home/content_cert_card.dart` | ① 1440/820/390px에서 히어로 버튼 인라인·3/2/1열 우측 여백 0 확인 ② 첫 방문자(`empty`) vs 복귀 학습자(`학습 중인 자격증`) 분기 검증 ③ `PathsSection` 칩 탭 라우팅 확인 | `home_hero_cta_test`, `brand_name_test` 등 홈 위젯 테스트와 `home_page.dart` 앵커 스크롤(`_goto`) 섹션 키 정합성 재검증 필요 |

---

# 8. 하지 말아야 할 것 / 사용자 결정이 필요한 것

## 하지 말아야 할 것
1. **「조용한 레퍼런스」 정체성 훼손 금지:** 홈이나 리포트에 연속 출석 스트릭, XP/배지, 축하 애니메이션, 그라데이션 배너, 합격 보장 마케팅 카피를 넣지 마십시오.
2. **시험 결과에 합불 색(초록/빨강) 도입 금지:** Decisions Log 2026-11-22 A1대로 AWS 환산 점수(700/720/750)는 단순 정답률과 다르므로 도메인별 정답률·총점에 합불 색을 쓰지 마십시오.
3. **모바일 문항 번호 그리드 칩(34dp + 8dp 간격) 48dp 확대 금지:** Decisions Log 2026-10-30·2026-11-19 결정대로 65칩의 9행 밀도와 Material 완화 규격을 이미 충족하므로 유지하십시오.
4. **스크롤 본문을 `SafeArea`로 감싸기 금지:** Decisions Log 2026-11-19 A6-2대로 edge-to-edge를 깨고 하단 죽은 띠를 만들므로 반드시 `scrollBottomInset(context)` 패딩 패턴을 유지하십시오.
5. **표본 5문항 미만 약점 Task에 빨간 경고 카드 적용 금지:** Decisions Log 2026-11-22 A2의 중립색 + `잠정` 표기 원칙을 유지하십시오.

## 사용자 결정이 필요한 것
1. **학습 문서 독서 폭 (`DESIGN.md` 2026-06-18 `Layout.measure = 1080px` 수정 여부):**
   - **선택지 A (권장):** 표·코드 블록만 `1080px` 유지하고 산문·인용·체크리스트는 `Layout.exam(768px)`로 제한합니다(표 가독성과 한글 산문 가독성 양립).
   - **선택지 B:** 현행 `1080px` 일괄 유지합니다(블록 간 우측 들쭉날쭉함이 싫은 경우).
2. **홈 페이지 5중 반복 구조 압축 범위 (`DESIGN.md` 2026-06-13 PR4 홈 헤더 7개 앵커 변경 여부):**
   - **선택지 A (권장):** 홈의 `상세 학습 문서`·`모의고사`·`일정` 별도 8카드 섹션을 단계별 자격증 카드(검증 문항·열람 배지 통합)와 상단 `학습 중인 자격증` 허브로 흡수하고, 헤더 내비를 `자격증 · 추천 순서 · 오디오` 3개로 단순화합니다(자격증별 세부 도구는 `/cert/:code` 6종 허브에서 진입).
   - **선택지 B:** 기존 6개 앵커 섹션을 유지하되, 상단 `학습 중인 자격증` 스트립 추가·`RoadmapSection` 접기·미해금 약점 행 1줄 압축만 적용합니다.
3. **Task 연습 퀴즈 / Task 시험의 출제 문항 수 (`AG-08`):**
   - **선택지 A (권장):** 현행 5문항 추출(`taskSampleCount = 5`)을 유지하고, 학습 문서 하단 버튼 문구를 `연습 문제 풀기 (5문항 · 총 15문항 풀)` / `시험처럼 풀기 (5문항 · 10분)`으로 정직하게 맞춥니다.
   - **선택지 B:** 사용자가 `5문항 / 전체 15문항` 중 선택할 수 있게 합니다.
4. **학습 문서 체크리스트(`학습 목표 체크리스트`) 처리 방식 (`AG-12a`):**
   - **선택지 A (권장):** `localStorage`에 Task별 체크 상태를 저장하는 실제 인터랙티브 체크리스트로 구현합니다.
   - **선택지 B:** 저장 범위를 늘리지 않고 체크박스 아이콘을 정적 불릿(`•`)으로 교체해 거짓 어포던스만 제거합니다.
5. **오디오 강의 배속(1.0x / 1.25x / 1.5x) 지원 범위 (`AG-34`):**
   - 웹 HTML5 Audio 및 Android `just_audio`/네이티브 백엔드에서 배속 변경을 제품 범위에 포함할지 확정이 필요합니다(백엔드 배속 구현 상태는 **「미확인」**).

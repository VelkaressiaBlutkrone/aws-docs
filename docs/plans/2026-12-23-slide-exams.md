# 시험별 통합 강의 적용 계획과 PC·모바일 검증

2026-12-23 · [시험별 시안 열기](../audits/2026-12-23-slide-lecture-review/exams.html) · [문서 154편 작업 목록](../audits/2026-12-23-slide-lecture-review/coverage.md) · [화면 설계](../audits/2026-12-23-slide-lecture-review/integrated.md)

**2026-12-24 · [P2 판본과 전용 음성 검수](../audits/2026-12-24-slide-p2/README.md)** — MLA 학습 자료 12편과 문항 321개의 소속을 확인해 [판본 차이](../audits/2026-12-24-slide-p2/mla-editions.md)를 정리했다. MLA 시범본 12구간과 [후속 153편의 1,839구간](../audits/2026-12-24-slide-p2/voice-results.md)을 실제 녹음에 맞췄다. 공개 승인 0편이며 실기기 검사는 사용자 요청으로 보류했다.

**2026-12-24 · [전체 154편의 Flutter 적용과 PC·모바일 검증](../audits/2026-12-24-slide-all/README.md)** — SAA 23편, CLF 18편, DVA 11편, MLA-C01 12편을 추가했다. 학습 자료가 있는 9개 시험에서 문서당 대표 절 하나를 다룬다. 전체 조건 실험은 462개이며 확인 문제로 끝나는 강의는 142편, 문서 복습으로 끝나는 강의는 12편이다. 운영 웹과 Play 배포 범위는 유지했다.

**2026-12-24 · [P1 Flutter 적용과 검증표](../audits/2026-12-24-slide-p1/README.md)** — 다섯 시험의 25개 도메인에서 선정한 25편에 62편을 추가했다. SOA 20편, DEA 17편, AIF 14편, SCS 16편, AIP 20편으로 **P1의 87편 모두** 한 절씩 강의가 있다. 조건 실험 261개와 같은 절의 검증 문항 87개를 연결했다. 이 단계에서 P0 포함 8개 시험 90편이었다. Play 내부 테스트 코드 6에는 P0만 들어 있다.

**2026-12-24 · [P0 Flutter 미리보기 3개](../audits/2026-12-24-slide-flutter/README.md)** — SAA·CLF·DVA 각 한 절에 통합 화면을 적용했다. 학습 문서 상단과 절에서 진입한다. SAA와 CLF는 승인된 기존 문서 오디오와 검증 문항을 사용한다. DVA는 채점 없이 문서 복습으로 마친다. 운영 배포와 1월 출시 조건은 유지했다.

12개 등록 시험 중 9개는 로컬 HTML 시안에서도 한 절씩 직접 실행할 수 있다. 8개는 같은 절의 검증 문항으로 마치고, DVA는 문서 복습으로 마친다. 나머지 3개는 시험 목록에 준비 상태만 표시한다. 아래 표의 시안 검사 수치는 HTML 기준이다.

## 1. 적용 단위와 우선순위

[시험 등록 정보](../../flutter_app/lib/data/site_data.dart), [학습 인덱스](../../flutter_app/lib/data/content_index.dart), 저장소의 [시험 가이드](../../flutter_app/assets/exam_guides), Markdown의 `coversTasks`, 문항의 `verified` 및 `section`을 대조했다. 아래 작업 수는 이 저장소의 가이드 기준이다. 시험의 실제 시행 여부와 일정은 별도 확인 대상이다.

- 가이드 작업 **137개**를 문서 **154편**이 다룬다. SAA는 14개 작업에 24편, SOA는 13개 작업에 20편이다. 식별자 끝 숫자를 가이드 번호로 해석하지 않는다. 예를 들어 `saa-t3-7`은 가이드 3.4에 속한다.
- 142편에 검증 문항 **2,288개**가 연결된다. 12편은 DVA 문서다. 공통 가드가 문항의 시험·문서·절을 대조한다. 시안은 8개 문항만 가져오며 앱의 시험 이력·점수·오답 기록에는 쓰지 않는다.
- 기존 승인 음성은 CLF 19편과 SAA 20편이다. 이 39편과 청취 대기 재합성본 43편을 합산하지 않는다. 시안의 6초 자동 넘김은 무음 검토용이다. 전용 강의 음성 승인은 0편이다.
- HTML 시안은 9편에서 한 절씩 구성하고 나머지 145편의 후보 절을 선정했다. Flutter에는 154편 모두에 강의를 적용했다. 문서의 나머지 절까지 확대할 때는 주제 분할과 별도 검수가 필요하다.

### 시험별 작업표

우선순위는 이번 검토에서 제안한 착수 순서다. 문서와 음성 수는 현재 앱 인덱스 기준이며 검증 문항 수는 시험 전체의 합계다.

| 순서 | 등록 시험 | 가이드 작업 / 문서 | 검증 문항 / 승인 음성 | HTML 시범 절과 검증 문항 | 검토 기준과 후속 작업 |
|---|---|---:|---:|---|---|
| P0 | SAA-C03 | 14 / 24 | 360 / 20 | Alias와 CNAME · `saa-t3-7-q2` | 루트·비어 있는 www·기존 A가 있는 www의 결과가 불가·가능·불가다. [문서 음성 교정본](../audits/2026-12-24-slide-p2/saa-review.md)에 ALB 과금 범위와 IP 설명을 반영했다. 재합성과 검수가 남았다. |
| P0 | CLF-C02 | 19 / 19 | 301 / 19 | 탄력성·고가용성·민첩성 · `clf-t1-1-q3` | 용량·장애·출시 속도를 구분한다. 파일명 `t1-1.md`와 문서 ID `clf-t1-1`의 차이를 보존한다. |
| P0 | DVA-C03 | 12 / 12 | 0 / 0 | 동기와 비동기 · `dva-t1-1#sync-async` | 12편 모두 문항 파일 요청 없이 동작해야 한다. 접수와 처리 결과를 구분하고 검증 문항 등록 전까지 답안·점수·시험 기록을 만들지 않는다. |
| P1 | SOA-C03 | 13 / 20 | 300 / 0 | CloudWatch 경보 · `soa-t1-1-q4` | 누락이 없는 3/5 예에서 위반 수 1·3·2에 따라 OK·ALARM·OK가 된다. 평가 창 이동과 누락 처리 예시를 분리한다. |
| P1 | DEA-C01 | 17 / 17 | 256 / 0 | 스트리밍 수집 · `dea-t1-1-q1` | 관리형 전달·재처리·Kafka 호환을 구별한다. 같은 문서의 다른 절과 문항이 섞이지 않아야 한다. |
| P1 | AIF-C01 | 14 / 14 | 210 / 0 | 데이터 구조 · `aif-t1-1-q11` | 표·JSON·사진을 정형·반정형·비정형으로 구분한다. 긴 설명이 작은 화면에서 잘리지 않아야 한다. |
| P1 | SCS-C03 | 16 / 16 | 240 / 0 | 보안 모니터링 · `scs-t1-1-q2` | 같은 S3에서도 내용 조사와 활동 탐지를 구분한다. 6개 도메인을 빠짐없이 매핑한다. |
| P1 | AIP-C01 | 20 / 20 | 300 / 0 | 워크로드와 렌즈 · `aip-t1-1-q5` | 같은 플랫폼의 생성형·전통 ML을 분리한다. 긴 보기의 선택과 해설을 확인하고 기존 75문항 연습 세트를 변경하지 않는다. |
| P2 | MLA-C01 | 12 / 12 | 321 / 0 | 저장 형식 · `mla-t1-1-q2` | 쓰기 중심 수집과 읽기 중심 분석을 구분한다. 후속 판의 작업·출처를 대조했다. C02 문항은 별도로 작성하고 두 판의 진도를 분리한다. |
| 대기 | SAP-C02 | 20 / 0 | 0 / 0 | 진입 없음 | 앱의 [수명 안내](../../flutter_app/lib/data/cert_lifecycle.dart)를 유지하고 후속 판 가이드 및 문서 확정 후 재산정한다. |
| 대기 | DOP-C02 | 19 / 0 | 0 / 0 | 진입 없음 | [작업 1.1 첫 원고](../audits/2026-12-24-slide-p2/dop-t1-1.md)와 출처를 대조했다. 나머지 학습 범위 검토와 앱 등록이 남았다. |
| 대기 | ANS-C01 | 16 / 0 | 0 / 0 | 진입 없음 | 수명 안내와 자료 유지 범위를 확인하기 전 신규 강의 제작은 보류한다. |

### 실제 적용 순서

1. **P0 공통 화면과 예외 경로 구현 완료** — [학습 문서](../../flutter_app/lib/pages/study_doc_page.dart)에서 [강의](../../flutter_app/lib/pages/slide_lesson_page.dart)로 이동한다. [라우터](../../flutter_app/lib/app_router.dart)에서 시험 코드·문서 ID·절·강의 판본을 확인한다. 지원하지 않는 강의는 기존 문서로 돌아간다. 읽던 위치, 기존 재생 큐와 반복 모드를 보존하며 직접 주소에서 복귀하면 해당 절을 보여 준다. [P0 검증 기록](../audits/2026-12-24-slide-flutter/README.md)에 실기기 점검과 음성 검수 잔여 항목을 분리했다.
2. **P1 문서 87편 구현 완료** — 각 문서의 대표 절과 검증 문항을 [Flutter 강의 적용표](../audits/2026-12-24-slide-p1/README.md)에 연결했다. 당시 검사는 5개 시험의 문서 ID 전체를 강의 목록과 대조했다. 학습 문서나 절을 변경하면 강의와 문항 연결, 원문 복귀를 함께 재검사한다. 승인된 음원이 없는 절은 화면과 확인 문제로만 제공한다.
3. **나머지 64편 구현 완료** — [전체 적용표](../audits/2026-12-24-slide-all/README.md)에 절·문항·오디오 승인 여부를 기록했다. 테스트는 학습 인덱스 전체와 강의 목록을 대조한다. MLA-C01의 12개 강의는 같은 판의 문항만 쓰며 DVA의 12개 강의는 문항을 요청하지 않는다.
4. **[P2 판본과 음성 검수 진행 중](../audits/2026-12-24-slide-p2/README.md)** — MLA 시범본은 로컬에서 전체 청취와 장면 전환, 일시정지, 탐색, 확인 문제 앞 정지를 검사했다. 다른 강의 끼어들기와 판본 불일치 차단은 자동 테스트로 확인했다. 후속 153편은 대본을 교정하고 구간표를 측정했다. 불명확한 발음을 검토하고 전체 청취 후 공개를 결정한다. 문서 오디오의 절 위치를 재사용하지 않는다.
5. **공개 판단** — 소재 검수, Flutter 앱 연결과 기기 검증, 음성 검수가 끝난 주제만 공개 후보에 올린다. 단계별로 끌 수 있는 진입점을 두고 문제가 생기면 문서와 기존 오디오만 유지한다. [2027년 1월 Play 출시](2026-11-18-productization-roadmap.md)의 선행 조건에 추가하지 않는다.

## 2. 12월 23일 HTML 시안과 기존 앱 회귀 검사

| 대상 | 검증 방법과 기대 결과 | 이번 결과 |
|---|---|---|
| 데이터 | 목록·인덱스·가이드·본문·문항·승인 메타를 대조한다. 시범 문항이 해당 절의 검증 문항인지 검사한다. | 12개 시험, 154개 문서, 2,288개 문항 일치 |
| PC와 모바일 레이아웃 | 9개 주제의 모든 단계를 순회한다. 페이지 가로 넘침, 주요 표·버튼 넘침, 48px 미만의 조작 영역을 확인한다. | 136단계 × 10개 크기 = **1,360개 상태 통과** |
| PC 1366×820 · 터치 390×844 | 9개 모두 목록 진입 → 자동 진행 중 탐색 → 비교표 이동 → 표시 필터 → 세 조건 → 초기화·복귀 → 확인·재시작을 수행한다. 오답과 정답을 각각 선택한다. | 각 9개 통과. DVA는 보기 없이 종결. 문서가 없는 3개 시험과 임의 코드는 모든 크기에서 목록으로 복귀 |
| Android 에뮬레이터 | API 36 WebView에서 411×866 CSS px로 실행한다. 모든 단계의 폭, 탐색 결과 이동, 실험 복귀, 확인 문제의 정답 또는 채점 없음 경로를 확인한다. | 9개 통과. SOA에서 가상 키보드를 열고 ALARM을 입력해 첫 결과를 탭한 뒤 6/15단계 복귀 확인 |
| 기존 통합 시안 | [SAA 원형](../audits/2026-12-23-slide-lecture-review/integrated.html)에서 18단계와 PC·모바일 전환, 테마 변경, 오답·재시작, 자동 정지를 검사한다. | 10개 크기 통과. 원형의 CloudFront 예시는 화면 검토용이고 시험별 SAA는 기존 ALB 검증 문항을 쓴다. |
| Flutter 회귀 | 콘텐츠 파싱, 인덱스와 승인 음성, 절 연결, 문항 로드, 라우터, 수명 안내, 문서·플레이어 동작을 검사한다. | 기존 테스트 13개 파일 **561건 통과**. 신규 HTML이 앱에 탑재되었다는 의미는 없다. |
| 실제 제품 | Android 실기기와 모바일 Safari에서 한글 조합 입력·글자 확대·화면 낭독·회전·뒤로 가기, PC 키보드 초점 순서, 앱 재진입·기존 재생 복구를 확인한다. | [Fold6 내부 테스트 코드 6](../audits/2026-12-24-slide-flutter/README.md#galaxy-z-fold6-실기기-결과)에서 세 강의의 문서 복귀와 SAA·CLF 재생을 확인했다. 정지 후 알림 잔류, 접근성·회전·잠금화면·Safari 검증은 남아 있다. |

10개 크기는 320×568, 360×720, 390×844, 412×915, 768×1024, 844×390, 961×700, 1024×768, 1366×820, 1440×900이다. 기본 글자 크기에서 검사했다. 1,360개는 서로 다른 렌더링 상태 수이며 학습 성과나 완성한 강의 수가 아니다.

[시험 목록](../audits/2026-12-23-slide-lecture-review/exam-list.png) · [PC 조건 비교](../audits/2026-12-23-slide-lecture-review/exam-pc.png) · [모바일 문서 복습](../audits/2026-12-23-slide-lecture-review/exam-mobile.png) · [모바일 확인 문제](../audits/2026-12-23-slide-lecture-review/exam-quiz.png) · [Android 키보드 검색](../audits/2026-12-23-slide-lecture-review/android-keyboard.png) · [검색 후 강조된 행](../audits/2026-12-23-slide-lecture-review/android-result.png)

## 3. 재현 및 유지보수

시안 목록은 저장소에서 `exams.html`을 열면 된다. 브라우저에서 추가 서버 없이 동작한다. [주제 정의](../audits/2026-12-23-slide-lecture-review/topics.js)에는 HTML 시안의 문서와 절, 설명, 실험, 문항 ID를 둔다. [154편 목록](../audits/2026-12-23-slide-lecture-review/coverage.md)은 Flutter 강의 정의에서 적용 절을 읽고 미적용 문서만 후보로 표시한다. 강의·문항·인덱스가 바뀌면 아래 첫 명령에서 `--check`를 빼고 재생성한 뒤 차이를 검토한다. [P1 연결표와 웹 검사](../audits/2026-12-24-slide-p1/README.md)도 함께 갱신한다.

저장소 루트에서 Node 22 이상과 Playwright Chromium을 사용한다. 다른 위치에 설치한 Playwright는 각 테스트 스크립트의 첫 인자로 모듈 경로를 전달한다.

```powershell
node docs/audits/2026-12-23-slide-lecture-review/build-exams.cjs --check
node docs/audits/2026-12-23-slide-lecture-review/exams.test.cjs
node docs/audits/2026-12-23-slide-lecture-review/integrated.test.cjs
Set-Location flutter_app
flutter test --no-pub --reporter expanded test/all_content_parse_test.dart test/content_index_test.dart test/content_index_audio_test.dart test/study_deep_link_test.dart test/section_anchor_link_test.dart test/question_banks_test.dart test/study_doc_preflight_fix_test.dart test/cert_detail_sections_test.dart test/cert_lifecycle_test.dart test/app_router_test.dart test/anchor_scroll_test.dart test/lecture_playlist_test.dart test/study_audio_player_test.dart
```

Android 검증은 위 브라우저 검사와 별도로 수행했다. 네트워크 권한 없는 임시 WebView에 HTML·CSS·JS와 로컬 글꼴을 같은 상대 경로로 묶었다. 계정 로그인 없이 읽기 전용 에뮬레이터에서 실행하고 종료했다. 임시 테스트 APK와 서명 파일은 저장소에 포함하지 않는다. 실기기 재현 시에는 SOA-C03에서 문장 탐색 → ALARM → 3.2 선택 → 6/15의 ALARM 행 강조와 키보드 닫힘을 확인한다.

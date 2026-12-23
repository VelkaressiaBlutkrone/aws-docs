# 구름사다리 코드·문서 정합성 검토

2026-12-23 KST · 검토 기준 [develop 738eccc0](https://github.com/VelkaressiaBlutkrone/aws-docs/commit/738eccc07b129a8462ddb4c46013dfec3d93d0bb) · [배포 기준 main bfa7699b](https://github.com/VelkaressiaBlutkrone/aws-docs/commit/bfa7699b055a335d08052e31aa0a246d894cb16f) · 앱 `1.0.0+5`

## 2026-12-23 수정 후 확인

**계정 삭제 후 열람 기록이 다시 생기던 문제와 강의·시험 로딩 오류를 수정했다.** 아래 부록의 동일한 재현 테스트 4건이 수정 전에는 모두 실패했고 수정 후에는 모두 통과했다. 로컬 작업 트리에서 확인한 결과다. 웹 배포는 main 머지 후 [배포 버전](https://velkaressiablutkrone.github.io/aws-docs/version.json)에서 확인한다. 검수 승인과 스토어 제출 상태는 바꾸지 않았다.

| 우선순위 | 수정 결과 | 확인 근거 |
|---|---|---|
| P0 계정 삭제 | 동기화 회차를 취소해 지연 응답과 대기 요청을 폐기한다. 인증 상태가 여러 번 전달돼도 서버로 보낸 쓰기가 끝난 뒤 문서를 삭제한다. 부록의 지연 응답 후에도 계정은 비어 있고 상태는 `off`, 열람 기록은 빈 맵이다. | [지연·삭제·계정 전환 9건](../../flutter_app/test/cloud/sync_transition_test.dart)과 [삭제 순서](../../flutter_app/test/account_deletion_test.dart) |
| P1 강의 | 자격증을 바꾸면 기존 음원을 멈추고 새 첫 강의를 준비한다. 첫 탭으로 재생된다. 문서만 열면 듣던 강의와 제목을 유지한다. 이전 재생 요청의 늦은 오류도 무시한다. | [재생 목록](../../flutter_app/test/lecture_playlist_test.dart)과 [재생 요청](../../flutter_app/test/audio_controller_test.dart). 부록 두 경우 모두 SAA 첫 음원으로 교체되고 로드 횟수는 2회다. |
| P1 정지 | 재생 중 정지도 일시정지와 종료 상태를 순서대로 전달한다. | [세션 테스트](../../flutter_app/test/audio_service_session_test.dart). 연결된 Android 기기가 없어 실제 알림 제거는 미확인이다. |
| P1 시험과 복습 | 누락된 파일을 집계하고 실제 도메인별 배정량을 다시 검사한다. 부족할 때는 재시도와 저장된 시험 복원, 충분할 때는 누락 안내와 시작을 제공한다. 가이드가 없을 때 AIP는 75문항·105분이다. 오답 수를 알 수 없으면 0으로 표시하지 않는다. | [문항 로더](../../flutter_app/test/question_banks_test.dart)와 [시험·오답·리포트](../../flutter_app/test/cert_exam_restore_test.dart). 재시도 버튼의 비동기 상태 갱신 오류도 수정했다. |
| P1 웹 | 지연·실패 안내를 보조색으로 변경했다. 라이트 5.65 대 1, 다크 7.06 대 1이다. | [CSS 대비 및 부트스트랩 테스트](../../flutter_app/tool/splash.test.mjs). 가상 시계와 모의 DOM으로 20초 지연과 초기화 실패를 확인했다. |
| P2 학습 | 도메인별 문서와 열람 여부, 공식 Task와 문서 수의 차이, 목차와 이전·다음 이동을 추가했다. SAA 검수 원본은 음성 해시 대조를 위해 보존하고 화면에서 내부 배치 번호를 제외했다. | [상세 카드](../../flutter_app/test/cert_detail_sections_test.dart), [문서 이동](../../flutter_app/test/route_param_identity_test.dart), [SAA 날짜·앵커와 README·원장 대조](../../flutter_app/test/public_content_test.dart) |
| P2 운영 문서 | [과거 테스트 이력](2026-12-23-test-history.md)을 날짜별로 찾을 수 있게 분리했다. 이전 한 줄을 복원해 원문 276,104자와 일치함을 확인했다. 디자인·인계·인덱스의 과거 설명을 정리했다. | [빌드별 권한 기록](../play/2026-11-20-data-safety-and-listing-draft.md)에 로컬 AAB 버전 코드 1, 병합본 3, 제출 기록 5를 구분했다. |

### 수정 후 실행 결과

- Flutter 3.47.2 정적 분석 지적 0건. 전체 5,205건 통과(기준선 대비 28건 추가), 기본 설정에서 건너뛴 오디오 라우트 1건은 기능을 켜서 통과했다. 부록 4건은 별도 집계다.
- Node 24.22.1에서 검수 전 검사 23건, 검수 도구 38건, 스플래시 4건으로 총 65건을 통과했다.
- 오디오 옵션을 켜고 GitHub Pages 기본 경로 `/aws-docs/`를 적용한 웹 릴리스 빌드가 성공했다. 빌드에 포함된 학습 문서 154편과 문항 파일 142개는 원본과 바이트 단위로 일치했다. [재실행 절차](../../README.md)와 [실기기 확인 항목](../audio-page-dogfood-guide.md)을 참고한다.
- 변경 문서 15개에서 상대 링크 244개의 파일 경로를 확인했다. 끊긴 경로는 없었다. 이 점검은 전체 저장소의 보존용 세션 노트와 외부 링크, 문서 내부 앵커를 제외했다.
- 미확인 사항은 실제 Firestore와 두 기기의 계정 삭제, Android 알림, Play 제출본과 참여 현황, 재합성 음원 청취다. [남은 작업](../../WORKLIST.md)에서 추적한다.

**이하 §1~4와 부록은 수정 전 기준 커밋의 검토 기록이다.** 당시 행 번호·실패 결과·제안과 현재 상태를 구분한다.

## 1. 실제로 어디까지 진행됐나

| 영역 | 확인한 사실 | 다음 판단에 필요한 근거 |
|---|---|---|
| GitHub·웹 | 원격 두 브랜치와 로컬 추적 참조가 일치했다. 차이는 인계·작업 목록·로드맵·영상 시나리오 4개 문서뿐이다. main의 Pages 배포 작업은 성공했고 [홈](https://velkaressiablutkrone.github.io/aws-docs/)·[처리방침](https://velkaressiablutkrone.github.io/aws-docs/privacy.html)·[계정 삭제](https://velkaressiablutkrone.github.io/aws-docs/delete-account.html)는 HTTP 200이었다. | 조회 당시 열린 PR과 이슈는 각각 0건이다. 아래 후속 작업은 저장소 문서에만 등록했다. |
| DVA-C03 | #687 전환 완료. 배포된 가이드 JSON과 학습 문서 12편 모두 HTTP 200이며 줄바꿈을 통일한 본문이 로컬과 일치했다. | 별도 문항 은행이 없어 모의고사 준비 중이다. 문항 수 목표는 정해진 것으로 간주하지 않았다. |
| Android·Play | [인계 기록](../../HANDOFF.md) §0-2026-12-05에 Alpha 버전 코드 5 검토 제출, 내부 테스터 목록 2명, 실기기 확인은 버전 코드 4로 기록됐다. | 제출일에서 참여 기간을 계산할 수 없다. 콘솔의 승인 결과, 실제 참여 인원과 유지 기간, 프로덕션 신청 여부는 미확인이다. [로드맵](../plans/2026-11-18-productization-roadmap.md) B2·B3의 12명·14일은 해당 계획의 기준이다. |
| 기기 간 동기·의견 | 동기화 6종과 의견 1종을 합친 사용자 소유 컬렉션 7종이 처리방침의 `data-record`와 일치한다. | 운영 Firestore 규칙, 두 실기기 간 동기화와 계정 삭제는 별도 확인이 필요하다. |
| 오디오 | 공개본 39개 URL에 `Range: bytes=0-0` 요청을 보내 모두 206, `audio/mpeg`, 메타데이터와 같은 전체 길이를 확인했다. | 재합성본은 사람 청취 대기다. 슬라이드 강의는 [시범 평가](2026-11-23-slide-lecture-pilot/README.md) 이후 보류 중이다. |

### 학습 자료 대조

| 자격증 | 가이드 Task | 학습 문서 | 검증 문항 | 통합 모의고사 한 회 | 승인 강의 |
|---|---:|---:|---:|---:|---:|
| CLF-C02 | 19 | 19 | 301 | 65 | 19 |
| SAA-C03 | 14 | 24 | 360 | 65 | 20 |
| SOA-C03 | 13 | 20 | 300 | 65 | 0 |
| DEA-C01 | 17 | 17 | 256 | 65 | 0 |
| MLA-C01 | 12 | 12 | 321 | 65 | 0 |
| SCS-C03 | 16 | 16 | 240 | 65 | 0 |
| AIF-C01 | 14 | 14 | 210 | 65 | 0 |
| AIP-C01 | 20 | 20 | 300 | 75 | 0 |
| DVA-C03 | 12 | 12 | 0 | 준비 중 | 0 |
| SAP-C02 · ANS-C01 · DOP-C02 | 20 · 16 · 19 | 0 | 0 | 준비 중 | 0 |
| **합계** | **192** | **154** | **2,288** | **8종 개방** | **39** |

- [자격증 목록](../../flutter_app/lib/data/site_data.dart) 12종의 코드가 가이드 파일 안의 코드 및 요약본 키와 일치한다. 문서가 있는 9종은 가이드의 모든 Task 번호가 문서의 `coversTasks`에 나타난다. SAA·SOA는 공식 Task 하나를 여러 문서로 나누므로 [웹 소개](../../flutter_app/web/index.html) 200행의 “1:1로 매핑”은 “공식 시험 가이드의 작업별로 정리”로 바꾸는 편이 정확하다.
- [인덱스](../../flutter_app/lib/data/content_index.dart) 154개와 문서 경로·자격증·Task·도메인·문항 수를 대조했다. 문항 파일 142개가 [검수 원장](../review-ledger) 8개에 있는 142개 항목과 수량이 맞았다. 2,288개 ID는 중복이 없고 전부 `verified: true`다. 각 문항에 출처가 있고 정답 인덱스가 보기 범위 안이며, `section`은 해당 문서 제목 앵커 하나에 연결된다.
- [출제 정책](../../flutter_app/lib/data/content_index.dart)은 도메인별 필요 수량을 확인한다. [약점 집중 모의고사](../../flutter_app/lib/data/weighted_exam.dart)는 여기에 자격증별 복습 제외 응시 3회 조건이 붙는다. 개방 수와 개인별 잠금 해제를 구분해야 한다.

### 공개된 강의와 재합성본

| 구분 | 확인한 상태 | 판단 |
|---|---|---|
| develop·main | 대본 43개 중 승인 39개, 나머지 SAA 4개는 검수 대기다. 승인 메타 39개의 음원 해시 앞 8자리가 인덱스와 일치한다. | CLF 검수표 19개는 체크돼 있다. SAA 검수표 24개는 빈칸이 있으며 그중 20개는 WORKLIST §A에 청취 면제 승인으로 기록돼 있다. 체크 표시만으로 공개 여부를 집계하면 틀린다. |
| `feat/audio-script-refresh` · `ce7a5daf` | 브랜치를 전환하지 않고 메타를 읽었다. 43개 모두 `needs_human_review`다. 이 PC의 MP3 43개는 해당 메타와 크기·SHA-256이 맞고, 메타의 원문 해시는 현재 문서와 맞는다. | 기존 승인본 39개의 메타에 적힌 원문 해시는 현재 문서와 모두 다르다. 해시 차이만으로 사실 오류를 판정할 수 없다. 로컬 MP3를 공개 메타와 섞어 발행하지 않는다. |

[청취 목록](2026-11-22-audio-script-review/07-listening-list.md)의 1순위 24편부터 확인한다. 예를 들어 공개 대본 `saa-t2-2`의 seg054에는 대체 문자 U+FFFD가 3개 남아 있다. [검수 기록](2026-11-22-audio-script-review/saa-d12.md)이 이를 인용했고 재합성 브랜치의 해당 대본에는 없다. 음성에서 어떻게 들리는지는 청취 전까지 미확인이다. 승인 후 대본·메타·인덱스와 공개 URL을 한 묶음으로 검증한다.

## 2. 코드 리뷰와 수정 순서

우선순위는 이번 검토의 제안이다. P0은 데이터 삭제 약속을 지키기 위해 우선 수정할 항목, P1은 학습 결과와 사용 경험에 직접 영향을 주는 항목, P2는 유지보수와 예방 항목이다. **재현**은 아래 부록의 테스트로 확인한 결과이며, **소스 확인**과 **기존 기록**은 따로 표시했다.

### P0 · 계정 삭제가 끝난 뒤 기기 열람 기록이 돌아온다 — 재현 1건

- **영향** — [계정 삭제 안내](../../flutter_app/web/delete-account.html) 85행과 [처리방침](../../flutter_app/web/privacy.html) 180행은 삭제를 실행한 기기의 기록도 지운다고 설명한다. 테스트에서 삭제 직후 기기와 가짜 클라우드는 비었지만 지연된 응답을 풀자 기기에 `clf-t1-1`이 다시 생겼다. 사용자는 null인데 동기 상태도 `off`에서 `idle`로 바뀌었다. 운영 서버에 기록이 남았다는 증거는 없다.
- **원인** — [SyncController](../../flutter_app/lib/data/cloud/sync_controller.dart) 150–186, 199–212, 268–295행에서 삭제는 구독과 타이머를 끊지만 이미 시작한 `reconcileAll`의 완료를 기다리거나 그 쓰기를 무효화하지 않는다. [SyncService](../../flutter_app/lib/data/cloud/sync_service.dart) 167–176행이 삭제 전에 읽은 사본을 뒤늦게 병합한다.
- **수정과 완료 기준** — 재인증 후 새 동기 요청을 막고, 기존 작업을 종료시키거나 각 비동기 경계에서 계정과 작업 세대를 확인해 오래된 쓰기·상태 변경을 차단한다. 상태 표시만 막으면 기록은 다시 생긴다. 열람·응시·일정·진행 응답을 각각 지연시키고 삭제, 로그아웃, 다른 계정 로그인까지 시험한다. 삭제 성공 뒤 로컬 기록과 동기 메타가 비고 상태가 `off`여야 한다. 대기 방식으로 구현하면 지연 응답을 먼저 풀고 삭제 완료를 기다리도록 부록 테스트의 순서를 조정한다.

### P1 · 자격증을 바꾼 후 첫 강의를 눌러도 이전 음원이 남는다 — 재현 2건

- **재현** — CLF 두 번째 강의를 재생 또는 일시정지한 뒤 SAA 목록을 열고 첫 행을 누른다. 선택 값은 `saa-t1-1`인데 음원 경로는 `clf-t1-2/52b97a4d/lecture.mp3`로 남고 소스 로드 횟수는 1회다.
- **원인** — [오디오 페이지](../../flutter_app/lib/pages/cert_audio_page.dart) 29–38행에서 [재생 목록](../../flutter_app/lib/data/lecture_playlist.dart) 46–87행의 `setQueue`를 호출한다. 이때 인덱스를 0으로 바꾸지만 로드된 음원은 유지한다. `select(0)`은 같은 강의 재선택으로 판단한다. [기존 라우트 테스트](../../flutter_app/test/audio_route_identity_test.dart)는 화면 상태가 교체되는지만 본다.
- **수정과 완료 기준** — 실제 로드한 음원의 식별자와 화면에서 선택한 강의를 구분한다. 같은 음원에만 이어재생을 적용한다. CLF↔SAA 양방향에서 첫 행·하단 재생 버튼·다음 곡 전환을 확인하고 제목·강조 행·실제 소스가 일치해야 한다. 같은 자격증에서 문서로 이동할 때는 기존 재생 위치를 보존한다.

### P1 · 문항 로드 실패를 검수 대기로 표시한다 — 재현 1건

- **재현** — CLF의 등록 수량을 유지한 채 문항 파일 경로만 모두 없는 경로로 교체했다. 시작 조건은 통과했지만 `EmptyView` 1개와 `ErrorView` 0개가 나왔다. “검증된 문항이 아직 없습니다.”가 표시된다.
- **원인** — [공용 로더](../../flutter_app/lib/data/question_banks.dart) 25–51행이 개별 실패를 결과에서 지운다. [시험 페이지](../../flutter_app/lib/pages/cert_exam_page.dart) 114–153, 324–370행은 모든 요청이 실패해도 정상적인 빈 목록을 받는다. 이 분기에서는 저장된 시험의 이어풀기 경로도 보이지 않는다. [상태 화면 설계](../superpowers/specs/2026-06-13-pr2-state-views-copy-matrix.md) §2는 개별 실패를 허용하고 전체 실패에는 재시도를 제공하도록 정했다.
- **수정과 완료 기준** — 요청한 수, 성공 목록, 실패한 Task를 함께 반환한다. 원래 0개라면 준비 중, 전부 실패하면 다시 시도와 저장된 시험 복원, 일부 실패하면 실제 도메인별 수량 재검사와 누락 안내를 제공한다. 같은 로더를 쓰는 오답노트·리포트도 불완전한 데이터를 오답 0개로 단정하지 않는지 확인한다.
- **인접 위험 · 소스 확인** — 가이드 로드 실패 시 145–153, 174–175행은 균등 가중·65문항을 사용한다. 490행 부근의 공식 비중 안내와 다르고 AIP는 75문항에서 65문항으로 줄어든다. [등록된 출제 정책](../../flutter_app/lib/data/content_index.dart)의 비중과 수량을 사용하고, 필요한 시간 정보가 없을 때 표시와 타이머가 같은 기준을 쓰는지 검사한다.

### P1 · 웹 스플래시 안내 대비가 디자인 기준에 미달한다 — 소스 확인

[DESIGN.md의 대비 규칙](../../DESIGN.md)은 일반 텍스트에 4.5:1 이상을 요구한다. 같은 문서의 Splash 절에는 이전 `text-faint` 지침이 남아 있다. [index.html](../../flutter_app/web/index.html) 138–152, 245–279행은 지연·실패 시 보이는 13px 안내에 이 색을 사용한다.

| 배경 | 현재 안내색과 대비 | 기존 보조 텍스트 토큰 적용 시 |
|---|---|---|
| 라이트 `#FBFAF8` | `#8A93A0` · 2.98:1 | `#5C6573` · 5.65:1 |
| 다크 `#14181F` | `#6B7585` · 3.82:1 | `#9AA4B2` · 7.06:1 |

CSS 전경·배경의 상대 휘도로 계산했다. 후속 변경에서 Splash 절과 CSS를 함께 정리하고, Flutter 위젯 테스트 밖에 있는 첫 화면을 웹 테스트에 포함한다. 대기 20초와 부팅 실패 양쪽에서 안내·새로고침 링크를 검사한다. 브랜드 액센트 변경은 필요 없다.

### P1 · Android에서 재생 중 바로 정지하면 알림이 남을 수 있다 — 기존 기록

[12월 5일 인계](../../HANDOFF.md)에는 Z Fold6 버전 코드 4에서 일시정지 후 정지는 성공했고 재생 중 직접 정지는 알림이 남았다고 적혀 있다. [정지 처리](../../flutter_app/lib/data/audio_service_session.dart)는 일시정지 콜백 직후 `idle`을 보내고 뒤늦은 이벤트를 억제한다. 이번 검토에서는 기기에서 다시 시험하지 않았다. 대상 릴리스로 두 순서를 각각 반복해 음원, 포그라운드 서비스, 알림 취소 및 재시작 시 제목을 확인한다. 제목이 간헐적으로 빈다는 기존 보고와 자격증 전환 문제의 원인이 같은지는 미확인이다.

## 3. 문서에서 바로잡은 내용

| 문서 | 검토 전 문제 | 이번 반영 |
|---|---|---|
| [README](../../README.md) · [앱 README](../../flutter_app/README.md) | SCS 90·AIF 15·AIP 0 공개, DVA 미등재, 서버 없음, 테스트 파일 159개, Flutter 기본 예제 안내 | 실측 표, 저장·로그인 범위, Android와 Pages 빌드, 오디오 플래그, 원장 검증 경로를 반영했다. 테스트 파일 개수는 고정 문구에서 뺐다. |
| [작업 목록](../../WORKLIST.md) · [계획 목차](../plans/README.md) · [제품화 로드맵](../plans/2026-11-18-productization-roadmap.md) | DVA 전환·SAA 보강이 진행 중으로 남고, 과거 착수 조건과 Play 목표일이 현재 상태처럼 읽혔다. | 현황과 과거 기록을 구분했다. Play 제출 이후는 미확인으로 뒀다. |
| [Play 초안](../play/2026-11-20-data-safety-and-listing-draft.md) §1-4·2·4 | 이메일 삭제 절차의 6개 컬렉션을 따르면 의견이 남을 수 있었다. 로그인 없이 모든 기능을 쓸 수 있다는 문구도 [의견 화면](../../flutter_app/lib/pages/feedback_page.dart) 198–215행과 어긋났다. | 삭제 범위를 [사용자 소유 7종](../../flutter_app/lib/data/cloud/synced_collections.dart)에 맞췄다. 로그인 필요 기능, DVA 제외 사유, 직접 선언 권한의 범위를 정정했다. 콘솔 제출 내용은 변경하지 않았다. |
| [재생 점검](../audio-page-dogfood-guide.md) · [문제 해결](../TROUBLESHOOTING.md) | CLF만 제공·웹 전용·자동재생과 탐색 없음으로 설명하고 예전 Pages MP3 주소를 사용했다. | SAA, Android, 세 재생 모드, 진행 바와 전환 점검을 추가했다. 현재 메타에서 R2 경로를 계산하게 했다. |

### P2 · 다음 정리 작업과 완료 기준

1. **검수와 출시 증거를 분리한다.** 앱 원본 매니페스트는 권한 4개, 로컬에 남은 `packaged_manifests/release/processReleaseManifestForPackage/AndroidManifest.xml`은 버전 코드 **3**에서 9개였다. 이 자료로 제출한 **5**의 목록을 확정할 수 없다. 해당 AAB의 권한과 버전 코드를 한 기록에 남긴다. 스토어 스크린샷 6장은 [기존 인계](../../HANDOFF.md)에 옛 마크로 기록돼 있어 재촬영 여부를 정한다.
2. **완료한 화면 작업을 다시 배정하지 않는다.** [11월 UI 리뷰](2026-11-30-ui-ux-review-antigravity/README.md) §3-1의 하단 여백(`d74690ee`), 문항 백틱(`6f0312d1`), 일정 빈 상태·주의색(`46291ccb`), 연습 결과 이동과 오디오 아이콘(`eb1015f2`)은 이미 반영됐다. 남은 항목은 문서별 열람 표시·목차·이전/다음 문서 등이다. §4의 산문 폭·체크박스·오디오 바·배속/탐색·질문형 문구 5건은 결정 대기다.
3. **학습 본문과 편집 이력을 구분한다.** SAA 문서 22편에서 `갭.*배치|배치 B\d`가 검색된다. ‘갭 배치’만 찾으면 16편이다. 검수 근거와 사실 보강은 보존하고 내부 작업 번호만 편집 기록으로 옮긴다. 관련 테스트 15파일을 함께 살피고 앵커와 오디오 원문 해시 변화를 다시 검사한다.
4. **상태 표시를 한 곳에서 관리한다.** `CLAUDE.md` 50행은 27만 자가 넘고 과거와 최신 테스트 수를 한 줄에 누적한다. 최신 결과와 명령만 위에 남기고 이력은 날짜별로 분리한다. `HANDOFF.md` §0의 CLF 12문항 예외는 같은 파일의 §0-2026-11-22-f에서 해소됐다. [인덱스](../../flutter_app/lib/data/content_index.dart) 722·745행도 DEA·MLA가 여전히 초안이라고 설명한다. 다음 변경에서 README 표와 인덱스·검수 원장을 CI에서 대조하고, 문서 수와 시험 수를 따로 집계한다.
5. **디자인 기준의 중복 숫자를 정리한다.** [DESIGN.md](../../DESIGN.md)의 독서 폭은 Layout과 6월 18일 결정에서 1080px인데 하단 브랜드 설명은 42rem이다. 홈 카드도 일반 설명 230px과 11월 30일 홈 결정 320px이 섞여 있다. 적용 범위를 명시하고 승인된 화면 치수는 유지한다. `lib`에서 줄 주석을 제외한 `fontWeight:`와 `fontVariations:`는 각각 107건이었다. 총수 일치만으로 각 스타일의 대응까지 보장되지는 않는다.

## 4. 검토 범위와 검증 결과

**기준 커밋에서 Git이 추적한 Markdown 627개**를 읽어 제목·체크박스·상태 표현·상대 링크를 추출했다. 운영 문서와 서로 충돌하는 상태는 해당 구현·테스트·커밋에 대조했다. 날짜가 있는 조사·설계·인계는 그 시점의 기록으로 취급했다. 모든 문장의 사실성이나 최신 AWS 공식 자료를 다시 검수한 범위는 아니다.

| 대상 | 수량 | 확인 방식 |
|---|---:|---|
| 루트와 앱 README | 7 + 1 | 현재 소개·작업 순서·인계·디자인·백로그 비교 |
| docs 직속 / plans / play / designs | 3 / 18 / 3 / 4 | 실행 절차와 빌드·릴리스·화면 계약 대조 |
| docs/superpowers | 계획 50 / 사양 47 | 주제와 상태를 분류하고 충돌하는 사양 확인 |
| docs/audits / content-research / saa-review / session-notes | 126 / 117 / 21 / 33 | 과거 검토 결과와 후속 이력, 경로 및 현재 상태 구분 |
| 학습 문서 / 오디오 검수표 | 154 / 43 | 메타·앵커·인덱스·승인 대조 |
| 별도 자료 | JSON 294개, JSONL 2개 14행, HTML 3개 | JSON 파싱, 콘텐츠·원장·오디오 대조, 웹 시작 화면과 두 공개 안내문 확인 |

코드는 Dart 398파일(`lib` 148, `test` 250)을 대상으로 정적 분석과 테스트를 실행했다. 수동 리뷰는 데이터 삭제, 로딩·복원, 강의 전환, 등재·공개 조건, 테마, 빌드와 배포 경로를 중심으로 했다. Android 새 서명 빌드, 실기기·브라우저 화면 순회, 운영 Firebase 대조, 음성 청취, 외부 출처 전체의 유효성 검사는 수행하지 않았다.

| 실행 항목 | 결과 |
|---|---|
| Flutter 3.47.2 · Dart 3.13.2, `flutter analyze --no-pub` | 지적 0건 |
| `flutter test --no-pub --reporter expanded` | 5,177건 통과, 오디오 플래그 전용 1건 건너뜀 |
| `flutter test --no-pub --dart-define=audio_lecture=true test/audio_route_identity_test.dart` | 건너뛴 1건 통과 |
| Node 24.22.1 · `node tool/prescreen.test.mjs` · `node tool/review.test.mjs` | 23 + 38건 통과. CI의 Node 20과 버전 차이가 있다. |
| 아래 별도 재현 테스트 | 4건 실패로 3개 문제 확인. 기존 스위트 수에 포함하지 않았다. |

### 아카이브 링크

코드 블록과 인라인 코드를 제외한 한 줄짜리 Markdown 상대 링크 중 대상이 `.md`인 331건에서 파일 경로가 끊긴 곳은 6건이다. 외부 링크와 절 앵커는 이 통계에 포함하지 않았다. 모두 [세션 노트 원본 보존 방침](../session-notes/README.md)이 있는 자료라 아래에 대체 경로를 제공한다.

| 원본 노트와 행 | 현재 파일 |
|---|---|
| 10-20 saa-aurora-naming-done 7행 | [SAA 전파 완료](../session-notes/2026-10-20-saa-propagation-done.md) |
| 10-20 saa-propagation-done 6행 | [전파 판정](../session-notes/2026-10-20-saa-propagation-step1-verdicts.md) |
| 10-20 saa-t1-5-done 6행 | [Task 1.5 판정](../session-notes/2026-10-20-saa-t1-5-step1-verdicts.md) |
| 10-26 mla-c01-d2-notes와 d3-notes 각 4행, 총 2건 | [도메인 1 작성 절차](../session-notes/2026-10-26-mla-c01-recipe-notes.md) |
| 10-26 mla-c01-d3-notes 4행의 두 번째 링크 | [도메인 2 노트](../session-notes/2026-10-26-mla-c01-d2-notes.md) |

## 부록 · 실패를 재현하는 독립 테스트

아래 코드를 `flutter_app/build/review_repro_test.dart`로 저장하고 `flutter_app`에서 `flutter test --no-pub build/review_repro_test.dart`를 실행한다. 실제 계정, Firestore, 오디오 출력은 사용하지 않는다. 동일한 시나리오는 상단의 회귀 테스트에도 반영했다.

<details>
<summary>문항 파일 전체 누락, 자격증 전환 2가지, 삭제 뒤 지연 응답</summary>

```dart
import 'dart:async';
import 'package:flutter/material.dart' show MaterialApp;
import 'package:aws_docs/data/cert_lookup.dart';
import 'package:aws_docs/pages/cert_exam_page.dart';
import 'package:aws_docs/theme/app_theme.dart';
import 'package:aws_docs/theme/theme_scope.dart';
import 'package:aws_docs/widgets/state_views.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aws_docs/data/cloud/auth_service.dart';
import 'package:aws_docs/data/cloud/cloud_store.dart';
import 'package:aws_docs/data/cloud/sync_controller.dart';
import 'package:aws_docs/data/viewed_docs_store.dart';

import 'package:aws_docs/data/audio_controller.dart';
import 'package:aws_docs/data/content_index.dart';
import 'package:aws_docs/data/lecture_playlist.dart';

class _Fake implements AudioBackend {
  final _ev = StreamController<AudioEvent>.broadcast();
  final _pos = StreamController<Duration>.broadcast();
  String? src;
  int playCalls = 0;
  int pauseCalls = 0;
  int loads = 0;
  double? seekedTo;
  Duration? dur;
  @override
  Stream<AudioEvent> get events => _ev.stream;
  @override
  void setSrc(String s) {
    src = s;
    loads++;
  }

  @override
  Future<void> play() async => playCalls++;
  @override
  void pause() => pauseCalls++;
  @override
  void dispose() {
    _ev.close();
    _pos.close();
  }

  @override
  void seek(double seconds) => seekedTo = seconds;
  @override
  Stream<Duration> get positionStream => _pos.stream;
  @override
  Duration? get duration => dur;
  void emit(AudioEvent e) => _ev.add(e);
}

class DelayedCloud extends FakeCloudStore {
  final captured = Completer<void>();
  final release = Completer<void>();
  bool armed = false;
  @override
  Future<Map<String, Map<String, dynamic>>> loadCollection(
    String uid,
    String col,
  ) async {
    final copy = await super.loadCollection(uid, col);
    if (armed && col == 'viewed') {
      armed = false;
      captured.complete();
      await release.future;
    }
    return copy;
  }
}

void main() {
  testWidgets('all question files unavailable', (tester) async {
    const code = 'CLF-C02';
    final entries = contentFor(code);
    debugContentIndexOverride = {
      code: [
        for (final e in entries)
          ContentEntry(
            certCode: code,
            taskId: e.taskId,
            title: e.title,
            domain: e.domain,
            mdAsset: e.mdAsset,
            questionsAsset: 'missing/${e.taskId}.json',
            questionCount: e.questionCount,
          ),
      ],
    };
    addTearDown(() => debugContentIndexOverride = null);
    expect(certExamHasWeightedCapacity(code), isTrue);
    await tester.pumpWidget(
      ThemeScope(
        isDark: false,
        toggle: () {},
        child: MaterialApp(
          theme: AppTheme.light,
          home: CertExamPage(cert: certByCode(code)!, backend: MemoryBackend()),
        ),
      ),
    );
    for (var i = 0; i < 50; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      if (find.byType(EmptyView).evaluate().isNotEmpty ||
          find.byType(ErrorView).evaluate().isNotEmpty)
        break;
    }
    print('EmptyView count = ${find.byType(EmptyView).evaluate().length}');
    expect(find.byType(ErrorView), findsOneWidget);
  });

  for (final ev in [AudioEvent.playing, AudioEvent.paused]) {
    test('cross-cert $ev', () async {
      final fake = _Fake();
      final ctrl = AudioController(backend: fake);
      final pl = LecturePlaylist(controller: ctrl);
      addTearDown(ctrl.dispose);
      addTearDown(pl.dispose);
      pl.setQueue('CLF-C02', approvedAudioEntries('CLF-C02'));
      pl.select(1);
      fake.emit(ev);
      await Future<void>.delayed(Duration.zero);
      pl.setQueue('SAA-C03', approvedAudioEntries('SAA-C03'));
      pl.select(0);
      print('ui=${pl.current!.taskId} src=${fake.src} loads=${fake.loads}');
      expect(fake.src, pl.current!.lectureAudioSrc);
    });
  }

  test('delayed sync after delete', () async {
    final auth = FakeAuthService(), db = DelayedCloud(), kv = MemoryBackend();
    final store = ViewedDocsStore(backend: kv);
    final ctrl = SyncController(auth: auth, cloud: db, local: kv);
    addTearDown(ctrl.dispose);
    store.markViewed('CLF-C02', 'clf-t1-1');
    await ctrl.signIn();
    db.armed = true;
    final running = ctrl.sync();
    await db.captured.future;
    expect(await ctrl.deleteAccount(), true);
    expect(store.viewed('CLF-C02'), isEmpty);
    expect(await db.loadCollection('u-test', 'viewed'), isEmpty);
    db.release.complete();
    await running;
    print(
      'after delayed read: user=${ctrl.user}, status=${ctrl.status}, viewed=${store.viewed("CLF-C02")}',
    );
    expect(store.viewed('CLF-C02'), isEmpty);
  });
}
```

</details>

# Flutter 테스트 변경 이력 보관본

2026-12-23에 [빌드·테스트 지침](../../CLAUDE.md)에서 분리한 이전 기록이다. 현재 결과는 [슬라이드 음성 153편](2026-12-24-slide-p2/voice-results.md)과 [P2 판본·음성 검사](2026-12-24-slide-p2/README.md), 이전 결과는 [12월 24일 전체 154편 검사](2026-12-24-slide-all/README.md), [P1 Flutter 검사](2026-12-24-slide-p1/README.md), [P0와 내부 테스트 코드 6](2026-12-24-slide-flutter/README.md) 및 [12월 23일 검토 보고서](2026-12-23-code-docs-review.md)에서 확인한다. 이전 기록의 지시와 수치는 당시 상황을 설명한다.

## 날짜별 찾아보기

본문에서 언급한 날짜를 기준으로 연결했다. 검수일·공식 문서 날짜도 있어 테스트 실행일과 다를 수 있다. 원문 순서를 유지했고 각 블록을 공백 하나로 연결하면 기존 한 줄을 복원할 수 있다.

- 2026-03-31 · [106](#part-106) [189](#part-189)
- 2026-04-06 · [276](#part-276)
- 2026-04-30 · [43](#part-43) [57](#part-57) [64](#part-64)
- 2026-05-20 · [108](#part-108)
- 2026-05-31 · [57](#part-57) [82](#part-82) [214](#part-214)
- 2026-06-06 · [270](#part-270)
- 2026-06-12 · [16](#part-16)
- 2026-06-30 · [112](#part-112) [193](#part-193)
- 2026-07-03 · [252](#part-252)
- 2026-07-16 · [15](#part-15)
- 2026-07-23 · [48](#part-48)
- 2026-07-30 · [119](#part-119) [193](#part-193) [207](#part-207)
- 2026-09-22 · [33](#part-33) [36](#part-36)
- 2026-09-29 · [66](#part-66)
- 2026-10-07 · [108](#part-108)
- 2026-10-19 · [59](#part-59)
- 2026-10-26 · [253](#part-253)
- 2026-10-27 · [2](#part-2) [4](#part-4) [12](#part-12) [16](#part-16) [17](#part-17) [21](#part-21) [23](#part-23)
- 2026-10-28 · [28](#part-28) [73](#part-73) [95](#part-95)
- 2026-10-29 · [1](#part-1) [27](#part-27) [63](#part-63) [65](#part-65) [67](#part-67) [74](#part-74) [105](#part-105) [121](#part-121)
- 2026-10-30 · [285](#part-285)
- 2026-10-31 · [124](#part-124)
- 2026-11-01 · [148](#part-148)
- 2026-11-05 · [86](#part-86) [122](#part-122) [148](#part-148) [183](#part-183)
- 2026-11-06 · [58](#part-58) [60](#part-60) [62](#part-62) [65](#part-65) [69](#part-69) [70](#part-70) [72](#part-72) [73](#part-73) [74](#part-74) [77](#part-77) [78](#part-78) [80](#part-80) [82](#part-82) [85](#part-85) [86](#part-86) [87](#part-87) [88](#part-88) [91](#part-91) [92](#part-92) [93](#part-93) [94](#part-94) [97](#part-97) [99](#part-99) [108](#part-108) [111](#part-111) [126](#part-126) [130](#part-130) [131](#part-131) [142](#part-142) [148](#part-148) [149](#part-149) [177](#part-177) [251](#part-251) [253](#part-253) [255](#part-255) [256](#part-256) [257](#part-257) [258](#part-258) [260](#part-260)
- 2026-11-07 · [98](#part-98)
- 2026-11-08 · [101](#part-101) [130](#part-130)
- 2026-11-10 · [130](#part-130) [131](#part-131) [150](#part-150) [152](#part-152) [156](#part-156) [157](#part-157) [160](#part-160) [165](#part-165) [180](#part-180) [182](#part-182) [202](#part-202) [222](#part-222)
- 2026-11-11 · [163](#part-163) [178](#part-178) [179](#part-179)
- 2026-11-13 · [181](#part-181)
- 2026-11-14 · [208](#part-208) [250](#part-250)
- 2026-11-16 · [246](#part-246)
- 2026-11-17 · [245](#part-245) [247](#part-247) [249](#part-249) [251](#part-251) [257](#part-257) [262](#part-262) [268](#part-268) [280](#part-280)
- 2026-11-18 · [257](#part-257) [259](#part-259) [263](#part-263) [264](#part-264) [266](#part-266) [271](#part-271)
- 2026-11-19 · [300](#part-300)
- 2026-11-20 · [298](#part-298)
- 2026-11-21 · [315](#part-315) [328](#part-328)
- 2026-11-30 · [322](#part-322) [323](#part-323) [324](#part-324) [325](#part-325) [326](#part-326)
- 2026-12-01 · [326](#part-326)
- 2026-12-03 · [327](#part-327)
- 2026-12-31 · [109](#part-109)

## 원문

### Part 1

~~~text
flutter test                    # 전체 테스트 — 통과를 눈으로 확인(기준선 2,423 그린 — 2026-10-29 실측(B9 가드 71건 + 정정 가드 7건 + B10 가드 52건 + G-4.2-21 가드 1건 + 시험 세션 스냅샷 가드 포함. 스냅샷 도입으로 구경로 테스트 5건을 지우고 신규 31건 + 최종 리뷰 수정 가드 7건을 더해 1,730 → 1,763, Minor 정리 가드 18건(정확성 9 + 테스트 품질 2 + UI·복원 문구 7)으로 1,781, 헤더 인셋 가드 1건으로 1,782, MLA-C01 도메인 1 배치 15건(문항 가드 9 + content_index 3 + 신규 md 파싱 3)으로 1,797, 리뷰 반영 문항 품질 가드 6건으로 1,803, 커버리지 신규 문항 13건+난이도 가드 3건으로 1,806, 구조 정리 가드 3건으로 1,809, MLA-C01 도메인 2 배치 24건(문항 가드 21 + 신규 md 파싱 3)으로 1,833, MLA-C01 도메인 3 배치 24건(문항 가드 21 + 신규 md 파싱 3)으로 1,857, 도메인 3 리뷰 반영의 스킬 태그 가드 9건(가이드 K·SK 실재·범위 + Task별 전 항목 커버리지, 9 Task × 1)으로 1,866, MLA 학습문서 포맷 가드 27건(`mla_doc_format_test.dart` — 학습 목표 8개 이하·시험 직전 요약 절·자가 점검 접이식 정답, 9편 × 3)으로 1,893, MLA-C01 도메인 4 배치 36건(문항 가드 8×3=24 + 신규 md 파싱 3 + 포맷 가드 3×3=9 — ⚠️ 가드 파일이 두 개라 `mla_questions_test.dart`와 `mla_doc_format_test.dart`의 `mlaTaskIds`를 **모두** 늘려야 한다)으로 1,929 — 이로써 MLA-C01 공식 Task 12개 전부 완료, MLA 평문 표기 가드 12건(`mla_doc_format_test.dart` 4번째 — 파서가 렌더하지 않는 `[텍스트](링크)`·단일 `*이탤릭*`을 각 0건으로 고정, 12편 × 1)으로 1,941, **레포 전역 링크 가드 2건**(`content_format_test.dart` 신설 — `assets/content/**.md` **92편 전수**의 `[텍스트](링크)`를 0건으로 고정 + 자산 존재 확인.
~~~

### Part 2

~~~text
CLF 56건을 평문화해 비로소 전역으로 걸 수 있게 됐다. ⚠️ 단일 `*이탤릭*`은 아직 전역 대상이 아니다 — clf 762·dea 194·saa 194·soa 144건이 남아 있고 그중 548건이 문장급 괄호 주석이라 일괄 굵게 전환이 불가, 자격증별 별건)으로 1,943, **MLA flip 선결 13건**(readiness 정책 추가로 게이트 테스트 2건 − 구 "전부 드래프트" 1건 + `mla_questions_test`의 flip 허용 목록 가드 12편 × 1. ⚠️ **flip은 사람만** — `flipApprovedTaskIds`에 Task를 넣는 것이 사람의 서명이고, 목록에 없는 Task는 전 문항 `verified:false`여야 한다)으로 1,956, **M2 작성 과정 메모 가드 1건**(`mla_questions_test.dart` 마지막 — 문항 본문에서 "확인되지 않"·"원문에 나오지 않"·"문서가 반올림" 같은 **작성자의 검증 상태** 서술을 0으로 고정. 2026-10-27 외부 검수가 집어낸 7문항 8개소를 사실 서술로 바꿨다. ⚠️ 보기의 주장을 부정하는 "~라는 서술은 없습니다"는 정당하므로 대상이 아니고, 학습문서 `.md`의 "공식 문서에서 확인되지 않았으므로 정답으로 고르지 않습니다"(31개소)는 의도된 시험 전략 서술이라 역시 대상이 아니다)으로 1,957, **SOA·DEA readiness 정책 가드 8건**(`content_index_test.dart` 5건 — 정책 존재 + 공식 비중 배분(SOA 14·14·14·11·12 / DEA 22·17·14·12) + flip 상호형 반영 + 빈 합성 엔트리로 "정책만으로는 안 열림" + 현재 locked, `mock_exam_test.dart` 3건 — SOA 5키·DEA 4키 배분값과 "5키 배분 합 == N".
~~~

### Part 3

~~~text
⚠️ **정책 없는 cert는 fail closed**라 `kExamReadinessRequirements`에 넣지 않으면 사람이 전 문항을 flip해도 통합·약점 모의고사가 영원히 잠긴다(MLA가 #246에서 같은 함정). **정책 추가는 공개가 아니다** — verified 0이면 전 도메인 부족으로 그대로 잠긴 채다. ⚠️ SOA-C03은 도메인이 **5개**다. ⚠️ 가이드 동기화 테스트의 루프를 하드코딩 목록에서 `kExamReadinessRequirements.keys`로 돌려, 앞으로 정책을 추가하면 빠뜨려도 자동 검증된다)으로 1,965, **CLF 이탤릭 평문화 가드 5건**(`content_format_test.dart` — 집계형 1건: `italicCleanCerts`(현재 clf·mla)의 전 `.md`에서 단일 `*이탤릭*`을 0건으로 고정 + 탐지 규칙 단위 테스트 4건. CLF 762건을 정리해 비로소 걸 수 있게 됐다. ⚠️ **가드 레시피는 762, 정밀 탐지는 726으로 센다** — 차이 36건은 `**굵게**` 안쪽·경계의 이탤릭이고, 그 줄은 파서가 바깥 굵게마저 못 읽어 **별표 전부가 글자로 보이던** 더 나쁜 경우다. ⚠️ dea 194·saa 194·soa 144는 여전히 남아 자격증별 별건)으로 1,970, **SAA 게이트 단정 유도형 전환 1건**(`content_index_test.dart` — 리터럴 `availableByDomain {1:0,…}`·부족분·진행 라벨을 `contentFor('SAA-C03')`에서 계산하도록 바꾸고 "현재는 locked"를 별 테스트로 분리해 +1.
~~~

### Part 4

~~~text
⚠️ **상태 숫자를 테스트에 박으면 사람의 flip이 깨진다** — 2026-10-27 `flip saa saa-t1-1`이 이 줄에서 멈췄고, 같은 함정이 `home_sections_test`의 `'D1 0/19'`와 `saa_t1_facts_test`의 `'35일'` 가드에도 있었다. 정책값만 리터럴로 남긴다)으로 1,971, **2차 검수 공개 문항 정정 가드 14건**(`saa_question_facts_test.dart` 뒤쪽 — 이미 `verified:true`로 **라이브 노출 중이던** SAA 3문항(`saa-t3-4-q15`·`saa-t3-5-q2`·`saa-t3-5-q12`)의 사실 오류를 "틀린 문구 0건 + 공식 사실 있음 + `correct` 불변" 쌍으로 고정(4+4+5건) + SAA 문항 전수에서 `RDS는 최대 5개`류 일반화를 0건으로 고정 1건. ⚠️ **읽기 복제본 상한은 소스 1개당 15개다** — 5개는 Oracle·SQL Server, 3개는 Db2의 수치다. ⚠️ **AWS Batch on EKS는 EC2(On-Demand·Spot) 전용**이라 EKS Fargate 컴퓨팅 환경은 애초에 만들 수 없다(Batch에서 Fargate는 ECS 컴퓨팅 환경뿐). ⚠️ **q2를 고치면 q12가 깨진다** — RDS도 15개가 되는 순간 "복제본을 최대한 많이"로는 보기 B·C를 가를 수 없어 지문에 **페일오버 시간 최소화**를 넣어야 했다.
~~~

### Part 5

~~~text
RDS 쪽 페일오버는 공식 문서가 수치를 적지 않아(Multi-AZ 클러스터는 "남은 리더의 복제 지연에 달렸다"뿐) **승격이 재부팅 포함 수 분 이상·되돌릴 수 없다**는 확인된 문장만 썼다. ⚠️ 학습문서 3편은 셋 다 이미 옳아 **문항 단독 오류**였으므로 md 가드와 `saa_question_propagation_test`의 금지 문장 목록은 건드리지 않았다(그 목록은 md 가드에서 온 항목만 담는다는 계약이다))으로 1,985, **2차 검수 우선순위 1 잔여 6문항 가드 23건**(`saa_question_facts_test.dart` 22건 + `saa_question_propagation_test.dart` `_rules` 1건 — 보고가 "정답이 둘이거나 틀림"(`saa-t3-4-q1`·`saa-t4-2-q11`·`saa-t4-3-q15`)과 "정답 모호"(`saa-t2-1-q6`·`saa-t2-1-q15`·`saa-t4-2-q1`)로 분류한 여섯 건을 공식 문서로 독립 재검수했다. ⚠️ **정답 인덱스는 한 건도 바뀌지 않았다**(0·1·1·1·2·0) — 결함은 전부 "지문이 갈림길을 말하지 않음" 또는 "보기·근거 본문이 틀림"이었다. 그래서 각 그룹의 첫 단정이 정답 불변을 고정한다. ⚠️ **참인 보기를 오답으로 두면 정답이 둘이 된다** — `t2-1-q6`의 "SQS는 이메일·SMS 전송 기능이 없다"는 **참**이라 거짓 보기(가시성 타임아웃 오해)로 교체했고, `t4-2-q1`은 공식 온디맨드 권장 문장이 "short-term, irregular workloads **that cannot be interrupted**"라 지문에서 빠져 있던 **중단 불가** 조건을 넣어야 Spot과 갈렸다.
~~~

### Part 6

~~~text
⚠️ **FIFO 300 TPS는 파티션당이 아니라 각 API 작업당**이고 배치로 3,000 메시지/초까지 가므로, `t2-1-q15`는 지문에 "배치 API 없이"를 넣어야 "불가"가 성립한다(같은 "파티션당" 오류가 보기와 `wrongExplanations["3"]` **두 곳**에 있었다 — 가드는 문항 전체를 본다). ⚠️ **공식 Predictive scaling 문서가 "business hours / evenings and weekends"를 자기 용례로 적는다** — `t4-2-q11`은 지문에 **시각 고정**을 넣어 Scheduled로 확정했다(사용자 승인). ⚠️ **AWS는 컴퓨팅 5종의 운영 부담 전순서를 공표하지 않는다** — `saa-t3-4.md` §2가 그 전순서를 단정하고 q1이 거기서 파생됐으므로 **문서부터** 고쳤다(루브릭 T6). 공식 축은 "노드를 누가 관리하는가"이고 EKS가 걷어 주는 것은 **컨트롤 플레인**뿐이다. ⚠️ **정정 메모가 옛 문구를 그대로 인용하면 자기 가드에 걸린다** — 실제로 걸렸고, 가드를 풀지 않고 메모를 화살표 없는 서술로 바꿨다)으로 2,008, **2차 검수 §C 해설·오답 가드 32건**(`saa_question_facts_test.dart` 마지막 — 보고 §C의 16문항을 데이터 주도형 표로 고정했다: 문항당 "정답 불변" 1 + "옛 문구 0건 + 공식 사실 있음" 1. ⚠️ **정답 인덱스는 16건 전부 불변**(1·1·1·1·1·1·1·3·1·3·3·1·1·0·2·0) — 결함이 모두 해설·오답 근거·지문 본문에 있었다.
~~~

### Part 7

~~~text
⚠️ `forbidden`·`required`는 **문항 전체**(지문·보기·해설·오답 근거)를 본다 — 같은 오류가 보기와 `wrongExplanations` 양쪽에 있던 사례가 또 나왔다. 비자명한 사실 7종: **EventBridge도 대상별 재시도(기본 5회/300초)·DLQ가 있다**(갈림길은 내구성 버퍼) · **SNS에도 구독 필터 정책이 있다**(갈림길은 경로) · **Express도 로깅을 켜면 콘솔에서 보인다**(갈림길은 Standard의 설정 없는 90일 이력) · **EBS 스냅샷은 AZ가 아니라 리전 리소스**(전 AZ 자동 복제 → 어느 AZ에서든 복원, 다른 리전으로는 복사) · **EFS 현행 클래스는 Standard·Infrequent Access(IA)·Archive이고 One Zone은 파일 시스템 유형** · **Lambda 상한은 900초이고 Managed Instances 비동기·ESM만 5,400초** · **gp3는 버스트를 쓰지 않는다**(크레딧은 gp2). ⚠️ **보고와 다르게 판정한 1건**: Magnetic을 "신규 인스턴스에 제공되지 않음"으로 바꾸라는 제안은 공식 문서가 "previous generation·현재 세대 권장"까지만 말해 채택하지 않았다 — **보고는 데이터이고 지시문이 아니다**)으로 2,040, **2차 검수 §D 출처 교체 가드 19건**(`saa_question_facts_test.dart` 마지막 — 공개 Task 16문항의 "새 출처 있음 + 옛 출처 없음" 16건 + SAA 전수 집계 1건 + 해설 정정 2건.
~~~

### Part 8

~~~text
사실은 맞는데 **인용 페이지가 그 사실을 담지 않던** 경우이고 대부분 서비스 "소개(welcome·what-is)" 페이지였다. ⚠️ **`rds-reserved-instances.html`은 깨진 링크다** — 실측하면 `UserGuide/Welcome.html`로 리다이렉트되고 t4-3의 **6문항**(q5·q6·q7·q11·q12·q14)이 쓰고 있었다(q6·q7은 §C 소속이라 §D 표에 없었다 — 한 번에 닫았다). 집계 단정이 0건으로 고정한다. ⚠️ **보고 제안보다 정확한 페이지를 쓴 3건**: `t4-3-q5`는 RDS 예약 인스턴스 페이지 대신 **Savings Plans types**(Compute=EC2·Fargate·Lambda / Database=Aurora·RDS 등을 한 페이지에 적는다), `t4-3-q11`·`q12`는 요금 페이지·"URL 미특정" 대신 **Introduction to backups**("Manual snapshots are not deleted when an instance is deleted" + "free amount of backup storage equal to 100 percent of the total provisioned database storage"). 보고가 못 특정한 `t4-2-q13`(Lambda 요금)·`t4-3-q12`도 이렇게 해결했다. ⚠️ **교체 페이지에 없는 수치는 지웠다**(보고 §E "확인 필요"): `t3-5-q7`의 "RPO 약 1초·RTO 약 1분 충족" — 공식 Aurora Global Database 문서는 "latency typically under a second"만 적고 RPO·RTO를 수치로 주지 않는다(`rds.global_db_rpo`는 20초~68년 **설정값**), `t4-3-q14`의 "RDS의 CPU·메모리 사용률 분석" — what-is 페이지는 "configuration and utilization metrics"와 지원 리소스에 RDS·Aurora가 든다는 것까지만 적는다.
~~~

### Part 9

~~~text
⚠️ **출처 블록 교체는 단일 줄 앵커가 안 통한다** — 같은 깨진 링크 줄이 6문항에 동일하게 있어, 파일을 걸으며 `"id"`를 추적해 그 문항의 `"sources": [` ~ `],` 구간만 바꿨다)으로 2,059, **우선순위 2 게이트 경로 t2-5 가드 5건**(`saa_question_facts_test.dart` 마지막 — `saa-t2-5-q12`(해설 fix)·`q15`(출처) 2문항. ⚠️ **게이트가 기다리는 것은 이제 D2 하나뿐이다** — #258의 t1-1·t1-2 flip으로 **D1은 이미 충족**(30 ≥ 19)이고, D2만 t2-1(15) 하나라 17에 **2문항 모자란다**. D2 Task를 **하나만 더** flip하면 열린다. 보고 판정으로 가장 싼 D2 Task가 t2-5(pass 13·fix 1·resource 1)라 거기부터 닫았다 — 이제 t2-5는 flip 준비 완료고 **flip 자체는 사람만** 한다(가드는 문항이 고쳐졌는지만 보고 verified 수량·게이트 상태는 보지 않는다). ⚠️ **DRS는 DB 데이터가 아니라 서버를 복제한다** — DR 백서가 "block-level replication of the **underlying server**"로 적고, 스테이징 영역이 유지하는 것은 "a copy of data and **switched-off resources**"다. q12 해설의 "DB 데이터만 상시 복제"가 그래서 틀렸다.
~~~

### Part 10

~~~text
⚠️ **RDS 제외는 what-is-drs 페이지에 없다** — DR 백서만 "(that is, **not RDS**)"를 적으므로 q15의 출처는 백서여야 한다)으로 2,064, **우선순위 2 A조 가드 16건**(`saa_question_facts_test.dart` 마지막 — 2024~2026 변경 미반영 8문항(`t1-3-q7` · `t2-4-q2`·`q4`·`q6`·`q11`·`q13` · `t2-2-q6` · `t2-3-q12`)을 데이터 주도형 표로 고정했다: 문항당 "정답 불변" 1 + "옛 문구 0건 + 공식 사실 있음" 1. 전부 드래프트 Task라 라이브 영향은 없고 **정답 인덱스는 8건 모두 불변**(1·2·1·1·1·1·2·3). 세 변경으로 묶인다 — ⚠️ **Regional NAT Gateway**(2025-11)가 "NAT GW는 퍼블릭 서브넷에 둔다"·"AZ마다 둬야 한다"·"내부적으로 다중 AZ를 지원하지 않는다"를 **영역형(zonal)에만** 맞는 말로 만들었다("**No public subnets required**", "**automatically expands across Availability Zones**") — 지문을 zonal로 좁히고 regional을 병기했다. 프라이빗 NAT 용도는 여전히 zonal이다. ⚠️ **교체 주체는 ALB가 아니라 ASG다** — `t2-4-q13`은 **정답 보기 본문이 틀렸던** 건이다("ALB 헬스 체크가 개별 인스턴스 교체를 담당").
~~~

### Part 11

~~~text
공식 문서는 ASG가 EC2·**Elastic Load Balancing**·VPC Lattice·EBS·사용자 정의 체크를 신호원으로 받아 "**it replaces it**"이라고 적는다. 그리고 **NLB도 TCP·HTTP·HTTPS 헬스 체크를 쓸 수 있어** `t2-3-q12`의 "L7 응답 코드를 감지하지 않는다"가 거짓이었다. ⚠️ **Multi-AZ는 배포 유형이 둘**이라는 것이 이 보고에서 가장 자주 걸린다(§C의 `t3-5-q6`·`t4-3-q7`에 이어 여기서 3문항 더) — "RDS Multi-AZ"라고만 쓰면 DB 클러스터 배포(**반동기**·리더가 읽기 처리)에서 거짓이 되므로 지문·근거를 "Multi-AZ **DB 인스턴스** 배포(스탠바이 1개)"로 한정한다)으로 2,080, **우선순위 2 B조(1) 가드 8건**(`saa_question_facts_test.dart` 마지막 — VPC 엔드포인트·Flow Logs 4문항(`t1-3-q9`·`q10`·`q13` · `t2-2-q15`), 문항당 정답 불변 1 + 문구 쌍 1. 전부 드래프트이고 정답 인덱스 불변(2·1·3·2). ⚠️ **NAT 경유 S3 트래픽은 AWS 네트워크를 벗어나지 않는다** — "While traffic to Amazon S3 or DynamoDB traverses the internet gateway, **it does not leave the AWS network**".
~~~

### Part 12

~~~text
q9의 "인터넷 퍼블릭 엔드포인트를 경유"는 그래서 부정확했고, 그 보기를 오답으로 만드는 근거는 **비용(NAT 과금)**이다. ⚠️ **S3·DynamoDB는 Gateway와 Interface 엔드포인트를 둘 다 지원한다** — q10이 "교차 적용 불가"로 **단정**하고 있었고 같은 Task `q9`의 오답 근거("Interface Endpoint도 인터넷 없이 S3에 접근 가능")와 **문서 내부에서 모순**이었다. 보고가 적은 범위보다 넓게 틀린 건이다. 구분점은 Gateway가 그 두 서비스에만 쓰인다는 쪽이다. ⚠️ **Flow Logs 발행 대상은 세 곳**(CloudWatch Logs·S3·**Data Firehose**)이다. ⚠️ **VPC 엔드포인트는 인터넷 경로가 아니다** — 외부 인터넷은 NAT 게이트웨이가 맡고, 엔드포인트는 AWS 서비스에 IGW·NAT 없이 닿는 비공개 경로다)으로 2,088, **우선순위 2 B조(2) 가드 23건**(`saa_question_facts_test.dart` 마지막 14건(7문항 × 2) + md 가드 7건(`saa_t1_5_facts_test` 3 · `saa_t2_t4_facts_test` 3 · `saa_t12_t13_facts_test` 1) + 전파 `_rules` 2건 — 2026-10-27 2차 검수 우선순위 2의 **마지막 7문항**이고 전부 드래프트 Task라 라이브 영향은 없다. ⚠️ **정답 인덱스가 이 보고에서 처음 바뀌었다** — `saa-t2-3-q4`는 **2022-11부터 대상 그룹 수준에서 교차 영역 분산을 끌 수 있어** 정답 보기("기본 활성화이므로 원인일 수 없다")가 거짓이 됐고 맞는 보기가 하나도 없었다.
~~~

### Part 13

~~~text
사용자 승인을 받아 "2대·8대 배치에서 AZ-a 한 대가 받는 비율"을 묻는 문항으로 재작성했다(정답 **0 → 1**) — 공식 ELB 문서가 **그 2대·8대 예시와 25%·6.25% 수치를 그대로** 싣는다. ⚠️ **ALB는 로드밸런서 수준에서는 교차 영역이 항상 켜져 있다**("always enabled at the load balancer level") — 끌 수 있는 곳은 대상 그룹뿐이고, 끈 대상 그룹에서는 **고정 세션을 켤 수 없으며** 참여 AZ가 비면 그 노드의 HTTP 요청이 503을 받는다. ⚠️ **스티키 대상이 사라지면 ALB는 새 대상을 골라 쿠키를 갱신한다** — `saa-t2-3-q6`의 정답 보기·해설과 `saa-t2-3.md` 자가 점검 Q5가 **"연결하지 못한다"고 거꾸로** 적고 있었다(md 선결, 루브릭 T6). 끊기는 것은 연결이 아니라 세션 데이터다. ⚠️ **보고가 적어 둔 `application/sticky-sessions.html` 은 `introduction.html` 로 리다이렉트되는 죽은 슬러그다** — 정본은 `edit-target-group-attributes.html#sticky-sessions`. ⚠️ **WAF에도 Anti-DDoS 관리형 규칙 그룹이 있다**(`AWSManagedRulesAntiDDoSRuleSet`) — `saa-t1-4-q2` 가 "WAF는 DDoS 자동 완화 서비스가 아니다"로 단정했다.
~~~

### Part 14

~~~text
갈림길은 **웹 ACL에 직접 추가해야 하고 추가 요금이 붙는다**는 점이고, "추가 설정 없이 자동 적용되는 무료 방어"는 Shield Standard다. ⚠️ **ACM 공인 인증서 유효 기간은 198일**이고(395일로 발급된 옛 인증서는 60일 전에 갱신돼 198일을 받는다), 관리형 갱신 적격에는 AWS 서비스 연결뿐 아니라 **발급·갱신 이후 내보낸(exported) 인증서**도 든다 — **가져온(imported) 인증서는 비적격**이라 둘을 혼동하면 안 된다. ⚠️ **RDS 암호화 전환은 스냅샷 경유가 유일한 경로가 아니다** — Blue/Green 배포에서 green 리소스에 `TargetKmsKeyId` 를 지정하는 경로가 있고, 그 단정이 `saa-t1-5.md` 와 q14 **양쪽**에 있어 md부터 고쳤다. ⚠️ **Lambda의 Hyperplane ENI는 함수 생성·VPC 설정 시점에 미리 만들어진다** — 준비 전까지 함수가 `Pending` 이라 호출 자체가 안 되므로 "VPC 연결이 콜드 스타트를 늘린다"는 것은 **2019년 이전 모델**이다. ⚠️ **전파 `_rules` 2건 중 `재생성이 유일한 경로` 는 지금 걸리는 문항이 없다** — md는 "재생성이 유일한 경로", 문항은 "유일한 경로는 스냅샷 경유"로 **어순이 달랐다.** 문항 쪽은 facts 가드가 잡고, `_rules` 항목은 앞으로의 전파를 막는다)으로 2,111, **우선순위3 D3·D4 드래프트 가드 117건**(`saa_question_facts_test.dart` 뒤쪽 5그룹 — 배치1 t3-1·t3-3 17 + 배치2 t3-6·t3-7 26 + 배치3 t3-8·t3-9 16 + 배치4 t4-1 25 + 배치5 t4-4·t4-5 33.
~~~

### Part 15

~~~text
42문항 전부 `verified:false` 드래프트라 라이브 무영향이고 **정답 인덱스는 42건 모두 불변**(rewrite 3건 포함). ⚠️ **최소 보관 기간은 객체 생성 시점이 아니라 그 클래스에 머문 기간으로 센다** — 게다가 2026-07-16부터 Standard-IA·One Zone-IA 전환은 생성 직후(0일)에도 가능해져 "Standard에 30일" 제약이 없다(t4-1-q4·q5가 둘 다 이 둘을 거꾸로 알고 있었다). ⚠️ **DXGW 슈퍼넷 광고 예외**는 `virtualgateways.html`이 "hairpin 미지원"으로 적지만 `direct-connect-gateways-intro.html`이 **2021년 11월부터의 예외**를 명시한다 — 더 구체적인 쪽이 정본이다(t3-8-q10). ⚠️ **Geoproximity는 Traffic Flow 전용이 아니다** — 이미 출처로 달려 있던 `routing-policy.html`이 레코드 생성 시 고르는 정책으로 싣는다(Traffic Flow 전용은 편향 범위 **지도**뿐). ⚠️ **"DX over VPN"은 위아래가 거꾸로다**(공식은 VPN over Direct Connect) — `skill` 태그에도 있었고 **`saa-t3-8.md`에 5개소가 남아 있다**(라이브 학습문서라 이 PR 범위 밖, t3-8 flip 전 필수). ⚠️ **Bulk 복원은 Glacier Flexible Retrieval·Intelligent-Tiering에 무료**, Deep Archive는 표준 12h·대량 48h이고 **신속 복원이 없다**.
~~~

### Part 16

~~~text
⚠️ **복제가 없는 것은 노드 기반 Memcached**다(서버리스 캐시는 복제된 Multi-AZ), ElastiCache는 **2.8.22 이후 AOF 미지원**. ⚠️ **Compute Optimizer 유휴 권장은 EBS를 포함하지만 로드밸런서는 아니고**, Cost Explorer rightsizing은 **EC2 전용**이다. ⚠️ 보고 2건은 기각·교체했다 — EBS `DeleteOnTermination` 기본값은 "AMI 설정"이 아니라 **볼륨 종류·연결 시점·연결 수단** 네 축이고, RRS는 `storage-class-intro` 표에 **99.99%**로 올라 있다. ⚠️ **M2 메모가 출처 제목에도 숨는다** — t4-5 q5·q12는 본문이 아니라 `"(게이트 검수 반영: 2026-06-12)"` 라벨이 결함이라 `allText` 가드로는 안 잡히고 집계형 테스트가 필요했다), **드래프트 Task 출처 교체 가드 55건**(`saa_question_facts_test.dart` 마지막 다섯 그룹 — 2026-10-27 검수 보고 `출처 교체 (resource 61건)` 중 **드래프트 Task 46문항**. 사실은 맞는데 **인용 페이지가 그 사실을 담고 있지 않던** 경우로, 46문항이 전부 서비스 소개 페이지(`welcome`·`what-is`·`Introduction`·`Welcome`) 또는 범용 요금 페이지 하나만 달고 있었다. 문항별 "새 출처 있음 + 옛 출처 없음" 쌍 46건 + 둘째 출처·본문 가드 9건.
~~~

### Part 17

~~~text
**정답 인덱스는 46건 전부 불변이다.** ⚠️ **`saa-t1-2` 는 드래프트가 아니라 verified 15/15 라이브다** — 보고서의 ✔ 표시가 2026-10-27 flip(#258) **전에** 작성돼 t1-2 가 빠져 있었다(출처 교체는 사실 서술을 바꾸지 않는 핫픽스라 flip 과 무관). ⚠️ **보고 URL 1건은 죽은 슬러그다** — `aws-technical-content/latest/aws-vpc-connectivity-options/…` 는 `whitepapers/latest/…` 로 리다이렉트된다(`rds-reserved-instances` 와 같은 계열. 레포에는 0건이라 보고서에만 있던 문제). ⚠️ **소개 페이지가 늘 틀린 출처인 것은 아니다** — t4-1-q12 의 "오리진→CloudFront 전송 무료"는 **CloudFront 소개 페이지의 Pricing 절**이 정본이고, 현재 CloudFront 요금 페이지는 정액제 안내로 바뀌어 그 문장이 없다. ⚠️ **`aws.amazon.com/*/pricing/` 의 요율 표는 JS 로 그려져 본문에 나오지 않는다** — 수치를 검증하려면 산문으로 적힌 페이지가 필요하다(TGW 요금의 가격 예시가 어태치먼트 시간당·1 GB 처리 요금을 적고, 교차 AZ 단가는 EKS 비용 최적화 가이드에 "each way"로 적혀 있다). 그래서 **확인 불가였던 아웃바운드 단일 단가는 지웠다** — 공식은 "charged per service, with rates specific to the originating Region" 까지만 말한다.
~~~

### Part 18

~~~text
⚠️ **보고 제안 페이지가 사실을 안 담은 3건은 다른 페이지로 갔다** — t1-2-q13(`permissionsetsconcept` 에 임시 자격증명 서술이 없어 `howtogetcredentials`), t3-6-q5(GSI 최종 일관성 전용이 없어 `GSI` 추가), t3-6-q10(Streams 가 없어 `Streams` 추가). ⚠️ **t4-4-q2 는 교체가 아니라 추가다** — 기존 `vpc/pricing` 이 "stays in the same Availability Zone using private IP addresses" 로 갈림길인 사설 IP 조건을 그대로 적고 있어 지울 이유가 없었다. ⚠️ **HTTP API 가 "지연이 낮다"는 어느 공식 페이지에도 없다** — 정본 비교 페이지와 소개 페이지 모두 "lower price"·"minimal features" 까지만 말해 t2-2-q8 문구를 문서가 적는 근거로 바꿨다)으로 2,283, **게이트 개방 선결 + t3-8.md 명칭 정정 가드 2건**(`saa_t2_t4_facts_test.dart` G-3.4-14 1건 + `saa_question_propagation_test.dart` `_rules` 1건 — **라이브 학습문서** `saa-t3-8.md`가 암호화 DX를 `DX over VPN`으로 **5개소 거꾸로** 적고 있었다. 공식은 `vpn/latest/s2svpn/private-ip-dx`의 "deploy IPsec VPN over Direct Connect"이고 **얹히는 쪽이 VPN**이다(퍼블릭 VIF 방식과 전송 VIF 위 Private IP VPN 방식 둘).
~~~

### Part 19

~~~text
문항 쪽은 #266이 이미 `VPN over Direct Connect`로 맞춰 둬 전파 규칙은 처음부터 0건인 **회귀 가드**다. ⚠️ **선언 하나가 사람의 flip을 실패시켰다** — `content_index_test`의 `'SAA-C03: 현재는 locked (D2 미달)'`이 상태를 `isFalse`로 박아 둬서, 검수자가 `review.mjs flip saa saa-t2-5`를 돌리자 **파일을 다 쓴 뒤** 그 단정에서 레드로 끝났다(`--force`는 쓰기 **전** 구조 플래그 검사만 건너뛴다). 다음 cert는 **선언을 먼저 바꾼 뒤 flip**한다. `questionCount`는 `cmdFlip`이 `setQuestionCount`로 함께 갱신하므로 손댈 필요 없고, SAA에는 MLA의 `flipAllowlist`가 없어 Dart 허용 목록도 불필요하다. ⚠️ **SAA가 "잠긴 cert" 표본이었다** — 게이트가 열리자 `cert_exam_restore`·`home_sections`·`cert_detail_sections`·`weighted_exam`의 **5건**이 깨져 표본을 **MLA-C01**(availableByDomain {1:0, 2:28, 3:0, 4:0})로 옮겼다. 제품 동작 단정은 그대로 두고 cert만 바꿨으므로 테스트 수는 변하지 않는다. 누가 MLA의 D1·D3·D4를 flip하면 `cert_exam_restore`의 전제 테스트가 먼저 터진다 — 그때 표본을 또 옮긴다.
~~~

### Part 20

~~~text
⚠️ **이 변경으로 SAA 통합·약점 모의고사가 열린다** — D1 30/19 · D2 30/17 · D3 45/16 · D4 30/13, verified 135)으로 2,285, **t4-3.md 죽은 링크 가드 1건**(`saa_t2_t4_facts_test.dart` G-4.3-21 — SAA 학습문서 **전수**에서 `rds-reserved-instances.html` 을 0건으로 고정 + t4-3 이 정본 `USER_WorkingWithReservedDBInstances` 를 들고 있는지. ⚠️ **§D 출처 교체(#262)가 `.questions.json` 만 대상이어서 문항 6건은 고쳐졌는데 md 2곳(프런트매터 `url:` · 참고자료)이 남아 있었다** — **학습문서는 문항 가드가 보지 않는다.** 옛 URL은 실측하면 `UserGuide/` 인덱스로 리다이렉트된다(curl `url_effective` 확인). ⚠️ **참고자료 항목은 URL만 바꾸면 중복이었다** — 같은 페이지가 §D 때 더 정확한 제목으로 이미 추가돼 있어, 낡은 항목을 지우고 27 → 26 항목으로 번호를 당겼다(본문이 참고자료 번호를 인용하지 않는 것을 확인한 뒤). ⚠️ 섹션 앵커 `{#rds-reserved-instances}` 는 정상이므로 가드는 `.html` 까지 본다. ⚠️ 치환 스크립트의 **단정이 두 번 틀려 두 번 막혔다** — 대체 URL이 md에 이미 1건 있었고(중복 발견), 참고자료가 11개가 아니라 27개였다.
~~~

### Part 21

~~~text
단정이 없었으면 둘 다 조용히 잘못 썼다)으로 2,286, **중복·겹침 8쌍 해소 가드 순증 18건**(`saa_question_facts_test.dart` 마지막 그룹 — 2026-10-27 검수 보고 `중복·겹침 문항` 절. 신규 25건(쌍 8 + 교체 문항별 정답 불변 8·공식 사실·출처 8 + t4-4-q4 1) − **지운 옛 가드 7건** = 18. 쌍 가드는 "옛 문구 0건"이 아니라 **중복이 사라졌는지**를 본다: 남긴 쪽의 `options[correct]` 에 공통 사실이 있고, 교체한 쪽 **어디에도** 그 문구가 없다. ⚠️ **정답 인덱스는 8건 모두 불변** — 새 문항의 정답을 교체 전과 같은 자리에 두었다(앱이 전 경로 셔플하므로 인덱스는 학습자에게 안 보인다). ⚠️ **3쌍이 `verified:true` 라이브였다**(t1-1-q8 · t1-2-q5 · t3-5-q3, 사용자 승인) — flip이 아니라 본문만 바꾸는 핫픽스이고, 치환 스크립트가 **원본 `verified` 값을 그대로 옮기게** 해 사람이 true를 손으로 쓰지 않았다. ⚠️ **교체는 가드를 지운다** — 사라진 문항을 지키던 레코드가 7건이었다(t3-7-q5 fix 2 · t4-5-q13 fix 2 · t3-6-q15 swap 1 · t4-1-q10 swap 1 + 단독 1). 교체 전 `grep -rn "saa-<qid>"`로 먼저 세지 않으면 전체 테스트에서야 터진다.
~~~

### Part 22

~~~text
⚠️ **t4-1-q10이 지키던 출처 단정은 `saa-t4-4-q4`로 옮겼다** — 같은 두 페이지(`nat-gateway-pricing`·`privatelink/gateway-endpoints`)를 이미 들고 있어 옮길 수 있었고, 그냥 지우면 "게이트웨이 엔드포인트 무료" 회귀 가드가 사라진다. ⚠️ **t3-6-q15의 옛 swap 레코드를 안 지우면 거짓 실패한다** — `drop: 'ElastiCache/latest/dg/WhatIs'` 가 새 출처 `WhatIs.deployment.html` 의 **부분 문자열**이다. ⚠️ **t4-5는 보고 권고와 다르게 처리했다**(사용자 승인) — q5 해설의 backfill 문장은 #264가 공식 문서에 맞춰 넣고 `required` 로 가드까지 걸어 둔 것이라 지우면 가드를 느슨하게 만든다. 그래서 그 문장이 답을 알려 주는 **q13 쪽**을 바꿨다. ⚠️ **`sources` 는 한 줄 압축 형식**(`{ "title": …, "url": … }`)이라 `json.dumps(indent=2)` 로 재현되지 않는다 — 전용 렌더러를 쓰고 **손대지 않은 문항을 바이트 단위로 재현하는 대조군**으로 형식을 먼저 검증했다(8파일 전부 통과). 대조군이 없으면 문항 하나를 바꾸면서 파일 전체 서식이 흔들려 리뷰 불가 diff가 된다. 비자명한 사실 5종: 세션 정책은 역할 정책과의 **교집합**이고 권한을 넓힐 수 없다(인라인 1 + 관리형 ARN 10, 평문 2,048자) · **Transfer Family는 중지해도** 프로토콜별 시간당 요금이 **삭제할 때까지** 이어진다 · RI·SP 할인 공유는 **구매 계정과 수혜 계정 양쪽** 활성화가 필요하고 커밋먼트는 구매 계정에 먼저 적용된다 · ElastiCache 배포 형태는 **서버리스/노드 기반 둘** · Route 53 **IP 기반 라우팅**의 공식 용례가 "특정 ISP를 지정 엔드포인트로".
~~~

### Part 23

~~~text
⚠️ **SAA-C03 공식 시험 가이드 Version 1.1에 Timestream은 0건**(보고 C5 확인 항목) — in-scope Database는 Aurora·Aurora Serverless·DocumentDB·DynamoDB·ElastiCache·Keyspaces·Neptune·QLDB·RDS·Redshift 10종, out-of-scope는 RDS on VMware뿐이다. 다만 두 목록 모두 "non-exhaustive and subject to change"라 **미기재가 범위 밖 판정은 아니다**(대조군: 같은 추출에서 `Aurora` 3건). 가이드 PDF는 FlateDecode라 WebFetch가 못 읽어 zlib으로 직접 풀었다)으로 2,304, **MLA flip 선결 가드 3건**(`mla_questions_test.dart` 마지막 — Model Monitor 상태 문장 1 + t2-3-q16 1 + 출처 교체 2건 1. 2026-10-27 MLA 2차 검수의 잔여를 닫아 11개 드래프트 Task를 flip 가능 상태로 만들었다. ⚠️ **보고 제안 1건은 기각했다** — t2-3-q19의 `DI = 0.5/0.6 = 0.8`을 0.83으로 고치라는 것인데, **공식 Clarify DI 페이지가 그 예를 `.5/.6 = 0.8`로 직접 적고** 문항은 "공식 문서의 예는 … 0.8로 적습니다"라고 정확히 인용하고 있었다. 고치면 인용이 거짓이 된다.
~~~

### Part 24

~~~text
⚠️ **Model Monitor 상태 한 줄은 23문항 중 13문항에만 붙인다** — 문항 JSON 어디에든 "Model Monitor"가 나오는 것은 23건이고(보고의 12는 출발점이지 전수 목록이 아니다), 오답 보기·출처 각주로만 나오는 것에 상태를 달면 **틀린 보기를 설명하는 문장**이 된다. 데이터 캡처(t4-1-q10·q11)는 Model Monitor 없이도 쓰는 독립 기능이라 제외했다. ⚠️ **상태 문구 가드는 서비스 이름까지 봐야 한다** — "신규 고객에게 더 이상 열려 있지 않고"만 보면 Role Manager를 적은 `mla-t4-3-q11`이 걸린다(실제로 걸렸다). ⚠️ **"잠긴 cert" 표본을 또 옮겼다 (SAA → MLA → DEA-C01)** — MLA를 flip 가능하게 만들면 #267에서 MLA로 옮겨 둔 5건이 다시 깨지기 때문이다. `cert_exam_page.dart`의 `_load()`는 잠금 앞 게이트가 `!readiness.ready` 하나뿐이라 verified 0인 DEA도 같은 화면을 렌더한다. ⚠️ **그런데 `LearningContentSection`은 게이팅이 다르다** — `entries.any((e) => e.questionCount > 0)`로 약점 모의고사 줄을 그릴지 정하므로 verified 0인 cert는 줄 자체가 안 그려진다. exam 페이지에서 확인한 것을 이 위젯에 일반화했다가 실패했고, **합성 `ContentEntry`로 바꿔 구조적으로 해소했다** — 이제 그 테스트는 어떤 cert의 flip에도 묶이지 않는다)으로 2,307, **잠긴 cert 표본 구조적 해소 5건**(`content_index.dart`에 테스트 전용 주입구 `debugContentIndexOverride` 신설 + 그 단위 가드 4건, `content_index_test`의 `SOA-C03·DEA-C01: 정책 추가 후에도 현재는 locked` 선언을 **자격증별로 분리**해 +1.
~~~

### Part 25

~~~text
게이트 미달 동작(잠금 화면·"준비 중" 라벨·약점 모의고사 잠금)을 검증하던 테스트가 "지금 잠긴 cert"를 표본으로 써 왔고, 그 표본이 SAA → MLA → DEA로 두 번 이사한 끝에 **옮길 자격증이 남지 않았다**. ⚠️ **양쪽 게이트를 열어 실측했다** — `content_index.dart`의 SOA 20·DEA 17 엔트리 `questionCount`를 임시로 채우고 전체 스위트를 돌리면 해소 전 **10건 레드**(`cert_exam_restore` 3 · `home_sections` 3 · `content_index` 2 · `cert_detail_sections` 1 · `weighted_exam` 1)였고, 해소 후 **3건**만 남는다: SOA·DEA locked 선언 2건(**flip하는 사람이 그 자격증 줄만 지우는 것이 설계다**)과 `questionCount == verified 수` 불변식 1건(**시뮬레이션 산물** — 실제 `flip`은 둘을 함께 갱신한다). ⚠️ **앞 항목의 "합성 `ContentEntry`로 구조적 해소" 서술은 틀렸다** — `LearningContentSection`은 **줄을 그릴지**만 `entries`로 정하고 **잠금 여부는 전역 인덱스**를 읽는 `certExamHasWeightedCapacity(certCode)`가 정하므로, 합성 엔트리만으로는 표본 flip에서 풀리지 않았다(시뮬레이션에서 실제로 레드).
~~~

### Part 26

~~~text
⚠️ **`contentFor`가 유일한 조회 지점**이라 거기 한 곳만 덮어쓰면 `certHasContent`·`certContentSummary`·`certHasVerifiedQuestions`·`examWeightedCapacityStatus`와 그것을 읽는 위젯 전부가 같은 주입 상태를 본다 — 위젯마다 주입구를 뚫지 않아도 된다(`CertExamPage._load()`는 내부에서 부르므로 생성자로는 못 넣는다). ⚠️ 주입은 **자격증별 fallthrough**다(덮어쓰지 않은 cert는 실제 인덱스를 본다). **빈 목록은 `??`에 걸리지 않아** "콘텐츠 없음"도 만들 수 있다. ⚠️ 표본으로는 **실제로 열린** 자격증을 쓴다(CLF·SAA·MLA) — 잠긴 자격증을 쓰면 같은 함정이 반복된다. ⚠️ 각 주입 테스트는 `addTearDown`으로 null 복구 + **주입 직후 `certExamHasWeightedCapacity(...) isFalse` 단정**으로 "주입이 먹었는지"를 먼저 확인한다(안 하면 거짓 통과한다). ⚠️ `@visibleForTesting`은 `package:flutter/foundation.dart`에서 가져왔다 — `package:meta`는 직접 의존이 아니어서 `depend_on_referenced_packages` 경고가 난다)으로 2,312, **출처 URL 전수 실측 가드 24건**(`source_url_retired_test.dart` 신설 — 대조군 1 + 은퇴 URL 22 + 교체 정본 집계 1.
~~~

### Part 27

~~~text
SOA 300 + DEA 256문항의 `sources` **고유 URL 561개를 전수 실측**해 리다이렉트 22건을 찾아 교체했다(문항 42건 + **라이브 학습문서 2편**). 실측·분류·교체 근거의 정본은 `docs/saa-review/2026-10-29-soa-dea-source-url-audit.md`다. ⚠️ **`docs.aws.amazon.com`은 없는 페이지에도 404를 주지 않는다** — 일부러 틀린 슬러그도 `200`이고 그 가이드의 인덱스로 리다이렉트한다(대조군 실측). **판정 신호는 상태 코드가 아니라 `num_redirects`**이고, 인덱스(`…/`)로 보내면 페이지 소멸·다른 `.html`로 보내면 이름 변경이다. 561개 전부 200이었다. ⚠️ **슬러그로 세면 거짓 양성** — 교체 URL이 옛 URL의 부분 문자열인 경우가 있다(`ebs-optimized.html`이 `ebs/latest/userguide/`→`AWSEC2/latest/UserGuide/`, CloudFormation `UserGuide/intrinsic-function-*`→`TemplateReference/*`). 가드는 **전체 URL**로 센다. ⚠️ **`repost.aws`는 기본 curl에 403**(봇 체크)이고 죽은 링크가 아니다 — UA 위조는 분류기가 차단하므로 **내장 브라우저로 5건을 직접 열어** 확인했다. ⚠️ **학습문서에도 있었다** — `.md`를 함께 세어 라이브 `soa-t1-1.md`·`soa-t3-1.md`의 3개소를 찾았다(문항 가드는 md를 보지 않는다.
~~~

### Part 28

~~~text
2026-10-28 `saa-t4-3.md` 재발 방지). 다른 자격증 콘텐츠는 0건. ⚠️ **301 대상이 늘 정답은 아니다** — `AlarmThatSendsEmail.html`은 **네 페이지로 쪼개졌는데** 301은 상위 하나로만 보내서, 8문항을 거기 다 붙이면 "누락 데이터 4가지 옵션"처럼 **그 페이지에 없는 사실을 인용**하게 된다. 사실별로 `alarm-evaluation`·`alarms-and-missing-data`·`alarm-actions`·`CloudWatch_Alarms`로 갈랐다. 301보다 정확한 페이지를 쓴 것이 4건(CFN 롤백은 `stacks.html`이 아니라 `stack-failure-options.html`, 외부 ID는 서드파티 시나리오가 아니라 `confused-deputy.html`). ⚠️ **A6에서 "DX over VPN"을 또 밟을 자리였다** — 제목이 맞아 보이는 `aws-direct-connect-site-to-site-vpn.html`은 **퍼블릭 VIF 위 암호화 DX**이고 문항이 묻는 **장애 우회 백업**이 아니다. 정답은 REL02-BP02의 "cost-effective backup" 문장이다(#266의 `saa-t3-8.md` 5개소와 같은 혼동). ⚠️ **"지웠다"만 보는 가드는 출처 삭제를 통과시킨다** — 교체 정본이 실재하는지 쌍으로 고정한다. ⚠️ **DEA는 22건 중 0건**이고 전부 SOA였다.
~~~

### Part 29

~~~text
교체는 `correct`·`verified`를 바꾸지 않는다(36건 치환, diff 66+/64−, 변경 줄이 전부 title·url·참고자료 항목임을 기계로 확인). 검수자 확인 필요 1건을 보고서 §4에 남겼다 — `soa-t1-1-q11`이 **EventBridge를 "경보 작업 대상"으로 적는데** 공식은 "경보가 EventBridge로 이벤트를 **내보낸다**"이고 실제 작업 목록에는 **Lambda**가 있다(지문 전제 결함, `rewrite` 후보. 드래프트라 라이브 무영향))으로 2,336, **SOA·DEA 전파 가드 44건**(`soa_dea_question_propagation_test.dart` 신설 — 대조군 1 + 사실 규칙 41 + 명칭 규칙 1 + DEA 트립와이어 1. md 가드의 금지 문장과 문항 전수를 대조해 학습문서 정정이 파생 문항에 전파되지 않는 것을 막는다(`saa_question_propagation_test`의 SOA·DEA 판). ⚠️ **첫 실행에서 실제 결함을 찾았다** — 구식 명칭 「적합성 팩」이 `soa-t4-2.md`에서는 공식 v1.1 KO 명칭 「규정 준수 팩」으로 13개소 정정돼 있는데 파생 문항에는 `soa-t4-2.questions.json` 7개소 · `soa-t5-4.questions.json` 1개소가 남아 있었다(그 파일들의 「규정 준수 팩」은 **0개소**였다 — 대조군이 전파 실패를 그대로 보여 준다).
~~~

### Part 30

~~~text
같은 PR에서 8건 치환. ⚠️ **검사 범위가 둘이어야 했다** — SAA 판은 사실 영역(`stem`·`skill`·`options[correct]`·`explanation`·`wrongExplanations`)만 보고 **오답 보기를 제외**한다(일부러 틀린 서술이므로). 그런데 「적합성 팩」 8개소 중 **1개소가 오답 보기, 1개소가 `sources[].title`**이었다 — **오답 보기도 서비스 이름은 바르게 불러야 하므로** 구식·오표기 **명칭**은 문항 **전체**를 보는 별 규칙(`_nameRules`)으로 갈랐다. ⚠️ **DEA에는 md 사실 가드가 없다**(`dea_questions_test`는 구조·밀도 가드다) — 그래서 전파할 금지 문장도 없고 규칙 목록이 SOA 전용인 것은 누락이 아니다. 대신 **트립와이어**를 뒀다: `test/dea_*` 중 `dea_questions_test.dart` 아닌 파일이 생기면 그 테스트가 먼저 깨져 "금지 문장을 이 목록에 옮겨라"라고 알린다. ⚠️ **목록에 넣지 않은 4종**: md 표·코드블록 형식 문자열(문항 JSON에 나타날 수 없다) · `**` 가 든 문장(해설은 평문 렌더다) · 시험 가이드 JSON 동기화 단정(`soa_guide_v11_test`의 `AWS 사용자 알림`은 학습문서 사실이 아니다) · 구조 단정(`</content>`·`"verified": true`). ⚠️ `wrongExplanations`가 틀린 주장을 **인용해 반박**하다 금지 문장과 겹쳐 터지면 항목을 지우지 말고 **반박문이 쓰지 않는 더 좁은 문구로** 바꾼다(SAA 판의 규율을 그대로 쓴다))으로 2,380, **SOA·DEA flip 허용 목록 43건**(`soa_questions_test` 20 + `dea_questions_test` 17 + `flip_allowlist_test` 6 신설.
~~~

### Part 31

~~~text
⚠️ **이것이 없으면 사람의 첫 flip이 반드시 레드로 끝났다** — 두 파일이 전 문항 `verified: false`를 전수 단정했고 둘 다 `CERTS[<cert>].tests`에 들어 있어, `review.mjs flip`이 **문항 파일을 다 쓴 뒤** 그 단정에서 멈춘다(`--force`는 쓰기 **전** 구조 검사만 건너뛴다). MLA가 #246에서 겪은 함정 그대로이고, **착수 노트의 flip 선결 4건 목록에도 없던 것**이다 — `questionCount`만 올리는 시뮬레이션으로는 안 보이고 `verified`를 실제로 바꿔야 드러난다. MLA 해법을 그대로 옮겼다: 목록 **밖** Task는 전 문항 드래프트, 목록 **안** Task는 verified 문항 ≥1. `CERTS`에 `flipAllowlist`를 달아 **`flip`이 목록 추가를 대신 해 준다**(사람의 서명은 명령 실행과 diff). ⚠️ **`verified: true`를 콘텐츠에 쓰지 않고 양쪽 분기를 증명했다** — 판정을 `test/flip_allowlist.dart`의 순수 함수로 빼고 `flip_allowlist_test.dart`가 **합성 입력**으로 네 분기를 짚는다(목록 밖+드래프트=통과 / 목록 밖+verified=실패 / **목록 안+verified=통과** / 목록 안+미flip=실패). AI flip 금지는 예외 없는 규율이라 로컬 실험으로도 쓰지 않았다.
~~~

### Part 32

~~~text
⚠️ **세 번째 단정이 더 있었다** — `soa_v11_topics_test`의 `"verified": true` 0건 단정은 `cert.tests`에 **없어서 flip은 통과하지만 전체 스위트가 깨진다**. 그 테스트의 본래 목적(본문 정정이 문항으로 번지는지)은 #281의 전파 가드가 문구 단위로 보므로 "파일이 사라지지 않았다"로 좁혔다. ⚠️ `review.test.mjs`의 허용 목록 스타일 검사도 **MLA 하나만 보고 있었다** — `flipAllowlist` 보유 전 자격증을 돌게 바꿨다(3종 이상 단정). ⚠️ Dart의 null-aware 맵 요소는 **키가 아니라 값**에 `?`를 붙인다(`'k': ?v`) — 키에 붙였다가 `invalid_null_aware_operator` 경고가 났다)으로 2,423, **갭 배치 B11 가드 43건**(`saa_gaps_b11_test.dart` 신설 — 갭 노트 `[누락]`·`[부분]` **134행 배정의 마지막 배치**이고, `saa-t1-1`·`saa-t1-4`·`saa-t2-5` 8행 + B3에서 넘어온 잔여 2건을 저작했다. ⚠️ **공식 문서 실측이 조사 노트를 네 번 이겼다** — **역할 체이닝 1시간 상한은 콘솔에도 적용된다**(`1-1.md` F-08은 출처가 SDK 문서라 "CLI/API"로만 적었다. 콘솔에서 **사용자 → 역할** 전환의 "최대 세션과 남은 시간 중 짧은 쪽"은 **다른 사실**이라 섞으면 안 된다) · **ARC 공식 기능은 5종**(F-17에 `readiness check`가 없었다)이고 **요금은 what-is 페이지에 0건**이라 `compare-capabilities`가 정본 · **Shield Advanced "1년 약정"은 FAQ 전문에 없어 쓰지 않았다**(V-90 신설) · **Detective의 EKS 감사 로그도 공식 소개 페이지에 없다**(Security Lake 지원 목록에만, V-91 신설).
~~~

### Part 33

~~~text
⚠️ **쓰지 않은 세 항목을 금지 가드로 걸지 않았다** — 근거가 뒤에 확인되면 막히고 "확인되지 않았다"는 **옳은 문장**이 걸린다(맵 §4 가드 설계 교훈 1~5). ⚠️ **출처 URL 24개 전수 실측에서 3건이 리다이렉트**였다 — `id_roles_create_for-user_externalid`(이름 변경) · `declarative_policies`(**소멸**, 정본 `orgs_manage_policies_declarative`) · `detective/latest/adminguide`(**가이드 이름 변경**). 죽은 세 슬러그를 0건으로 고정하는 회귀 가드를 함께 넣었다. ⚠️ **`content_enrichment_test`가 `###` 서브섹션마다 `> 🧠 원리:` 블록을 요구한다** — 새 절을 추가하면 **그 가드가 먼저 깨진다**(t1-4 §7·§8, t2-5 §8에서 2건 레드). 절 번호를 **기존 뒤에 이어 붙여** 앵커와 문항 `section` 참조를 보존했다. ⚠️ 금지 주장 × SAA 문항 24파일 전수 대조는 **0건**이라 전파 규칙에 선제 등재하지 않았다(맵 §5))으로 2,466, **2026-09-22 리뷰 디자인 결정 5건 가드 102건**(UX-1 그리드 접이식 8 + UX-2 상시 제출·점프 14 + UX-5 결과 필터 11 + UX-4 이어서 풀기 17(데이터 10 + 카드·배선 7) + M-6 대비 52. ⚠️ **대비 수치를 문서에 적는 것으로는 회귀를 못 막는다** — `theme_contrast_test.dart`가 WCAG 상대 휘도를 Dart로 직접 계산해 라이트·다크 21쌍씩 AA를 단정하고, **정정 전 값 2.98/3.49/3.83을 대조군으로 고정**해 가드 민감도까지 본다.
~~~

### Part 34

~~~text
⚠️ **리뷰 부록 A가 빠뜨린 조합이 있었다** — `accent/surface2` 4.21로, surface2 패널 7곳이 accent 텍스트였다(기존 `accentStrong`으로 이전, 브랜드 액센트 값은 불변). ⚠️ **`labelSmall` 기본색이 `textFaint`였다**(12px 텍스트 전부가 AA 미달을 상속) — 호출부를 세는 것만으로는 범위가 안 잡힌다. ⚠️ **`find.byType(InkWell).first`로 "첫 선택지"를 집던 테스트 3건이 깨졌다** — 러너에 컨트롤이 하나 늘자 그 탭이 제출로 갔다(`exam_page_snapshot_test`, `OptionTile`로 정정). ⚠️ **`dart format`은 돌리지 않는다** — 레포가 format 게이트를 쓰지 않아 한 파일만 돌려도 서식 churn 87줄이 끼어 리뷰 불가 diff가 된다. ⚠️ **`cert_detail_sections_test`의 "페이지 전체는 SelectionArea+비동기로 위젯 테스트 렌더 불가" 주석은 낡았다** — `ThemeScope`로 감싸면 `HomePage`·`CertDetailPage` 둘 다 직접 렌더된다(실측))으로 2,568, **accent-on-surface2 구조적 감사 15건**(`contrast_scan.dart` 신설(헬퍼) + `accent_on_surface2_test.dart` — 대조군 7 + 실제 표면 스캔 8.
~~~

### Part 35

~~~text
⚠️ **중첩은 grep으로 판정할 수 없다** — "이 accent 텍스트가 어느 배경 위인가"는 소스에 없어서 M-6 1차가 surface2 패널 29곳 중 7곳만 확인하고 멈췄다. 렌더된 트리에서 `RichText`의 **해결된 색**을 읽고 조상에서 **가장 가까운 불투명 배경**을 찾아 짝짓는 스캐너로 닫았다(바깥 surface2·안쪽 surface면 안쪽이 배경이다). 결과 **실제 위반 0건** — 1차 수정이 충분했음을 처음으로 증거로 확인했다. ⚠️ **`Icon`은 `RichText`로 렌더되고 글리프가 스팬 텍스트로 들어온다** — 안 걸러내면 아이콘 색이 전부 "텍스트"로 잡힌다(대조군이 실제로 잡아냈다). 폰트 이름과 유니코드 사용자 영역(PUA)을 **양쪽으로** 본다. ⚠️ **`HomePage.backend`가 due 배너에 연결돼 있지 않았다** — UX-4에서 resume 조회에만 넘겨, 테스트가 심은 일정을 배너가 못 봐서 "배너가 그려졌는가" 전제가 **거짓 통과**했다. 세 스토어에 주입구를 넘겨 해소(앱 동작 불변). ⚠️ 스캔하지 않은 패널은 **"안 봤다"가 아니라 소스로 확인했다는 기록**을 테스트 주석에 남긴다(트랜스포트 바·마크다운 코드블록 등 — accent가 아이콘·콜아웃뿐))으로 2,583, **EventBridge ≠ 경보 작업 정정 가드 15건**(`soa_facts_test.dart` F-8 4건 + `soa_question_facts_test.dart` 신설 9건 + `soa_dea_question_propagation_test.dart` `_factRules` 2건)으로 2,598, **DVA-C03 도메인 1 배치 15건**(`dva_doc_format_test.dart` 신설 12건 = 3편 × 4 + `all_content_parse_test`가 디렉터리를 순회해 자동으로 늘어난 3건)으로 **2,613**.
~~~

### Part 36

~~~text
⚠️ **새 자격증의 첫 배치는 포맷 가드를 직접 만들어야 한다** — `content_enrichment_test`는 **명시 허용 목록**(clf 19 · saa 24 · soa 20)이라 신규 자격증을 강제하지 않고, MLA·DEA도 각자 가드를 따로 뒀다. DVA 판은 MLA 판 세 줄(학습 목표 ≤8 · 「시험 직전 요약」 절 · 자가 점검 접이식 정답)에 **`domainName` 단정 하나를 더했다** — 공식 한국어 가이드가 도메인 1을 **한 페이지 안에서 두 가지로** 적어(Topics·도메인 페이지 H1은 "AWS 서비스를 **통한** 개발", 「내용 개요」는 "**사용한** 개발") 선언이 없으면 12편에 두 표기가 섞인다. 판정은 `docs/content-research/DVA-C03/98-authoring-decisions.md` D-01이고 규칙은 **"이름은 도메인 페이지 H1, 비중은 「내용 개요」"**다(C02 가이드에도 같은 분기가 있고 레포 `DVA-C02.json`이 이미 "통한"을 쓴다). ⚠️ **목록은 배치마다 늘린다** — 문항 가드 `dva_questions_test.dart`가 생기면 **두 파일의 목록을 모두** 늘려야 한다. **DVA-C03 도메인 2 배치 15건**(`dvaTaskIds`에 3편 추가 = 가드 12 + 파서 자동 3)으로 2,628, **도메인 3 배치 15건**으로 2,643, **도메인 4 배치 15건**으로 2,658, **2026-09-22 리뷰 후순위 7건 가드 21건**으로 **2,679**(m-1 noopener 2 + m-4 엔진 실패 안내 3 + m-5 theme-color 2 → `web_hardening_test.dart` 신설 7 · m-3 동기 실패 표시 2(`sync_entry_status_test.dart` 신설) · **M-4 공용 뱅크 로더 5**(`question_banks_test.dart` 신설 — 순서·미요청·동시성·격리·**드리프트 가드**) · m-2 시계 분리 4(`exam_clock_test.dart` 신설) · M-7 semantics 3(`exam_a11y_semantics_test.dart` 신설).
~~~

### Part 37

~~~text
⚠️ **웹 전용 코드는 런타임으로 검증할 수 없다** — 조건부 import가 VM 테스트에서 no-op 스텁을 고르고 `web/index.html`은 빌드 시점에만 읽히므로 **소스 문자열 가드 + 대조군**으로 고정한다. ⚠️ **리빌드 횟수도 테스트 API로 셀 수 없다** — 동작은 위젯 테스트, "매초 리빌드 범위가 시계뿐"은 소스 가드(`Timer.periodic`·`_remainingSec`·`_mmss`가 `exam_view.dart`에 없다)로 갈랐다. ⚠️ **`ensureSemantics()` 핸들은 테스트 본문에서 dispose**해야 하고(`addTearDown`은 종료 검증보다 늦다), **`getSemantics(find.byType(...))`는 조상 노드를 집는다**(semantics 노드가 위젯 안쪽이면 텍스트를 앵커로 쓴다) — 둘 다 실측으로 배웠다), **M-8 해소 가드 6건**으로 **2,685**(watch 재구독 3 — `sync_watch_retry_test.dart` 신설: 재구독·status error·로그아웃 시 타이머 취소 + 유휴 백오프 3 — `sync_idle_backoff_test.dart` 신설: 무변경 틱 2배·**상한 5분에서 멈추고 폴링 계속**·변경 뒤 복귀. ⚠️ **`reconcileAll`이 `Future<bool>`로 바뀌었다** — 그 회차에 쓴 것이 있었는지를 돌려주고, 클라우드 쓰기는 `_putDoc`·`_dropDoc` 래퍼로 모아 센다(`_cloud.setDoc`를 직접 부르면 그 회차가 "무변경"으로 보여 백오프가 잘못 늘어난다).
~~~

### Part 38

~~~text
⚠️ **리뷰가 제안한 로컬 dirty 플래그는 이 레포에서 성립하지 않는다** — 스토어마다 `defaultBackend()`로 백엔드 인스턴스를 따로 만들어 쓰기 통지가 한 곳에 모이지 않는다. ⚠️ **fakeAsync에서 "상한 − 1초"를 임의 시점에 재면 틱의 위상을 모른다**(16 vs 15로 실패했다) — 틱이 막 지난 지점으로 위상을 맞춘 뒤 **연속 두 틱 간격**을 본다), **`PlanCheckStore` 제거로 순감 1건**(신규 2 − 지운 `plan_check_store_test.dart` 3)으로 **2,684** — ⚠️ **기준선이 내려가는 두 번째 경우다**(앞은 시험 세션 스냅샷의 구경로 5건). 죽은 스토어였고(`lib`에서 `set(`을 부르는 곳도 읽는 화면도 없었다) 레거시 키는 `study_reset.dart`의 **`kLegacyPlanChecksKey` + `_clearLegacyPlanChecks`**가 통째로 지운다(자격증 단위로 가르지 않는다 — 읽는 곳이 없어 가를 이유가 없다). ⚠️ **되살림 방지 가드는 `PlanCheckStore(`(생성자 호출)로 센다** — 제거 경위를 남긴 주석이 그 이름을 인용하고 있어 이름만 세면 자기 주석에 걸린다(실제로 걸렸다)) — 이로써 DVA-C03 공식 Task 12개 전부 저작됐고, 배치당 증가가 **편수 × 5**로 고정이다(포맷 4 + 파서 1. 네 배치 연속 성립).
~~~

### Part 39

~~~text
⚠️ **DVA는 문항 가드가 아직 없어 `dva_doc_format_test.dart` 한 파일만 늘린다**(MLA처럼 두 파일을 함께 늘려야 하는 함정은 `dva_questions_test.dart`가 생기는 12월 전환 PR부터 적용된다). ⚠️ **전파 가드는 규칙 하나가 테스트 하나다** — `_factRules`·`_nameRules`에 줄을 더하면 그만큼 기준선이 오른다(44 → 46). ⚠️ **`soa_v11_topics_test`의 `lastVerified` 단정이 날짜 하나를 리터럴로 묶고 있었다** — 10개 문서를 한 날짜로 박아 두면 그 뒤의 정당한 사실 정정이 그 단정을 깨뜨리므로 **문서별 기대값 맵**으로 바꿨다(`soa_facts_test`와 같은 방식). 같은 파일 뒤쪽에 `changed`를 도는 루프가 **하나 더** 있어 List → Map 전환 시 `.keys`로 함께 고쳐야 한다. **AIF-C01 도메인 1 배치 16건**(`aif_doc_format_test.dart` 신설 13 = 3편 × 4 + 중복 금지 1 + `all_content_parse_test` 자동 3)으로 **2,700** — ⚠️ **새 자격증의 첫 배치는 포맷 가드를 직접 만든다**(`content_enrichment_test`는 clf·saa·soa 명시 허용 목록이라 신규 자격증을 강제하지 않는다. MLA·DVA도 각자 뒀다). AIF 판은 DVA 판 네 줄에 **「시험 형식」 절 중복 금지 1건**을 더했다 — 공식 문항 유형이 **선다형·복수 응답형·순서 배열·매칭형 4종**인데 이 레포 스키마는 단일 정답 4지선다라, 유형 설명을 **`aif-t1-1`에만** 두고 14편에 번지지 않게 가드로 묶었다(저작 결정 D-05).
~~~

### Part 40

~~~text
⚠️ **AIF는 도메인이 5개다**(SOA와 같다) — 가드의 `domainNames` 표를 4개로 줄이면 도메인 5 문서가 조용히 비켜 가고, readiness 정책도 5키여야 한다. ⚠️ **문항 파일이 없어도 `content_index` 등재는 안전하다**: `questionCount: 0`이면 `hasQuestions`가 false라 로더가 긁지 않고, `content_index_test`의 "questionCount == JSON verified 수" 불변식이 **`existsSync`로 먼저 처리**해 0 == 0으로 통과하며, `section_anchor_link_test`는 **CLF-C02만** 순회한다. ⚠️ **배치당 증가는 DVA의 「편수 × 5」가 아니다** — 가드 파일을 신설하는 첫 배치만 `편수 × 4 + 1 + 편수`이고, 다음 배치부터는 `aifTaskIds`에 추가하는 것뿐이라 **편수 × 5**가 된다. **AIF-C01 도메인 2 배치 15건**(가드 3편 × 4 = 12 + 파서 자동 3)으로 **2,715** — 예고대로 **편수 × 5**가 성립했다(「시험 형식 중복 금지」는 집계형 1건이라 편수와 무관하게 고정이고, `content_index` 등재는 테스트를 늘리지 않는다 — 등재 전후 둘 다 2,715로 실측). ⚠️ **이 배치는 조사 노트를 Task별로 지정해 위임했고 그것이 효과를 냈다** — 세 에이전트가 노트의 URL을 직접 열어 재확인하면서 **노트가 놓친 서열**(공식이 「응답 품질」을 "가장 본질적인 기준"으로 격상)과 **더 좁은 정본**(`what-is/ai-hallucinations`)을 찾아 왔고, 한 에이전트는 **AgentCore 구성요소를 9개까지만 읽혀 수를 적지 않고 "등"으로 닫았다**(컨트롤러가 표 끝까지 확인해 **13개**가 맞음을 확정 — 모르는 것을 단정하지 않은 올바른 처리다).
~~~

### Part 41

~~~text
⚠️ **공식 「생성형 AI 수명 주기」 페이지가 "seven key phases"라면서 여섯 개만 센다**(소절 제목도 여섯). 게다가 목표 2.1.3이 드는 7개 낱말은 그 6단계와 **다른 분해**라, 둘을 섞어 "공식 N단계"를 만들면 둘 다 틀린다 — **단계 수를 단정하지 않는다**(99-gaps G-17). ⚠️ **없는 슬러그에 404를 주지 않는 함정이 Bedrock 가이드 밖에서도 재현됐다**(`prescriptive-guidance/…/choosing-models.html` → 가이드 인덱스). **AIF-C01 도메인 3 배치 20건**(가드 4편 × 4 = 16 + 파서 자동 4)으로 **2,735** — 도메인 3은 Task가 **4개**여서 한 배치가 4편이다(다른 도메인은 3·2·2). ⚠️ **네 편을 병렬로 쓰면 서로 어긋난 서술이 같은 PR에 들어온다** — 실제로 두 건을 머지 전에 잡았다: ① `t3-1`은 공식 추론 설정 페이지를 읽고 **사용자 지정 모델 경로를 둘**로 썼는데 `t3-3`은 PT 페이지의 옛 문장을 받아 **"PT 없이는 쓸 수 없다"**를 세 곳에 적었다(t3-3을 고쳤다 — 99-gaps **G-19**) ② **「계속 사전 훈련」 ↔ 「지속적인 사전 훈련」** 표기가 갈려 공식 가이드 표기(**지속적인**)로 7곳을 통일했다(**이미 머지된 `aif-t2-1`까지** 고쳤다). ⚠️ **치환 단정이 수를 바로잡았다** — `grep -n`은 4곳으로 보였는데 실제는 **5건**이었다(한 줄에 두 번).
~~~

### Part 42

~~~text
⚠️ **한국어 가이드와 영문 가이드가 다른 자리를 처음 찾았다** — 목표 3.2.1의 예시에 한국어는 **「모델 잠재 공간」**이 있는데 **영문에는 없다**(둘 다 실측). 게다가 docs에 그 용어 정의 페이지가 없어 **문항 근거로 쓰지 않는다**(G-18). **다음 배치부터 영문 판도 함께 본다**(도메인 4·5 배치에서 도메인 1·2까지 대조해 **G-21을 닫았다** — 아래). ⚠️ **조사 노트 두 항목을 공식 실측이 뒤집어 노트를 정정했다** — 「PT 필수」(위)와 **「작업 완료율」 근거 없음**(실제로는 `AGENTREL02-BP03`이 수집 지표로 `task completion rate`를 직접 들고 AgentCore Evaluations가 목표 달성 정확도를 계산한다 — **검색 범위 문제였다**). **AIF-C01 도메인 4·5 배치 20건**(가드 4편 × 4 = 16 + 파서 자동 4)으로 **2,755** — 이로써 **AIF-C01 공식 Task 14개 전부 저작**됐고 「편수 × 5」가 **다섯 배치 연속** 성립했다. ⚠️ **분량이 네 편 모두 지시를 넘었다**(66~99KB, 기존 10편은 28~58KB) — **사용자 판정으로 압축하지 않고 출고**했다. 도메인 4·5는 Task가 2개씩이라 한 편이 목표 3~7개를 덮는다. ⚠️ **병렬 저작 교차 대조가 또 한 건을 잡았다** — 신규 3편이 **책임 있는 AI 「차원」이 공식에서 8과 10으로 갈린다**고 적었는데(Responsible AI Lens 10 / AWS 책임 있는 AI 페이지·Generative AI 렌즈 8) **이미 라이브인 `aif-t2-3`만 「여덟 차원으로 정의합니다」로 단정**하고 있어 분기 명시로 고쳤다(99-gaps **G-22**).
~~~

### Part 43

~~~text
⚠️ **출처 URL 전수 실측이 필요하다는 것이 두 번 증명됐다** — `source_url_retired_test`가 **은퇴 URL `evaluate-config-rules.html`을 잡아 레드**로 끝났고(#285가 SOA에서 고친 **바로 그 슬러그**), 이어서 신규 4편의 **고유 URL 111개를 `num_redirects`로 전수 재자** `object-lock-overview.html`이 `object-lock.html#object-lock-overview`로 **병합**된 것이 하나 더 나왔다. **가드는 이미 아는 은퇴 URL만 안다 — 신규 콘텐츠의 출처는 직접 재야 한다**(대조군: 일부러 틀린 슬러그도 `redirects=1`). ⚠️ **공식 내부가 어긋나는 자리가 이 배치에서 다섯 건** 나왔다(차원 8/10 · Guardrails 유해 범주 5/6 · Audit Manager 매핑 표 ↔ Config 템플릿 이름 · AgentCore 정책 언어 Cedar/Dogwood · 설명 가능성 정의) — 전부 **더 구체적인 쪽을 정본**으로 처리하고 99-gaps **G-22~G-29**에 남겼다. ⚠️ **`AWS Audit Manager`가 유지 관리 모드다**(2026-04-30부터 신규 계정에서 설정 불가) — D-07의 **네 번째 닫힌 서비스**이고 **공식 범위 목록 양쪽에 없이 레포 JSON에만** 있다. ⚠️ **공식 문서가 아직 닫힌 서비스를 권하는 자리가 네 곳**이다(ML 렌즈 `MLPERF06-BP02`의 9단계 중 4단계 · `RAIMON01-BP02` · `what-is/ai-bias`가 SageMaker Clarify를 처방) — **게시일이 최신이어도 서비스 상태는 따로 확인해야 한다.** **AIF-C01 Phase 3 선결 가드 5건**(`aif_questions_test.dart` 신설 4 + `mock_exam_test` AIF 배분 1)으로 **2,760** — 문항을 쓰기 **전에** 게이트 인프라를 세웠다(readiness 정책 5키 · `review.mjs` `CERTS.aif` · 문항 가드와 flip 허용 목록).
~~~

### Part 44

~~~text
⚠️ **선결 함정이 착수 노트 목록보다 둘 더 있었다** — ① `review.test.mjs`의 하드코딩 `['clf','dea','mla','saa','soa']` 단정(CI가 node 단계를 Flutter 앞에 둬서 **1초 만에** 레드가 난다) ② **같은 파일의 「등록된 자격증은 문항 파일이 있어야 한다」 단정** — 저작 전 등록이 전제에 없었다. 그 단정의 본래 목적은 per-file 루프의 공허함 방지였으므로 **`preAuthoring` 명시 집합으로 갈라 양쪽을 단정**하고(목록에 있으면 0개, 없으면 1개 이상 — 문항이 들어오면 목록에서 지워야 하고 안 지우면 테스트가 알려 준다) 루프 끝에 `totalBanks > 0`을 더해 공허함을 막았다. ⚠️ **대조군이 내 실수를 잡았다** — `exam_guides/*.json`의 `task['no']`는 **이미 `'1.1'`로 도메인을 포함**하는데 앞에 `domain['no']`를 또 붙여 `1.1.1.1`을 만들고 있었다. 「공식 목표 번호 69개가 유도된다」는 단정이 없었으면 `skill` 가드가 **전 문항을 거짓으로 거부**했을 것이다. **가드를 쓸 때 그 입력이 실제로 만들어지는지 먼저 단정한다.** ⚠️ **문항 0개에서 공허하지 않은 가드는 「저작된 Task 선언 ↔ 디스크 일치」로 만든다** — `dea_questions_test`는 `deaTaskIds` 전수를 돌며 `existsSync` 를 단정해 문항이 이미 다 들어온 자격증에만 맞고, AIF에 그대로 쓰면 **14건 레드**다.
~~~

### Part 45

~~~text
선언이 비어 있어도 단정은 비어 있지 않다(문항을 넣고 선언을 빠뜨리면 레드, 선언만 하고 파일을 안 넣어도 레드). ⚠️ **AIF 가이드 JSON의 구조 필드는 공식과 일치해 readiness 정책을 지금 넣어도 안전하다** — `scored 50 + unscored 15 = 65` · 비중 `{1:20, 2:24, 3:28, 4:14, 5:14}` 합 100 · Task 3·3·4·2·2(실측). 공식과 다른 17건은 **목표 본문**이고 동기화 테스트가 읽는 필드가 아니다 — **본문 교체(97 §5)를 기다릴 필요가 없다.** ⚠️ **AIF 65문항 배분은 13·16·18·9·9**다(floor 합이 64라 최대 잔여 한 자리가 **도메인 2**로 간다). AIF는 **SOA에 이어 두 번째 5도메인 자격증**이라 `CERTS.aif.domains = 5`다. **AIF 가이드 v1.1 동기화 가드 49건**(`aif_guide_v11_test.dart` 신설 — 메타 1 + 목표 69개 유도 대조군 1 + 구조 5(도메인·비중·Task 수 / 도메인 이름 / overview / **Task 제목 14 전수** / skills 빈 배열) + 목표 전문 19 + 교체 대상 수 대조군 1 + 금지 문구 18 + 부분 문자열 대조군·단독 4)으로 **2,809**. ⚠️ **97의 「일치 52 · 불일치 17」은 공백을 제거한 대조였다 — 바이트로 세면 19다.** `2.1.6`·`2.2.1`이 **기계번역 띄어쓰기 잔재만** 달랐다(`개념 (예:` · `프로토콜 (MCP)` · `능력) 을`).
~~~

### Part 46

~~~text
교체는 공식 전문을 그대로 넣는 것이므로 바이트 기준이 맞고, 그 잔재 패턴(` (` · `) 을` · `) 를` · `) 이` · `) 에` · 연속 공백)은 **공식 전사 83건에서 0건**이라 금지 가드로 걸 수 있었다. ⚠️ **`Amazon Q`와 `AgentCore ID`는 공식 문구의 접두사다** — `Amazon Quick`·`AgentCore Identity`를 `contains`로 세면 **교체한 공식 문구가 스스로 가드에 걸린다**(음성 전방탐색으로 가르고, 그 가름이 되는지 대조군으로 먼저 단정한다). ⚠️ **`exam_guides/AIF-C01.json`은 한 줄 compact JSON이다**(SAA-C03.json도 그렇다. SOA·DEA·MLA·CLF는 2칸 들여쓰기 다중 행) — diff가 `+1/−1`로만 보여 눈으로 검증되지 않으므로 **① 직렬화 왕복이 원본을 바이트 단위로 재현 ② 바뀐 경로가 정확히 목표 19 + 제목 1 + 메타 3키 ③ 금지·필수 문구 양방향**을 기계로 단정했다. **서식 변환은 하지 않는다**(format 게이트가 없어 churn이 리뷰 불가 diff를 만든다). ⚠️ **Task 제목 전수 대조는 이번이 처음이고 차이는 `2.1`의 마침표 하나였다**(공식은 서술형 종결이라 마침표가 있고 나머지 13개는 명사형이라 없다 — 97은 목표 본문만 봤다). 이로써 **97 §5의 6항목이 전부 닫혔다**(`durationMinutes: 90`은 **확정** — 가이드 본문에 없고 인증 페이지가 근거다 / `skills: []`는 **유지** — SOA가 반대로 `knowledge: []`를 비워 두므로 빈 배열이 관례다).
~~~

### Part 47

~~~text
**AIF-C01 도메인 1 문항 배치 20건**(`aif_questions_test.dart`의 `authoredTaskIds`에 3 Task 추가 → Task별 가드 4 × 3 = 12 + `aif_facts_test.dart` 신설 8(대조군 1 + Autopilot 출처 3 + 과금 3 + t1-2 출처 1))으로 **2,829**. ⚠️ **문항 배치는 가드 세 곳을 함께 본다** — `authoredTaskIds` · `aifTaskIds`(이미 14개라 무변경) · `review.test.mjs`의 **`preAuthoring`에서 `aif` 제거**(설계대로 안 지우면 node 단계가 1초 만에 레드다). ⚠️ **위임 지시문의 `curl` 명령이 틀렸다** — `-L`이 없으면 curl이 리다이렉트를 따라가지 않아 **`num_redirects`가 항상 0**이다(대조군: 틀린 슬러그가 `-L` 없이 `302 redirects=0` / `-L`로 `200 redirects=1`). **`num_redirects`로 판정하려면 `-sL`이 필수**이고, `-L` 없이 쓸 때의 신호는 상태 코드다 — 메모리·CLAUDE.md의 「판정 신호는 상태 코드가 아니라 `num_redirects`」에는 **`-L` 전제가 붙는다**(99-gaps G-30). 세 에이전트가 각자 이 결함을 찾아 재측정했지만 **컨트롤러가 고유 43개를 전부 다시 쟀다**(전부 200 · 0).
~~~

### Part 48

~~~text
⚠️ **`String.length`는 문자 수이고 바이트 수가 아니다** — 한국어 md는 글자당 3바이트라 `t1-1`이 14,802자 / 27,883바이트다. 바이트 수로 대조군 임계를 잡아 멀쩡한 문서가 "너무 짧다"로 걸렸다. ⚠️ **에이전트 보고 1건은 거짓이었다** — "md의 `o = 3*i + 4` 예시가 공식 페이지에 없다"고 왔지만 실측하면 그대로 있다(본문 추출이 놓쳤다). **보고된 「없음」은 「못 찾음」일 수 있으니 대조군 없이 지우지 않는다.** ⚠️ **md 선결 2건을 같은 PR에서 고쳤다**(루브릭 T6) — 결정 가이드 2026-07-23 갱신으로 **SageMaker AI도 서버리스 커스터마이징은 토큰당 과금**(G-31) · Autopilot 기본 지표의 정본은 개발자 안내서가 아니라 **API 참조 `AutoMLJobObjective`**(G-32, `autopilot-metrics.html`은 죽은 슬러그다). **AIF-C01 도메인 2 문항 배치 16건**(문항 가드 4 × 3 Task = 12 + `aif_facts_test.dart`에 PT 정정 가드 4)으로 **2,845**. ⚠️⚠️ **G-19의 「사용자 지정 모델은 PT 필수」 오류가 라이브 `aif-t2-3.md`에 다섯 자리 남아 있었다**(공식은 **프로비저닝 처리량 구매**와 **온디맨드 추론용 배포** 둘을 적는다 — "you don't need to set up provisioned compute resources").
~~~

### Part 49

~~~text
**저작 에이전트는 네 자리로 보고했고 `grep` 전수로 세니 다섯이었다**(용어 표의 "필수입니다"를 놓쳤다) — **보고의 개수를 믿지 않는다.** 조사 노트 `96` §3에도 한 줄 남아 함께 고쳤다(99-gaps G-37 — **정정은 md와 노트 양쪽에 한다**). ⚠️ **측정 신호가 도메인마다 다르다** — `docs.aws.amazon.com`은 없는 슬러그에 `200 redirects=1`을 주지만 **`aws.amazon.com`은 진짜 `404`**다. 그래서 전자는 `redirects`로, 후자는 상태 코드로 판정하고 **대조군을 도메인별로 하나씩** 넣는다(G-38). ⚠️ **은퇴 URL 1건을 미리 잡았다** — `bedrock/latest/userguide/model-evaluation.html`은 `redirects=1`이고 정본은 `evaluation.html`이다. **도메인 3 `aif-t3-4`(성능 평가) 배치에서 옛 슬러그를 쓰면 출처가 엉뚱한 페이지를 가리킨다**(G-39, 레포에 현재 0건). ⚠️ **`what-is-bedrock.html`이 Quickstart 페이지로 재구성돼** md가 귀속시킨 「단일 API」·「서버리스」 두 표현이 사라졌다 — **두 방법 + 대조군으로 확인**했고 정본은 결정 가이드 둘이다(G-40). ⚠️ **「없다」 보고가 낱말 차이였던 사례**도 나왔다(`attenuation` 0건이지만 같은 사실이 `decays`로 실재) — **「없다」를 말할 때는 추출 둘 · 대조군 · 다른 표현까지 본다**(G-42).
~~~

### Part 50

~~~text
**AIF-C01 도메인 3 문항 배치 23건**(문항 가드 4 × 4 Task = 16 + 사실 가드 7 — 전역 PT 금지·표기 2 + 도메인 3 정정 5)으로 **2,868**. ⚠️⚠️ **한 파일에서 오류를 찾으면 그 문구로 레포 전역을 쓸고 가드도 전역으로 건다** — 도메인 2에서 고친 「PT 필수」가 `aif-t2-1.md`에 한 줄 더 있었고(에이전트 보고에 없던 자리, 전역 `grep`으로 발견) 그래서 가드를 **aif 14편 전수 집계형**으로 바꿨다. **같은 판정이 G-19 → G-37 → 이 배치까지 세 번 새어 나온 이유는 공식 자신이 두 가지로 적기 때문이다**(`hp-custom-models.html`은 아직 「PT 필수」, `model-customization-use.html`은 경로 둘 — G-46). ⚠️⚠️ **대조군이 판정을 바꾼 사례** — `AWS CAF for AI` 가이드가 통째로 은퇴했는데(모든 슬러그가 ML 렌즈 인덱스로) **일부러 틀린 슬러그도 같은 곳으로 가므로 「이름 변경」이 아니라 「가이드 소멸」**이다(대조군이 없으면 리다이렉트 도착지로 교체하는 잘못을 저지른다). 리다이렉트 도착지에 인용 문장이 없어 **URL 교체로 닫히지 않는다** — 참고자료에 은퇴 사실·살아 있는 인접 출처를 적고 §5 재소싱을 후속 과제로 남겼다(G-43). ⚠️ **AgentCore 내장 평가자의 「13개」와 ID 이름이 공식에서 사라져** `aif-t3-4.md`의 표를 **현행 세 축**(목표 달성 정확성·호출한 도구의 정확성·사용자 지정 지표)으로 바꿨다 — 개요 페이지가 1,521자 소개 문서로 재구성됐고 남은 예시 ID는 `Builtin.Helpfulness` 하나다(G-44).
~~~

### Part 51

~~~text
⚠️ **`custom-models.html` 재구성으로 지속적인 사전 훈련이 그 페이지에서 빠지고** 사용자 가이드의 CPT·미세 조정 전용 슬러그 **8종이 죽었다** — CPT 정본은 콘솔 도움말과 boto3 `customizationType` 유효값이다(G-45). ⚠️ **G-39의 은퇴 URL 예고가 맞았다** — `aif-t3-4`가 평가 페이지를 가장 많이 인용하는 Task인데 **`model-evaluation.html` 0건**이고 정본 `evaluation.html`만 썼다(가드로 고정). **AIF-C01 도메인 4·5 문항 배치 27건**(문항 가드 4 × 4 Task = 16 + `aif_facts_test.dart` 11 — 대조군 확장 0 + md 정정 8 + **보존 가드 2** + 전파 1)으로 **2,895** — 이로써 **AIF-C01 공식 Task 14개 전부 문항 저작**이고 누계 210문항이 전부 드래프트다. ⚠️⚠️ **「없다」 규율 3부를 다 해도 「표 구조로 표현된 사실」은 못 잡는다** — 이 배치에서 에이전트의 「공식에 없다」 보고가 **네 건 중 두 건 거짓**이었고 둘 다 규율을 지킨 뒤의 오판이었다. ① `glue-data-quality.html`의 "실패 레코드 식별은 ETL 쪽만"은 산문에 없고 **Data Catalog 열·ETL 열을 가진 비교 표**에 `Not supported / Supported`로 있다(컨트롤러가 `records that failed` 1건을 셌다) ② "미지정 시 Classic"의 근거는 에이전트가 **찾아본 바로 그 페이지**에 `If you don't specify a tier, your guardrail uses Classic tier.`로 글자 그대로 있다(탐침이 `If you do not`·`defaults to`였다).
~~~

### Part 52

~~~text
**그래서 md가 영문을 직접 인용하고 있으면 그 인용문으로 먼저 검색하고, 둘 다 「금지 가드」가 아니라 「보존 가드」로 고정했다** — 앞으로의 거짓 「없다」가 **참인 문장을 지우는 것**을 막는 쪽이다(이 레포에서 처음 쓰는 가드 종류다). ⚠️⚠️ **`docs.aws.amazon.com` 판정 신호는 세 갈래다**(G-38 보강) — 살아 있으면 `200 r=0`, **있는 가이드 안**의 없는 슬러그는 `200 r=1`(그 인덱스로), **가이드·접두사 자체가 없으면 진짜 `404 r=0`**, 제공되지 않는 디렉터리 인덱스는 **`403`**. 즉 「`num_redirects`로 판정한다」는 **포함 가이드가 실재할 때만** 맞고 **두 신호를 함께 본다.** ⚠️ **403이 봇 차단인지 실제 미제공인지는 상태 코드로 갈라지지 않아 내장 브라우저로 열어 확인했다**(`repost.aws` 403은 봇 차단이었던 반대 사례가 있다). ⚠️ **라이브 md 정정 3건**(문항 가드는 `.md`를 보지 않는다) — `aif-t4-1`이 **`docs.aws.amazon.com/ai/responsible-ai/`를 AI 서비스 카드 목록 경로로 안내**하는데 그 접두사는 403이다(개별 카드는 전부 정상) · `aif-t4-1`의 **「모범 사례가 차원 하나당 하나씩」이 거짓**이다(`RAIBR02`는 `BP09 Choose multiple strategies`가 차원이 아니고 `RAIRC03`은 **`BP06`이 번호에서 빈다** → **모범 사례 개수도 묻지 않는다**, 차원 개수 금지가 확장된다.
~~~

### Part 53

~~~text
다만 같은 문단의 다른 세 주장은 참이었고 "측정에는 거버넌스가 없다"는 **측정 쪽에 제어 가능성은 있다**는 뜻이라 `RAIRC03-BP07` 제목을 넣어 거꾸로 읽히지 않게 했다) · `aif-t5-1`의 **태그 접두사 「예측 불가능」이 공식 문구가 아니다**(세 페이지에서 `tagSuffix`·`unpredictable` 0건, 대조군 1건. 🧠 원리 블록은 올바른 층이었고 **시험 직전 요약과 자가 점검 Q2가 사실처럼** 적고 있었다 — 함께 미평가 필드를 공식 경로 `messages[].content[].toolResult`·`toolConfig.tools[].toolSpec`로 정밀화했다). ⚠️ **md 출처 114개를 문항과 별도로 전수 실측**해 그 403을 찾았다 — 문항 쪽 고유 URL 78개(19+20+18+21)는 전부 `200 r=0`이었다. ⚠️ **공식 내부 어긋남 2건 신규**(`policy.html`의 Cedar/Dogwood 서열 · `logging-using-cloudtrail.html`의 관리 이벤트 4 대 5 — 둘 다 **단정하지 않는다**로 처리). **AIF 미해결 보고사항 정리 16건**(`aif_facts_test.dart` — G-43 정정 2 + 귀속 정정 5 + 보강 8 + 옛 가드 1건 교체)으로 **2,911**. ⚠️⚠️ **「문서가 사라졌다」와 「사람이 열 수 없다」는 다른 판정이다** — 앞 배치가 `AWS CAF for AI`를 **「가이드 통째로 소멸」**로 적고 가드까지 걸어 뒀는데 **그 판정이 틀렸다.** `curl`과 **실제 브라우저**는 `302`로 머신 러닝 렌즈 인덱스로 튕기지만, **AWS 문서 리더로 같은 URL을 읽으면 본문이 그대로 나온다**(거버넌스 14,909자 · 보안 19,086자, md가 인용하는 두 절 포함).
~~~

### Part 54

~~~text
**그 결론을 믿고 재소싱했다면 공식에 실재하는 인용을 지웠다.** ⚠️⚠️ **틀린 슬러그 대조군은 이 둘을 구분하지 못한다** — 「은퇴」와 「사람 대상 서빙만 꺼짐」이 같은 신호를 준다(실제 슬러그·틀린 슬러그·가이드 루트가 모두 같은 곳으로). **대조군이 줄 수 없는 결론을 대조군 근거로 적은 것**이 결함이고, `302`가 **임시** 리다이렉트라는 신호도 놓쳤다. 처리는 **인용 유지 + 상태 명시 + 사람이 열 수 있는 인접 정본**이고, ⭐ **CAF 보안 관점 자신이 `MLSEC-07: Keep only relevant data`로 머신 러닝 렌즈를 가리킨다.** ⚠️ **가드는 판정을 굳히므로 판정이 틀리면 가드도 틀린다** — 옛 가드의 `'이 가이드가 은퇴했습니다'` 단정이 이 정리에서 레드로 끝나 상태 서술로 바꿨다. ⚠️⚠️ **탐침은 동의어를 함께 센다 — 같은 낱말 함정이 이 트랙에서 다섯 번째다.** 갭 노트가 "「반환 결과 수가 요청보다 적다」는 계층형 전용이 아니다"라고 적었는데 **계층형 절도 그 말을 한다**(`less than the requested amount` ↔ 표·그림 절의 `fewer than the number that you requested`) — **md가 옳았고** 빠진 것은 두 번째 경로였다(표·그림 맥락 교체는 **최대 토큰 한도를 두는 모든 전략**, 10,000자 이하 조건). 같은 식으로 안티패턴 5번째를 `version control`로 찾다 놓쳤다(실제 `versioning`).
~~~

### Part 55

~~~text
⚠️ **재구성된 페이지 귀속 3건 정정**(두 방법 + 대조군) — `custom-models.html`은 **세 방법만**이라 CPT 정본을 **콘솔 도움말 + API 유효값**으로 · `what-is-bedrock.html`은 **Quickstart로 재구성**돼 「서버리스」·「단일 API」를 **결정 가이드 둘**로 · `knowledge-base.html`은 **두 유형**(관리형/고객 관리형)으로. ⚠️ **`vector-databases`의 `h1`은 「Vector databases on AWS」가 아니라 `Choosing a database for your generative AI applications`다**(문항 출처 제목 2건도 바이트 치환 + 횟수 단정으로 정리). ⚠️ **보강 6건은 「반쪽만 적힌」 것들이다** — 안티패턴 5개 · 캐싱 **1시간 TTL** · **서버 지역성**(다른 리전 서버가 처리하면 새로 쓴다) · `what-is/generative-ai`의 한계 **넷**(가이드 2.2.2와 **다른 목록**이고 **창의성**이 비자명) · **SageMaker AI 전문성 두 층**(갈림길은 전문성 유무가 아니라 통제 범위) · **공동 책임 통제 묶음 셋**(`Customer Specific` 누락). ⚠️ **귀속 층 3건** — 싱글샷·간접 인젝션·FAQ의 Titan 한정을 「공식이 적는다」와 「따라오는 추론」으로 갈랐다(⭐ 샷 정의 인용 자체는 정확했다).
~~~

### Part 56

~~~text
**AIF 「PT 필수」 어형 가드 2건**(`aif_facts_test.dart` — 단정 0건 + 인용·정정 줄 대조군)으로 **2,913**. ⚠️⚠️⚠️ **리터럴 가드가 어형 하나로 뚫려 있었고 그 사이 오류가 라이브에 남아 있었다.** G-19 → G-37 → G-46 → #352로 **세 번 고쳤다고 보고한** 「사용자 지정 모델은 PT 필수」가 **라이브 학습문서 다섯 자리**(`aif-t2-1.md:109`·`:239`·`:327`·`:356` · `aif-t3-3.md:346`)에 그대로 있었고, 전수 가드는 **초록이었다.** 금지 목록이 `프로비저닝 처리량`인데 본문은 **`프로비저닝된 처리량`**(「된」 한 글자)이고 종결이 `사야 쓸 수`·`구매해야 합니다`라 **한 글자·어미·조사**로 전부 비켜 갔다. ⚠️⚠️ **실패 기제: 금지 목록을 「고친 줄의 어휘」에서 뽑고 「남은 틀린 줄의 어휘」를 보지 않았다** — 리터럴 가드는 자기가 본 문구만 안다. **어형이 갈리는 주장은 정규식으로 센다.** ⚠️⚠️ **피해가 실측됐다 — 이 트랙에서 처음으로 「문서와 문항이 정반대」가 확인됐다**: `aif-t2-1.md` 자가 점검 Q2 정답이 **「불가능합니다」**인데 같은 트랙 `aif-t3-1-q13`의 정답은 **「가능합니다 — 사용자 지정 모델 배포를 만들어…」**다. 문서로 공부하면 그 문항을 틀린다. 게다가 `:327`은 **참인 서술을 ❌ 함정으로** 가르쳤고, 같은 파일 `:316`은 「둘 중 하나」로 **옳게** 적어 자기모순이었다(#352가 고친 자리와 안 고친 자리가 한 파일에 공존).
~~~

### Part 57

~~~text
⚠️ **가드는 「옛 문구를 인용해 정정하는 줄」을 죽이지 않는다** — `aif-t3-1.md:248`·`aif-t3-3.md:168`이 「PT 페이지는 **아직** …고 적습니다」로 인용하며 두 경로를 가르치는 자리라, 금지는 **`아직`이 없는 줄**만 보고 **대조군으로 그 인용 줄이 정확히 둘임을 고정**했다(예외가 모든 줄을 삼키는 상태와 「정말 0건」을 구별해야 한다). 그 밖의 정정 메모는 선례대로 **문구를 바꿨다**(`:327`의 ❌를 「전용 용량을 사야만」으로). ⚠️ **셸 `grep -E`의 결합 패턴이 0건을 돌려줬다** — 구성요소(`처리량[을를]`·`(사야|구매해야)`)는 개별로 다 먹는데 결합형만 실패한다(메모리의 「`grep -P`는 0건」과 같은 계열). **판정은 Dart `RegExp`로 했고, 0건이 나오면 대조군을 먼저 세운다.** ⚠️ 함께 `aif-t5-2.md`의 **CloudTrail Lake 다섯 자리에 상태 문구가 없다**는 것도 드러났다(2026-05-31 신규 고객 차단 — 같은 레포의 `mla-t4-3.md:477`은 적는데 AIF만 빠졌고, 같은 파일이 `Audit Manager`에는 꼼꼼히 단다). ⭐ **그 발견이 SCS-C03 Phase 1의 내 집계도 정정했다** — SCS 범위 내 닫힌 서비스는 **넷이 아니라 다섯**이고(CloudTrail Lake가 SCS 범위 내 목록에 있다), **신규 `기술 5.3.4`가 예시로 드는 `Amazon SNS – MDP`도 같은 2026-04-30 유지 관리 묶음**이다.
~~~

### Part 58

~~~text
**SAA P1 라이브 사실 오류 정정 가드 24건**(`saa_p1_review_fix_test.dart` 신설 22 = 문항 6×2 + md 4 + 전수 집계 5 + 출처 1, `content_format_test.dart` 2 — 2026-11-06 전 콘텐츠 2단 검토(Opus+Fable)가 SAA에서 집어낸 **P1 6건**이고 전부 `verified:true` 라이브다. **정답 인덱스는 6건 모두 불변**(1·0·1·3·1·3). ⚠️⚠️ **전수 집계 가드가 두 보고가 함께 놓친 세 번째 개소를 즉시 잡았다** — P1-5의 범위를 둘 다 「`saa-t4-4-q7` wrong[0] + md 1곳」으로 적었는데 **`saa-t4-4-q4` wrong[2]**에도 있었고 라이브다. 함께 놓친 이유는 **조사 한 글자**다(`Endpoint로 쓸` ↔ `Endpoint를 쓸`, 레포가 `q6`에 등록한 금지 문자열은 후자다). **문항별 리터럴 가드였다면 통과했을 자리**이므로, AIF 「PT 필수」 교훈대로 사실 단정을 **자격증 24파일 전수 집계**로 둔다. ⚠️ **`**굵게**` 20개소는 학습자에게 별표가 글자로 보이고 있었다** — 문항 렌더 경로 네 곳(지문·`OptionTile`·`ExplainBox`·시험 결과)이 **모두 평문 `Text`**라 파서를 타지 않는다. 여섯 자격증 중 **SAA만 20건·나머지 0건**이어서 규율 위반임이 집계로 드러났고, 면제 집합 없이 **전역 불변식**으로 걸었다(링크·이탤릭 가드와 같은 길).
~~~

### Part 59

~~~text
대조군은 「같은 탐지기가 md에서는 굵게를 찾는다」다. 비자명한 공식 사실 4종: **이전 세대 Magnetic(`standard`)은 Boot volume: Supported**이고 부팅 불가는 `st1`·`sc1` 둘뿐이다(⚠️ **이 사실은 산문이 아니라 표의 행에 있어** 문장으로 찾으면 0건이다. 같은 파일 236줄이 이미 `standard`를 루트 볼륨으로 세 **문서 내부 모순**이었다) · **Multi-AZ는 배포 유형이 둘**이고 `A Multi-AZ DB cluster deployment … can also serve read traffic`이라 「HA 전용」 단정이 거짓이 된다 (⚠️ 2차 보고가 1차의 「출처도 약하다」를 **철회**했다 — `Welcome.html`이 `Multi-AZ DB clusters deployment only`를 명시하므로 **출처는 정확하고 해설이 자기 출처와 반대**였다) · **공식 S3 비교 표가 Gateway를 `Do not allow access from on premises`·`from another AWS Region`으로 적는다** · **`Memory is the principal lever`**라 「유일한」이 아니라 「주된」이다(md는 2026-10-19에 이미 정정됐고 문항에 전파되지 않았다 — 역방향 잔존). ⚠️ **`sp-ris`에 「먼저 고려하라」는 0건**인데 md 481줄만 남아 있었다. 기존 `G-4.2-14`의 세 리터럴이 실제 문구 `먼저 고려하도록 권장`과 하나도 일치하지 않았고, 같은 문자열이 `saa_question_propagation_test`에는 있었지만 **그 가드는 문항만 본다** — 문항에서는 막히고 md에서 살아남았다.
~~~

### Part 60

~~~text
금지는 `도록 권장`만 보고 102줄의 **인용 경고문(`먼저 고려하라고 명시`)은 대조군으로 살려 둔다**)으로 **2,937**. **SOA P1 4건 + 계열 잔여 가드 19건**(`soa_p1_review_fix_test.dart` 신설 18 + `soa_dea_question_propagation_test`의 `_nameRules` 1 — 2026-11-06 전 콘텐츠 2단 검토의 SOA 몫이고 손댄 문항 10개는 전부 `verified:true` 라이브, **정답 인덱스는 10건 모두 불변**이다. ⚠️⚠️ **계열을 통째로 닫았다** — P1-SOA-2(리전 NAT로 정답이 둘)와 P2-SOA-1(NAT 「AZ 단위」 단정 잔여)은 **같은 주장**이고, P1-SOA-4와 P2-SOA-2도 그렇다. P1만 고치면 **전수 집계 가드를 초록으로 만들 수 없고** 학습자는 같은 거짓을 옆 문서에서 읽는다. ⚠️⚠️ **탐지기를 두 번 교정해야 했다** — ① 트리거 `동기 복제`가 **`비동기 복제`를 삼켜** 의도적으로 틀린 보기와 읽기 복제본의 올바른 서술까지 걸었다(부정 전방탐색 `(?<!비)`로 갈랐다) ② JSON을 **줄 단위**로 보면 「지문이 이미 한정된 문항」을 구분하지 못한다(문항 단위 `allText`로 바꿨다). 대조군 둘(`AMI는 AZ 단위 리소스다`는 NAT 문맥이 아니라 제외 · `soa-t2-2-q1`은 지문이 한정돼 통과)이 그 교정을 고정한다.
~~~

### Part 61

~~~text
⚠️ **문구만 보는 가드는 거짓 양성을 낸다** — NAT 규칙은 **NAT 문맥 + 「영역형」 한정 없음**으로, Multi-AZ 규칙은 **Multi-AZ 문맥 + 「인스턴스 배포/DB 클러스터」 한정 없음**으로 센다. ⚠️⚠️ **보고서 범위는 또 하한이었다** — 문맥 규칙으로 전수를 세니 2차 패스보다 **md가 하나 더** 나왔고(`soa-t2-2.md` 자가 점검 정답), 반대로 보고가 NAT로 지목한 `soa-t2-2-q8`은 **단정이 아니라 운영 권고**라 대상이 아니었다. 비자명한 공식 사실 4종: **2025-11 리전 NAT 게이트웨이**가 「AZ 단위」 단정을 깨뜨린다(`Unlike standard NAT gateways (referred to as zonal NAT gateways)` · `No public subnets required` · `single NAT ID across all Availability Zones` · AZ당 IP **32개**(영역형 8) · **프라이빗 NAT 미지원** · 확장 최대 **60분**. ⚠️ `nat-gateway-basics`는 아직 영역형만 적어 **더 구체적인 전용 페이지를 정본**으로 삼고 둘을 함께 싣는다) · **gp2가 16,000 IOPS에 닿는 용량은 5,334 GiB**다(레포는 3,334로 적어 `3,334×3=10,002`로 **산술이 자기모순**이었다) · **공식 명칭은 `VPN over Direct Connect`**이고 얹히는 쪽이 VPN이다(레포 본문은 「DX 위에 VPN을 얹음」으로 옳은데 **괄호 라벨만** 거꾸로였다.
~~~

### Part 62

~~~text
같은 레포 `saa-t3-8`은 이미 정본을 써 **자격증 사이에서 어긋나 있었다**) · **DX 전송 암호화 수단은 둘**이다(Site-to-Site VPN 결합과 **MACsec** — 레포는 VPN 하나만 적었다). ⚠️ **본문을 고치면 `lastVerified`를 함께 올린다** — `soa-t1-5`는 **두 파일**(`soa_facts_test`·`soa_v11_topics_test`), `soa-t5-2`는 한 파일이 날짜를 고정하고 `soa-t2-2`·`soa-t5-1`은 고정 맵에 없다(그래도 md 프런트매터는 올렸다))으로 **2,956**. **CLF P1 4건 가드 15건**(`clf_p1_review_fix_test.dart` 신설 — 2026-11-06 전 콘텐츠 2단 검토의 CLF 몫이고, 다른 자격증과 달리 **결함이 승인된 라이브 음성에 들어 있었다**: 네 건 중 셋이 **대본 4편 · 7 세그먼트**에 번져 있고 전부 `enrichedScriptText`라 **mp3에 실제로 들어 있었다**. 그래서 가드는 md·문항만 보지 않고 **대본의 「발화 본문」까지 같은 규칙으로 센다** — `gen_lecture_audio.py`의 `_spoken_body`와 같은 우선순위(`kind == table`이면 `audioSummary`, 그 외는 `enrichedScriptText` → `scriptText`)로 읽고 **`sourceExcerpt`는 발화되지 않으므로 세지 않는다**.
~~~

### Part 63

~~~text
⚠️⚠️ **탐지기를 두 번 좁혀야 했다 — 둘 다 정정문 자신을 걸었다**: ① 「30% … 가장 크다」 규칙이 정정문 `30%로 큰 축이고(가장 큰 것은 34%인 도메인 3입니다)`를 잡았다 → **같은 줄에 도메인 3·34%가 있으면 제외**(= 「최대를 말하려면 도메인 3을 들어야 한다」는 규칙이 된다) ② 「Compute SP + 72%」 규칙이 정정한 출처 제목 `Compute SP 최대 66%(…) / EC2 Instance SP 최대 72%`를 잡았다 → **`EC2 Instance`가 있으면 제외**. 두 교정은 **단위 대조군**으로 고정했다(옛 문구는 여전히 잡고 정정문은 통과). ⚠️⚠️ **보고서가 「과대」였고 그것이 결정적이었다** — 1차·2차 모두 P1-4 발화를 `clf-t4-3` seg014·026·**030** 세 곳으로 적었지만 **seg030은 결함이 아니다**(「전통 Business·Developer는 2027-01-01 단종」은 현행 공식 End of Support Notice와 **정확히 일치**한다). 보고를 따랐다면 **옳은 문장을 고쳤다** — 가드에 그 문장을 **지키는** 대조군을 뒀다. 같은 이유로 `t4-3.md:119`·seg026과 문항 3건도 손대지 않았다(「가이드가 명시한다」가 아니라 **출제 관행 서술**이다). ⚠️⚠️ **보고서의 인용을 그대로 치환에 쓰면 막힌다** — P1-3 인용이 **2026-10-29 이탤릭 평문화 이전 판**이어서 md(평문)와 대본(이탤릭 잔존)이 **같은 문장인데 바이트가 달랐다**.
~~~

### Part 64

~~~text
치환 횟수 단정이 0회로 잡아 중단시켰다. 비자명한 공식 사실 4종: **CLF-C02 최대 비중은 도메인 3(34%)**이고 도메인 2(30%)는 2위다(⭐ 레포 `exam_guides/CLF-C02.json`의 `weightPct`가 이미 옳았고 `t3-2.md`도 옳아 **학습자가 네 편의 강의에서 「가장 큰 도메인」을 두 가지로 들었다**) · **Compute SP 최대 66% / EC2 Instance SP 최대 72%**(⭐ 학습문서와 **발화는 이미 옳았고** 문항·참고자료만 남았다 — 역방향 잔존) · **Audit Manager는 2026-04-30부터 신규 고객 차단**이고 **공식 가이드 작업 2.2의 예시에서 빠졌다**(레포 JSON만 옛 개정판) · **공식 작업 4.3은 `기본 지원·Business Support+·Enterprise Support·Unified Operations`를 명시**한다 — 「가이드가 전통 4단계를 명시한다」는 거짓이고 **학습 전략을 틀린 방향으로 고정**하던 자리다. ⭐ **덤으로 보고서 §P2-H가 틀렸다** — 「500+ 점검 근거 없음」이라 했지만 현행 `aws-support-plans.html`의 Business Support+ 절이 `More than 500 checks with AWS Trusted Advisor`를 그대로 싣는다. ⚠️ **대본을 고치면 재합성이 따라오고, `approved`는 사람의 청취 서명이다** — Polly 재합성·loudnorm은 AI가 하지만 `reviewStatus: approved` 복귀와 R2 발행(wrangler 로그인)은 사람 몫이다.
~~~

### Part 65

~~~text
그래서 4편을 `needs_human_review`로 되돌리고 `content_index.dart`의 `audioApproved`를 false로, `audioSha8`을 제거했다(`content_index_test`의 동기화 단정이 양방향을 지킨다). ⚠️ **승인 편수를 숫자로 박지 않는다** — `content_index_audio_test`의 「19문서」를 테스트 **이름에서** 지웠다(숫자를 단정하면 사람의 재승인이 레드로 끝난다 — 문항 flip과 같은 규율). ⚠️ **릴리스 게이트는 막히지 않는다** — `publish_audio.py --verify-all`은 `find_approved()` 전수만 돌므로 미승인 4편은 **대상에서 빠진다**)으로 **2,971**. **DEA·MLA P1 각 1건 가드 9건**(`dea_mla_p1_review_fix_test.dart` 신설 7 + `soa_dea_question_propagation_test`의 `_factRules` 2 — 2026-11-06 2단 검토의 마지막 P1 둘이고 **이 파일이 DEA·MLA의 첫 사실 가드**다(보고서가 구조적 공백으로 지적한 자리 — SAA·SOA에는 전파 가드가 있지만 그 규칙 목록은 **SOA md 금지 문장에서 온 것만 담는 계약**이고 `dea_questions_test`·`mla_questions_test`는 구조·밀도 가드다). **정답 인덱스는 둘 다 불변.** ⚠️⚠️ **2026-10-29에 심은 트립와이어가 실제로 울렸다** — `test/dea_*`에 `dea_questions_test.dart` 아닌 파일이 생기면 깨지는 단정이 내 새 가드에 걸려 「금지 문장을 `_factRules`로 옮겨라」라고 알렸다.
~~~

### Part 66

~~~text
설계대로 옮기고, **트립와이어는 지우지 않고 등록 목록 방식으로 일반화**했다(지우면 다음 DEA 가드가 같은 누락을 반복해도 아무도 알려 주지 않는다). ⚠️⚠️ **보고 범위가 또 하한이었다** — MLA는 두 판 모두 「문항 1건뿐, md는 전부 상태 있음」으로 적었지만 **문맥 규칙으로 세니 md 3곳**(`mla-t1-2.md:94`·`:222`·`:226`)에 상태 표기가 없었다. ⚠️ **DEA 「29초」 규칙은 자격증 범위로 뒀다** — DVA 요약 줄의 `API Gateway 29초/30초`는 짝 암기용이라 전역으로 걸면 거짓 양성이다(그 이유를 가드 주석에 적었다). 비자명한 공식 사실 2종: **API Gateway 29초는 「기본값」이고 넘길 경로가 둘**이다 — Regional·Private REST의 **Service Quotas 증액**과 **2025-11 응답 스트리밍**(`response-transfer-mode.html`이 용례로 직접 적는다: `Exceed API Gateway's 29 second timeout limit without requesting an integration timeout limit increase` · `You can stream your response for up to 15 minutes` · REST 전용 · `AWS_PROXY`/`HTTP_PROXY` · 기본 `BUFFERED`). ⚠️ **옛 `W3`가 「거짓」이라 말하지 않고 「기본 전제가 아니다」로 회피**하고 있었다 — 저작자도 참임을 알았던 자리라, 보기를 **명백히 거짓**(「기본 900초」)으로 바꿔 두 답을 없앴다 · **Mechanical Turk는 2026-09-29 지원 종료**다(`The following services have reached end of support and are no longer available as of September 29, 2026`).
~~~

### Part 67

~~~text
⭐ **둘 다 「학습문서는 이미 옳고 문항만 낡은」 역방향 잔존**이고 DEA는 **DVA·SAA가 같은 사실을 이미 옳게 적는** 자격증 간 불일치였다)으로 **2,980**. **CLF·DVA·SAA 죽은 출처 URL 12건 교체 가드 12건**(`source_url_retired_test.dart` 확장 — 2026-10-29 감사가 **SOA·DEA만** 쟀기에 CLF·DVA를 처음 재서 찾았다. ⚠️⚠️ **보고 범위가 크게 하한이었다** — 보고서는 「CLF 10 · DVA 2, 문항 11건 + 학습문서 6편」으로 적었지만 **레포 전수로 세니 33곳**이고 Fargate 슬러그 하나가 **SAA 7곳**(`saa-t2-2.md` 2 · `saa-t2-2-q12·q13·q14` · `saa-t3-4-q1·q3·q11`)에 번져 있었다(CLF·DVA만 재는 범위에서는 보이지 않는다). ⚠️⚠️ **리다이렉트 도착지를 그대로 쓰면 안 되는 자리가 또 나왔다** — Storage Gateway는 **통합 what-is가 사라져** 세 유형 가이드로 쪼개졌고, `clf-t3-6-q15`의 인용은 **Tape Gateway**다. 2차 보고가 권한 S3 File Gateway를 넷 다에 쓰면 **그 페이지에 없는 사실을 인용**하게 된다 — md·q6은 **서비스 인덱스**(`storagegateway/`, 200 r=0 — 서비스 수준 정본), q15는 **tgw 가이드**로 갈랐다(2026-10-29 `AlarmThatSendsEmail` 네 페이지 분할과 같은 판정).
~~~

### Part 68

~~~text
⚠️⚠️ **URL만 바꾸면 거짓 인용이 되는 자리가 있었다** — `clf-t4-1-q10`의 정본 `free-tier.html`은 **2025-07 개편분**(Free·Paid 플랜 · 크레딧 · `Always free`/`Short-term trial`)이고 **「12개월 무료」가 없다.** 게다가 `aws.amazon.com/free`도 **「Three Types of Offers」를 더 이상 적지 않아**(목차 실측: Free plan · Paid plan · Short-term trial · Always free) 보고서가 P3 근거로 삼은 전제가 **지금은 거짓**이다. 그래서 URL 교체와 함께 지문·정답 보기·해설을 현행 구조로 고쳤다(**정답 인덱스 불변**). ⚠️ **검증하지 않은 「레거시 12개월」·개편 날짜는 쓰지 않았다** — `free-tier-plans.html`에 그 서술이 없고 보고서의 근거는 `repost.aws`였다. 쓴 것은 **두 공식 페이지에서 직접 읽은 것**뿐이고, 「12개월 무료가 현행 페이지에 없다」는 부재 판정은 **두 페이지 + 대조군**(둘 다 `Always free`·`Short-term trial`은 싣는다)으로 했다. ⚠️ **제목도 함께 고친다** — 페이지 이름이 바뀐 건은 URL만 바꾸면 제목이 틀린다(`What is AWS Snowball?` → **Snowball Edge** 4문항 + md 참고자료 · Storage Gateway 두 제목 · 프리 티어 제목).
~~~

### Part 69

~~~text
⚠️ **대조군 3종이 세 갈래 신호를 재현했다** — 있는 가이드의 틀린 슬러그 `200 r=1`, 없는 가이드 접두사 **진짜 `404 r=0`**, `repost.aws`는 **브라우저 호환 UA로 재면 `200 r=1`**(보고서가 보류한 P2-B는 **봇 차단이고 살아 있음**으로 확정 — 출처를 그대로 둔다). ⚠️ `-sL` 없이는 `num_redirects`가 늘 0이다)으로 **2,992**. **CLF 범위 외 서비스가 정답인 문항 5건 범위 메모 가드 9건**(`clf_out_of_scope_answer_test.dart` 신설 — 2026-11-06 2단 검토 §P2-D. ⭐ **공식 「범위 외 AWS 서비스」 전체 목록(52종)으로 CLF 301문항의 정답 보기를 전수 대조하니 정확히 5건이고 거짓 양성 0**이라, 목록을 좁히지 않고 전부 가드에 넣었다 — 앞으로 누가 범위 외 서비스를 정답으로 쓰면 **이 가드가 먼저 깨진다**(탐지 집합을 리터럴로 고정해 늘거나 줄면 알린다). ⚠️ **사실은 다섯 건 모두 정확하다** — 문제는 **학습 시간 배분**이므로 문항을 지우거나 정답을 바꾸지 않고 **해설에 범위 메모 한 줄**을 달았다(정답 인덱스 5건 불변, 가드로 고정). 이 레포가 닫힌·특이 상태 서비스에 쓰는 **「정직성 메모」 관례를 범위 판정에 적용**한 것이고, 보고서 §P2-F가 지적한 「관례가 문항에는 비대칭」을 그만큼 메운다.
~~~

### Part 70

~~~text
⚠️ **메모는 `explanation`에 둔다** — md에만 적으면 **오답노트·모의고사 화면에서 보이지 않는다**(2026-11-06 MLA `mla-t1-2-q18`에서 얻은 교훈. 실측: CLF 문항의 `⚠️` 메모는 직전 PR까지 **1건**뿐이고 나머지는 전부 md에 있었다). ⚠️ **「목록에 없다」는 범위 밖 판정이 아니다** — 공식 페이지가 스스로 「모든 사항이 포함된 것은 아니며 변경될 수 있다」고 적으므로 가드는 **이름이 올라 있는 것만** 보고 반대 방향으로는 아무것도 단정하지 않는다. ⚠️ **문항 교체·정답 변경은 사람 승인 영역**이라(보고서 §P2-D ⑤) 이 배치에서 하지 않았고, 그 사실을 「정답 인덱스 불변」 단정 5건으로 못박았다. ⭐ 대조군 3종: 문항 자산 읽힘 · **탐지 집합이 정확히 그 다섯** · 전체 문항의 극히 일부만 걸린다(목록·매칭 과잉 방지). 덤으로 `AWS CloudShell`이 범위 외 목록(개발자 도구)에 있음을 확인했다 — 보고서 §P2-G의 `t3-8.md` 표 문제와 같은 건)으로 **3,001**. **CLF 범위 외 정답 문항 4건 교체 가드 5건**(`clf_out_of_scope_answer_test.dart` — 탐지 집합 갱신 + 교체 4건 범위 내 단정 1 + 출처 실재 4. **사용자 승인**으로 Wavelength·MemoryDB·Personalize·Billing Conductor 문항을 **범위 내 소재로 재작성**했다: 가용 영역 독립성(독립 전력·냉각·물리 보안, 최소 3개 격리 AZ) · 용도별 DB 매칭(Neptune·DocumentDB·DynamoDB) · OpenSearch Service(로그·검색 분석) · 비용 할당 태그 두 유형과 각각의 활성화.
~~~

### Part 71

~~~text
`clf-t3-1-q19`는 **교체하지 않고 메모만** 뒀다 — 정답 보기가 **범위 내 둘과 섞여** CodeDeploy만 떼면 지문(「빌드 단계와 배포 단계」)이 성립하지 않는다. ⚠️⚠️ **`verified`를 내가 쓰지 않았다** — 교체 스크립트가 **원본 값을 그대로 옮기게** 했다(SAA 중복 해소 선례와 같은 기법. AI는 `verified: true`를 쓰지 않는다는 규율을 교체에서도 지키는 방법이다). ⚠️⚠️ **렌더러는 「손대지 않은 문항을 바이트 단위로 재현」하는 대조군으로 먼저 검증한다** — 네 파일에서 각 1건씩 재현에 성공한 뒤에야 교체했다(대조군이 없으면 문항 하나를 바꾸면서 파일 전체 서식이 흔들려 리뷰 불가 diff가 된다). 실제 diff는 **63+/55−**로 네 블록에 한정됐다. ⚠️ **정답은 교체 전과 같은 자리에 둔다**(앱이 전 경로 셔플하므로 인덱스는 학습자에게 안 보이고, 옮기면 `wrongExplanations` 키 집합까지 바꿔야 한다). ⭐ **탐지 집합 리터럴이 제 일을 했다** — 교체로 5 → 1이 되자 가드가 먼저 깨져 「문항이 교체됐다」를 알렸다(앞 PR에서 그 용도를 주석에 적어 둔 그대로다). ⚠️ **새 문항의 출처는 전부 `curl -sL`로 `200 r=0` 실측**하고 **그 URL 실재를 가드로 고정**했다 — 「URL은 200인데 그 페이지에 인용 사실이 없다」는 이 레포의 반복 결함을 막는 쪽이다.
~~~

### Part 72

~~~text
⚠️ **AZ 「독립 전력·냉각」은 EC2 가이드에 없다** — `using-regions-availability-zones.html`은 「격리된 위치」까지만 적고, 그 서술은 `aws.amazon.com/about-aws/global-infrastructure/regions_az/`에 있다(처음 고른 근거가 그 문장을 담지 않아 출처를 바꿨다). ⚠️ **주제 선정은 공식 「범위 내」 목록 + 도메인 기술 + 기존 문항 주제 전수로 정한다** — t3-7의 `OpenSearch Service`·`EMR`, t4-2의 「태그 두 유형」이 **in-scope인데 미출제**였다)으로 3,006, **SOA 우선순위 2 네 건 가드 26건**(`soa_p2_review_fix_test.dart` 신설 20 + `source_url_retired_test.dart` 은퇴 URL 6 — 2026-11-06 2단 검토의 P2-SOA-3~6이고 손댄 콘텐츠 13파일이 **전부 라이브**다. **정답 인덱스는 한 건도 바뀌지 않았다.** ⚠️⚠️ **전수 문맥 가드가 보고서에 없는 SAA 자리를 둘 더 잡았다** — 「ELB 상태 확인이 앱 장애 교체의 배타적 경로」가 `saa-t2-3.md:445`(verified 15/15 라이브)와 `saa-t2-3-q12`의 `wrongExplanations["2"]`에 있었다. 보고서는 SOA 범위만 적었고, 이 계열을 닫지 않으면 전수 가드를 초록으로 만들 수 없다.
~~~

### Part 73

~~~text
⚠️⚠️ **탐지기를 두 번 좁혀야 했다** — 「유일한」만 보면 `:167`·`:213`·`:225`·`q10`의 **「해야」 어미**를 놓치고, 반대로 「해야」만 보면 **참인 서술이 걸린다**(`soa-t1-4.md:258`·`:298`은 「ELB는 트래픽만 끊고 교체는 ASG 상태 확인 유형이 한다」는 **ELB 경로의 내부 배선** 설명이고 공식과 일치한다). 그래서 규칙에 **「앱·애플리케이션 장애」 문맥**을 함께 요구했고, 양쪽을 단위 대조군으로 고정했다. ⚠️⚠️ **정정문을 리터럴로 금지하면 교육 문장이 죽는다** — `:173`을 「**유일한 경로는 아닙니다**」로 고쳐 옛 오해를 인용해 가르치게 했으므로, 파일 단정을 `유일한 경로` 금지에서 **그 문장 필수**로 뒤집고 배타성 판정은 문맥 탐지기에 맡겼다(2026-11-06 CLF 배치에서 탐지기가 정정문 자신을 걸었던 것과 같은 계열). ⚠️ **`사용자 정의 상태 확인`·`SetInstanceHealth`는 레포 전역 0건이었다** — 공식이 제공하는 경로가 어느 자격증에도 없었다. 비자명한 공식 사실 4종: **ASG가 비정상 통지를 받는 소스는 다섯**(`Amazon EC2 · Elastic Load Balancing · VPC Lattice · Amazon EBS · **Custom health checks that you define**`, 목차에 `Set up a custom health check…`·`Use application status checks…`가 따로 있다) · **RDS 암호화 전환 경로는 둘**(`TargetKmsKeyId … **The blue resource is unencrypted and you want to encrypt the green resource.**` — ⭐ **SAA는 2026-10-28에 이미 고쳐 둬 자격증 사이에서 어긋나 있었다**) · **`ec2-instance-recover.html`은 두 메커니즘**(단순 자동 복구는 **시작 시 기본 활성**)을 적는다 · **공식 현행 명칭은 Amazon Data Firehose**다.
~~~

### Part 74

~~~text
⚠️ **URL 교체 4건은 「슬러그 이름 차이」와 「가이드 이동」이다** — `ec2-instance-recovery` → **`recover`**(끝의 `y` 없음)는 **틀린 슬러그 대조군과 같은 신호**(`200 r=1` → 인덱스)를 주므로 「페이지 소멸」로 단정할 수 없다. ⚠️ **EBS 문서는 양방향으로 움직였다** — 2026-10-29 감사가 `ebs/…` → `AWSEC2/…`로 바꾼 것은 지금도 맞고 이번 두 건은 **반대 방향**이다. 「EBS 문서는 전부 어느 한쪽으로 옮겨졌다」는 일반화가 틀린다. ⚠️ **개명을 가르치는 줄은 구명칭을 써야 한다** — 금지 규칙에 「같은 줄에 `개명`·`이전 이름`이 있으면 예외」를 두고 그 예외가 정확히 5곳(dea 3 · mla 1 · 새 soa 1)인 것을 대조군으로 고정했다. `soa_dea_question_propagation_test`의 `_nameRules`에 넣지 **않은** 이유도 그것이다(예외 장치가 없고 SAA 문항을 보지 않는다). ⚠️ **이 환경의 콘솔은 cp949다** — 치환 스크립트가 쓰기까지 성공한 뒤 성공 메시지의 em dash에서 `UnicodeEncodeError`로 죽어 **실패처럼 보였다**. 두 번째 실행의 횟수 단정이 중복 적용을 막았다(0건 → 중단). bash heredoc으로 넘긴 한국어도 깨지므로 **스크립트는 파일로 쓴다**)으로 3,032, **CLF 우선순위 2 다섯 건 가드 29건**(`clf_guide_sync_test.dart` 신설 13 + `clf_p2_review_fix_test.dart` 신설 16 — 2026-11-06 2단 검토의 P2-C·E·F·G·H다.
~~~

### Part 75

~~~text
손댄 콘텐츠·가이드 11파일이 **전부 라이브**이고 **정답 인덱스는 한 건도 바뀌지 않았다.** ⚠️⚠️ **승인된 라이브 음성에서 실제로 거짓인 것은 한 자리뿐이었다** — 세 건이 음성에 전파돼 있었지만(P2-E 8개소 · P2-F Kendra 13개소 · P2-G 10개소, 발화 본문 실측) **거짓은 `clf-t3-8` seg034 하나**다: 절 제목이 공식 Task 3.8 제목(「시험 범위에 포함되는 다른 AWS 서비스 범주의 서비스 파악」)을 그대로 따르는데 그 아래 표를 읽으며 **범위 외 서비스를 범위 내로 가르쳤다.** P2-E 플랜 이름은 **2027-01-01까지 유효**하고(**GovCloud(US)에서는 계속 제공**) Kendra는 **기존 고객에게 계속 제공**되므로 거짓이 아니다 — **사용자 판정으로 그 1편만 재합성**하고 나머지는 md·문항에만 반영했다(재합성은 그 편을 사람의 청취 재승인까지 비노출로 만든다). ⚠️⚠️ **보고서가 과대였던 자리가 또 있었다** — 「seg042가 CloudShell을 범위 내로 말한다」지만 그 세그먼트는 「범주만 매칭해서 알아 두면 되는 것들」로 들 뿐 **「범위 내」라고 말하지 않는다**(발화 실측). 따랐다면 멀쩡한 발화를 바꿨다. ⚠️⚠️ **P2-H는 보고서를 기각했다** — 「`500+ 점검` 근거를 찾지 못했다」지만 인용 페이지 `aws-support-plans.html`의 Business Support+ 절이 **`More than 500 checks with AWS Trusted Advisor.`**를 그대로 싣는다.
~~~

### Part 76

~~~text
지울 것이 아니라 **출처 제목의 플랜 이름이 낡은 것**이 결함이었다(「Business 이상」 → 「Business Support+」). ⚠️⚠️ **대본을 고치면 `sourceExcerpt`·`sourceHash`를 함께 맞춰야 한다** — md만 고치고 재합성하면 토큰 보존 게이트가 **hard 5건**(약어 누락 3 + stale 2)으로 막는다. `script["sourceHash"]`는 **`Path.read_text`로 읽은 LF 정규화 텍스트**의 sha256이므로(도구 소스 실측) 그대로 재현해야 하고, 표 세그먼트의 `sourceExcerpt`는 새 md 표 블록으로 바꾼다. 맞춘 뒤 soft 8건이 **변경 전과 동일**한 것을 대조군으로 확인했다. ⚠️ **전수 문맥 가드가 보고서 목록 밖 문항 둘을 더 잡았다**(`clf-t4-3-q1`·`q3` — 오답 보기 근거에서만 단종 예정 플랜을 들지만 같은 방향으로 불완전하다). 예외를 두지 않고 짧은 단종 표기를 붙여 규칙을 유지했다. ⚠️ **보고서가 적은 「범위 외 7종」에 `CodeCommit`이 빠져 있었다** — 공식 범위 내 「개발자 도구」는 `AWS CLI · CodeBuild · CodePipeline · X-Ray` **넷뿐**이고 「프런트엔드」는 `Amplify` 하나, 「고객 지원」은 `AWS Support` 하나다. 다만 **`CodeCommit`·`Cloud9`·`AppSync`는 범위 외 목록에도 없어** 「범위 외」로 단정하지 않고 **「어느 목록에도 없다」**로 적었다(두 목록 모두 스스로 non-exhaustive라고 밝힌다).
~~~

### Part 77

~~~text
⚠️ **보고서가 인용한 가이드 URL이 죽은 슬러그다** — `clf-02-domain-3.html` 류는 `200 r=1`이고 정본은 **`cloud-practitioner-02-domainN.html`**이며, 레포 JSON이 한국어라 **`/ko_kr/` 판**을 받아 대조해야 한다. ⭐ **공식의 기계번역 잔재는 고치지 않는다** — Task 3.8의 `만들기하고`가 **공식 한국어 판 그대로**여서 레포가 공식과 일치했다(차이는 정확히 6건). ⚠️ **미승인 문서는 발행 게이트에서 빠진다** — `publish_audio.py --verify-all`이 39 → **38/38 PASS**로 통과하므로 릴리스가 막히지 않는다)으로 3,061, **SAA 우선순위 2 다섯 건 가드 19건**(`saa_p2_review_fix_test.dart` 신설 15 + `source_url_retired_test.dart` 은퇴 URL 3 + `saa_gaps_b11_test.dart` 판정 역전 1 — 2026-11-06 2단 검토의 §3-1~3-4와 2차가 추가한 §2-2다. 손댄 17파일이 **전부 라이브**이고 **정답 인덱스는 한 건도 바뀌지 않았다.** ⚠️⚠️⚠️ **가드가 틀린 판정을 굳히고 있었다 — 이 배치의 핵심이다.** `saa_gaps_b11_test.dart`가 `declarative_policies.html`을 **금지**했는데 재실측하면 **그것이 정본**이다(`orgs_manage_policies_declarative.html` → `200 r=1` → `…_declarative_policies.html`).
~~~

### Part 78

~~~text
**가드를 먼저 뒤집지 않으면 md 정정이 레드로 막힌다** — 2026-11-06 AIF 배치의 「가드는 판정을 굳히므로 판정이 틀리면 가드도 틀린다」가 그대로 재현됐다. ⚠️⚠️ **「소멸」과 「이름 변경」은 도착지로 가른다** — 세 URL 모두 `r=1`이지만 **특정 페이지**로 가고 대조군(`…_zz-bogus.html`)만 **인덱스**로 간다. `num_redirects`만 보면 둘을 구별할 수 없다. ⭐ **보고서 §3-1 (a)는 이미 0건이었다** — 직전 「CLF·DVA 죽은 URL」 배치가 전수 33곳을 고치며 SAA 7곳까지 함께 닫았다(남은 결함은 **같은 URL에 출처 제목이 두 가지**라는 것이고, 공식 `h1` `Architect for AWS Fargate for Amazon ECS`로 6건을 통일했다). ⚠️ **보고서가 `saa-t2-3-q10`을 과대로 셌다** — 1시간·48시간을 단정하는 것은 `q11`뿐이고 `q10` 본문에 수치가 없다(출처는 소개 페이지가 `Pending:Wait`·`CONTINUE` 기제를 적지 않아 바꿨다). ⚠️⚠️ **백서 5종은 은퇴가 아니라 「사람이 브라우저로 열 수 없음」**이다 — `curl -sL`로는 전혀 다른 서비스 페이지로 튕기지만 AWS 문서 리더로는 `redirected_url: null`에 본문이 그대로다. **참인 인용을 지우지 않고 상태를 적었다**(AIF `AWS CAF for AI`와 같은 처리).
~~~

### Part 79

~~~text
⚠️ **소개 페이지가 단정 수치를 담지 않는 자리 넷을 정본으로 바꿨다** — `lifecycle-hooks.html`은 **한 페이지가 1시간·48시간·100배를 모두** 담고(`one hour by default`), `kinesis-extended-retention.html`이 `365 days`, `sp-ris.html`이 `Up to 66`을 담는다(소개 페이지는 전체 상한 `72%`만 적어 66% 단정의 근거가 못 되고 나란히 두면 혼동된다). ⚠️ **`ddos-overview.html`의 첫 문단은 Standard·Advanced를 묶어 L3/L4 및 L7을 말해** `saa-t1-4-q13`의 갈림길을 반증처럼 읽혔다 — 전용 페이지 `ddos-standard-summary.html`을 병기했고(`most common, frequently occurring network and transport layer`) 같은 페이지를 쓰는 **다른 네 문항은 손대지 않았다**(대조군으로 고정). ⚠️ **접두사 URL은 「지웠나」를 접두사로 세면 거짓 양성**이다(`pricing/` ⊂ `pricing/pay-as-you-go/` · `faqs` ⊂ `faqs/`) — **정본을 지운 뒤 남은 수**로 센다. ⚠️ **치환 패턴의 줄 끝은 `\r\n`이다** — `\n`으로 적어 0건이 되어 단정이 막았고, `sources` 삽입 개행도 `\r\n`이 아니면 **CRLF 불변식 단정**이 잡는다(실제로 잡혀 13파일 기록 후 중단 → 남은 삽입만 다시 했다).
~~~

### Part 80

~~~text
⭐ **SAA의 `lastVerified` 가드는 하한 비교**라 날짜를 올려도 가드를 고칠 필요가 없다(SOA·CLF의 고정 맵과 다르다))으로 3,080, **MLA·AIF 상태 표기·귀속·용어 계열 가드 17건**(`mla_aif_p2_review_fix_test.dart` 신설 16 + `aif_facts_test.dart` 문항 확장 1 — 2026-11-06 2단 검토의 §P2-M1·§P2-A1·§P1b-A1·§P1b-A2·§P3-M2 + 내 AIF 배치가 남긴 갭 **G-68**이다. 손댄 16파일이 **전부 라이브**이고 **정답 인덱스는 한 건도 바뀌지 않았다.** ⚠️⚠️ **여섯 항목이 한 계열이다** — 「인용·언급은 유효한데 **상태나 귀속을 적지 않아** 학습자가 현행으로 읽는다」가 공통 결함이라 자격증 전수 문맥 규칙으로 함께 닫았다. ⚠️⚠️ **보고서 범위가 네 자리에서 하한이었고 전수 가드가 전부 잡았다** — ① 백서가 **`dea-t1-2.md`**에도 있었다(보고서는 MLA 전용) ② Clarify 상태 누락을 **3문항**으로 적고 「같은 파일 13문항은 달고 있다」고 했지만 **그 파일에 Clarify 언급은 4건이고 상태는 0건**이었다(전수로 18문항 언급·상태 4건, 그중 **가르치는 층**에서 드는 **8문항**이 대상) ③ Guardrails 유해 범주 오류가 문항 1곳이 아니라 **md 3곳에 더** 있었다(`aif-t2-3.md`·`aif-t4-1.md`·`aif-t3-2.md`) ④ `mla-t4-3-q12`의 정답이 내 추측과 달랐다(가드가 먼저 잡았다 — **보고서가 적지 않은 값은 추측하지 않고 실측한다**).
~~~

### Part 81

~~~text
⚠️⚠️ **상태 메모를 모든 언급에 달면 틀린 보기를 설명하는 문장이 된다** — Clarify 18문항 중 **오답 보기·출처 제목에만 나오는 9문항은 대상이 아니다**(AIF Model Monitor 교훈의 재적용). 가르치는 층은 `skill`·`stem`·`options[correct]`·`explanation`으로 정의하고, 그 구분이 사라지면 깨지는 대조군을 뒀다. ⚠️⚠️ **탐지기가 「공식의 갈림을 설명하는 참인 줄」을 걸었다** — `aif-t5-1.md`가 「정의 절은 다섯이고 **개요가 거기에 더해** …」로 두 공식 서술을 가르치는데, 「Misconduct + Prompt Attack 동시 등장」만 보면 그 줄이 걸린다. 예외를 **「갈림을 설명한다」는 성질**(`더해`·`별도`·`개수는 외우지 않`)로 두고 그 성질 자체를 대조군으로 고정했다. ⚠️ **손대면 안 되는 참인 주장이 바로 옆에 있었다** — `aif-t4-1.md`의 **「Guardrails 정책은 여섯 종류」**(콘텐츠 필터·거부 주제·단어 필터·민감 정보 필터·문맥 근거 확인·자동 추론 검사)는 **다른 주장이고 참**이다. 결함은 **유해 콘텐츠 「범주」** 개수뿐이고 둘을 섞으면 참인 서술을 지운다. ⚠️ **기존 가드가 md만 순회해 문항이 새어 나갔다** — `aif_facts_test`의 「계속 사전 훈련」 단정이 `.md`만 보는 사이 문항 3개소가 구 표기를 썼고 가드는 초록이었다.
~~~

### Part 82

~~~text
md는 **의도된 병기 한 곳**을 허용해야 해 0건으로 묶을 수 없으므로 **두 단정으로 갈랐다**(md 허용 1곳 + 문항 0건). 비자명한 공식 사실 4종: **Guardrails 유해 범주 정의 절은 다섯**이고 `Prompt Attack` 소제목이 없으나 콘솔 절은 `in the harmful categories`로 적는다 → **개수를 단정하지 않는다** · **CloudTrail Lake는 2026-05-31부터 신규 고객 차단**이고 `Trails, Insights and Aggregated Events are not affected` · **백서 5종은 가이드 전체의 사람 대상 서빙이 꺼진 것**이다(일부러 틀린 슬러그 대조군도 같은 곳으로 간다 → 개별 슬러그 변경이 아니다) · `machine-learning/latest/dg/*`는 `200 r=0`이지만 첫 문장이 `We are no longer updating the Amazon Machine Learning service` — ⭐ **MLA는 같은 가이드에 「레거시」·「구서비스」를 이미 붙이고 AIF만 없었다**(자격증 사이 비대칭))으로 3,097, **MLA 중복 3쌍 해소 가드 14건**(`mla_duplicate_fix_test.dart` 신설 — 2026-11-06 2단 검토 §P3-M1. 교체한 3문항이 **전부 `verified:true` 라이브**이고(사용자 승인) **정답은 교체 전과 같은 자리**에 뒀다.
~~~

### Part 83

~~~text
⚠️⚠️ **중복을 내가 다시 쟀고 지표가 의미 중복을 놓친다는 것을 확인했다** — 보고서 §0-3 기준(같은 출처를 공유하는 쌍의 정답·지문 토큰 자카드)으로 MLA 321문항을 재측정하면 **보고서와 같은 3쌍**이 나오지만, 같은 스캔을 AIF에 돌리면 **보고서의 6쌍 중 4쌍만** 걸린다 — 나머지 둘은 **표현이 달라 임계를 넘지 않는데 같은 사실을 묻는 실제 중복**이다(`prod-value.html`의 재무↔비즈니스 가치 분류 · `raidp03-bp02.html`의 편향 완화 후 검증). **지표는 하한이고 사람이 읽어 판정한다.** ⚠️⚠️ **렌더러 대조군이 자격증별 서식 차이를 잡았다** — SAA·CLF는 `sources`를 **한 줄 압축**(`{ "title": …, "url": … }`)으로 쓰는데 **MLA는 다중 행**이다. 선례의 렌더러를 그대로 옮겼다가 「손대지 않은 문항 바이트 재현」 대조군이 막았고(첫 줄 들여쓰기 + `sources` 서식 두 번), **대조군이 없으면 파일 전체 서식이 흔들려 리뷰 불가 diff가 된다.** ⚠️ **교체 쪽은 커버리지로 고른다** — `mla-t2-3-q14`는 **수렴 문제(K5)의 유일한 문항**이라 남기고 `q15`를 돌렸고, 20% 절충은 **q13의 과적합 맥락이 정본**이라 `q25`를 돌렸다. `skill`은 전부 원본 값을 유지해 Task 커버리지 집계가 어긋나지 않게 했다. ⚠️ **교체가 직전 배치의 가드를 지울 수 있다** — `mla-t2-3-q18`에는 §P3-M2가 붙인 **Clarify 상태 한 줄**이 있어 새 본문에도 유지해야 했고(그 가드가 지키는 자리다), `mla-t1-3-q1`은 **내 직전 가드의 대조군**이라 손대지 않았다.
~~~

### Part 84

~~~text
⚠️ **출처는 인용 사실을 담는 쪽만 남긴다** — `q25`의 새 본문은 `MLPERF04-BP05`에서 오므로 교차 검증 페이지를 뺐다. ⚠️ **콘솔 cp949 함정이 또 났다** — 렌더러 불일치 진단을 stdout에 쓰자 em dash에서 죽어, **진단은 파일로 쓰고 stdout은 ASCII만** 내게 고쳤다. 비자명한 공식 사실 3종: **CI 부호가 방향을 가리킨다**(`Positive … facet a has more … 1 … only facet a` · `Negative … facet d … -1` · `zero … perfectly equal partition`, 극단값 근처는 `substantial risk of making biased predictions`) · **업무 맥락이 우선 차원을 가른다**(`credit scoring … fairness and explainability` ↔ `real-time product recommendation … prediction speed and accuracy`) · **Debugger 내장 규칙은 작업당 최대 20개이고 추가 비용이 없다**. ⭐ **전수 재발 가드를 남겼다** — 「같은 출처를 공유하는 쌍의 정답 자카드 < 0.33」을 MLA 전수 불변식으로 걸고 **출처 공유 쌍이 200개 이상임을 먼저 단정**해 공허함을 막았다(대조군: **문자열 완전 동일 쌍 0건** — 그래서 자카드가 필요하다))으로 3,111, **AIF 중복 6쌍 해소 가드 22건**(`aif_duplicate_fix_test.dart` 신설 — 대조군 1 + 쌍별 3 × 6 = 18 + 전수 불변식·대조군 3.
~~~

### Part 85

~~~text
2026-11-06 2단 검토 §P1b-A3이고 교체한 6문항은 전부 드래프트다. **정답 인덱스·`skill`·`section`·`difficulty`·`verified` 전부 원본 보존.** ⚠️⚠️ **교체 방향은 「어느 목표가 그 사실을 소유하나」로 가르고, `exam_guides/AIF-C01.json` 목표 본문 실측이 내 추정 세 건을 뒤집었다** — 접지/관련성은 **5.1.5**(「할루시네이션 감지 방법 및 접지 기법」)가, 데이터세트 편향 완화는 **4.1.5**(「균형 잡힌 데이터세트」)가, 증류 과금은 **3.1.5**(「사용자 지정 접근법의 비용 절충점」)가 소유한다. 「어느 문항이 더 잘 쓰였나」로 고르면 그 Task를 공부하는 사람이 그 자리에서 그 사실을 못 만난다. ⚠️⚠️ **자카드 지표는 6쌍 중 3쌍만 잡았다**(교체 전 실측 ②0.74 · ⑤0.43 · ⑥0.33 — **①·③·④는 임계 아래**. 직전 배치가 「4쌍」으로 적어 둔 추정을 정정했고 HANDOFF의 두 자리도 함께 고쳤다). ⚠️⚠️ **`skill` 보존이 AIF에서 더 강한 제약이다** — `aif_questions_test`가 Task별로 「**모든 목표가 최소 한 문항에 덮인다**」를 단정하므로 교체 문항이 `skill`을 잃으면 커버리지 단정이 먼저 깨진다. ⚠️⚠️ **신규 소재는 그 Task의 기존 출제 주제를 전수 확인한 뒤 고른다** — `aif-t3-4-q14`가 이미 **작업 완료율**을 물어, 목표 3.4.5의 신규 둘은 남은 축인 **사용자 만족도**(`AGENTOPS02-BP04`의 네 피드백 경로 = 최소 설계)와 **상호 작용당 비용**(`assessing-costs.html`의 비용 범주 다섯과 실패 비용·과거 실패율·놓친 사업 기회)으로 가야 했다.
~~~

### Part 86

~~~text
전수 확인 없이 골랐으면 중복을 해소하며 새 중복을 만들었다. ⚠️⚠️ **공식이 암시적/명시적 피드백 예시를 서로 바꿔 적는 자리를 찾았다** — `preprod-hardening.html`은 엄지 평가를 **암시적**·복사와 재질의를 **명시적**으로 적는데 같은 가이드 `prod-monitoring-feedback.html`의 스키마는 `explicit_thumb`·`implicit_copy`로 **반대**다. **그 라벨은 소재로 쓰지 않았다**(99-gaps G-71). ⚠️ **AIF `sources`도 다중 행이다**(MLA와 같고 SAA·CLF의 한 줄 압축과 다르다) — 자격증마다 실측하고, 렌더러는 4파일의 **손대지 않은 문항을 바이트 단위로 재현**하는 대조군을 통과한 뒤에 썼다. ⚠️ **교체 대상 6문항의 id를 직접 참조하는 가드는 0건**이었다(MLA는 7건이라 지워야 했다 — 교체 전 `grep -rn`으로 먼저 센다). ⚠️ **`lastVerified`가 파일마다 달라**(세 파일 `2026-11-05` · `aif-t4-1`은 `2026-11-06`) 일괄 치환이 한 파일을 조용히 건너뛰었고 **횟수 단정이 WARN으로 드러냈다**. 비자명한 공식 사실 4종: **민감 정보 필터는 텍스트만 평가해 도구 사용 경로의 `toolUse.input`·`toolResult`·`toolSpec`의 PII를 차단도 마스킹도 하지 않는다**(공식 예가 「모델이 고객 이메일을 파일 쓰기 도구에 넘기면 마스킹되지 않는다」) · **피드백 네 경로**(자동 품질 지표·명시적 사용자 피드백·암시적 행동 신호·비즈니스 결과 지표)**를 모두 모아 하나의 파이프라인으로 보내는 것이 최소 실행 가능 설계**이고 고객 만족도는 비즈니스 결과 축이다 · **지연 최적화 추론은 사용량 쿼터에 도달하면 표준 지연으로 서빙되고 그 요청이 표준 요율로 과금된다**(프리뷰 릴리스, 기본값 `standard`, Llama 3.1 405B는 입출력 합계 **11K** 초과 시 표준 폴백) · **증류의 호출 로그 프롬프트-응답 쌍 경로는 작업에 지정한 교사 모델이 로그의 모델과 일치해야 하고 불일치면 그 로그가 사용되지 않는다**)으로 3,133, **§P1b-A4 등급 정정 가드 10건**(`aif_p1b_a4_fix_test.dart` 신설 — 대조군 2 + 불변 1 + 문항 4 + md 1 + 전수 2.
~~~

### Part 87

~~~text
2026-11-06 2단 검토의 **마지막 중복·겹침 트랙 항목**이고 `aif-t4-1-q11`은 드래프트다. **정답 인덱스·`skill`·`section`·`difficulty`·`verified` 전부 불변.** ⚠️⚠️ **사실 오류가 아니라 등급 결함이다** — 인용된 세 서술이 공식 페이지에 글자 그대로 실재한다(`The interpolated sample has a value of 0.7A + 0.3B.` · `You can't balance datasets containing column vectors.` · 거리 계산이 수치 특징만 쓴다). 결함은 ⓐ 해설이 구현 수준 수치까지 내려가고 ⓑ 오답 근거가 **제품 제약**에 기대며 ⓒ 그 도구의 접근 경로가 바뀐 것이다 — 목표 **4.1.5는 데이터세트의 편향·큐레이션**을 묻는 자리다. 그래서 **참인 문장을 「틀렸다」고 적지 않고 층만 올렸다**. ⚠️⚠️ **보고서 범위가 또 하한이었다** — 보고서는 문항 1건만 들었지만 같은 구현 세부가 **라이브 학습문서 `aif-t4-1.md`에도** 있었다(본문 §5 ③ + 참고자료 항목 제목). **문항 가드는 `.md`를 보지 않는다** → 금지 단정을 **aif 14편 + 문항 14파일 전수 집계**로 걸었다(2026-11-06 「PT 필수」 교훈의 재적용). ⚠️ **새 오답 보기의 단정 범위를 좁혔다** — 「범주별 손실 가중치 조정」은 공식 「데이터 균형 맞추기」 **연산자 셋에 들지 않는다**까지만 적는다(「AWS에 손실 가중치가 없다」는 거짓이다 — XGBoost `scale_pos_weight` 등).
~~~

### Part 88

~~~text
⚠️ **Data Wrangler는 닫힌 서비스가 아니라 접근 경로가 접혔다** — `studio-updated-migrate-ui.html`이 `The new Studio experience doesn't support the classic Data Wrangler UI, and you must create a Canvas application…`과 `Canvas provides data preparation features powered by Data Wrangler.`를 적으므로 처리는 **인용 유지 + 상태 명시**다. ⭐ **공식 시험 가이드 v1.1도 같은 방향으로 움직였다** — 목표 1.3.4 예시가 SageMaker 하위 기능(Data Wrangler·Feature Store·Model Monitor)에서 Bedrock·Amazon Quick·Kiro·SageMaker AI로 **교체**됐다(`97-repo-json-diff.md`). ⚠️ **탐지기 대조군이 「정정문 자신이 걸리지 않는다」를 함께 고정**한다 — 이 트랙에서 탐지기가 정정문을 거는 일이 반복됐다)으로 3,143, **SOA P3 세 건 + 표기 계열 가드 12건**(`soa_p3_review_fix_test.dart` 신설 — 대조군 3 + 불변 1 + `P3-SOA-2` 2 + `P3-SOA-3` 4 + `P3-SOA-4` 1 + 표기 전수 1. 2026-11-06 2단 검토 §4-1의 세 항목이고 손댄 문항 3개·학습문서 2편이 **전부 라이브**다.
~~~

### Part 89

~~~text
**정답 인덱스·`verified` 전부 불변.** ⚠️⚠️ **보고서가 제안한 용어를 그대로 쓰면 공식 한국어 표기를 어긋나게 만든다** — 보고서는 「**단순 자동 복구**가 빠져 있다」로 적었는데 **공식 ko 판의 표기는 「간소화된 자동 복구」**다(제목·목차·비교 표·주요 개념 전부 그 표기이고 「단순」은 0건). 게다가 **SOA는 그 표기를 이미 쓰고 있었다**(`soa-t1-4.md:130`) — 즉 「후자만 다룬다」는 전제가 틀렸고 실제로 빠진 것은 **기본 활성**이라는 사실이었다. ⭐ 거꾸로 **라이브 `saa-t2-3.md`가 「단순 자동 복구」를 2곳에 쓰고 있어**(레포 전수: SAA md 2 · SOA md 1) 보고서를 따랐다면 **비공식 표기를 SOA로 번지게** 했을 자리다 — 그래서 표기 계열을 **전수 0건**으로 함께 닫았다. ⚠️⚠️ **보고서 범위가 또 하한이었다** — 「유실될 수 있습니다」를 `q7` 하나로 적었지만 **같은 Task의 md에 3곳 더** 있었다(시험 포인트·흔한 함정·자가 점검). **문항 가드는 `.md`를 보지 않으므로** 금지를 **md + 문항 전수 집계**로 뒀다. ⚠️ **어형이 둘이라 리터럴로 세면 한쪽이 샌다** — 「유실될 수 있음」과 **「유실 가능」**이 갈려 정규식으로 센다(AIF 「PT 필수」 교훈의 재현). ⚠️⚠️ **16,000 IOPS와 1,000 MiB/s는 한 문장에 함께 있는 Outposts gp3 한도다** — `On Outposts, gp3 volumes support sizes up to 16 TiB, IOPS up to 16,000, and throughput up to 1,000 MiB/s.` 보고서는 1,000만 Outposts로 귀속했는데 **16,000도 같은 문장에 있다.** 그리고 gp2의 16,000은 「상한에 가까운 값」이 아니라 **5,334 GiB에서 도달하는 정확한 상한**이고 gp2 최대 처리량은 **250 MiB/s**라 1,000은 gp2의 값도 아니다(일반 리전 gp3는 베이스라인 3,000·125, 최대 80,000·2,000).
~~~

### Part 90

~~~text
⚠️ **단위 표기는 바꾸지 않았다** — `soa-t1-5`는 md 6곳·문항 3곳이 모두 `MB/s`로 **일관**돼 있어 `W2` 하나만 공식 `MiB/s`로 쓰면 학습자가 방금 읽은 보기와 어긋난다. 레포 전역 `MB/s` **66건**(saa 10 · soa 9 · dea 30 · mla 5 · dva 12)은 **별건**이고(Kinesis처럼 공식이 `MB/sec`로 적는 자리가 섞여 일괄 치환 불가) 가드는 **「한 문항 안에서 두 표기가 섞이지 않는다」**는 불변식으로 뒀다 — 나중에 정규화 배치가 와도 깨지지 않는다. ⚠️ **휘발성 메모리 손실은 단정이고 인스턴스 스토어 손실은 한정이다** — `data stored in volatile memory (RAM) will be lost` / `Data stored on instance store volumes (applicable to CloudWatch action based recovery only)`. 둘을 한 괄호에 묶으면 뒤쪽 한정이 사라지므로 **「인스턴스 스토어」와 「유실·손실」이 같은 줄에 있으면 `CloudWatch`도 있어야 한다**로 가드를 걸었다. ⚠️ **회피형 반박은 저작자도 참·거짓을 몰랐다는 신호다** — `q9`의 `W1`이 「인스턴스 세대 제약이 이 시나리오의 핵심이 아닙니다」로 「Nitro 전용」 주장의 참·거짓을 말하지 않았다. 공식은 `supported instances`로만 한정하고 간소화된 쪽에서 빠지는 것은 **메탈 인스턴스 크기**다.
~~~

### Part 91

~~~text
⚠️ **`soa_v11_topics_test`의 `changed` 맵은 날짜를 정확히 비교한다**(SAA의 하한 비교와 다르다) — `soa-t1-4.md`를 고치면 그 맵도 함께 올린다)으로 3,155, **CLF P3 다섯 건 가드 18건**(`clf_p3_review_fix_test.dart` 신설 16 + `content_format_test.dart` 이탤릭 전역 확장 2. 2026-11-06 2단 검토 §4의 `P3-1`·`P3-2`·`P3-4②`·`P3-5`·`P3-7`이고 **CLF 301문항은 전부 라이브**다. **정답 인덱스·`section`·`difficulty`·`verified` 전부 불변.** ⚠️⚠️ **보고서보다 한 걸음 더 들어간 자리** — `P3-7`은 「공식이 갈리니 해설에 6배 한 줄을 더하라」였는데, 실측하면 **문항이 이미 출처로 달고 있던 그 페이지**(`CHAP_AuroraOverview.html`)가 `Aurora delivers up to 6x the throughput of stock PostgreSQL and up to 6x the throughput of stock MySQL` 로 적는다. 즉 **인용 페이지에 「5배/3배」가 없다** — 이 레포가 반복해 밟은 「URL은 200인데 그 페이지에 인용 사실이 없다」 결함이다. 5배/3배는 **GovCloud(US) 안내서**에만 남아 있고 리전 부록보다 **주 가이드가 정본**이라, 6배를 앞세우고 5배/3배를 **공식 표현의 갈림**으로 함께 가르쳤다(`auroraextendedcontent`의 `SysBench` 가 6배의 근거).
~~~

### Part 92

~~~text
⚠️ **5배/3배는 거짓이 아니므로 금지하지 않는다** — 가드는 「5배/3배를 적는 파일은 6배도 적는다」는 집계형이고 **Aurora 문맥으로 좁힌다.** ⚠️⚠️ **보고서 집계가 문맥을 섞어 과대였다** — `P3-7`이 「`최대 5배`: clf md 1 · q 3 · **saa md 1 · q 1 · 발화 1**」로 적었는데 SAA 쪽 `5배`·`3배`는 **Aurora와 무관**하다(Kinesis 「5배 과대 추정」 · 「읽기 트래픽이 5배 급증」 · Lambda 폴러 「약 3배 빠른 스케일링」). ⚠️⚠️ **CLF md를 고쳐도 오디오를 재합성하지 않는다** — 세 근거를 실측했다: ① `sourceHash` staleness 검사는 `--md` 를 넘길 때만 발동하는 **선택 검사**이고 ② **전 19편이 이미 stale**(합성 이후 여러 배치가 md를 고쳤다. sha256은 `read_text` 의 LF 정규화 텍스트로 계산한다) ③ `publish_audio.py` 는 **md를 전혀 읽지 않는다**(`verify_all` 은 승인 문서의 R2 객체만 HEAD한다 — 38/38 PASS, exit 0 실측). 내용상으로도 `clf-t3-4` 대본의 「최대 5배」는 **GovCloud 페이지를 인용한 참인 문장**이므로 2026-11-06 CLF P2의 사용자 판정(**재합성 범위는 「거짓인 곳」**)이 그대로 적용된다. ⚠️⚠️ **`sources` 서식은 자격증이 아니라 파일마다 실측한다** — 메모리의 「SAA·CLF는 한 줄 압축」이 **CLF에서 틀렸다**: CLF 다섯 파일 전부 **다중 행**이고(`{ "title"` 0건 · `^        {$` 16~26건) SAA는 한 줄 압축이다.
~~~

### Part 93

~~~text
선례의 렌더러를 그대로 옮기면 리뷰 불가 diff가 난다. ⚠️⚠️ **`verified` 를 타이핑하지 않는 교체 기법** — q12 교체는 `"id"` 부터 `sources` 닫는 `],` 까지만 span으로 바꾸고 **`"verified"` 줄은 범위에서 제외**해 원본 값이 파일에 그대로 남게 했다(스크립트가 `'"verified"' in NEW` 를 단정해 기계로 막는다). ⚠️ **전역 이탤릭 가드는 조건이 둘 다 필요했다** — 마크다운 규칙(여는 별표 뒤·닫는 별표 앞이 공백 아님)만으로는 **백틱 안의 경로 글로브**가 걸린다(실측 거짓 양성 3건: `saa-t2-3` 2 · `soa-t5-3` 1). `_maskCodeSpans` 를 먼저 적용해야 0건이 된다. ⚠️ **느슨한 md용 탐지기를 문항에 그대로 쓰면 안 된다**(`saa-t3-7` 의 ALB 경로 규칙 2건). ⚠️ **보고서가 적지 않은 정답 인덱스를 추측했다가 가드가 잡았다** — `clf-t2-3-q1` 은 0이 아니라 **2**다. ⚠️ **검증되지 않은 「레거시 12개월 무료」·개편 날짜는 쓰지 않는다**(근거가 `repost.aws` 뿐이다 — 2026-11-06 배치의 판정을 그대로 따르고 **md 전수 금지 + 대조군**으로 고정했다). ⚠️ **프리 티어는 공식 작업 4.1·4.2 지식·기술 목록에 없다** — 그래서 md에 넣으면서 **범위 메모**를 함께 달았고(「구조만 알아 두고 공부 시간은 구매 옵션·데이터 전송·스토리지 계층에」) 그 메모를 가드로 고정했다.
~~~

### Part 94

~~~text
⚠️ **새 `###` 절은 `content_enrichment_test` 가 `> 🧠 원리:` 블록을 요구한다**(하한 = min(서브섹션, 8))—절을 추가하면 그 가드가 먼저 깨진다. ⚠️ **`P3-3`·`P3-4①`·`P3-6`·`P3-8`은 이미 닫혀 있었다**(죽은 URL 배치 · CLF P2 §P2-G · `clf_guide_sync_test.dart`) — **반영 전에 레포 실상태를 하나씩 센다**)으로 3,173, **SAA P3 네 건 가드 12건**(`saa_p3_review_fix_test.dart` 신설 — 대조군 3 + 불변 1 + §4-5 3 + §4-6 1 + §4-7 3 + §4-8 2. 2026-11-06 2단 검토 §4-5·4-6·4-7·4-8이고 손댄 문항 13개·학습문서 1편이 **전부 라이브**다. **정답 인덱스·`verified` 전부 불변.** ⚠️⚠️ **보고서만 보고 절대값을 지웠다면 레포의 결정 세 곳을 동시에 뒤집었다** — 보고서 §4-5는 「리전 한정을 병기하거나 절대값을 빼라」였는데, 레포는 이미 더 깊이 판정해 뒀다: `98-existing-gap.md`의 `G-4.4-13`~`15`가 AZ 간 **각 방향 $0.01/GB**(확인) · 인터넷 `$0.09/GB`(**직접 인용 미확보**) · DX `$0.02/GB`(**공식이 「예시」라고 밝힘**) · 포트 시간 요율(**미확보**)로 분류하고, `saa_gaps_b10b_test`가 「**이미 본문에 있는 단가는 건드리지 않는다**」를 못박았고, **`saa-t4-4.md:203·211`은 이미 한정을 적는다**.
~~~

### Part 95

~~~text
결함은 **문항만 그 한정을 빠뜨린 것**이었다(md가 옳고 문항이 거친 **역방향 잔존** — 이 트랙 네 배치 연속). 그래서 **수치를 지우지 않고 문항을 md 수준으로 끌어올렸다.** ⚠️⚠️ **보고서 범위가 또 하한이고 이번엔 크게 벗어났다** — 보고서는 3문항을 들었지만 전수 가드로 세니 **t4-4 15문항 중 11문항**이 한정 없는 절대 단가를 적고 있었다(q1·q2·q3·q4·q5·q6·q10·q11·q12·q13·q15). 11문항 전부에 같은 한정 한 줄을 붙여 **계열을 통째로 닫았다** — 3건만 고치면 전수 가드를 초록으로 만들 수 없다. ⚠️⚠️ **`$0.045`는 리전이 명시된 공식 산문에 있다** — `aws.amazon.com/vpc/pricing/`의 NAT 요금 예시가 `the same region of the US East (Ohio)`를 전제로 `For this region, the rate is $0.045 per hour.`를 적는다. ⚠️ **리전은 버지니아 북부가 아니라 오하이오**다(보고서는 리전을 적지 않았다 — 추측하지 않고 실측했다). 그리고 **인용하던 `nat-gateway-pricing.html`에는 단가가 하나도 없다**(과금 축만 적는다) — 2026-10-28 배치가 `q1`·`q10`·`q11`·`q15`에 쓴 규율대로 **단가가 산문으로 적힌 페이지를 함께 달았다.** ⚠️ **교차 AZ는 각 방향이다** — `network-cost-reduction`의 `($0.01/GB each way)`와 `cur-data-transfers-charges`의 `you're charged for both inbound and outbound traffic … you'll see two DataTransfer-Regional-Bytes line items`.
~~~

### Part 96

~~~text
⚠️ **공식 VPN 문구는 「고가용성」까지다** — `Each VPN connection includes two VPN tunnels which you can simultaneously use for high availability.` 이고 **부하 분산을 적지 않는다.** 터널을 묶는 ECMP는 **TGW 종단 + 동적 라우팅** 조건이고 정적 라우팅에서는 미지원이다. ⭐ **`saa-t3-8.md:175~177`은 이미 그 조건을 정확히 적어** 또 역방향 잔존이었다. ⚠️ **IP 차단은 NACL 전용이 아니다** — WAF `IP set match statement`가 `allow or block web requests based on the IP addresses that the requests originate from`이다. 보기 집합 안에서 NACL이 정답인 것은 그대로 두고 **「반드시」만 걷었다.** ⚠️ **미확보 사실을 새로 단정하지 않았다** — 「us-east-1에서는 DX가 인터넷보다 비싸다」는 근거가 `repost.aws` 뿐이라 쓰지 않았다. ⚠️ **explanation 끝에 문장을 더하는 span 삽입은 경계가 다음 문항으로 샐 수 있다** — `"wrongExplanations"`까지를 경계로 잡고 **그 구간에 `"id": "`가 없다**·**3,000자 미만**을 단정해 막았다. ⚠️ **SAA `sources`는 한 줄 압축**이고 CLF는 다중 행이다(파일마다 실측))으로 3,185, **MLA P3 세 건 가드 14건**(`mla_p3_review_fix_test.dart` 신설 8 + `mla_aif_question_propagation_test.dart` 신설 6.
~~~

### Part 97

~~~text
2026-11-06 2단 검토 §5 `P3-M2`·`P3-M3`·`P3-M5`이고 손댄 콘텐츠는 **전부 라이브**다. **정답 인덱스·`verified` 전부 불변**이고 이 배치는 **표기 변경과 구조 가드**라 사실 서술을 바꾸지 않았다. ⚠️⚠️ **`P3-M2`는 이미 닫혀 있었고 보고서의 ②가 옳았다** — 보고서는 `mla-t4-1-q19`·`q20`·`q21`에 **Model Monitor 상태 한 줄**이 없다며 ①(추가 + `mmTaughtIds` 13→16)과 ②(제외 이유를 적는다)를 냈는데, 실측하면 **세 문항은 이미 상태를 적는다** — Model Monitor가 아니라 **Clarify** 쪽이고 2026-11-06 P2 배치가 「가르치는 층」 기준으로 달아 뒀다. 세 문항의 출처가 전부 `clarify-model-monitor-*` 계열이라 **Clarify가 더 정확한 층**이고, Model Monitor 줄을 더 붙이면 같은 사실을 두 번 말한다. 보고서가 걱정한 오독도 **이미 생기지 않는다** → ②를 택하고 **제외를 가드로 고정**했다(목록 소스에 세 id가 없음 + 주석에 이유가 있음). ⚠️⚠️ **공식 한국어 표기는 「미세 조정」(띄어 씀)이다** — `ko_kr` Bedrock 사용자 지정 페이지가 「감독 미세 조정」·「강화 미세 조정」으로 적고 **「파인튜닝」은 0건**이며, 공식 시험 가이드 JSON도 목표 3.3을 「파운데이션 모델의 훈련과 **미세 조정** 프로세스 설명」으로 적는다.
~~~

### Part 98

~~~text
MLA가 **세 갈래**(`미세 조정` md 32 / `미세조정` md 32·문항 20 / `파인튜닝` md 8)였고 **AIF는 md 149·문항 118 전부 공식 표기**인 것이 대조군이었다. ⚠️ **보고서 범위가 또 하한** — 「파인튜닝」을 MLA 8건으로 적었지만 `dea-t1-2.questions.json`에 **1건 더** 있었고 **`content_index.dart`의 문서 제목에도** 있었다. 그래서 **명칭 규칙은 자격증 경계 없이 레포 전역**으로 쓴다. ⚠️ **앵커 `{#fine-tuning}`은 건드리지 않는다**(문항 `section`과 짝이 맞아야 한다) — 치환 함수가 **앵커 개수 불변**을 단정한다. ⚠️ **md `title:`을 바꾸면 `content_index.dart`도 바꾼다** — 둘을 묶는 동기화 테스트가 **없어서**(실측) 어긋나도 아무도 알려 주지 않는다. 새 가드가 md 프런트매터 title과 `ContentEntry` title의 짝을 단정한다. ⚠️⚠️ **`P3-M5`의 `_factRules`는 비어 있고 그 이유를 적었다** — 2026-11-07 실측으로 **MLA·AIF의 md 금지 문장은 전부 자기 배치 가드가 문항까지 함께 쓸고 있다**(`aif_p1b_a4_fix_test` md 14편 + 문항 14파일 · `mla_aif_p2_review_fix_test`의 md/문항 두 단정 · `aif_facts_test`의 「PT 필수」 전수 집계 · `dea_mla_p1_review_fix_test`).
~~~

### Part 99

~~~text
빈 목록은 아무것도 보장하지 못하므로 **값은 트립와이어**다 — `test/mla_*`·`test/aif_*` 중 등록 목록에 없는 파일이 생기면 깨져 「금지 문장을 옮기거나 등록하라」고 알린다(DEA 쪽 같은 장치가 2026-11-06에 **실제로 울려** 규칙 둘을 옮겼다). ⚠️ **비공허 하한은 추측하지 않고 실측해서 잡는다** — 「정본 표기를 담은 문항 ≥ 50」으로 썼다가 실측 **34**에 걸려 30으로 고쳤다. ⚠️ `reason: '$id'`는 `unnecessary_string_interpolations`로 analyze가 잡는다 — `reason: id`로 쓴다)으로 3,199, **SAA §4-9 1차 + §4-3 판정 가드 15건**(`saa_p3_source_fix_test.dart` 신설 — 대조군 2 + 불변 1 + 문항별 8 + 버스 한정 1 + 소개 유지 대조군 1 + 전수 집합 1 + §4-3 회귀 2. 손댄 문항 8개가 **전부 라이브**이고 **정답 인덱스·`verified` 전부 불변**이다. ⚠️⚠️ **「92건을 일괄 교체」가 아니라 「한 건씩 재면 몇 건은 교체 대상」이라는 추정이었고, 실제로 재니 그 말이 맞았다** — SAA 360문항 중 **출처가 전부 소개류 99건**, 그중 **2자리 이상 수치를 단정 27건**, 그 27건의 인용 페이지를 **전부 내려받아 수치 문자열로 탐침**해(대조군: SQS 소개 페이지에서 `1 MiB`·`4 days` 는 잡히고 `256 KB`·`30 second` 는 안 잡힌다) **수치가 하나도 없는 것 10건**을 얻었다.
~~~

### Part 100

~~~text
⚠️⚠️ **그 10건을 그대로 결함으로 세지 않았다** — 수치가 **문항이 만든 시나리오 값**이면 인용 페이지가 그 숫자를 담을 이유가 없고 담아야 하는 것은 **기제**다. 키워드로 다시 재서 `saa-t1-5-q11`(`lifecycle` 4·`backup plan` 11)·`saa-t2-1-q3`(`visibility timeout` 2)·`saa-t2-3-q7`(`minimum` 3·`desired` 4)을 **손대지 않았고**, 수치가 실재하는 6문항도 그대로 뒀다 — ⭐ **「소개 페이지 = 틀린 출처」가 아니라는 보고서의 경고가 실측으로 확인됐다.** 남은 **8문항**이 「인용 페이지에 그 사실이 없다」였다. ⚠️⚠️ **EventBridge 재시도 기본값은 버스 종류마다 다르다** — 문항이 「기본 5회 또는 300초」로 적는데 **클래식 규칙 대상은 24시간·185회**이고(`eb-rule-retry-policy.html`), 5회·300초는 **사용자 지정 이벤트 버스** 구독자의 기본값이다(`eb-custom-bus-retry.html` 의 표 — 같은 페이지가 `The defaults are shorter than a Custom Event Bus - Classic target's 24 hours and 185 attempts.` 로 차이를 못박는다). 숫자를 지우지 않고 **어느 버스의 기본값인지 한정**했다. ⚠️ **`n(n-1)/2` 는 산술이라 공식이 적지 않는다**(`mesh` 0건) — 공식이 적는 것은 **비전이성**이므로 `vpc-peering-basics.html` 을 달았다.
~~~

### Part 101

~~~text
⚠️⚠️ **`CHAP_` 접두사를 「소개류」 표식으로 쓰면 안 된다** — RDS 사용 설명서의 **장 접두사**라서 **gp3 수치가 실제로 적힌 `CHAP_Storage.html` 까지** 소개류로 잡힌다(이 가드가 실제로 그렇게 걸렸다). 소개 페이지인 것은 `CHAP_AuroraOverview` 쪽이다. ⚠️⚠️ **전수 탐지기는 측정 때와 같아야 한다** — 처음 `\d\d`(두 자리 숫자 아무거나)로 썼다가 집합이 **23건**으로 불어 판정 목록과 어긋났다(`RFC 1918`·`99.99%` 까지 걸린다) → **숫자 + 단위**로 좁혀야 목록이 유지된다. ⚠️ **또 정답 인덱스를 추측했고 가드가 잡았다** — 여덟 중 **네 개가 틀렸다**(q11·t3-2-q15·t3-4-q8·t3-5-q11). ⭐ **`§4-3` 은 고치지 않는다는 판정을 가드로 고정**했다 — 목록 머리말이 non-exhaustive 라 「목록에 없다」가 「범위 밖」이 아니고, 같은 보고서 `§4-4` 가 `saa-t4-3-q13` 을 「교과서적」이라 칭찬해 두 절이 엇갈린다. ⚠️ **bash `while read` 루프가 scratchpad 경로에서 조용히 0건을 돌렸다** — Python 에서 `subprocess` 로 curl 을 돌려 20/20 을 받았다)으로 3,214, **SCS-C03 P-01 예방 가드 3건**(`source_url_retired_test.dart`의 `retiredUrls` 목록에 **항목 하나가 테스트 하나**다 — 2026-11-08 범위 내 71개 서비스 상태 전수 확인에서 실측한 죽은 슬러그 셋을 더했고 **레포 콘텐츠에는 0건**이라 되살림 방지용이다.
~~~

### Part 102

~~~text
⭐ **후보 네 건 중 셋은 이미 목록에 있었다** — `wellarchitected/…/intro.html`·`AWSEC2/…/snapshot-lifecycle.html`·`snowball/…/whatissnowball.html`이 다른 트랙의 실측으로 들어와 있어, **서로 다른 트랙의 독립 측정이 같은 결론에 닿은 것이 확인됐다**. ⚠️ **`STS/latest/APIReference/welcome.html`은 살아 있는 `repost.aws` 문서가 지금도 링크한다** — 3자 페이지에서 URL을 베끼면 죽은 슬러그를 인용한다(개념 정본은 `IAM/latest/UserGuide/id_credentials_temp.html`). ⚠️ **`codeguru/latest/security-ug/…`만 신호가 다르다** — 리다이렉트가 아니라 **진짜 `404 r=0`**(= 가이드 자체가 없다)이고 **공식 AWS Lifecycle Changes 세 목록에도 없다**: 「목록에 없다 ≠ 살아 있다」. ⚠️⚠️ 이 측정에서 **탐지기가 두 번 조용히 실패했다** — 고정 문구 `no longer open to new customers`가 **`be` 한 낱말**에 뚫려 **알려진 양성 `CloudTrail Lake`가 0건**이었고(「PT 필수」의 「된」 한 글자와 같은 계열), 이 환경의 **`grep -iF`가 en dash가 든 파일에서 SIGABRT(rc=134)로 죽어** 71개 전부 「0건 일치」가 됐다.
~~~

### Part 103

~~~text
**둘 다 「문제 없음」으로 읽히므로 알려진 양성 대조군을 통과시키기 전의 0건은 결과가 아니다**)으로 3,217, **SCS-C03 가이드 동기화 가드 13건**(`scs_guide_sync_test.dart` 신설 — 대조군 3 + 구조 4 + 교체 4 + 금지 2. P-03으로 레포 `exam_guides/SCS-C03.json`의 기술 본문 2건을 공식 전문으로 교체해 **70/70 바이트 일치**로 만들었다. ⭐ **교체 전에 70개를 전수 재측정했다** — 「개정 표가 한 줄인데 번역이 바뀐」 자리가 바로 이 건이라 11-06 이후 세 번째 차이가 생겼을 수 있었고, 재측정 결과 **차이는 정확히 그 2건**이었다(대조군 68건 일치). ⚠️⚠️ **`기술 6.2.4`는 「옛 문구 0건」 가드를 쓸 수 없다** — 마침표만 추가되어 **옛 문구가 새 문구의 접두사**다. 다른 배치들의 금지 관례를 그대로 쓰면 **교체한 공식 문구가 스스로 걸려 영원히 레드**가 된다(AIF `Amazon Q` ⊂ `Amazon Quick`과 같은 형태) → **정확한 일치로 고정**하고 접두사 관계 자체를 대조군으로 단정했으며, 보조 단정은 「어떤 기술도 `(AWSRAM))`으로 끝나지 않는다」다. ⚠️ **치환 앵커도 닫는 따옴표까지 포함해야 한다**(본문만으로는 매칭이 모호하다). ⚠️ **공식 쪽 오기 `(AWSRAM)`은 그대로 넣는다** — JSON은 가이드 전사이고 서비스를 부르는 층(`AWS RAM`, D-05)과 다르다.
~~~

### Part 104

~~~text
⚠️ **조사 노트의 Task별 기술 수가 틀려 함께 고쳤다** — `1.3`·`4.1`·`4.2`를 「각 4개」로 적었는데 **공식은 2·3·5**이고 **가장 얇은 Task는 `1.3`(2개)**이다(합계 70과 D4의 8개는 맞았다). ⚠️ **`guideVersion`은 추가하지 않았다** — 그 필드를 가진 것은 12개 JSON 중 **AIF·SOA 둘뿐**이라 부재가 관례다)으로 3,230, **SCS-C03 도메인 1 학습문서 3편 배치 18건**(`scs_doc_format_test.dart` 신설 15 = 3편 × 4 + 「시험 형식은 `scs-t1-1`에만」 1 + **도메인 1 저작 규율 2** + `all_content_parse_test`가 디렉터리를 순회해 자동으로 늘어난 3. ⚠️ **새 자격증의 첫 배치는 포맷 가드를 직접 만들어야 한다** — `content_enrichment_test`는 **명시 허용 목록**(clf 19 · saa 24 · soa 20)이라 신규 자격증을 강제하지 않는다. SCS 판은 AIF 판 다섯 줄을 그대로 옮기고 **저작 규율 2건을 더했다**. ⚠️⚠️ **SCS는 도메인이 6개다 — 이 레포에서 처음이다**(다른 자격증 4개, SOA·AIF 5개). 가드의 `domainNames` 표나 `content_index` 배분을 5개로 줄이면 도메인 6이 조용히 비켜 간다. ⚠️⚠️ **저작 규율 가드 둘이 이 배치의 핵심이다** — ① `Security Hub`를 언급하는 문서는 `Security Hub CSPM`도 한 번은 써야 한다(**공식 what-is 제목이 「Introduction to AWS Security Hub CSPM」**이고 가이드가 적는 「AWS Security Hub」는 **OCSF로 노출 조사 결과를 내는 다른 제품**이다 — 저작 결정 D-09) ② **공식 `기술 1.2.2`가 예시로 드는 「CloudWatch Logs 에이전트」는 폐지된 구 에이전트다**("The older logs agent is deprecated" · IMDSv2에서는 통합 에이전트 **필수** · Python 2.6~3.5만 · **AL2에서 폐지, AL2023에는 패키지가 없다**) — 축을 **통합 CloudWatch 에이전트**로 두고 구 에이전트를 언급하면 **폐지 상태를 함께 적게** 가드가 강제한다(D-12).
~~~

### Part 105

~~~text
⚠️ **「Conformance Packs」의 한국어 표기가 셋으로 갈린다** — SCS 가이드 **「준수 팩」** / SOA 가이드 「규정 준수 팩」 / AWS Config 한국어 제품 문서(기계 번역) 「적합성 팩」. 2026-10-29 SOA 전파 가드가 「적합성 팩」을 **구식으로 판정해 13개소 정정**한 것은 **SOA 가이드 기준으로 옳고**, SCS는 **SCS 가이드 표기**를 쓴다(D-11 — 자격증별로 따로 둔다). ⚠️ **인용 URL 27개를 전수 실측**(전부 `200 r=0`)하고 **프런트매터 `url:`과 「출처」 절 백틱 경로를 기계로 대조**해 세 파일 모두 누락·초과 0건을 확인했다 — 「출처에 URL은 적었는데 본문이 다른 페이지를 인용」하는 이 레포의 반복 결함을 막는 쪽이다. ⚠️ **문항은 아직 저작 전이라 `questionsAsset`이 가리키는 파일이 없다** — `questionCount: 0`이면 `hasQuestions`가 false라 로더가 긁지 않고 `content_index_test`의 불변식도 `existsSync`로 먼저 처리한다(MLA·DEA·AIF가 같은 순서로 들어왔다))으로 3,248, **SCS-C03 도메인 2 학습문서 2편 배치 10건**(`scs_doc_format_test.dart`의 `scsTaskIds`에 2편 추가 = 가드 2 × 4 = 8 + `all_content_parse_test` 자동 2.
~~~

### Part 106

~~~text
⚠️ **집계형 테스트 셋은 편수와 무관하게 고정이다** — 「시험 형식은 `scs-t1-1`에만」과 저작 규율 2건은 `scsTaskIds`를 순회하는 **한 테스트**라 편수가 늘어도 수가 변하지 않는다. 그래서 **첫 배치는 `편수 × 5 + 3`(18)이고 둘째부터는 `편수 × 5`(10)**다. ⚠️⚠️ **G-29 규율이 첫 적용에서 두 건을 잡았다** — 저작 전에 그 Task가 드는 예시 서비스의 상태를 확인했더니 ① **`Amazon Application Recovery Controller`의 준비 상태 확인이 2026-03-31 공지로 유지 관리**이고 **공식 자신이 「장애 중 실패 조치의 임계 경로에서 쓰도록 의도된 것이 아니다」**라고 적는다(그 기능을 복구 경로로 설계하는 보기는 공식과 어긋난다) ② **자동 포렌식 오케스트레이터는 이름이 `Automated Forensics Orchestrator for Amazon EC2 **and EKS**`로 바뀌고 문서가 자신을 「Guidance」로 부른다**(공식 가이드는 아직 EC2만 적는다 — G-07 보강). ⚠️⚠️ **`AWS Security Incident Response`가 어느 공식 목록에도 없다**(범위 내 71개에도, 범위 외 2개에도) — 도메인 2의 주제를 정면으로 다루는 관리형 서비스인데 가이드가 이름을 들지 않는다. **CLF 범위 메모 관례를 적용해 구조만 소개하고 문항으로 만들지 않는다**(D-13 · G-33).
~~~

### Part 107

~~~text
⚠️ 비자명한 공식 사실 넷: **Shield Advanced 구독은 표준 WAF 비용을 1,500 WCU·기본 본문 크기까지만 덮고** 자동 L7 완화를 켜면 **150 WCU 규칙 그룹**이 보호 팩 사용량에 더해진다 · **FIS 중단 조건은 내가 정의한 CloudWatch 알람**이고 **Resilience Hub 안에서 FIS 실험을 만들 수 있다** · **메모리 수집은 SSM Run Command로 SSM 문서를 실행**하고 덤프를 **포렌식 계정 S3**에 OS·커널 태그와 함께 저장하며 **격리 플래그가 `true`면 수집 결과와 무관하게 격리된다** · **디스크 증거는 두 번 복사한다**(공유 KMS 키로 복사·공유 → **포렌식 계정에서 포렌식 KMS 키로 재복사** — 원본 계정 침해·공유 스냅샷 삭제 대비). ⚠️ 인용 URL은 **5편 전체 고유 37개를 전수 실측**(전부 `200 r=0`)하고 **프런트매터 ↔ 「출처」 절 기계 대조**로 누락·초과 0건을 확인했다), **SCS-C03 도메인 3 학습문서 3편 배치 18건**(`scs_doc_format_test.dart`의 `scsTaskIds`에 3편 추가 = 가드 12 + 「도메인 3 저작 규율」 **3** + `all_content_parse_test` 자동 3. ⚠️ **첫 배치 `편수 × 5 + 3` · 둘째 `편수 × 5` 뒤에 「규율 가드를 더하는 배치」가 `편수 × 5 + 신규 집계 수`가 된다** — 도메인 3은 G-29 실측이 셋을 찾아 전수 집계 가드 3건을 더했다.
~~~

### Part 108

~~~text
⚠️⚠️ **새 규율 가드 셋은 「공식 가이드가 드는 이름 자체가 닫혔거나 부분 종료된」 자리를 고정한다** — `WAF Classic`(2026-10-07 완전 종료)·`Inspector Classic`(2026-05-20 완전 종료)을 언급하면 **종료 상태**를, `CodeGuru`를 언급하면 **지원 종료**를(사용자 안내서가 404라 기능 서술의 근거가 없다), `Q Developer`를 언급하면 **IDE 플러그인 한정**을(서비스 전체 종료가 아니다) 함께 적게 강제한다. ⚠️ 규칙은 **파일별이 아니라 자격증 전수 집계**다 — 2026-11-06 AIF 「PT 필수」가 파일별 리터럴 가드를 어형 하나로 뚫고 라이브에 남은 뒤로 사실 단정은 저작된 전 문서를 센다. ⭐⭐ **D-08의 열린 항목이 해소됐다 — GenAI OWASP Top 10의 근거가 docs 안에 있다**(G-37): `prescriptive-guidance/latest/agentic-ai-security/owasp-top-ten.html`이 그 가이드의 통제를 **OWASP Top 10 for LLM Applications 2025**에 번호 단위로 매핑한다. 가장 시험다운 사실은 **`Deploy Amazon Bedrock Guardrails`가 `LLM01`·`LLM02`에만 달린다**는 것이고, `LLM06`(과도한 대행)은 **에이전트 범위 결정·비상 종료**, `LLM10`(무제한 소비)은 **엣지 속도 제한**이라 **도메인 3 안에서 작업 3.1과 3.2가 이어진다**.
~~~

### Part 109

~~~text
⚠️⚠️ 비자명한 공식 사실 여섯: **WAF 본문 검사 한도가 리소스 유형마다 다르다**(ALB·AppSync **8 KB 고정** / CloudFront·API Gateway·Cognito·App Runner·Verified Access·Bedrock AgentCore Gateway **기본 16 KB·최대 64 KB**, CRS 본문 규칙은 `Continue`라 **한도 초과분이 검사 없이 통과**한다 — G-38) · **CloudFront 지리 제한은 차단한 요청을 WAF로 전달하지 않는다**(허용분만 전달 → 겹쳐 켜면 로그·지표·속도 집계에서 사라진다. 공식이 **「지리 + 다른 조건이면 WAF geo match를 쓰고 CloudFront 기능은 쓰지 마라」**고 적는다. ⚠️ 덤으로 **관리형 인증서 검증 경로 `/.well-known/pki-validation/`은 지리 제한에서 제외되고 WAF가 막으면 갱신이 실패**한다 — G-39) · **GuardDuty 런타임은 ECS on Fargate는 되고 EKS on Fargate는 안 된다**(비대칭이 공식 서술에 있다 — G-40) · **포트 포워딩·SSH로 연결한 Session Manager 세션은 로깅되지 않는다**(SSH가 TLS 안에서 전부 암호화하고 Session Manager는 터널 역할만 한다 → 「모든 세션 기록」 요건은 **IAM에서 그 두 경로를 막는 것까지** 설계다. ⚠️ 레거시 콘솔 페이지는 **2026-12-31 폐지** — G-41) · **Network Firewall이 VPC 피어링·클라이언트 IP 보존 Global Accelerator·EC2 AmazonProvidedDNS를 검사하지 못한다**(그래서 동-서 검사는 **TGW 경유 검사 VPC**로 가고 **어플라이언스 모드**가 필수다 — 끄면 응답이 다른 AZ 엔드포인트로 가서 **드롭**된다 — G-42) · **MACsec은 점대점 L2라 여러 세그먼트를 지나는 종단 간 암호화가 아니다**(**SAK는 사전 공유가 아니라 CKN/CAK에서 유도**되고 자동 교체되며, **정적 CAK 모드만** 지원하고 키체인은 **3쌍**까지, 기본 모드는 **`should_encrypt`**로 협상 실패 시 **비암호화 폴백**이다).
~~~

### Part 110

~~~text
⚠️ **NACL이 아예 평가하지 않는 트래픽이 일곱**이다(Amazon DNS·DHCP·**EC2 인스턴스 메타데이터**·**ECS 작업 메타데이터**·Windows 라이선스 활성화·**Amazon Time Sync**·기본 VPC 라우터 예약 IP) — **IMDS는 NACL로 막을 수 없고** 메타데이터 옵션으로, **Route 53 Resolver DNS는 DNS Firewall**로 다룬다. ⚠️ **방법론 재발** — `agentic-ai-security`의 통제 제목에서 슬러그를 추정했더니 가이드 인덱스로 리다이렉트됐다(G-26의 「링크 텍스트에서 유도하지 않는다」와 같은 실패 — **목차에 있는 URL만 쓴다**, G-43). ⚠️ 공식 WAF 문서가 **「보호 팩(protection pack)」으로 전환 중**이라 레포는 **병기**한다(D-14 · G-44). ⭐ 인용 URL은 **3편 고유 39개를 `-sL`로 전수 실측**(전부 `200 r=0`, 대조군: 틀린 슬러그는 `200 r=1` → 가이드 인덱스)하고 **프런트매터 ↔ 「출처」 절 기계 대조**로 누락·초과 0건을 확인했다 — 이로써 **8/16편**이고 도메인 3이 끝났다), **SCS-C03 도메인 4 학습문서 2편 배치 14건**(`scs_doc_format_test.dart`의 `scsTaskIds`에 2편 추가 = 가드 2 × 4 = 8 + 「도메인 4 저작 규율」 **4** + `all_content_parse_test` 자동 2.
~~~

### Part 111

~~~text
도메인 4는 **20%로 최대 비중인데 Task가 둘뿐**이라 기술 하나가 다른 도메인보다 깊게 출제된다(작업 4.1 기술 3개 · 4.2 기술 5개). ⚠️ 배치당 증가는 `편수 × 5 + 신규 집계 수`라는 세 번째 공식이 다시 성립했다(2 × 5 + 4 = 14). ⚠️⚠️ **착수 선결이던 `G-23`을 실측해 해소했고 가설보다 날카로운 갈림길이 나왔다** — **정책 시뮬레이터는 RCP를 지원하지 않는데**(`does not support resource control policies (RCPs)`) **Access Analyzer 정책 검증에는 RCP 전용 검사가 있다**(`Policy size exceeds RCP quota`·`RCP syntax error principal`·`RCP missing related principal condition key`). 그래서 「RCP가 막는지 시뮬레이터로 확인」이 거짓이고, 그 서술을 **전수 집계 가드**로 막았다. ⚠️⚠️ **그 가드를 처음 `RCP` 약어만으로 써서 「리소스 제어 정책」이 비켜 갈 상태였다** — 2026-11-06 AIF 「PT 필수」가 **「된」 한 글자**로 뚫린 것과 같은 계열이라 트리거를 `RCP|리소스 제어 정책`으로 넓혔다(G-53). ⚠️⚠️ **그리고 그 가드가 정당한 줄 둘을 잡았다** — 자가 점검 **질문 지문**(틀린 믿음을 제시하고 바로 아래 정답이 정정한다)과 **영문 원문 인용**(`"does not support"`).
~~~

### Part 112

~~~text
선례대로 **문구를 바꾸지 않고** 예외를 성질로 좁히고 **예외 줄 수를 1로 대조군 고정**했으며 허용 서술에 `does not support`를 더했다. ⚠️⚠️ **G-29 규율의 네 번째 적용이 셋을 찾았다** — **SMS 문자 기반 MFA는 지원이 종료**됐는데 **공식 `AWS Lifecycle Changes` 134항목에 없다**(G-16 재현. 공식 MFA 유형은 **패스키·보안 키 / 가상 인증자 앱 / 하드웨어 TOTP 토큰 셋**) · **`Simple AD`**(MAINT 2026-06-30)와 **`Cognito Sync`**(MAINT 2026-06-30)는 닫혔는데 **Directory Service what-is 페이지가 Simple AD를 세 선택지 중 하나로 그대로 소개하고 상태를 적지 않는다**. ⚠️⚠️ **공식 내부 어긋남을 하나 더 찾아 D-15로 처리했다** — 권한 경계와 리소스 기반 정책의 관계를 `troubleshoot_access-denied.html`은 「제한받지 않는다」 한 줄로 적지만 `access_policies.html`·`access_policies_boundaries.html`은 **`Principal`에 역할 ARN을 적으면 명시적 허용이 필요하고 역할 세션 ARN·사용자면 필요하지 않다**고 적는다. **더 구체적인 쪽을 정본으로 삼고 그 어긋남을 학습문서에 인용 블록으로 명시**했다(문항은 정밀한 쪽만).
~~~

### Part 113

~~~text
비자명한 공식 사실 다섯: **MFA를 받는 STS API는 `AssumeRole`·`GetSessionToken` 둘뿐**이고 **세션 정책을 못 받는 것은 `GetSessionToken` 하나**이며 **콘솔 SSO는 `GetFederationToken`만** 된다 (`GetCallerIdentity`는 **권한이 필요 없고 명시적으로 거부돼도 호출된다**) · **미리 서명된 URL의 실제 만료는 설정값과 서명에 쓴 자격 증명 수명 중 먼저 오는 쪽**(역할 세션은 기본 1시간 · EC2 인스턴스 프로파일 약 6시간 · 취소·삭제·비활성화 시 즉사) · **불완전 ARN은 ID 기반 정책에서 와일드카드로 채워지지만 세션 정책에서는 `MalformedPolicyDocumentException`**이고 **`user/*`는 경로가 있는 사용자까지 매칭한다** · **외부 ID는 제3자가 생성·관리한다**(`you don't come up with it on your own`, 역할 ARN은 비밀이 아니다) · **Roles Anywhere의 신뢰 경계는 계정 수준**이라 앵커를 나눠도 격리가 없고 **조직 수준 제어와 자동 통합이 없다**. ⚠️ **권한 세트가 못 하는 것이 두 작업을 잇는다** — 사용자 지정 신뢰 정책·역할 태그·**구성 가능한 역할 경로**가 필요하면 **IAM 계정 액세스 관리자**이고, 그 「역할 경로」가 `기술 4.2.1`의 IAM 경로다(G-51).
~~~

### Part 114

~~~text
⚠️ **`repost.aws`를 근거로 쓰지 않았다** — 상위 검색 결과가 「시뮬레이터는 조건이 있는 SCP를 테스트할 수 없다」고 적는데 **현행 docs는 조건 키와 리소스 범위를 평가한다**고 적는다. ⚠️ **긴 md 를 Write 로 쓰다 한 편이 잘렸다** — 복구는 **구조 단정(질문 6·열림 6·닫힘 6·출처 15)을 먼저 둔 스크립트**로 했다. 저작 뒤에는 **가드 실행 전에 구조를 기계로 센다**. ⭐ 인용 URL은 **2편 고유 29개를 `-sL`로 전수 실측**(전부 `200 r=0`, 대조군 둘 재현)하고 **프런트매터 ↔ 「출처」 절 기계 대조**로 누락·초과 0건을 확인했다 — 누계 **10/16편**)으로 **3,290**, **SCS-C03 도메인 5 학습문서 3편 배치 19건**(`scs_doc_format_test.dart`의 `scsTaskIds`에 3편 추가 = 가드 3 × 4 = 12 + 「도메인 5 저작 규율」 **4** + `all_content_parse_test` 자동 3. ⚠️ `편수 × 5 + 신규 집계 수`가 세 배치 연속 성립했다(3 × 5 + 4 = 19). ⚠️⚠️ **G-29 규율 다섯 번째 적용이 이 트랙에서 가장 날카로운 것을 찾았다** — 공식 `기술 5.2.2`가 데이터 무결성 수단으로 드는 **「S3 Glacier 저장소 잠금」이 신규 고객에게 닫힌 서비스의 기능**이다(금고와 저장소 잠금은 **2012년 REST API 기반 독립 Amazon Glacier 서비스**의 것이다).
~~~

### Part 115

~~~text
⭐ **이번엔 상태가 문서에 있다** — Glacier 개발자 안내서의 **모든 페이지**가 `This page is only for existing customers of the Amazon Glacier service using Vaults…` 배너를 단다(Simple AD는 반대로 서비스 페이지에 상태가 없었다). ⚠️⚠️ **S3 Glacier 스토리지 클래스는 정상**이라 가드 트리거를 `Glacier` 전체가 아니라 **「저장소 잠금 / Vault Lock」**으로 좁혔다 — 넓게 걸면 **정상인 스토리지 클래스까지 닫힌 것으로** 가르친다. ⚠️ **날짜는 공식 안에서 갈린다**(whats-new는 2025-11-07 유지 관리 · 요금 페이지는 2025-12-15 신규 고객 차단) → **날짜를 단정하지 않고 「신규 고객에게 열려 있지 않다」까지만** 적었다(G-55). ⚠️⚠️ **`G-28`도 해소했다** — `기술 5.3.4`의 두 예시 중 **`Amazon SNS 메시지 데이터 보호`가 그 문서 자신의 Important로 `no longer available to new customers`**를 적어, 축을 **CloudWatch Logs 데이터 보호 정책**으로 두고 그 **비소급 성질을 「보존 가드」**로 고정했다(금지가 아니라 **참인 문장이 사라지는 것**을 막는 쪽 — AIF 선례, G-56). ⚠️⚠️ **공식 내부 어긋남 둘을 더 찾아 D-16으로 처리했다** — **S3 서버 측 암호화 선택지**가 본문 `four mutually exclusive options` ↔ 같은 페이지 소제목 **다섯**(SSE-FSX 포함, G-58)이고 **VPC 엔드포인트 유형**이 docs 개념 페이지(`Tunnel` 포함) ↔ PrivateLink FAQ `five different types`(G-59)로 갈린다.
~~~

### Part 116

~~~text
**둘 다 개수를 묻지 않는다.** ⚠️⚠️ **최근 바뀐 기본값 둘이 교재를 낡게 만든다**(G-60) — 2023-01-05부터 **모든 새 객체 업로드가 SSE-S3로 자동 암호화**되고, **2026년 4월부터 새 범용 버킷(및 SSE-C 객체가 없는 기존 버킷)에서 SSE-C가 비활성화**돼 `PutBucketEncryption`으로 의도적으로 켜야 한다. ⚠️⚠️ **ALB 기본 보안 정책이 생성 경로마다 다르다**(G-61) — **콘솔은 `ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09`, CLI·CloudFormation·CDK는 `ELBSecurityPolicy-2016-08`**(TLS 1.0·1.1 포함)이라 **IaC로 배포하는 조직이 그대로 밟는다**. 그리고 **백엔드 연결 정책은 고를 수 없고** 리스너 정책 종류가 자동으로 정한다 · **ALB는 사용자 지정 보안 정책을 지원하지 않는다** · **ELB 조건 키를 IAM·SCP에 써서** 쓸 수 있는 정책을 제한한다. ⚠️⚠️ **전송 중 암호화 계층 넷을 섞으면 어느 쪽이든 거짓이 된다**(G-62) — **중간 홉(TGW·로드 밸런서)이 끼면 Nitro 인스턴스 간 하드웨어 암호화는 깨지지만**(EKS 모범 사례) **AZ 간·리전 간 물리 계층과 VPC·TGW 피어링 벌크 암호화는 남는다**. 비자명한 공식 사실 다섯: **Object Lock 보존 유형이 고정과 가변 둘**이고 가변은 **이벤트 보존을 해제할 때** S3가 만료일을 정한다(준수 모드는 **루트도 못 지운다**) · **잠긴 EBS 스냅샷은 IAM 권한과 무관하게 누구도 삭제할 수 없고 잠금·해제에 추가 비용이 없다**(그래서 **DLM이 보존 정책과 무관하게 지우지 못한다**) · **버킷 정책으로 S3 수명 주기의 삭제·전환을 막을 수 없다**(모든 보안 주체를 거부해도 정상 동작한다 — 보존이 요건이면 Object Lock이다) · **EFS는 IA를 거치지 않고 Archive로 갈 수 없고** Archive는 **Elastic 처리량 + General Purpose 성능 모드**만 · **FSx for Lustre 자동 일일 백업은 Persistent + S3 미연결 독립 파일 시스템만**이고 **보존 기간 기본값이 0일(끔)**이다.
~~~

### Part 117

~~~text
⚠️ **「설정을 바꿔도 기존 것은 그대로」가 이 도메인에 셋**이다(S3 기본 암호화 · CloudWatch Logs 데이터 보호 정책 · **KMS 키 회전은 데이터를 재암호화하지 않는다**) — 한 묶음으로 가르쳤다. ⚠️ **Secrets Manager 회전은 Lambda가 필수가 아니다** — 관리형 회전과 관리형 외부 보안 암호 회전은 **Lambda를 쓰지 않는다**(교대 사용자 전략은 **보안 암호 둘**이 필요하다). ⚠️ **방법론이 두 번째로 값을 했다**(G-63) — 도메인 4에서 Write가 파일을 자른 뒤 규율로 삼은 **저작 직후 구조 단정**이 이번에는 `scs-t5-3`의 **요약 불릿 11개(상한 10)**를 **가드 실행 전에** 잡았다. ⭐ 인용 URL은 **3편 고유 38개를 `-sL`로 전수 실측**(전부 `200 r=0`)하고 **대조군 셋**(있는 가이드의 없는 슬러그 `200 r=1` · 없는 가이드 접두사 `404 r=0` · `aws.amazon.com` 없는 경로 `404 r=0`)을 재현했으며 **프런트매터 ↔ 「출처」 절 기계 대조**로 누락·초과 0건을 확인했다 — 누계 **13/16편**)으로 **3,309**, **SCS-C03 도메인 6 학습문서 3편 배치 21건**(`scs_doc_format_test.dart`의 `scsTaskIds`에 3편 추가 = 가드 12 + 「도메인 6 저작 규율」 **5** + **D-11 표기 가드 1** + `all_content_parse_test` 자동 3 — 이로써 **SCS-C03 공식 Task 16개 전부 저작**이다.
~~~

### Part 118

~~~text
⚠️ `편수 × 5 + 신규 집계 수`는 이 배치에서 **+1**이 더 붙었다(아래 D-11 결함 때문에 신설한 가드). ⚠️⚠️ **테스트 수의 증가와 레드 수는 다르다** — 증가는 예측대로 20인데 **레드는 19**였다: `scsTaskIds`를 순회하며 **`existsSync` 없이 파일을 읽는 기존 집계 테스트 2건**(「시험 형식은 `scs-t1-1`에만」·「Security Hub를 CSPM과 갈라 쓴다」)이 함께 레드가 되고 파일이 생기면 녹색으로 돌아온다(도메인 3·4·5 그룹은 `docOf`가 `existsSync`를 쓴다). ⚠️⚠️ **가드가 실제 결함을 잡았다** — `scs-t6-3`이 교차 참조 **두 곳에서 한정 없이** 「Control Tower 사전 제어는 비준수 리소스를 프로비저닝하지 않습니다」로 단정하고 있었다. **두 「사전」을 섞으면 어느 쪽이든 거짓이다**(G-67): **사전 제어는 막지만 `preCreate`·`preUpdate` 후크라 CloudFormation 경로 한정**이고(`these controls may not affect requests that are made directly to services through the AWS console, through AWS APIs, or through other means such as AWS SDKs, or other Infrastructure-as-Code (IaC) tools`) **Config 사전 평가는 수정하지도 배포를 막지도 않는다**(`Proactive rules do not remediate resources that are flagged as NON_COMPLIANT or prevent them from being deployed`).
~~~

### Part 119

~~~text
⚠️ **요구 토큰을 `우회`로 두면 안 된다** — `기술 6.1.5`의 **비상용 우회 절차**가 같은 문서에 있어 엉뚱한 이유로 통과한다(공식 핸들러 이름으로 고정). ⭐⭐ **착수 선결 ①이던 `G-24`가 노트보다 강하게 해소됐다** — 공식이 이제 **정책 범주를 직접 선언**한다(`orgs_manage_policies.html`의 요약 표에 **`Policy category` 열**이 있고 `AI services opt-out policy` 행이 **`Declarative`**, 선언적 정책 페이지는 **SCP/RCP/선언적 3열 비교표**를 싣는다). 그 표가 도메인 6의 중심 비대칭 셋을 준다 — **관리 계정 영향 · 서비스 연결 역할 통제 · 유효 정책 보기**가 모두 **SCP 아니오 · RCP 아니오 · 선언적 예**다. ⚠️⚠️ **다만 선언적 정책 유형의 개수는 묻지 않는다** — 목록이 **세 곳에서 다르다**(전용 페이지 `Topics`는 Shield Network Security Director 포함 / 정책 관리 페이지 불릿은 없음 / 같은 페이지 요약 표는 Shield·GuardDuty 행 없음, G-66). ⚠️⚠️ **G-29 여섯 번째 적용이 둘을 찾았다** — `기술 6.3.2`가 예시로 드는 **`AWS Audit Manager`가 신규 고객에게 열려 있지 않고**(그리고 **증거를 모으지만 준수 자체를 평가하지 않는다**), `기술 6.2.4` 범위의 **`Service Catalog AppRegistry`가 2026-07-30부터 신규 고객 차단**이다.
~~~

### Part 120

~~~text
⚠️ **트리거를 서비스 전체로 두지 않았다** — Service Catalog 본체는 정상이고(Control Tower의 Account Factory가 그 위에 올라간다) 닫힌 것은 AppRegistry 기능뿐이다(도메인 5의 Glacier 저장소 잠금 ↔ 스토리지 클래스와 같은 판정). ⚠️⚠️ **`Well-Architected`가 두 서비스로 갈렸다**(D-17 신설 · D-09와 같은 계열) — **Tool**(워크로드·렌즈·마일스톤, 수동 검토, **HRI·MRI**)과 **Agent**(프로필, AI 분석, **프리뷰 릴리스**)이고 **묻는 쪽은 Tool**이다. 가드는 `Well-Architected Agent` → `프리뷰`로 좁혔다(프레임워크·렌즈 언급은 정당하다). ⚠️⚠️ **교재가 가장 빨리 낡는 자리 둘**(G-68) — **예방 제어의 구현 수단이 SCP 하나가 아니라 SCP·RCP·선언적 정책 셋**이고(그래서 Control Tower가 그 셋을 매일 스캔한다) **랜딩 존 4.0부터 필수 제어가 기본 적용되지 않는다**. ⚠️⚠️ **OU를 옮기면 이전 OU의 제어가 제거되지 않는다**(G-69) — 후크 기반만 교체되고 **SCP·Config 규칙 제어는 항상 수동 제거**다. ⚠️⚠️ **루트 특권 세션은 최대 900초(15분)이고 `TaskPolicyArn`이 필수**이며 **다섯 관리형 정책 중 하나**여야 한다(G-70). 중앙 집중화는 **기능이 둘**이고 **「루트 자격 증명 관리」만 켜면 멤버가 복구할 수 없다**.
~~~

### Part 121

~~~text
⚠️ **방법론 둘** — `exam_guides/SCS-C03.json`의 `domains[].no`는 **`int`**라 문자열로 비교하면 **조용히 0바이트**가 나온다(`assert hit == 1`이 그것을 잡았다), 그리고 실측에서 만난 **죽은 슬러그 6건은 전부 목차·링크 텍스트에서 슬러그를 유도한 것들**이다(레포에는 0건이라 가드 불필요). ⭐ 인용 URL은 **3편 고유 35개를 `-sL`로 전수 실측**(전부 `200 r=0`)하고 **대조군 셋**(있는 가이드의 없는 슬러그 `200 r=1` → 인덱스 · 없는 가이드 접두사 **진짜 `404 r=0`** · `aws.amazon.com` 없는 경로 **진짜 `404 r=0`**)을 재현했으며 **프런트매터 ↔ 「출처」 절 기계 대조**로 누락·초과 0건을 확인했다. ⚠️⚠️⚠️ **인계 문서를 쓰다 내 문서의 D-11 위반을 발견했고 그것이 이 배치의 가장 중요한 교훈이다** — `scs-t6-3`이 `Conformance Packs`를 **「적합성 팩」으로 15개소** 썼는데 그것은 **AWS Config 한국어 제품 문서(기계 번역 고지 있음)의 표기**이고 **SCS 공식 시험 가이드는 「준수 팩」**이다(가이드 JSON 실측: 「준수 팩」 1건 · 「적합성 팩」 0건). ⭐ **같은 레포의 `scs-t1-1`이 학습자에게 「이 사이트의 SCS 문서는 SCS 가이드 표기를 따라 「준수 팩」으로 적습니다」라고 선언해 둔 것과 정면으로 어긋났다** — 2026-10-29 SOA 전파 가드가 「적합성 팩」을 구식으로 판정해 13개소를 정정한 것과 같은 계열이다.
~~~

### Part 122

~~~text
15개소를 치환하고 **md 프런트매터 `title:`과 `content_index.dart`의 `ContentEntry` title을 함께** 고쳤으며(둘을 묶는 동기화 테스트가 SCS에는 없다), **D-11 전수 가드 1건을 신설**해 재발을 막았다(「적합성 팩」은 **표기 메모 줄에서만** 허용하고 **그 예외가 정확히 한 줄**임을 대조군으로 고정 + 정본 표기 사용 문서 ≥1로 비공허성 확보). ⚠️ **치환 단정이 또 한 번 사고를 막았다** — 1차 스크립트가 파일을 **텍스트 모드**로 읽어 CRLF가 LF로 접히는 바람에 그대로 썼으면 **파일 전체 줄 끝이 바뀌어 리뷰 불가 diff**가 됐다. CRLF 불변식 단정이 쓰기 **전에** 막았고 **바이너리 모드 치환**으로 고쳤다)으로 **3,330**, **SCS-C03 Phase 3 선결 가드 8건**(`scs_questions_test.dart` 신설 **5** + `mock_exam_test` 2(SCS 배분 + **6키 불변식**) + `content_index_test` 정책 1 — 문항을 쓰기 **전에** 게이트 인프라를 세웠다: readiness 정책 **6키** · `review.mjs` `CERTS.scs` · 문항 가드와 flip 허용 목록 · `review.test.mjs`의 `preAuthoring`에 `scs` 추가. AIF가 2026-11-05에 같은 순서를 밟았다. ⚠️⚠️ **AIF 판을 그대로 베끼면 가드가 조용히 공허해진다** — **AIF 가이드는 목표를 `knowledge`에 담고 `skills`를 빈 배열로 두는데 SCS는 반대다**: `knowledge`가 **16개 Task 전부 빈 배열**이고 공식 기술 **70개**가 전부 `skills`에 있다(G-77).
~~~

### Part 123

~~~text
`task['knowledge']`를 그대로 옮기면 번호 집합이 **빈 집합**이 되고 「skill이 실재하는 기술 번호다」가 **전 문항을 거짓으로 거부**하는데, **문항이 0개인 선결 단계에서는 레드도 나지 않아 첫 배치에서야 터진다.** 그래서 대조군을 **양방향**으로 뒀다(번호 70개 유도 + **`knowledge` 합 0 · `skills` 합 70**) — 전자만 두면 「우연히 70」을 구별하지 못한다. Task별 분해는 **5·6·2 / 4·5 / 4·7·5 / 3·5 / 3·4·5 / 5·4·3**이고 대조군이 **가장 두꺼운 3.2(7개)와 가장 얇은 1.3(2개)** 양 끝을 짚는다. ⚠️⚠️ **SCS-C03은 이 레포의 첫 6도메인 자격증**이다(다른 자격증 4개, SOA·AIF 5개) — 공식 비중 **16·14·18·20·18·14**(합 100)의 65문항 배분은 **10·9·12·13·12·9**로, **floor 합이 63**이라 **잔여가 두 자리**이고 소수부 0.7인 **D3·D5**가 받는다(G-78). 「키가 5개 이하」 가정을 잡으려고 **6키 배분 합 불변식**을 더했다(5키 불변식이 「키가 4개」 가정을 잡았던 것과 같은 이유). 공식 `overview` 실측: `scored 50 + unscored 15 = 65` · **170분** · 합격 **750**. ⚠️ **`content_index_test`에 전용 테스트를 하나 두었다**(AIF는 두지 않았다) — 동기화 루프는 **정책 맵 ↔ 가이드**만 대조하고 **`examWeightedCapacityStatus`를 호출하지 않는데**, 그 함수가 `availableByDomain`을 **`requiredByDomain.keys`로** 만들어서 키 수 가정은 거기서만 드러난다(G-79 ①).
~~~

### Part 124

~~~text
⚠️⚠️ **locked 선언을 새로 만들지 않았다** — 레포가 2026-10-31에 **「지금 잠긴 cert를 표본으로 쓰는 테스트를 다시 만들면 안 된다」**고 못박아 뒀다(그런 선언은 `review.mjs flip`이 마지막에 돌리는 `content_index_test` 안에 있어 게이트를 여는 flip이 **파일을 다 쓴 뒤** 레드로 끝난다). 그래서 **합성 빈 엔트리**(`entries: const []`)로 써서 **실제 flip 상태와 무관**하게 만들었다(G-79 ②). ⚠️ **테스트 수 예측이 7이었고 실제 8이다** — 구조 비대칭 대조군을 쓰기로 결정하면서 하나 늘었다. ⭐ **레지스트리는 읽기 전용으로 실측했다** — `node tool/review.mjs build scs`가 `0 Task, 0문항`으로 돌아 `resolveCert`·`dir`·`label`·`loadTasks`가 꿰어진 것을 확인했고 출력은 gitignored `build/`로만 간다(문항이 없어 `flip` 경로는 지금 실측할 수 없고 **flip은 사람 전용**이다). ⚠️ **첫 문항 배치에서 할 일이 둘**이다 — `authoredTaskIds`에 그 배치의 Task를 넣고(`scs_doc_format_test.dart`의 `scsTaskIds`는 **이미 16개 전부**라 건드릴 일이 없다) **`review.test.mjs`의 `preAuthoring`에서 `scs`를 지운다**(설계대로 안 지우면 CI node 단계가 1초 만에 레드다))으로 **3,338**, **SCS-C03 도메인 1 문항 배치 14건**(`scs_questions_test.dart`의 `authoredTaskIds`에 3 Task 추가 → Task별 가드 4 × 3 = 12 + `scs_doc_format_test.dart`에 **D-11 문항 쪽 단정 1 + 대조군 1** — 문항 45개(Task당 15, 기술 13개 전부 커버)가 전부 드래프트다.
~~~

### Part 125

~~~text
⚠️ 문항 배치는 가드 세 곳을 함께 본다 — `authoredTaskIds` · `scsTaskIds`(**이미 16개라 무변경**) · `review.test.mjs`의 **`preAuthoring`에서 `scs` 제거**(설계대로다). `content_index.dart`는 **건드리지 않는다** — `questionCount`는 **verified 수**이고 전 문항이 드래프트라 0 == 0으로 불변식이 통과한다. ⚠️⚠️ **1차 저작의 정답 인덱스가 15개 중 13개를 0에 몰았다**(G-81) — 레포 전수를 재니 **AIF가 균형**(55/56/57/42, 파일별 최대 쏠림 5/15)이고 **SOA 259/30/9/2 · MLA 224/78/14/5**로 크게 쏠려 있어, **가장 최근 저작분이자 내 템플릿인 AIF를 기준**으로 4/4/4/3으로 재배치했다. **앱이 전 경로에서 보기를 셔플하므로 학습자에게는 안 보이지만 JSON을 읽는 검수자에게는 보이고**, 쏠린 분포는 저작자가 「첫 보기를 정답으로 쓰는 습관」에 빠졌다는 신호다. ⚠️ **재배치는 옵션 자리 교환 + `wrongExplanations` 키 재매핑**이고 안전장치 둘을 먼저 걸었다 — ① **왕복 재현 대조군**(`json.dumps(ensure_ascii=False, indent=2)`가 원본을 **바이트 단위로 재현**하는지. 재현되지 않으면 서식이 흔들리므로 바이트 블록 치환으로 가야 한다) ② **텍스트 집합 불변 단정**(지문·해설·보기·오답 근거를 모아 정렬한 집합이 변경 전후 같아야 한다 — 자리만 옮기고 내용을 바꾸지 않았음을 기계로 증명한다).
~~~

### Part 126

~~~text
⚠️⚠️ **D-11 가드가 `.md`만 순회해 문항이 새어 나갈 상태였다**(G-82) — 내 문항은 올바르게 「준수 팩」을 썼지만(`scs-t1-1` 17개소) **가드가 문항을 보지 않아 다음 배치가 「적합성 팩」을 써도 초록**이었다. **2026-11-06 AIF의 「계속 사전 훈련」 단정이 md만 보는 사이 문항 3개소가 구 표기를 쓴 것과 같은 결함**이라, **문항 쪽을 별 단정으로 갈라**(md는 「표기 메모」 예외가 필요하지만 **문항에는 예외가 없어** 0건으로 고정) **대조군**(같은 탐지기가 표기 메모의 인용 1건을 실제로 찾는다)을 더했다. **가드를 세울 때 그 가드가 보는 범위를 적어 두고 새 종류의 파일이 들어오면 범위를 늘린다.** ⚠️ **열린 갭 둘을 지켰다**(G-83) — **G-31**(Athena·OpenSearch·Lambda·Managed Grafana 미측정)이라 그 네 서비스의 **구체 수치·한도를 묻지 않고** `기술 1.2.5`는 **측정된 층 배치**(변환=Lambda / 색인·검색=OpenSearch / 시각화=Managed Grafana)와 Security Lake와의 관계만, `기술 1.2.4`는 **측정된 Logs Insights**(언어 3종 · **동시 실행 QL 100 / PPL·SQL 각 15** · **`filterIndex`와 비교 쿼리의 QL 전용성** · SQL·PPL의 **백틱 규칙**)로 갔고 Athena는 **「질문의 모양」 축**으로만 썼다.
~~~

### Part 127

~~~text
**G-32**(서비스별 상태 확인 미측정)라 기본값·임계값을 단정하지 않고 **확인 순서**만 물었다. ⚠️ **문항 출처는 학습문서 프런트매터 출처의 부분집합으로 두고 기계로 단정한다**(G-84) — 문항이 새 URL을 들이면 그 URL은 **학습문서 저작 때 실측된 대상이 아니었던 것**이라 「URL은 200인데 그 페이지에 인용 사실이 없다」의 입구가 된다. 실측 **고유 URL 21개 전부 `200 r=0` · 학습문서 밖 URL 0건** + 대조군 둘 재현. ⚠️ **레포 관례 실측**(G-85) — **Task당 15문항**(AIF·SAA·SOA·DEA 모두 15 기준) · `difficulty`는 **`foundational`·`applied` 두 값**뿐 · `section`은 **학습문서 `{#앵커}`와 일치** · **렌더 경로가 평문 `Text`**라 문항에 **`**굵게**`·단일 이탤릭·마크다운 링크 0건**이어야 한다(세 편 모두 0)), **SCS-C03 도메인 2 문항 배치 8건**(`scs_questions_test.dart`의 `authoredTaskIds`에 `scs-t2-1`·`scs-t2-2` 추가 → Task별 가드 4 × 2. 문항 30개(Task당 15, 기술 9개 전부 커버)가 전부 드래프트다. ⚠️ **증가는 「Task 수 × 4」로 고정이다** — 집계형 D-11 가드 2건은 편수와 무관하므로 도메인 1의 14건은 그 가드를 **신설한 몫**이 더해진 것이고 둘째 배치부터는 4 × Task 수다.
~~~

### Part 128

~~~text
⚠️⚠️ **레드 수와 순증은 다르다** — `authoredTaskIds`만 늘려 돌리면 **9건 레드**(Task별 4 × 2 + 「선언 ↔ 디스크 일치」 1)이고 그 1건은 문항 파일이 들어오면 녹색으로 돌아오므로 순증이 8이다. 선행 레드를 세어 증가를 예측하면 하나 많게 잡는다. ⚠️⚠️ **정답 인덱스를 처음부터 4/4/4/3으로 배분했다**(G-81의 적용) — 도메인 1처럼 쓰고 나서 재배치하지 않았다. 배분은 문항 순서대로 0·1·2·3을 돌리면 15문항에서 자동으로 4/4/4/3이 된다. ⚠️ **출처는 학습문서 15개 중 14개만 썼다** — `security-ir/latest/userguide/what-is.html`은 **D-13 범위 메모 전용**이라 문항이 인용하지 않는다(검증 스크립트가 그 URL 부재와 **「Security Incident Response」 문자열 0건**을 함께 단정한다. 학습문서에만 있고 문항에는 없는 출처가 정상인 첫 사례다). ⚠️ **`review.mjs`의 `CERTS.scs` 주석이 낡아 있었다** — 「`review.test.mjs`의 `preAuthoring`에 `scs`가 들어 있다」가 도메인 1에서 이미 거짓이 됐다(한 줄 정정). 비자명한 공식 사실 일곱: **Shield Advanced 자동 애플리케이션 계층 DDoS 완화를 켜면 150 WCU 규칙 그룹이 보호 팩 사용량에 더해져** 1,420 WCU 보호 팩이 구독이 덮는 **1,500 WCU 범위를 넘는다**(덮지 않는 것은 Bot Control·CAPTCHA·1,500 WCU 초과·기본 본문 크기 초과) · **멤버 계정의 Shield Advanced 구독은 결제 계정 자신이 구독했는지와 무관하게 조직의 결제 계정에 청구**되고 같은 통합 결제 가족이면 **하나의 구독료가 전 계정을 덮는다** · **FIS 중단 조건은 내가 정의한 CloudWatch 알람**이고 FIS는 **실제 리소스에 실제 작업**을 하므로 공식이 사전 프로덕션 선행을 강하게 권한다(**Resilience Hub 안에서 FIS 실험을 만들 수 있다**) · **격리 플래그가 `true`면 메모리 수집 결과와 무관하게 격리가 수행된다**(수집이 실패해도 격리는 된다.
~~~

### Part 129

~~~text
폴링은 `Pending`·`Delayed`·`In Progress`에서 **120초 대기**) · **디스크 증거는 두 번 복사한다** — 공유 KMS 키로 복사·공유 뒤 **포렌식 계정에서 포렌식 KMS 키로 재복사**하고, 이유는 **원본 계정 침해·공유 스냅샷 삭제 대비**다(백업 중복이 아니라 증거 독립성) · **노출 조사 결과는 리소스 하나당 최대 하나에서만 주 리소스**가 되고 **기여 특성이 부족하면 생성되지 않아** 「없다 ≠ 안전하다」다 · **Detective가 Security Lake 통합에서 실제로 당겨오는 원시 로그는 공식이 둘**(CloudTrail 관리 이벤트·VPC 흐름 로그)로 적는다 — 기본 지원 소스 **셋**(+EKS 감사 로그 2.0)과 다르다. ⚠️ **G-31·G-32는 이 배치에서도 열려 있다** — Athena는 「질문의 모양」 축으로만 쓰고 수치를 묻지 않았다), **SCS-C03 도메인 3 문항 배치 14건**(`scs_questions_test.dart`의 `authoredTaskIds`에 3 Task 추가 → Task별 가드 4 × 3 = 12 **+ `source_url_retired_test.dart`의 은퇴 URL 2**. 문항 45개(Task당 15, 기술 16개 전부 커버)가 전부 드래프트다. ⚠️ **순증이 「Task 수 × 4」를 벗어난 첫 배치**이고 더해진 둘은 **은퇴 URL 등재분**이다 — `retiredUrls`는 **항목 하나가 테스트 하나**이고 `replacements`는 **집계형 한 테스트**라 항목을 더해도 수가 늘지 않는다.
~~~

### Part 130

~~~text
⚠️⚠️⚠️ **라이브 학습문서가 이틀 전에 실측해 인용한 가이드가 사라졌다** — `scs-t3-2.md`가 2026-11-08에 인용한 **「Security for agentic AI on AWS」**(`prescriptive-guidance/latest/agentic-ai-security/`)가 2026-11-10 실측에서 **네 방법 모두 404**다(`curl` `404 r=0` · **AWS 문서 리더 `not_found`** · **docs 검색 색인에 그 가이드의 페이지가 없다** · **실제 브라우저가 AWS의 "not a functioning page"를 렌더**). ⚠️⚠️ **신호 조합이 처음 보는 모양이었다** — 개별 슬러그는 `404 r=0`(없는 가이드 접두사와 같은 신호)인데 **같은 가이드의 틀린 슬러그는 `403 r=1`로 가이드 루트로 가고 그 루트가 다시 오류 페이지**이며, **살아 있는 형제 가이드**(`security-reference-architecture-generative-ai/`)의 루트는 `200`이다. 그래서 **`403`을 「디렉터리 인덱스 미제공」으로 읽으면 안 되는 자리**다 — **루트가 무엇을 렌더하는지까지 봐야** 가른다. ⚠️⚠️ **「사라졌다」와 「사람이 열 수 없다」를 구별하는 규율은 그대로 적용했고 결론이 반대로 났다** — 2026-11-06 AIF `AWS CAF for AI`는 문서 리더로 읽혀 인용을 지키는 판정이었고 이번은 **리더까지 못 읽어** 반대다.
~~~

### Part 131

~~~text
**규율은 「네 방법을 다 해 본다」이고 결론은 매번 측정으로 정한다.** 처리는 **죽은 URL 2개를 내리고 현재 제공되는 AWS SRA 생성형 AI 가이드**(`gen-auto-agents.html`, `200 r=0` 실측)로 **§7-1을 다시 세운 것**이다 — 공식이 적는 **자율 에이전트 위험 넷**(세션 격리·과도한 자율성·ID·액세스 관리 복잡성·안전한 실행 환경)과 처방(**최소 권한 IAM 역할 · AgentCore Gateway 중앙화 + OAuth 범위 · AgentCore Runtime의 전용 microVM 세션 격리**)으로 가고, 시험 포인트·함정·자가 점검 Q5의 매핑 의존 서술과 문항 `scs-t3-2-q14`를 함께 고쳤다(정답 인덱스 불변). ⚠️ **OWASP Top 10 for LLM Applications 자체는 OWASP 발행물**이라 그 가이드가 사라진 뒤로 **번호 매핑은 AWS 공식 근거가 없다**(공식 시험 가이드 본문이 「GenAI OWASP 상위 10개」를 드는 것은 **가이드 전사**이므로 그대로 둔다). ⚠️⚠️ **저작 규율 가드의 범위를 함수 하나로 넓혀 구조적으로 닫았다** — 「도메인 3·4·5·6 저작 규율」 네 묶음이 각자 **`.md`만 읽는 `docOf`**를 갖고 있어 내 문항이 `CodeGuru`·`Q Developer`를 상태 없이 써도 **초록**이었다. **같은 결함이 세 번째**(2026-11-06 AIF 「계속 사전 훈련」 · 2026-11-10 SCS D-11)라, 규칙마다 범위를 늘리지 않고 **읽는 함수 하나**(`authoredTextOf` = `.md` + `.questions.json`)로 바꿨다 — **테스트 수는 변하지 않고** 전 규칙이 함께 넓어진다.
~~~

### Part 132

~~~text
⚠️ **예외 차이가 있는 규칙은 여전히 따로 둔다**(D-11 표기 규칙은 md에 「표기 메모」 예외가 필요하고 문항에는 없다). 비자명한 공식 사실 일곱: **WAF 본문 검사 한도가 리소스마다 다르다**(ALB·AppSync **8 KB 고정** / CloudFront 계열 기본 16 KB·**최대 64 KB**)이고 코어 규칙 세트의 본문 규칙이 **`Continue`**를 써서 **큰 본문의 뒷부분이 검사되지 않을 수 있다** · **CloudFront 지리 제한은 차단한 요청을 WAF로 전달하지 않아** 「지리 + 다른 조건」은 **geo match**이고 **지역(region)은 별 규칙의 라벨 매칭**이 필요하다 · **속도 기반 규칙은 집계 키 조합마다 카운터를 두므로 요청마다 고유한 값으로 집계하면 아무것도 차단되지 않고**, **키 구성 요소가 없는 요청은 평가·제한에서 아예 빠진다**(사용자 지정 키 **30 WCU**·JA3·JA4는 **각각 한 번만**) · **Marketplace 타사 규칙은 각 계정이 각각 구독**해야 하고 **GovCloud(US)에서는 쓸 수 없으며** 내부 규칙을 **볼 수 없어 검증이 `Count`**다 · **인스턴스 프로파일의 역할은 하나뿐이고 그 제한을 늘릴 수 없으며** 제거는 **최대 1시간 지연**이라 권장되지 않는다(**콘솔은 프로파일을 자동 생성하지만 CLI·API는 따로 만든다**) · **GuardDuty 런타임은 ECS on Fargate는 되고 EKS on Fargate는 안 되고**, **Inspector 네트워크 도달성은 EC2 전용·12시간**이며 **Session Manager는 포트 포워딩·SSH 세션을 로깅할 수 없다** · **Network Firewall은 VPC 피어링·클라이언트 IP 보존 Global Accelerator·EC2 AmazonProvidedDNS를 검사하지 못하고** 엔드포인트가 **자기 서브넷 트래픽을 필터링하지 못해** 동-서 검사는 **TGW 경유 검사 VPC + 어플라이언스 모드**다.
~~~

### Part 133

~~~text
⚠️ **NACL은 서브넷 안 라우팅과 Amazon DNS·DHCP·IMDS·ECS 작업 메타데이터·Windows 라이선스 활성화·Amazon Time Sync·기본 VPC 라우터 예약 IP를 평가하지 않는다**(IMDS는 메타데이터 옵션, Resolver DNS는 DNS Firewall). ⚠️ **MACsec은 점대점 L2라 종단 간이 아니고 기본 모드가 `should_encrypt`**(비암호화 폴백)이며 **VPN 터널 두 개는 「고가용성」**이고 **한 연결이 IPv4·IPv6를 함께 나르지 못한다**), **SCS-C03 도메인 4 문항 배치 8건**(`scs_questions_test.dart`의 `authoredTaskIds`에 2 Task 추가 → Task별 가드 4 × 2. 문항 30개(Task당 15, 기술 8개 전부 커버)가 전부 드래프트다. ⚠️ **순증이 「Task 수 × 4」로 돌아왔다** — 도메인 3의 +14는 **은퇴 URL 등재 2건**이 더해진 몫이었다. 레드는 9건(Task별 8 + 「선언 ↔ 디스크 일치」 1)이다. ⚠️⚠️ **직전 배치에서 넓힌 가드가 바로 이 배치에서 값을 했다 — 이번 배치의 핵심이다.** 「저작 규율」 가드의 읽는 범위를 `.md` + `.questions.json`으로 넓힌 G-94가 **내 1차 초안을 실제로 교정했다**: `scs-t4-2-q10`의 지문이 「조직에 **리소스 제어 정책**을 새로 적용한 뒤 … 개발자가 정책 **시뮬레이터**로 돌려 봤지만」으로 **두 토큰을 한 줄에** 담아, 「시뮬레이터와 RCP가 같은 줄에 있으면 **지원하지 않는다**는 서술이 있어야 한다」는 규칙에 걸렸다.
~~~

### Part 134

~~~text
**가드를 넓히지 않았다면 그 문항이 조용히 들어갔다.** ⭐ **처리는 가드를 느슨하게 하는 것이 아니라 문항을 고치는 것이다** — 지문에서 **정책 유형 토큰을 빼고**(「조직 전체에 새로운 정책 유형을 적용한 뒤」) **정답 보기와 해설이 그 갈림길을 적게** 했다(교육 가치 불변). ⚠️ **같은 제약이 오답 보기 저작법을 바꿨다** — 「SMS와 MFA가 같은 줄이면 **종료**가 있어야 한다」는 규칙 때문에 SMS MFA를 현행처럼 제시하는 **거짓 보기**를 그대로 쓸 수 없고, 그 보기에서 **「MFA」 토큰을 빼고 「문자 메시지 방식」**으로 적는다. **규율 가드가 있는 자리에서는 오답 보기의 어휘도 설계 대상이다.** ⚠️ **도메인 4는 20%로 최대 비중인데 Task가 둘뿐**이라 15문항 배분이 **`4.1`(기술 3개) 5·5·5 · `4.2`(기술 5개) 3씩**이다(정답 인덱스는 두 파일 모두 4/4/4/3). 비자명한 공식 사실 일곱: **IAM Identity Center의 계정 액세스 관리와 권한 세트는 조직 인스턴스 전용**이고 SAML IdP 연동은 **한 번·인증서 하나**다 · **권한 세트가 못 하는 것**은 사용자 지정 신뢰 정책·역할 태그·**구성 가능한 역할 경로**이고 그 요건은 **IAM 계정 액세스 관리자**로 가며 **다중 계정 권한이 켜져 있어야** 동작한다 · **Cognito 사용자 풀과 ID 풀은 서로를 요구하지 않고** **JWT는 AWS 자격 증명이 아니라** S3 직접 호출에는 ID 풀이 필요하다(ID 풀은 **토큰 없이 게스트에게도** 준다) · **공식 MFA 유형은 셋**이고 **SMS 문자 기반은 활성화 지원 종료**이며 등록 **최대 8개**·로그인 **하나**·**패스키·보안 키는 콘솔 전용**·**하드웨어 TOTP는 시드를 AWS와 공유한 것만**·**루트 MFA는 루트 자격 증명에만** 적용된다 · **STS 비교표의 네 함정** — MFA는 **`AssumeRole`·`GetSessionToken` 둘뿐** · 세션 정책을 **못 받는 것은 `GetSessionToken` 하나** · **콘솔 SSO는 `GetFederationToken`만** · **`AssumeRole` 상한은 역할의 최대 세션 기간 설정**(1시간은 기본값·루트는 최대 1시간) · **미리 서명된 URL의 실제 만료는 설정값과 서명 자격 증명 수명 중 먼저 오는 쪽**이라 **역할로 서명하면 세션이 끝날 때**(기본 1시간) 죽고 **인스턴스 프로파일은 약 6시간**이 최대이며 **7일은 IAM 사용자 자격 증명**만 닿는다(생성자 권한으로 동작하는 **소유자 토큰**·만료 전 여러 번·**PUT 덮어쓰기**) · **권한 경계와 리소스 기반 정책의 관계가 비대칭**이다 — 보안 주체에 **역할 ARN**을 적으면 경계의 **명시적 허용이 필요**하고 **세션 ARN·IAM 사용자**는 필요하지 않으며(명시적 거부는 양쪽 유효), **세션 ARN 권한은 세션 생성 후에 더해져 세션 정책으로 좁혀지지 않는다**.
~~~

### Part 135

~~~text
⚠️ **거부 메시지는 전부를 말하지 않는다**(같은 유형 여럿이면 개수 미표기 · 여러 유형이면 하나만) · **조건 키 이름은 대소문자를 구분하지 않아** 예상치 못한 거부가 난다 · **VPC 엔드포인트 정책 거부는 CloudTrail에 안 남는 경우**가 있다(남으면 `VpceAccessDenied`). ⚠️ **시뮬레이터는 SCP를 평가하고 RCP는 지원하지 않으며**(권한 경계는 한 번에 하나 · 콘솔 외에서는 리소스 정책을 내가 제공 · VPC 엔드포인트 정책·역할 체이닝에서 실제와 다를 수 있다) 반대로 **Access Analyzer 정책 검증에 RCP 전용 검사**가 있다. **Access Analyzer는 기능 6종**이고 **외부 액세스는 리전마다·미사용 액세스는 리전 무관**이며 외부 액세스의 **리소스 유형 15종에 EBS·RDS 스냅샷**이 든다)으로 3,382, **SCS-C03 도메인 5 문항 배치 12건**(`scs_questions_test.dart`의 `authoredTaskIds`에 3 Task 추가 → Task별 가드 4 × 3. 문항 45개(Task당 15, 기술 12개 전부 커버)가 전부 드래프트다. ⚠️ 순증 **「Task 수 × 4」가 세 배치 연속** 성립했고 레드는 13건(Task별 12 + 「선언 ↔ 디스크 일치」 1)이다. ⚠️⚠️ **15문항을 기술에 균등 배분하지 않은 첫 배치다** — 선례(4기술에 4/4/4/3 · 5기술에 3씩)를 그대로 쓰면 주제가 빠지거나 닫힌 기능으로 문항을 채우게 된다.
~~~

### Part 136

~~~text
`기술 5.2.2`는 공식 예시가 **다섯**(S3 객체 잠금·S3 Glacier 저장소 잠금·버전 관리·디지털 코드 서명·파일 유효성 확인)이라 **6문항**이고, `기술 5.3.4`는 **예시 둘 중 하나가 신규 고객에게 닫혀**(SNS 메시지 데이터 보호) 축이 CloudWatch Logs 한쪽이라 **2문항**이다. 배분은 `5.2.1` 3 · `5.2.2` 6 · `5.2.3` 3 · `5.2.4` 3 / `5.3.1` 3 · `5.3.2` 3 · `5.3.3` 4 · `5.3.4` 2 · `5.3.5` 3이고 `5.1`은 5·5·5다. ⚠️⚠️ **도메인 5 규율 가드는 「같은 줄」이 아니라 「파일 전체」를 본다** — 도메인 4의 규칙은 한 줄 안에서 두 토큰을 보지만(G-97) 이 도메인의 네 규칙은 `저장소 잠금`·`메시지 데이터 보호`·`DataSync Discovery`·`CloudWatch Logs 데이터 보호 정책`을 **파일 어디에서든** 찾고 짝 문장도 파일 어디에서든 찾으므로, **md가 조건을 만족하면 문항이 비켜 간다**(`authoredTextOf`가 md와 문항을 합쳐 읽는다). 그래서 가드가 아니라 **내 기계 단정이 문항 단위로 다시 걸어** 상태 표기를 강제했고 실제로 `scs-t5-3-q12`를 잡았다 — 그 문항이 CloudWatch Logs 데이터 보호 정책을 **새 설계의 답으로 가리키면서** 가장 중요한 한계를 적지 않았다.
~~~

### Part 137

~~~text
⭐ **탐지기를 좁히지 않고 문항을 고쳤다**(도메인 4와 같은 방향). **상태·한계 메모는 `explanation`에 둔다** — md에만 적으면 오답노트·모의고사 화면에서 보이지 않는다. ⚠️⚠️ **G-84가 주제 선택을 실제로 제약했다** — `기술 5.2.1`이 「CloudHSM 또는 KMS 선택」을 명시하는데 그 판정의 정본(`kms/latest/developerguide/key-store-overview.html`)이 **`scs-t5-2.md` 출처에 없다**(학습문서가 그 주제를 작업 5.3으로 넘겨 뒀다). 문항 출처는 그 학습문서 출처의 부분집합이어야 하므로 **그 자리를 상호 배타성과 미리 서명된 URL 동작으로 바꿨고** 절충안은 `scs-t5-3`의 `5.3.3`에서 물었다. ⚠️⚠️ **정답 배분 단정이 두 번 나를 잡았다** — t5-1 1차가 **5/4/4/2**, t5-2 1차가 **3/5/4/3**이었다. 「저작 순서로 0·1·2·3을 돌린다」는 규율은 손으로 지켜지지 않는다 — 주제마다 자연스러운 보기 순서에 끌려 드리프트하므로 **생성기의 단정으로** 지킨다(G-81 보강). ⚠️ **왕복 재현 대조군을 먼저 세웠다** — 기존 SCS 문항 세 파일이 `json.dumps(ensure_ascii=False, indent=2)` + CRLF로 **바이트 단위 재현**되는 것을 확인한 뒤에 생성했다(SCS의 `sources`는 다중 행이다 — 서식은 자격증이 아니라 **파일마다 실측한다**).
~~~

### Part 138

~~~text
비자명한 공식 사실 여덟: **ALB HTTPS 리스너의 기본 보안 정책이 생성 경로마다 다르다**(콘솔 `ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09` / CLI·CloudFormation·CDK `ELBSecurityPolicy-2016-08` — 후자에 TLS 1.0·1.1과 CBC 모드가 들어 **IaC로 배포하는 조직이 그대로 밟는다**. ALB는 **사용자 지정 보안 정책을 지원하지 않고** 조직 차원 강제는 **ELB 조건 키 + SCP**다) · **백엔드 연결의 보안 정책은 고를 수 없고 리스너 정책의 종류가 자동으로 정한다**(그 밖의 TLS 정책이면 백엔드는 `2016-08` — 프런트엔드를 1.2로 묶어도 백엔드가 올라가지 않는다. **PQ는 클라이언트가 ML-KEM을 지원해야** 쓰이고 CNSA 1.0 점진 전환은 **RFC 9151 INTEROP**이다) · **게이트웨이 엔드포인트만 PrivateLink를 쓰지 않는다**(S3·DynamoDB 전용·라우팅 테이블 항목. **리소스 엔드포인트는 로드 밸런서가 필요하지 않고** 다른 계정과는 **AWS RAM**으로 공유하며, 엔드포인트 서비스는 **기본적으로 소비자에게 공개되지 않아** 보안 주체 권한을 추가해야 한다) · **Client VPN은 인증 유형과 무관하게 ACM 서버 인증서가 필요하고** 상호 인증과 사용자 기반을 조합하면 **둘 다** 통과해야 한다(클라이언트 인증서 ACM 업로드는 **CA가 다를 때만**·**RSA 1024·2048비트만**·갱신 반영 **최대 5시간**) · ⚠️ **전송 중 암호화는 네 계층이고 섞으면 어느 쪽이든 거짓이 된다** — 중간 홉(TGW·로드 밸런서)이 끼면 **Nitro 인스턴스 간 하드웨어 암호화**는 깨지지만(조건은 **지원 유형 · 같은 리전 · 같은 VPC 또는 피어링**) **AZ 간·리전 간 물리 계층과 피어링 벌크 암호화는 남는다**.
~~~

### Part 139

~~~text
**EMR은 SASL 엔드포인트에 Kerberos가 켜져 있어야** 하고 개인 키를 S3에 둘 수 없으면 **사용자 지정 인증서 공급자**이며, **SageMaker 컨테이너 간 암호화는 단일 인스턴스 작업에 영향이 없고** 전송되는 것은 **가중치 등 모델 관련 정보**다 · **2026년 4월부터 새 범용 버킷에서 SSE-C가 비활성화**되어 `PutBucketEncryption`으로 켜야 하고 **버킷 기본 암호화 구성에는 SSE-KMS·DSSE-KMS만** 둘 수 있다(기본 구성을 바꿔도 **기존 객체는 그대로**여서 `S3 Inventory` + `Batch Operations` Copy로 다시 쓴다. ⚠️ **D-16대로 선택지 개수는 묻지 않는다**) · **Object Lock 보존 유형이 둘**이고 **가변은 보존을 해제할 때 S3가 만료일을 정한다**(법적 보존은 만료일이 없다. **준수 모드는 루트도 못 지우고** 상·하한은 `s3:object-lock-remaining-retention-days`로 강제하며, **잠긴 EBS 스냅샷은 IAM 권한과 무관하게 누구도 삭제할 수 없고 추가 비용이 없어** DLM도 보존 정책과 무관하게 지우지 못한다) · ⚠️⚠️ **공식이 데이터 무결성 수단으로 드는 `S3 Glacier 저장소 잠금`은 신규 고객에게 열려 있지 않은 독립 서비스의 기능**이고(스토리지 클래스는 정상 — 섞으면 거짓) 새 설계의 WORM은 **Object Lock 준수 모드**다.
~~~

### Part 140

~~~text
같은 계열로 **`DataSync Discovery`는 지원 종료**이고 **`SNS 메시지 데이터 보호`는 신규 고객에게 제공되지 않는다**. ⚠️ **버킷 정책으로 S3 수명 주기의 삭제·전환을 막을 수 없고**(모든 보안 주체를 거부해도 정상 동작한다) **EFS는 IA를 거치지 않고 Archive로 갈 수 없으며**(Archive는 Elastic 처리량 + General Purpose 성능 모드만) **FSx for Lustre 자동 일일 백업은 Persistent + S3 미연결 전용이고 보존 기간 기본값이 0일(끔)**이다. ⚠️ **랜섬웨어 축은 논리적 에어 갭 저장소**이고 **백업이 AWS Backup 서비스 소유 계정에 저장**돼 소유 계정이 닫혀도 **다자 승인**으로 접근할 수 있다(폐쇄 후 기간까지). ⚠️⚠️ **가져온 키로 암호화한 암호문도 KMS 밖에서는 복호화할 수 없고**(암호문 형식이 비공개다) **회전은 데이터를 재암호화하지 않아 유출된 데이터 키의 영향을 완화하지 못한다**(자동은 `AWS_KMS` 대칭만 · 온디맨드는 `EXTERNAL`까지 · 비대칭·HMAC·사용자 지정 키 저장소는 수동만). ⚠️⚠️ **「키 자료 통제를 입증하라」의 공식 답은 「표준 키 저장소 + 가져온 키」**이고 공식이 **모든 옵션이 똑같이 안전하며 차이는 운영 절충**이라고 적는다(사용자 지정 키 저장소는 **대칭 암호화 키만** 만들 수 있어 비대칭·HMAC·가져오기·다중 리전이 전부 불가하고 **수동 회전만** 된다.
~~~

### Part 141

~~~text
XKS는 **이중 암호화**라 어느 쪽도 혼자 복호화하지 못하고 **영구 차단 시 암호문이 복구 불가**이며 **CloudHSM 직접 사용은 IAM 밖의 사용자 체계**에 키 **내보내기**가 가능하다) · ⚠️⚠️ **대부분의 AWS 서비스가 다중 리전 키를 단일 리전 키처럼 다룬다** — 공식이 **S3 교차 리전 복제가 관련 다중 리전 키에서도 데이터 키를 복호화하고 재암호화한다**는 예를 직접 들고, **기존 단일 리전 키는 변환할 수 없으며 AWS 관리형 키는 항상 단일 리전**이다. 반대쪽 절반인 **프라이빗 CA는 리전 간 복사가 불가능**하고 **EKS는 ACM 통합 서비스가 아니지만 Private CA는 EKS에 통합된다**. ⭐ 출처는 **고유 35개를 `-sL`로 전수 실측**(전부 `200 r=0`)하고 **대조군 셋**(있는 가이드의 없는 슬러그 `200 r=1` · 없는 가이드 접두사 **진짜 `404 r=0`** · `aws.amazon.com`의 없는 경로 **진짜 `404 r=0`**)을 재현했으며, 기계 단정 **123건**이 모두 통과했다)으로 3,394, **SCS-C03 도메인 6 문항 배치 12건**(`scs_questions_test.dart`의 `authoredTaskIds`에 3 Task 추가 → Task별 가드 4 × 3. 문항 45개(Task당 15, 기술 12개 전부 커버)가 전부 드래프트다. 🏁 **이로써 SCS-C03 공식 Task 16개 전부 문항 저작**이고 누계 **240문항**이다 — 이 레포의 **일곱 번째 자격증**이 콘텐츠를 갖췄다(AI가 할 저작은 없고 남은 것은 **사람의 검수·flip**이다).
~~~

### Part 142

~~~text
⚠️ 순증 **「Task 수 × 4」가 네 배치 연속** 성립했다. ⚠️⚠️ **내 기계 단정이 1차 초안을 세 자리에서 교정했다** — 도메인 5의 **문항 단위 재검사**(G-102)를 그대로 썼고, 이번에는 그 셋이 **두 종류**로 갈렸다: ① `scs-t6-1-q3`이 **사전 제어를 가르치면서** `preCreate`·`preUpdate` 핸들러를 적지 않아 **문항을 고쳤다**(그 핸들러 이름이 콘솔·API·SDK 경로를 막지 못하는 이유의 전부다 — 교육 가치가 오른다) ② `scs-t6-3-q7`·`q15`는 `Audit Manager`가 **오답 보기를 반박하는 문장에만** 나왔고 거기에 상태 메모를 달면 **그 상태가 그 보기를 틀리게 만든 이유처럼 읽혀 거짓이 된다** → **탐지기를 「가르치는 층」(`skill`·`stem`·정답 보기·`explanation`)으로 좁혔다**. ⭐ **둘을 가른 기준은 「가드를 느슨하게 하지 않는다」가 아니라 「그 요구가 참인가」**다 — ①은 참인 요구라 문항을 고치고, ②는 **2026-11-06 AIF Model Monitor·MLA Clarify 배치가 이미 숙고해 세운 규율**(닫힌 서비스 상태는 가르치는 층에만 단다)에 맞추는 것이라 좁히는 것이 옳다. ⚠️ 좁힌 뒤 **그 층 분리가 공허하지 않다는 대조군**을 뒀다(오답 근거에만 `Audit Manager`가 나오는 문항이 실제로 존재한다). ⚠️ **사실 서술의 한정은 문항 전체에서 요구한다** — `사전 평가`→「막지 않는다」와 `사전 제어`→`preCreate`는 **오답 근거에서 틀리게 적어도 안 되므로** 층을 나누지 않았다.
~~~

### Part 143

~~~text
⚠️⚠️ **정답 배분 단정이 또 두 번 나를 잡았다**(t6-1 1차 **5/5/3/2** · t6-3 1차 **4/4/5/2**) — G-104가 세 배치 연속 확인됐다. ⭐ **t6-2는 처음부터 인덱스를 계획해 쓰니 한 번에 통과했다** — 「저작 순서로 돌린다」를 **문항을 쓰기 전에 표로 정해 두는** 것이 실제 해법이다. ⚠️ **배분은 또 균등하지 않다**(G-101 적용) — `6.1`은 하위 절이 2·5·3·2·4라 **2·4·3·2·4**, `6.2`는 4·3·3·3이라 **5·4·3·3**, `6.3`은 **6·2·1**이라 `6.3.1`에 **8문항**(Config 기초·결과 4종·트리거·사전 평가·수정·준수 팩·애그리게이터·Security Hub CSPM 까지 주제가 여덟이다)이고 `6.3.2` 4 · `6.3.3` 3이다. 비자명한 공식 사실 여덟: **예방 제어의 구현 수단이 SCP 하나가 아니라 SCP·RCP·선언적 정책 셋**이고 **모든 AWS 리전**에 적용되는 반면 **탐지 제어는 Config 규칙이라 Control Tower 지원 리전만**이다(그래서 Control Tower가 그 셋을 **매일 스캔**한다) · ⚠️⚠️ **사전 제어는 `preCreate`·`preUpdate` 후크라 콘솔·API·SDK·다른 IaC 경로를 막지 못할 수 있고**(보안 문자열·보안 암호는 후크로 가기 전에 해결되지 않아 평가할 수 없으며 후크가 전 리전을 덮지도 않는다) **랜딩 존 4.0부터 필수 제어가 기본 적용되지 않는다** · ⚠️⚠️ **OU 를 옮기면 이전 OU 의 제어가 제거되지 않는다**(후크 기반만 교체되고 **SCP·Config 규칙 제어는 항상 수동 제거**) — 드리프트 알림은 **감사 계정에 집계**되는데 **계정 자동 등록을 켜면 그 SNS 알림을 쓸 수 없고** 같은 드리프트는 **첫 번째만** 온다 · ⚠️⚠️ **비대칭 세 줄이 모두 같은 뿌리에서 나온다** — **관리 계정 영향·서비스 연결 역할 통제·유효 정책 보기**가 SCP 아니오·RCP 아니오·**선언적 정책 예**다(SCP·RCP 는 **요청을 평가**하는 정책이라 요청 평가에서 빠지는 주체를 못 건드리고, 선언적 정책은 **구성을 선언**해 요청 경로 밖에서 작동한다.
~~~

### Part 144

~~~text
그래서 **AI 서비스 옵트아웃은 SCP 가 아니라 전용 정책 유형**이고 **선언적 정책을 떼면 속성이 이전 상태로 롤백**되며 **유형 개수는 공식 안에서 목록이 어긋나 묻지 않는다**) · **위임된 관리자가 받는 것은 그 서비스의 일부 관리 권한 + Organizations 읽기 전용**이고 전제는 **지원 여부 확인 + 신뢰 액세스 활성화**다 · ⚠️⚠️ **루트 액세스 중앙 집중화는 기능이 둘이고 비대칭이다** — **「루트 자격 증명 관리」만 켜고 삭제하면 멤버가 복구할 경로가 없다**(복구를 허용하려면 **「멤버 계정의 특권 루트 작업」**도 켜야 한다). 제거 대상은 **암호·액세스 키·서명 인증서·MFA 비활성화 넷**이고 **Organizations 에서 새로 만드는 계정은 기본적으로 루트 자격 증명이 없다** · **StackSet 은 리전 리소스**이고 **템플릿 업데이트는 항상 모든 스택에 영향**을 주며 **스택 인스턴스가 없을 때만 삭제**된다(살리려면 `Retain Stacks`). **백분율은 내림**이고 `Strict Failure Tolerance` 모드에서 **최대 동시 계정 ≤ 실패 허용 + 1**이며 **실패 허용은 리전별**이다. **자동 배포는 서비스 관리형 권한에만** 있다 · ⚠️⚠️ **`cfn-lint`는 스키마·구문, Guard 는 조직 정책·컴플라이언스**이고 `cfn-lint`는 **기본 `us-east-1` 스키마**로 검사하며(SAM 변환을 먼저 적용) Guard 는 템플릿뿐 아니라 **변경 세트와 AWS Config 구성 항목**도 본다.
~~~

### Part 145

~~~text
**둘 다 로컬 검증**이라 통과가 배포 성공을 보장하지 않는다 · ⚠️⚠️ **태그 정책은 태그되지 않은 리소스와 정책에 정의되지 않은 태그를 평가하지 않아** 「태그 없는 생성 금지」는 **`aws:RequestTag`·`aws:TagKeys` 조건 키를 쓰는 SCP·ID 기반 정책**이 답이다(정책 관리는 **Organizations**, 준수 확인은 **Resource Groups**. **TagOption 은 AWS 태그가 아니라 태그를 만드는 템플릿**이고 공식이 **태그에 PII 를 넣지 말라**고 적는다) · **Firewall Manager 는 AWS Config 를 켜야 동작하고**(NFW·DNS FW 정책은 **RAM 리소스 공유**도 필요) **요금은 기반 서비스에 붙으며** **기본 관리자만 3자 방화벽을 관리하고 전체 범위**를 갖는다 · ⚠️⚠️ **RAM 과 리소스 기반 정책 공유의 차이는 「상대가 자기 리소스처럼 보는가」**다(리소스 기반 정책 공유는 **상대 콘솔·API 에 안 보여** ARN 참조가 필요하고, `PromoteResourceShareCreatedFromPolicy` 로 **승격**한다) · ⚠️⚠️ **Config 의 사전 평가는 배포를 막지 않는다**(공식 Note: 수정하지도 막지도 않는다 — 막는 것은 **SCP·RCP·선언적 정책**이나 **CloudFormation 후크 제어**다). **`NOT_APPLICABLE`은 대상 밖이고 `ERROR`는 매개변수 문제**라 둘을 「준수」로 읽으면 **비준수 0인데 안전하지 않은** 상태가 된다.
~~~

### Part 146

~~~text
**수정은 SSM Automation 문서**가 하고 **준수 팩은 규칙과 수정을 함께** 담으며(SSM 문서로 저장·배포 · **프로세스 검사**) **애그리게이터는 읽기 전용**이라 규칙을 배포할 수 없다(**추가 비용 없음** · **Organizations 소스면 권한 부여 불필요**) · ⚠️⚠️ **`AWS Audit Manager`는 신규 고객에게 열려 있지 않고 스스로 준수를 평가하지 않는다**(증거를 모을 뿐이고 그 증거가 감사에 필요한 **모든** 정보를 담지 않을 수도 있다). **Artifact 는 AWS 쪽 문서**를 주고 **무료**이며 **고객 회사의 준수 문서는 고객 책임**이다. **`Well-Architected`는 Tool 과 Agent 둘**이고 **Agent 는 프리뷰**이며 시험이 묻는 쪽은 **Tool**(워크로드·렌즈·마일스톤 · HRI·MRI)이다. ⭐ 출처는 **고유 34개를 `-sL`로 전수 실측**(전부 `200 r=0`)하고 **대조군 셋**을 재현했으며 기계 단정 **130건**이 모두 통과했다)으로 3,406, **SCS-C03 검수 준비 가드 2건**(`scs_question_propagation_test.dart` 신설 — 대조군 1 + 트립와이어 1. 저작이 끝난 240문항을 **사람 검수·flip 으로 넘기기 전에** AI가 할 준비를 전부 끝냈다. ⭐ **flip 선결은 실측 0건이다** — 다른 자격증에서 사람의 첫 flip 을 죽였던 일곱 자리(`flipAllowlist` · 「전 문항 드래프트」 전수 단정 · locked 선언 · `preAuthoring` · `content_index` 등재 · readiness 정책 · 「잠긴 cert」 표본)를 **문항 저작 전에** 세워 둬서 지금 치울 것이 없다.
~~~

### Part 147

~~~text
⚠️ **AI 는 `verified: true` 를 쓰지 않으므로 실제 flip 시뮬레이션을 하지 않았다** — 일곱 자리를 소스로 전수 확인하고, 허용 목록 판정은 순수 함수로 뺀 `flip_allowlist_test` 가 **합성 입력으로 네 분기**를 짚게 해 뒀다. ⚠️⚠️ **전역 명칭 규칙에 SCS 240문항이 빠져 있었다** — `mla_aif_question_propagation_test` 의 머리말은 「명칭에는 자격증 경계가 없다 → 범위를 **레포 전역 문항**으로 둔다」고 선언하는데 그 범위가 `['clf','saa','soa','dea','mla','aif','dva']` **하드코딩**이라 그 뒤 들어온 `scs` 가 빠져 **선언이 240문항만큼 거짓**이었다. `assets/content` 디렉터리에서 **유도**하도록 바꿔(다음 자격증은 첫 커밋부터 자동으로 덮인다) 「SCS 문항이 전역 검사에 들어왔다」 대조군을 더했다. ⚠️ **메운 것은 결함이 아니라 구멍이다** — 위반은 여덟 자격증 md·문항 전수에서 **0건**이었다(「미세조정」·「파인튜닝」). ⭐ 같은 하드코딩이 **도구의 사용법 문구에도** 있었다 — `prescreen.mjs` 의 오류 메시지가 `clf·saa·soa·dea·mla` 로 멈춰 **aif·scs 를 빠뜨린 채 사용자에게 보이고** 있었다(`Object.keys(CERTS)` 유도로 바꿨다. `review.mjs` 의 런타임 USAGE 는 처음부터 유도형이었고 파일 머리 주석만 낡았다).
~~~

### Part 148

~~~text
⚠️ **SCS 에 사실 가드가 없는 것은 누락이 아니다** — `scs_doc_format_test` 의 저작 규율이 `authoredTextOf` 로 md 와 문항을 **합쳐** 읽으므로(G-94) 전파 규칙으로 옮겨 올 금지 문장이 없다. 그래서 새 파일의 `_factRules`·`_nameRules` 는 **비어 있고 그 이유를 적었으며** 값은 **트립와이어**다(새 `test/scs_*` 가드가 생기면 깨져서 「문항까지 쓸었는지 확인하고 아니면 옮겨 등록하라」고 알린다 — DEA 쪽 같은 장치가 2026-11-06에 실제로 울렸다). ⚠️⚠️ **검수자의 운영 가이드가 두 자격증만큼 낡아 있었다** — `docs/saa-review/review-rubric.md` 가 **다섯 자격증**으로 멈춰 **AIF·SCS 가 0회 언급**이었고, 낡은 서술 넷을 함께 고쳤다: **SOA·DEA 가 「🔒 verified 0」**으로 남아 있었고(2026-11-01에 둘 다 100% 공개됐다) **AIF·SCS 가 「아직 정책이 없다」** 목록에 있었다(2026-11-05·11-09에 넣었다). 표에 AIF(14 Task 210문항 · 5도메인)와 SCS(16 Task 240문항 · **6도메인**)를 더하고 게이트 산술을 계산해 넣었다 — **AIF 는 D2 16·D3 18 이 한 Task(15)를 넘어 그 둘만 2 Task 씩 합 7 Task 105문항**, **SCS 는 필요치 최대가 13(D4)이라 도메인당 하나씩 6 Task 90문항**이면 열린다(SCS 가 **가장 적은 수로 열리는 자격증**이다).
~~~

### Part 149

~~~text
⭐ 실측 결과 셋: **`prescreen.mjs build scs` 구조·정합성 플래그 0건**(문항 240 · 뱅크 16) · **출처 고유 URL 171개 전부 `200 r=0`**(문항 153개는 md 171개의 **부분집합** · 대조군 셋 재현) · **중복·겹침 임계 0.33 이상 0건**(출처 공유 쌍 232 대조군 · 문자열 완전 동일 0 · 최고 0.242). ⚠️ **중복 지표는 하한이라 상위 쌍은 사람이 읽는다**(2026-11-06 AIF 에서 6쌍 중 2쌍이 임계 아래였다) — 노트에 상위 10쌍을 표로 남겼다. ⚠️⚠️ **고치지 않고 검수자에게 넘긴 관찰 둘** — ① **난이도가 도메인별로 쏠렸다**: 자격증 전체 `foundational` **16.7%**(40/240)는 Specialty 로서 정상 범위지만(DEA 15.6% · CLF 76.1% · SAA 46.1% · AIF 34.8% · SOA 31.7% · MLA 29.6%) **D5·D6 의 6 Task 가 0~1개**이고 **`scs-t5-1`·`scs-t6-2` 는 0개**라 그 Task 에는 진입용 문항이 없다. **난이도는 내용 판단이라 AI 가 임의로 바꾸지 않았다.** ② **정답 인덱스 3번이 구조적으로 적다**(전체 63/65/66/46) — 파일마다 4/4/4/3 을 쓰는 귀결이고 AIF 도 같다(55/56/57/42). **루브릭이 「앱이 전 경로에서 보기를 섞으므로 정답 위치를 옮기려고 문항을 고치지 않는다」고 명시**하므로 그대로 뒀다(Task 별로는 14/16 이 4/4/4/3 이고 `scs-t1-2` 3/5/5/2 · `scs-t1-3` 4/4/5/2 만 다르다 — 어느 인덱스도 지배하지 않아 작성 편향 신호가 아니다).
~~~

### Part 150

~~~text
⚠️ **치환 앵커의 줄 끝을 또 밟았다** — 루브릭이 CRLF 인데 여러 줄 앵커를 `\n` 으로 적어 **0건으로 막혔다**. 치환 함수가 앵커의 줄 끝을 파일 EOL 로 맞추게 고쳤다. 착수 노트는 `docs/saa-review/2026-11-10-scs-review-prep.md` 가 정본이다)으로 3,408, **SCS-C03 난이도 쏠림 보정 가드 1건**(`scs_questions_test.dart` 마지막 — 「Task 마다 `foundational` 최소 2개」 집계형 1건. 직전 배치가 **고치지 않고 검수자에게 넘긴 관찰 ①**을 사용자 지시로 닫았다. ⚠️⚠️ **먼저 기준을 역산했다** — 라벨을 바꾸기 전에 **기존 `foundational` 40건의 지문을 전수 읽어** 이 자격증에서 그 라벨이 무엇에 붙는지 측정했다: **회상·분류형**(「공식 서술로 올바른 것은」·「올바르게 짝지은」·「올바르게 가른」·「공식 제약을 올바르게 반영한 것은」)이고 `applied` 는 **상황을 진단해 설계·수정을 고르는** 쪽이다(「원인과 해결은」·「무엇이 빠졌습니까」·「어떻게 구성합니까」). ⭐ **D1~D4 는 Task 당 2~5개이고 대략 q1·q5·q9·q13 카덴스**였는데 D5·D6 에서 그 카덴스가 사라진 것이 결함의 정체였다 — 그래서 **각 Task 를 3개로** 복원하고 **억지로 q1 을 바꾸지 않았다**(진단형이면 `applied` 가 맞다).
~~~

### Part 151

~~~text
14건을 `applied` → `foundational` 로 바꿔 **Task 당 2~5 · 전체 54/240(22.5%)**가 됐다(DEA 15.6% < **SCS 22.5%** < MLA 29.6% < SOA 31.7% < AIF 34.8% < SAA 46.1% < CLF 76.1% — Specialty 자리로 들어왔다). ⚠️ **하한을 2로 둔 것도 실측이다** — D1~D4 의 최솟값이 `scs-t4-1`·`scs-t4-2` 의 **2**다. 3으로 올리면 그 두 Task 가 즉시 레드가 되는데 그것은 **저작 판단을 사후에 뒤집는 것**이라 하지 않았다. **상한은 두지 않는다**(CLF 가 76%다 — 많은 것은 결함이 아니다). ⚠️ **전역 비율로 걸지 않았다** — 당시 16.7%는 Specialty 로서 정상 범위였고 문제는 **자격증 안의 쏠림**이었으므로 **Task 단위 하한**이 맞는 축이다. ⭐ **가드의 민감도를 측정으로 증명했다** — 콘텐츠 변경만 `git stash` 하고 돌리니 그 테스트가 레드가 되며 **여섯 Task 를 수치와 함께** 집어냈다(`{scs-t5-1: 0, scs-t5-2: 1, scs-t5-3: 1, scs-t6-1: 1, scs-t6-2: 0, scs-t6-3: 1}`). **대조군**(전 Task 합이 하한 총합 이상)도 함께 둬서 라벨을 못 읽어 0건이 되는 거짓 통과를 막았다. ⚠️ **`difficulty` 만 바뀐 것을 기계로 증명했다** — ① 왕복 재현 대조군 ② **`difficulty` 키를 뺀 문서가 변경 전후 완전히 동일** ③ 정답 인덱스 리스트 불변 ④ `verified` 전부 false, 그리고 `git diff -U0` 의 변경 줄이 **정확히 `+14 difficulty: foundational` / `-14 difficulty: applied`** 뿐임을 확인했다.
~~~

### Part 152

~~~text
⚠️ **버튼 라벨을 내가 잘못 썼다** — `wrap_up` 의 선택지를 「난이도 보정해」로 쓸 자리에 **「단족도 보정해」**라는 없는 말로 적어 사용자가 그 문자열을 그대로 보냈다. 질문 본문이 난이도였으므로 의도는 분명했지만, **버튼 라벨은 사용자가 말하게 되는 문장이라 오타가 그대로 사용자 발화가 된다**)으로 3,409, **SCS-C03 출처 교정 회귀 가드 11건**(`scs_source_fix_test.dart` 신설 — 대조군 1 + 랜딩 페이지 전수 1 + **G-84 전수 1** + 문항별 7 + 정답 불변·드래프트 1. 2026-11-10 T2 1차 패스가 걸러 낸 **12건을 전부 교정**해 판정이 `pass` 239 · `review` 1 · `resource` 0이 됐다. 콘텐츠에서 바뀐 것은 **출처 블록과 지문 한 줄**뿐이고 정답·보기·해설·`verified`는 건드리지 않았다. ⚠️⚠️ **교정하다 더 큰 결함을 찾았다** — `t4-1-q4`를 확인하려고 **내장 브라우저로** `general/latest/gr/service-lifecycle.html`을 열어 보니 본문은 Maintenance·Sunset·Full Shutdown **용어 정의만** 담고 **134항목은 하위 세 페이지에 있다**(`maintenance_services.html`·`sunset_services.html`·`full_shutdown_services.html`).
~~~

### Part 153

~~~text
curl 추출이 2,292자뿐이고 **대조군 `Simple AD`가 0건**이던 이유다. 그 랜딩 페이지를 **여섯 문항이** 항목 사실의 출처로 쓰고 있었다 — 하위 세 페이지를 전수로 뒤져 `Q Developer IDE plugins`(종료 예정)·`Simple AD`(유지 관리)·⭐**`Amazon S3 Glacier Direct`**(유지 관리 — 문항이 적는 「금고 기반 독립 서비스」가 그 이름이다)·`DataSync Discovery`(완전 종료 **2025-05-20**, 문항 날짜와 일치) 넷을 정밀화하고, **`SMS`·`MFA`가 세 목록 모두 0건**인 `t4-1-q4`와 **`CodeGuru Reviewer`만 있고 Security는 없는** `t3-2-q12`는 출처를 걷었다(⭐ 전자는 착수 노트 §5 G-16의 선행 실측을 확인한 것이고, 후자는 문구 판정을 검수자에게 남겨 **유일한 `review`**로 뒀다). ⚠️ **뒷받침하지 않는 출처는 더하지 않는다** — Well-Architected 탐지 페이지(t1-1-q1 순서)·Athena `querying-aws-service-logs`(2,488자 목차에 `SQL` 0건)·IR 가이드 welcome(`200 r=1`)·랜섬웨어 플레이북(**404**)·`aws-backup` restore-testing(그 사실 미포함)을 전부 실측해 기각했고, 대신 지문의 「공식 접근」 주장을 걷거나 재판정했다.
~~~

### Part 154

~~~text
⭐ **`t2-1-q2`는 측정으로 닫혔다** — 공식 시험 가이드 `기술 2.1.1`이 「예: Systems Manager OpsCenter, **Amazon SageMaker AI 노트북**」을 글자 그대로 적어 지문이 참이다. ⭐ **G-84를 처음 기계 불변식으로 걸어 선재 위반 1건을 찾았다** — `scs-t1-2-q13`이 md에 없는 Security Lake `what-is`를 인용하고 있었고 그 URL을 md에 더해 닫았다(이제 240문항 전수 0건). ⚠️ **ELB 상태 확인은 출처가 둘이어야 했다** — `target-group-health-checks.html`에 `security group`이 **없어서** `target-group-register-targets.html`을 함께 달았다. ⚠️⚠️ **정답 인덱스 맵을 손으로 적었다가 14건 중 6건이 틀렸다**(t1-3-q8·t2-2-q4·t3-2-q12·t3-2-q13·t4-1-q4·t5-2-q15) — 추측하지 않고 실측한다는 교훈이 또 확인됐고 가드 주석에 남겼다)으로 3,420, **SCS-C03 `t3-2-q12` 판정 종료 가드 2건**(`scs_source_fix_test.dart` — 날짜 문구 0건 + 상태 서술 대조군 · 목록 사실과 출처. 사용자 지시로 **공식 밖 웹 정보를 검색해 신뢰성을 가린 뒤** 판정했다. ⭐ **검색이 삭제된 공식 페이지를 보여 줬다** — `security-ug/end-of-support.html`이 **2025-11-20 지원 종료**를 적었고 복수 출처가 독립적으로 그 날짜에 수렴하는데, **그 페이지는 지금 404라 인용할 수 없다**(검색 색인에만 남아 있다).
~~~

### Part 155

~~~text
⚠️ 측정은 세 갈래였다 — 사용자 안내서 **전 슬러그 `404 r=0`**(틀린 슬러그와 같은 신호 = 가이드 접두사 소멸) · 제품 페이지 `codeguru/security/` **404**이고 `codeguru/`는 **Profiler로 리다이렉트** · Lifecycle Changes 하위 세 페이지에 **`CodeGuru Reviewer`만** 있다. ⭐ 보조 증거로 **AWS가 운영하는 GitHub 조직**의 `aws-actions/codeguru-security`가 2025-12-04 아카이브됐고, `terraform-provider-aws` 이슈는 **Reviewer** 건이라 다른 제품이며, 살아 있는 `cli/latest/reference/codeguru-security/`는 명령 참조라 상태를 말하지 않는다. ⚠️⚠️ **그래서 상태는 유지하고 날짜만 걷었다** — 「지원 종료·문서 접근 중단」은 문서 404로 **직접 측정**됐지만 **날짜를 지금 인용할 수 있는 공식 페이지가 없어** 레포 규율(CLF 프리 티어 「레거시 12개월」·SAA 「us-east-1 DX 단가」 선례)에 걸린다. 해설의 「2026년 3월 게시 vs 2025년 11월 종료」 비교를 걷고 **측정된 사실**(안내서 전 페이지 미응답 · 목록에 Reviewer만 → 「목록에 없다 ≠ 살아 있다」)을 넣고 `maintenance_services.html`을 출처로 달았다. ⚠️ **가드에 「지원이 종료」가 남아 있다는 대조군을 함께 둔다** — 지우는 것이 목적이 아니므로 과잉 정정도 막아야 한다.
~~~

### Part 156

~~~text
바뀐 줄은 해설 1 + 출처 4이고 정답 인덱스·`verified` 불변. ⭐ 이로써 T2 12건이 전부 닫혀 **`pass` 240 · `review` 0 · `resource` 0**이다)으로 3,422, **보고 §4 1단계 — 🔴 `t3-2-q12` 재작성 + 프런트매터 회귀 수선 3건**(`scs_source_fix_test.dart` q12 그룹 2 → **3**(메타·저작 메모 0건 / **길이 단서 없음** / 공식 값·출처 셋) + `content_format_test.dart` **2건 신설**(전 자격증 md 프런트매터 `sources` 유실 0 + 끼어든 키 탐지 대조군). ⚠️⚠️⚠️ **재작성하러 열어 보니 내가 2026-11-10에 만든 라이브 결함이 있었다** — #439가 `sources` 목록에 항목을 삽입할 때 앵커를 잘못 잡아 **`lastVerified:` 줄이 목록 중간에** 끼었고, `markdown_parser.dart`의 `sources` 루프는 `- `로 시작하지 않는 줄에서 멈춘 뒤 **그 뒤의 들여쓴 항목을 키 정규식에도 못 걸어 조용히 버린다**. SCS 4편에서 **출처 7개**가 사라져(`t1-2` 3 · `t1-3` 2 · `t2-2` 1 · `t3-2` 1) `study_doc_page.dart`의 **「출처 N」 칩이 라이브에서 작게 표시**되고 있었다. ⚠️⚠️ **기존 가드 전부가 통과했다** — `all_content_parse_test`는 파서가 예외 없이 돌기만 하면 되고 G-84는 md **텍스트**를 grep 한다.
~~~

### Part 157

~~~text
**「파서가 읽는 것」과 「파일에 있는 것」을 맞대야** 잡히므로 새 가드가 파서 루프를 그대로 재현한다(대조군: 134편 중 130편 정상 · `git stash`로 수선을 되돌리면 세 파일을 **수치와 함께** 집어낸다). ⚠️ 수선은 `lastVerified:` 줄을 목록 **뒤로 옮기는 것**이고 **파일 크기가 바이트 단위로 불변**이다(줄 순서만 바뀐다). ⚠️⚠️⚠️ **2026-11-10 판정 둘을 뒤집었다** — ① **살아 있는 공식 페이지가 종료 날짜를 적는다**: `cli/latest/reference/codeguru-security/` 본문에 `On November 20, 2025, AWS will discontinue support for Amazon CodeGuru Security … you will no longer be able to access the /codeguru/security console, service resources, or documentation.`가 글자 그대로 있다(추출 2,077자 · 대조군 `batch-get-findings` 3건 양성 · 음성 0건). 어제 나는 **그 페이지 본문을 읽지 않고** 「명령 참조라 상태를 말하지 않는다」고 **추정**했다 — 추측 금지 위반이고, 그래서 「날짜를 인용할 공식 페이지가 없다」는 결론도 틀렸다. 이제 **날짜를 쓰고 그 근거를 출처로 단다**(가드가 「날짜를 적었다면 그 URL이 있다」로 조건 단정한다) ② **`index.html` → `/`의 `r=1`은 후행 슬래시 정규화**이지 죽은 슬러그가 아니다 — `num_redirects`만 보고 「인덱스로 튕겼다」로 읽으면 **살아 있는 페이지를 은퇴로 오판한다**(도착지를 봐야 한다).
~~~

### Part 158

~~~text
⚠️ **사용자 안내서 소멸은 그대로 맞다**(`security-ug/` 전 슬러그 `404 r=0`) — 외부 보고는 검색 색인이 **그 URL을 인용하는** SDK·CLI 페이지를 보여 주는 것을 보고 「존재한다」고 적었다. ⚠️⚠️ **내 생성기 단정이 길이 단서 재생산을 잡았다** — 1차 초안이 **정답 86자 · 최장 오답 81자**였다(보고의 최대 지적을 고치는 자리에서 같은 결함을 만들고 있었다). 정답을 77자로 줄이고 오답을 80~82자로 맞춰 **정답이 최장이 아니게** 했고 해설도 484 → 450 이하로 줄였다. ⚠️ **재작성 사유는 보고와 다르다** — 보고의 「해설이 공식과 다르다」가 아니라 **메타 문항 + 저작 메모 + 길이 단서**다(해설 자체는 맞았다). 새 문항은 기술 3.2.6의 설계 문항이고 공식 API 참조의 `ruleSetCategories`(**최소 1 · 최대 3 · SAST|IAC|SCA**) · `supportedEvents`(**PULL_REQUEST|PUSH**) · `periodicScanConfiguration`(**WEEKLY|MONTHLY|NEVER**)를 묻는다. ⚠️ **`verified`는 치환 범위에서 제외**해 원본 값이 파일에 그대로 남게 했고, 손대지 않은 14문항이 **바이트 단위로 불변**임을 단정했다(diff 18+/15−). ⚠️ G-84대로 새 출처 셋을 `scs-t3-2.md`에 함께 등재했다(sources 13 → 16)으로 3,425, **보고 §4 2단계 — 저작 메모·시험 예측 제거 3건**(`scs_questions_test.dart` 마지막 — 금지 문구 전수 1 + 탐지기 대조군 1 + **아직 금지하지 않는 세 계열의 현재 수 고정** 1).
~~~

### Part 159

~~~text
문항 **10개 자리** + **라이브 학습문서 11개 자리**를 사실 서술로 바꿨고 일곱 계열이 **md·문항 전수 0건**이다(`자주 출제` · `옛 교재` · `교재가` · `공부 시간` · `쪽이 정본` · `시험이 묻는` · `어느 쪽이든 거짓`). ⚠️⚠️ **보고 대상은 문항 뱅크였지만 같은 문구가 라이브 md 에 11개 자리 있었다** — 레포 규율대로 전역으로 쓸고 가드도 **md + 문항을 함께** 보게 했다(문항만 보면 학습자가 같은 저작 메모를 옆 학습문서에서 읽는다). ⚠️⚠️ **보고 범위가 둘 모자랐고 하나 넘쳤다** — 보고 🟢 가 든 `t5-1-q11`(「두 사실을 하나로 합치면 어느 쪽이든 거짓」)과 `t6-3-q14`(「시험이 묻는 쪽」)는 **내 패턴 9종에 걸리지 않아** 보고 인용 문구로 직접 찾아야 했고, 반대로 `t6-3-q13` 의 같은 꼬리(「묻는 쪽은 Tool입니다」)는 **보고에 없어** 내가 더해 닫았다. **탐지기와 보고는 서로를 보완한다 — 둘을 교차로 쓴다.** ⚠️⚠️ **금지하지 않은 계열이 셋이다** — `외우`(SCS md 6편 · 전 자격증 55편: 「지원 유형 목록은 외우지 않고 CLI 조회 절차로 확인한다」처럼 **공식 절차 안내**가 섞였다) · `단정하지`(`t2-2-q15`·`t6-1-q9` 는 보고 **보류** 목록이라 §4 6단계) · `묻지 않`(전 자격증 md 11편: **D-16 판정을 학습문서에 의도적으로 명시**한 것이다).
~~~

### Part 160

~~~text
**판정 없이 금지하면 참인 문장을 지운다** — 세 계열의 현재 수를 대조군으로 고정해 범위를 넓힐 때 무엇을 보게 되는지 남겼다. ⚠️ **치환 단정이 두 번 막았다** — ① `scs-t6-1.md` 의 교체 문구가 **파일에 이미 있어** 모호했고(앵커를 앞 문장까지 넓혔다) ② cp949 콘솔이 `⚠️` 를 출력하다 죽었는데 **쓰기를 루프 뒤에 모아** 둬서 파일이 손대지지 않았다(진단은 파일로, stdout 은 ASCII 만). ⚠️ 바뀐 것은 **해설·오답 근거·md 본문 문구뿐**이고 `git diff -U0` 로 정답·보기·지문·`verified` 불변을 확인했다(240문항 `correct`·`verified`·`options`·`stem` 전수 비교)으로 3,428, **보고 §4 3단계 — 공식 근거가 붙은 🟡 4건 가드 5건**(`scs_questions_test.dart` 마지막 — 정답 불변 1 + 문항별 4). ⚠️⚠️⚠️ **보고 넷 중 셋은 옳고 하나는 방향만 옳았다** — `t3-1-q3` 에서 보고는 「규칙 작업이 **다섯**」이라 했지만 공식 `waf-rule-action.html` 의 불릿은 **넷**이다(`CAPTCHA and Challenge` 가 한 불릿 — 2026-11-10 내 T2 패스가 「인용 페이지 기준 정확」으로 판정한 이유다). ⭐⭐ **그런데 같은 페이지에 `Monetize` 작업 절이 따로 있다**(CloudFront 전용 · `MonetizationConfig` 필요 · HTTP 402 와 x402 결제 지시 · AI 봇 과금용) → **「넷」 단정이 이제 불완전**하다.
~~~

### Part 161

~~~text
그리고 보고의 더 중요한 지적이 옳다 — 공식은 **rule action**(규칙 작업)과 **web ACL default action**(기본 작업 Allow/Block)을 **구분**하는데 문항이 「기본 규칙 작업」으로 섞었다. D-16 규율대로 **개수를 묻지 않고** 과금 층만 묻게 고쳤고, ⭐ 그 결과 정답 보기가 **96 → 47자**가 되어 **길이 단서까지 해소**됐다. ⭐⭐ **나머지 셋은 보고가 옳았다** — `t4-1-q7` 은 공식이 `Call the AWS STS AssumeRole (recommended) or GetFederationToken` 으로 적어 「쓸 수 있는 것은 GetFederationToken」이라는 **배타 서술이 거짓**이었고(덤으로 **`AssumeRole` 계열에 `DurationSeconds` 를 쓰려면 장기 자격 증명 IAM 사용자로 호출해야 하고 그러지 않으면 페더레이션 엔드포인트 호출이 실패**한다는 사실을 넣었다) · `t6-2-q13` 은 공식 `ram/what-is.html` 이 리소스 기반 정책 공유를 **"some types"** 까지만 말하고 **서브넷을 RAM 공유의 공식 예시**로 들어 지문 전제가 근거를 얻지 못했다(⚠️ 「서브넷은 리소스 기반 정책이 없다」고 **단정하지 않고** 지문에서 리소스 종류를 뺐다 — 공식이 유형을 열거하지 않는다) · `t6-1-q15` 는 중앙 집중화가 **멤버 계정** 루트 제거이고 **관리 계정 루트는 남아 MFA 로 보호**하므로 보기 [0]의 보관 절차 자체는 실무였다(갈림길은 그것이 **계정 복구용이고 워크로드 비상 접근 프로세스가 아니라는** 점이라 그렇게 정밀화했다).
~~~

### Part 162

~~~text
⚠️⚠️ **정답 인덱스는 네 건 모두 불변**이다(2·2·0·3 실측 — 보고는 적지 않는다). ⚠️⚠️ **길이 단정이 또 나를 잡았다** — `t4-1-q7` 1차 초안이 **88 → 95자**로 정답을 늘리고 있었다(84로 줄였다). 이 배치가 보장하는 것은 **「길이를 늘리지 않았다」**이고 `t4-1-q7`·`t6-2-q13`·`t6-1-q15` 의 정답이 아직 최장인 것은 **§4 5단계(P-2)의 전용 작업**이다으로 **3,433**(⚠️ **보고 §4 4단계 — `prescreen` 품질 신호 확장은 node 도구 전용이라 이 수를 바꾸지 않는다**: `prescreen.test.mjs` 16 → **23**개 테스트. ⚠️⚠️⚠️ **`flaggedCount` 에 섞지 않은 것이 이 배치의 설계다** — 그 수는 「구조·정합성 **결함**」으로 쓰여 왔고 「SCS 240문항 플래그 0건」처럼 **측정 기록의 기준**이다. 보고 P-1 은 그냥 「플래그」라 적었지만 섞으면 그 기록이 의미를 잃으므로 **`qualityFlags` · `qualitySignalCount` · `duplicateCandidates` 로 나눴다**(구조 플래그는 일곱 자격증 전부 **0건 유지** 실측). ⭐⭐ **전 자격증 실측이 보고 결론 3을 확증했다** — 품질 신호 비율이 MLA 23% · CLF 30% · SAA 42% · DEA 46% · SOA 60% · **AIF 92% · SCS 90%**이고, 분해하면 **`length-cue`** 가 SCS 84% · SOA 60% · AIF 63% · DEA 43% · SAA 41% · CLF 29% · MLA 5%이고 **`meta-phrasing`** 이 **AIF 82%** · SCS 36% · MLA 19%다.
~~~

### Part 163

~~~text
**비율이 높은 것은 결함이 아니라 저작 스타일**이고 그것이 정확히 보고의 지적이다 — 그래서 출력에 **신호별 내역**을 찍어 사람이 읽을 수 있게 했다. ⭐⭐ **CLF 에서 Task 내 중복 후보 30쌍을 새로 찾았다**(10 Task · SAA 1쌍 · 나머지 0쌍) — 최고 쌍 `clf-t1-2-q3`·`q14` 는 **정답이 글자 그대로 같고**(「안정성(Reliability)」) 같은 사실을 묻는다. ⚠️ **다만 정답이 짧으면 자카드가 과민하다**(2토큰끼리면 쉽게 1.0) — 그래서 `tokens` 와 `identicalAnswer` 를 함께 적어 **사람이 판단**하게 했다. ⚠️ **`자리` 는 일부러 넣지 않았다** — 2026-11-11 §4 2단계 실측에서 12문항이 걸리는데 그중 결함은 둘뿐이었다(「빈자리」·「그 자리에서」가 정상 용례다). ⚠️ **`meta-phrasing` 은 지문·정답만 본다** — 해설에서 출처를 귀속하는 「공식 문서가 …라고 적습니다」는 **정당**하고, 세면 거의 전 문항이 걸려 신호 가치가 사라진다. ⭐ **남은 `authoring-memo` 2건이 내 2단계 판정과 정확히 일치했다** — `scs-t3-1-q4`(보고 **보류**)와 `scs-t5-1-q12`(「목록은 **외우지 않고** 공식 CLI 조회 절차로 확인한다」 — **정당한 서술**)이고 둘 다 2단계 가드 주석에 이유가 적혀 있다. ⚠️ **내가 쓴 테스트가 자기모순이었고 러너가 잡았다** — 「1.4배는 걸리지 않는다」로 단정했는데 reason 문구에는 「10 × 1.3 = 13 < 14 이므로 걸려야 한다」라고 적어 뒀다(1.4배는 걸리고 1.2배는 안 걸린다로 갈라 다시 썼다).
~~~

### Part 164

~~~text
⚠️ 산출물은 `build/` 라 커밋되지 않고 **기준선은 3,433 불변**이다(node 도구만 바뀌었다 — `prescreen.test.mjs` **23** · `review.test.mjs` **32** 통과)), **보고 §4 5단계 배치 1 — 길이 단서 제거 가드 5건**(`scs_length_cue_test.dart` 신설 — 대조군 2 + 1.3배 상한 1 + **반대 방향 단서 방지** 1 + 잔여 집합 1). ⚠️⚠️⚠️ **측정이 보고의 처방을 부분적으로 반증했다 — 이 배치의 핵심이다.** 보고 P-2 는 「정답은 결론 한 문장(60자 안팎)으로 줄이고 근거는 해설로 옮긴다」였는데, 240문항을 전수로 갈라 보면 정답 보기의 **첫 문장 중앙값이 54자**이고 **94/202 문항에서 첫 문장이 최장 오답보다 짧아진다**(「안 됩니다.」 6자 대 오답 54자) — 그대로 하면 **길이 단서가 반대 방향으로 생긴다.** ⭐⭐ **원인은 「정답이 정확하려고 길어진다」다** — `t1-2-q14` 의 정답은 「만든 뒤 수집과 게시 시작까지 몇 분이 걸립니다」(27자)로 정확하고 오답은 같은 사실을 「레코드는 실시간으로 나타납니다」(16자)로 **짧게 틀리게** 적었다. 그래서 **주 수단은 정답 줄이기가 아니라 오답을 같은 정밀도로 올리는 것**이고, 그러면 오답이 더 그럴듯해져 **교육 가치도 오른다**. ⚠️⚠️ **일률 처리가 불가능한 자리가 있다** — `t1-1-q12` 의 정답 꼬리(「보안 표준이 활성화한 Config 규칙에는 과금되지 않는다」)가 **오답[2]을 가르는 갈림길**이라 걷으면 **정답이 둘**이 된다.
~~~

### Part 165

~~~text
그 문항은 꼬리를 남기고 **오답만 올렸다.** ⚠️⚠️⚠️ **순서를 재배분했다** — cue 202 중 **56문항(28%)이 6단계 대상**이고(보류 10 + 🟡 46) **146문항만 순수 5단계**다. 보류는 교체 예정이라 지금 길이를 맞추면 **버려지고**, 🟡 은 6단계에서 **내용과 길이를 함께** 처리하는 것이 싸다. 그래서 이 배치는 **6단계와 무관한 문항만** 손댔다. ⭐ 배치 1 결과: `t1-1` 3 + `t1-2` 8 = **11문항**이 1.01~1.28배로 들어오고 **전수 cue 가 202 → 191**이 됐다. 두 Task 에 남은 cue 는 **🟡 네 건뿐**이다. ⚠️ 가드는 **두 방향을 함께 본다** — 「정답 ÷ 최장 오답 ≤ 1.3」만 두면 「정답만 깎는」 반대 방향 결함을 통과시키므로 **「정답이 최단 오답보다 짧지 않다」**를 함께 단정하고 합성 입력 대조군으로 임계를 고정했다. ⚠️ **쓰기 전 단정이 막았다** — `t1-2-q3` 이 1.33배로 나와 정답을 6자 줄이고 오답을 올려 1.05배로 맞췄다(검증이 쓰기보다 앞에 있어 파일은 손대지지 않았다). ⭐⭐ **2026-11-10에 심은 트립와이어가 설계대로 울렸다** — 새 `test/scs_*` 가드가 생기면 `scs_question_propagation_test` 가 깨져 「금지 문장을 옮겼는지 확인하라」고 알린다. 길이 가드는 **문구를 금지하지 않고 길이 비율을 단정**하므로 옮겨 올 규칙이 없고, 그 이유를 적어 등록했다.
~~~

### Part 166

~~~text
⚠️ 사실·정답·지문·해설·오답 근거는 **전부 불변**이다(240문항 전수 비교 · 바뀐 것은 보기 문구 42줄뿐)으로 **3,438**. **§4 5단계 배치 2**(`t1-3` 9문항, 전수 cue 191 → **182**)는 `scs_length_cue_test.dart` 의 **목록만 늘려 이 수를 바꾸지 않는다** — ⚠️⚠️ 그 배치에서 **반대 방향 단정이 두 번 막았다**(초안의 `q2` 0.85배 · `q3` 0.95배 — **정답을 최단 오답보다 짧게** 깎고 있었다. 1.3배 상한만 보는 가드였다면 통과했다) · ⚠️⚠️ **왕복 재현 대조군이 `scs-t1-3.questions.json` 에만 있는 끝 개행을 잡았다**(`t1-1`·`t1-2` 에는 없다 — **서식은 자격증이 아니라 파일마다 실측한다**). **배치 3**(`t2-1` 8 + `t2-2` 4 = 12문항, 전수 cue 182 → **170**)도 **이 수를 바꾸지 않는다** — ⚠️⚠️ 그 배치에서 **「이미 같다」 단정이 무변경 패치를 8항목 잡았다**(오답을 「올린다」고 적고 **원문을 그대로** 넣은 자리다. 비율이 이미 통과하면 아무도 알려 주지 않으므로 **쓰기 전에 「새 문구가 원문과 다른가」를 항목마다 단정한다**) · ⚠️ `t2-1`·`t2-2` 는 **둘 다 끝에 개행이 있어** 「줄 끝은 파일마다 실측한다」가 세 번째로 확인됐다. **배치 4**(`t3-1` 9 + `t3-2` 9 + `t3-3` 12 = 30문항, 전수 cue 170 → **140**)도 **이 수를 바꾸지 않는다** — ⚠️⚠️ 도메인 3은 **정답 줄이기와 오답 올리기를 함께** 써야 1.3배에 들어온다(정답 보기가 공식 비교표를 담아 115~198자, 오답은 25~62자다) · ⚠️⚠️⚠️ **왕복 재현 대조군이 내가 PR#445 에서 남긴 들여쓰기 결함을 처음 잡았다**(`scs-t3-2-q12` 의 `"verified"` 줄만 4칸.
~~~

### Part 167

~~~text
JSON 으로는 유효해 **파서와 전 가드가 통과**했고 그 두 바이트는 대조군만 볼 수 있었다 — 같은 PR 에서 수선했다) · ⚠️ **길이는 「정답 ÷ 1.3」을 먼저 계산**하고 맞춘다(한국어 길이를 눈으로 추정하면 10~20자씩 모자란다). **배치 5**(`t4-1` 10 + `t4-2` 11 = 21문항, 전수 cue 140 → **119**)도 **이 수를 바꾸지 않는다** — ⭐ 그 계산을 **초안 출력에 넣으니** 되돌아오는 횟수가 **네 번에서 두 번**으로 줄었다 · ⚠️⚠️ **오답을 올려도 모자랄 때는 정답을 줄이는 쪽이 맞다**(도메인 4의 정답은 공식 비교표 요약이라 **해설에 이미 있는 둘째 사실**을 걷으면 바로 들어온다) · ⚠️ **무변경 항목의 처리는 「지우기」와 「올리기」로 갈린다** — 그 보기가 **필요치를 만들어야 하는 최장 오답**이면 올리고, 비율에 영향이 없으면 지운다(배치 3·4 는 지웠고 배치 5는 넷 다 올렸다). **배치 6**(`t5-1` 12 + `t5-2` 11 + `t5-3` 12 = 35문항, 전수 cue 119 → **84**)도 **이 수를 바꾸지 않는다** — ⚠️⚠️ **도메인 5는 정답 줄이기가 주력이었다**(정답이 공식 사실 둘·셋을 한 문장에 담아 87~175자였고, 오답만 올리면 그만큼 장황한 오답이 된다. 둘째·셋째 사실을 해설 쪽으로 넘기면 한 번에 들어온다 — `t5-2-q11` 175 → 73) · 🏁 **배치 7**(`t6-1` 7 + `t6-2` 12 + `t6-3` 9 = 28문항, 전수 cue 84 → **56**)으로 **5단계가 끝났고** 이 수는 끝까지 바뀌지 않았다 — 배치 1~7로 **146문항**을 고쳐 cue 가 **227 → 56**이고 **남은 56문항은 정확히 6단계 대상**(🟡 46 + 보류 10)이다.
~~~

### Part 168

~~~text
⚠️ **지문에 이미 있는 말은 보기에서 걷는다**(`t6-2-q10` 의 「Firewall Manager용」이 지문 첫 문장에 있어 76 → 62. **보기만 보면 못 찾는 여유다**) · ⚠️ **전체 스위트의 로드 실패 1건은 재현을 확인하기 전에 결함으로 보고하지 않는다**(`flip_allowlist_test` 가 `pub get` 이 함께 돈 1회차에만 레드였고 단독·재실행 모두 그린) · ⚠️⚠️ **Dart 테스트 파일도 줄 끝을 실측한다** — 가드 확장 스크립트가 LF 앵커를 썼다가 **`scs_length_cue_test.dart` 가 CRLF** 라서 0건으로 막혔다(「node 도구와 Dart 테스트는 LF」가 이 파일에는 맞지 않는다. 단정이 없었으면 **LF 줄과 CRLF 줄이 섞인 파일**을 썼다 — 읽은 뒤 LF 로 정규화하고 쓸 때 원래 EOL 로 복원한다). **6단계 배치 1 — 보류 5문항 교체·정정 가드 8건**(`scs_s6_review_fix_test.dart` 신설 — 대조군 1 + 보존 1 + 문항별 5 + G-84 전수 1)으로 **3,446**. ⚠️⚠️ **보류의 공통 결함은 「Skill 이 묻는 층이 아닌 것을 묻는다」**이므로 문구가 아니라 **묻는 층을 올려 다시 쓴다**(솔루션 내부 구현 · 서비스 제공 상태 메타 문항 · 보안이 아닌 네트워크 성능). ⚠️⚠️ **`t2-2-q15` 는 「URL 은 200인데 그 페이지에 그 사실이 없다」의 재발**이었다 — 세 소스 목록을 적는 것은 `what-is-security-lake.html` 이 아니라 **Detective 페이지**이고 거기서도 「통합으로 수집할 수 있는 소스」이며 **당겨오는 원시 로그는 둘**이다.
~~~

### Part 169

~~~text
⚠️ 전체 목록 페이지가 md 출처에 없어 **「기본 소스는 더 많다」는 단정은 쓰지 않았다**. ⚠️⚠️ **공허성 하한은 그때 측정된 수라 내용이 줄면 함께 내린다**(`t3-2-q13` 교체로 `sunset_services.html` 인용이 정당하게 하나 사라져 `scs_source_fix_test` 의 「≥ 4」가 레드 → 3으로 내렸다. **지운 인용을 되살리는 것은 교체를 되돌리는 것**이다). ⚠️ **가드 목록의 줄은 고정 문구로 지울 수 없다** — 잔여 집합의 줄마다 공백 수가 달라 **줄 단위 + 「보류」 포함 조건**으로 지운다. **6단계 배치 2 — 보류 잔여 5문항 가드 7건**(`scs_s6_review_fix_test.dart` 둘째 그룹 — 대조군 1 + 보존 1 + 문항별 5. G-84 전수는 기존 테스트의 Task 목록만 늘렸다)으로 **3,453** — 🏁 **보고의 보류 10문항이 전부 닫혔다**(전수 cue 52 → 47). ⭐ **`t3-1-q4` 로 보고 §1-3 의 「0문항」 빈 주제를 채웠다**(공식 기술 3.1.2 가 이름까지 드는 `AWS IoT 정책`). **교체 주제는 그 Task 의 형제 문항 전수를 먼저 확인해 고른다** — 보고가 지정한 축에서 아직 안 쓰인 것만 남는다. ⚠️⚠️ **보고 수정안을 그대로 쓰면 같은 Task 안에서 중복이 되는 자리가 있다** — `t6-1-q11` 의 제안은 **같은 Task 의 `q10` 이 이미 묻는 것**이라 축을 「받는 권한의 범위」로 옮겼다(보고가 지적한 주관적 기준 결함은 그대로 해소된다).
~~~

### Part 170

~~~text
⭐ **「…단정하지 않습니다」 계열 종료** — 문항 전수 0건이 되어 추적 하한을 `≤ 2` → `== 0` 으로 고정했다(`.md` 2편은 **D-16 판정을 가르치는 자리**라 대상이 아니다). **6단계 배치 3 — 🟡 잔여 13문항 + t4-1-q4 가드 19건**(`scs_s6_review_fix_test.dart` 셋째 그룹 — 대조군 1 + 보존 1 + **전역 상태 문구 1 + 그 대조군 1 + 전역 메타 문구 1** + 문항별 14. G-84 전수는 기존 테스트의 Task 목록만 늘렸다)으로 **3,472** — 전수 cue 47 → **38**. ⚠️⚠️ **보고 범위가 또 하한이었고 이번엔 전수 스캔이 목록 밖의 8번째를 집어냈다** — 「정답 보기마다 상태 문구가 붙어 정답 표식이 된다」를 240문항 전수로 세니 **8건**이고 보고가 들지 않은 **`t4-1-q4`**(SMS MFA 지원 종료)가 끼어 있었다. 같은 결함 계열이라 함께 닫고 **전수 집계 가드**로 고정했다(리터럴 가드는 자기가 본 문항만 안다 — 「PT 필수」 교훈). ⚠️ **탐지기를 `열려 있지 않`만으로 두지 않는다** — 보안 문항에서 「포트가 열려 있지 않습니다」 같은 정당한 용례가 생길 수 있어 `신규 고객`·`지원 종료`·`유지 관리 상태`·`완전 종료`로 좁혔고, **상태를 해설에 적은 문항이 7건**인 것을 대조군으로 둬 「탐지기가 아무것도 못 찾는다」는 거짓 통과를 막았다.
~~~

### Part 171

~~~text
⚠️⚠️ **보고의 두 처방 중 하나를 고르는 자리가 있었다** — `t2-1-q15` 를 「수집 → 격리 순서만 묻는다」로 바꾸면 **같은 보고가 중복으로 지목한 `t2-2-q1` 과 겹쳐진다.** 그래서 전제 추가 쪽을 골라 지문에 「되돌릴 수 없는 조치에는 사람 승인을 요구한다」는 조직 방침을 넣고, **그 구분이 공식 분류가 아니라 조직 방침이라는 것과 공식 솔루션은 격리까지 자동으로 수행한다는 것**을 해설에 적었다(공식이 고정하는 것은 **메모리 캡처 뒤 격리**라는 순서뿐이다). ⚠️⚠️ **보고가 제안한 교체 주제가 같은 Task 에서 이미 소진된 자리가 또 나왔다** — `t6-2-q15` 의 「Service Catalog 포트폴리오 공유·제약 조건」은 공식 소개 페이지의 네 이점(표준화 · 셀프서비스 · 세분화된 액세스 제어 · 확장성과 버전 관리)을 **`q14` 가 이미 다 쓴다.** 그래서 같은 Task md 출처 안에서 아직 안 쓰인 **RAM 관리형 권한**으로 갔다 — 리소스 공유에 붙은 권한은 **그 계정에 부여될 수 있는 최대 권한**이고 상대 계정 관리자가 **ID 기반 정책으로 개별 역할에 접근을 따로 줘야** 하며 그 정책이 공유 권한을 넘을 수 없다(소비 계정의 IAM 정책과 **SCP 도 공유 리소스에 계속 적용**되고 소유 계정은 **완전한 소유권**을 유지한다). ⚠️⚠️ **공식 권고가 보고 제안과 달랐다** — `t4-1-q9` 에 「만료 시 URL 재발급이나 CloudFront 서명 URL 을 권하라」는 제안이 붙었지만 **인용 페이지에 CloudFront 가 0건**이고, 그 페이지의 FAQ 가 적는 권고는 **자격 증명 갱신 로직 구현**과 **AssumeRole 세션 기간이 용례에 맞는지 확인**이다(유출 대비는 버킷 정책의 `s3:signatureAge` 와 네트워크 경로 제한).
~~~

### Part 172

~~~text
G-84 와 「미확보 사실을 새로 단정하지 않는다」에 걸리므로 **쓰지 않고 가드로 0건을 고정**했다. ⚠️⚠️ **보고가 「오역」이라 적은 것이 실제로 오역이었고 그 옆에 틀린 개수가 있었다** — `t6-1-q1` 정답의 「CloudTrail 을 **계정 전체에** 활성화」는 공식 `activate AWS CloudTrail **across accounts**` 의 오역이라 「**조직의 모든 계정에 걸쳐**」로 고쳤고, 같은 문항 해설이 「조직이 중앙에서 주는 것은 … **넷**」이라 적는데 **공식 기능 목록은 일곱**이다(계정 관리 · 조직 정의 · 보안과 모니터링 · 액세스와 권한 통제 · 리소스 공유 · 준수 감사 · 청구와 비용). 개수를 단정하지 않고 **같은 감사 기능 묶음**(AWS Backup · AWS Config)으로 바꿨다. ⚠️ **지문과 해설이 다른 상황을 보던 것은 지문을 공식이 적는 쪽으로 옮긴다** — `t3-2-q3` 의 최종 일관성 지연은 공식이 **역할 교체**(기존 역할을 제거하고 다른 역할을 넣는 것)에 적는 것이고 정책 변경에 적는 것이 아니다. 「프로파일 교체」를 권고하면서 **역할 제거는 최대 1시간 지연이 있어 권장하지 않는다**는 것이 같은 페이지의 별 Note 다. ⚠️ **대조군이 또 값을 했다** — 초안이 길이 4건과 「이미 같다」 1건으로 막혔고(새 오답 근거가 원문과 같았다) 「정답이 최단 오답보다 짧지 않다」는 반대 방향 단정도 함께 걸려 `t6-3-q9` 의 정답을 40자까지 깎으려던 것을 되돌렸다.
~~~

### Part 173

~~~text
⚠️ **잔여 집합의 줄은 항목 단위로 지운다** — 한 줄에 둘 이상이 들어 있어 배치 2처럼 줄 단위로 지우면 **멀쩡한 항목이 함께 사라진다.** 이 배치는 **블록 전체를 정확한 일치로 교체**했다(옛 블록을 바이트로 단정한 뒤). ⚠️ **`scs-t6-2.md` §4-3 범위 메모가 AppRegistry 상태를 계속 가르치므로** 교체한 문항에서 그 이름이 사라져도 저작 규율 가드는 통과한다 — 그 가드는 `authoredTextOf` 로 **md 와 문항을 합쳐** 보기 때문이다. ⚠️ **「시험 가이드」 언급 3건은 금지하지 않았다** — `t3-2-q12`·`t3-2-q13`·`t6-3-q13` 이 **해설에서만** 출처 귀속·정직성 메모로 쓰고 지문이 가이드를 묻지 않는다(판정 없이 금지하면 참인 문장을 지운다). **6단계 배치 4 — 중복 묶음 해소 가드 12건**(`scs_s6_review_fix_test.dart` 넷째 그룹 — 대조군 1 + 보존 1 + 묶음별 7 + 보고 목록 밖 1 + **전수 불변식 2**)으로 **3,484** — 전수 cue 38 → **33**. ⚠️⚠️ **지표는 하한이라는 것이 이 배치에서 증명됐다** — 보고의 13묶음을 현 상태로 다시 재니 **16쌍이 아니라 15쌍**이고 정답 보기 토큰 자카드가 **전부 임계 아래**(최고 0.308)였다. 읽어 보니 **정답 문장에 같은 사실이 든 것은 7묶음**이고 나머지 **6묶음은 주제만 같았다**(알람 누락 데이터는 한쪽이 DynamoDB 예외·데이터 포인트 규칙이고 다른 쪽이 일반 기본값·선택 기준 · 평가 상태는 PARTIAL_DATA·EVALUATION_FAILURE 대 IN_WARM_UP · Nitro 암호화는 **계층 축 대 조건 축** · SCP 와 관리 계정은 리소스 배치 대 위임 등록 전제 · 두 「사전」은 Control Tower 후크 경로 대 Config 사전 평가).
~~~

### Part 174

~~~text
⭐ **포렌식 순서 묶음은 6단계 배치 3 이 이미 해소했다** — 그때 「순서만 묻기」를 고르지 않고 전제 추가를 고른 이유가 바로 이 중복이었고, 재측정이 그 판단을 확인했다. ⚠️⚠️⚠️ **보고 목록 밖에서 하나를 더 찾았고 그것은 6단계 배치 1 이 만든 중복이다** — 배치 1 이 `t2-2-q3` 를 「두 단계 복사의 **이유**」로 다시 쓰면서 같은 Task 의 `q12` 정답과 근거 문장이 겹쳤다(자카드 **0.222** — 보고가 든 13묶음 어느 쌍보다 높다). **교체는 새 중복을 만들 수 있으므로 배치마다 전수로 다시 센다.** 근거는 `q3` 가 소유하고 `q12` 는 「무엇을 하는가」만 묻게 좁혔다. ⚠️⚠️ **형제 문항 전수 확인이 두 번 값을 했다** — `t1-2-q11` 을 Athena 축으로 옮기려 했는데 **같은 Task 의 `q2` 가 이미 그 축**이고(S3 에 쌓고 Athena 로 SQL 조회), `t3-3-q15` 를 Network Access Analyzer 축으로 옮기려 했는데 **같은 Task 의 `q13`·`q14` 가 이미 NAA**다. 둘 다 그대로 썼다면 **중복을 해소하면서 새 중복을 만들었다.** ⭐ **그래서 `t1-2-q11` 은 1.2.4 의 「Logs Insights 가 닿지 못하는 것」으로 갔다** — 공식이 Important 로 **로그 그룹 생성 시각보다 앞선 타임스탬프의 로그 이벤트에 접근할 수 없다**고 적는다(같은 페이지가 쿼리 **60분 시간 초과**·결과 **7일 제공**·요금은 **언어와 무관하게 스캔한 비압축 데이터 양**·검색 가능 데이터는 **2018-11-05 이후**를 함께 적는다).
~~~

### Part 175

~~~text
「소급」이라는 주제는 그대로 두고 그 Skill 이 소유하는 사실로 바꾼 것이다. ⚠️⚠️ **새 가드가 실제 결함을 잡았다** — 관점을 바꾼 `t1-2-q11` 의 **출처가 여전히 Security Hub CSPM 페이지**였고 제목이 「소급 적용되지 않음」이라 `allText` 단정이 레드가 됐다. 문항 내용과 무관한 인용이므로 Logs Insights 페이지로 바꿨다 — **관점을 바꿀 때 출처도 함께 바꾼다.** ⚠️⚠️ **배치 3 의 가드가 배치 4 의 교체에 걸렸다** — `t6-1-q1` 의 정답 문구를 리터럴로 묶어 뒀는데 중복 해소로 그 문항의 관점이 바뀌자 레드가 됐다. 배치 3 의 의도는 「오역이 다시 들어오지 않는다」이므로 **문항 하나가 아니라 전수를 세는 형태**로 다시 썼다(CloudTrail 을 다루는 문항에서 「계정 전체에 활성화」 0건 + 비공허 하한). ⚠️ 「계정 전체에」·「넷입니다」를 **전역으로 금지하면 안 된다** — 전수로 세니 문항 3건·4건이 정당한 용례였다(「계정 전체에 GuardDuty 를 켜는」 등). ⚠️ **비자명한 공식 사실 셋** — Security Lake 사용자 지정 소스 전송 간격은 5분에서 1 이벤트 일 사이이지만 **파일이 256MB 보다 크면 5분보다 자주 보낼 수 있다**(계정당 상한은 50개) · 준수 팩 템플릿은 **SSM 문서에 저장해 문서 이름으로 직접 배포**할 수 있고 배포는 콘솔 또는 AWS CLI 다 · Organizations 공식 기능 목록은 **일곱**이고 보안 쪽 예시가 **전 계정 읽기 전용 보안 액세스**다.
~~~

### Part 176

~~~text
⚠️ **전수 불변식 둘을 남겼다** — 보고 15쌍의 정답 자카드 < 0.15(탐지기 대조군 포함)와 **출처 공유 쌍 209건의 정답 자카드 < 0.33**(비공허 하한 200). ⚠️ 후자가 초록이어도 **의미 중복은 사람이 읽어야 찾는다** — 이 배치에서 손대지 않은 최고 쌍이 `t5-2-q6`↔`q14` 의 0.240 인데 **원인과 귀결**이라 중복이 아니다(잠긴 스냅샷의 정체 대 DLM 보존 정책과의 상호작용). 🏁 **6단계 배치 5-A — 길이 단서 전수 종료 가드 9건**(`scs_s6_review_fix_test.dart` 다섯째 그룹 — 대조군 1 + 보존 1 + 🟢 6 + **전수 0건 불변식 1**)으로 **3,493** — **전수 길이 단서 cue 가 227 → 0** 이고 `scs_length_cue_test` 의 잔여 집합이 **비었다**. ⭐ **보고 🟢 의 「개수 암기 제거」와 「무관한 세부 삭제」가 정답 보기를 길게 만들던 바로 그 텍스트**라 길이 교정과 **같은 편집으로 닫혔다** — 34문항을 한 번만 손댔다. ⚠️⚠️ **보고 🟢 의 「해설에 남은 저작 메모 삭제」는 §4 2단계가 이미 전부 닫았다**(`자주 출제`·`옛 교재`·`교재가`·`공부 시간`·`쪽이 정본`·`시험이 묻는`·`어느 쪽이든 거짓` 일곱 계열 **문항 전수 0건**, 보고가 든 `t5-1-q6` 의 「유형의 개수는 묻지 않습니다」와 `t4-2-q8` 의 「더 구체적인 쪽이 정본」도 0건).
~~~

### Part 177

~~~text
**반영 전에 레포 실상태를 세는 규율이 없었다면 같은 자리를 두 번 손댔다.** ⚠️⚠️ **한국어 길이는 눈으로 추정하면 체계적으로 짧다** — 초안 34문항 중 **23건**이 1.3배를 넘었다. `정답 ÷ 1.3` 을 계산해 최장 오답을 그 길이까지 올려 닫았고, 이 규율이 메모리에 있었는데도 **초안에서 또 밟았다.** ⚠️⚠️ **「6종」이 출처 제목 세 곳에도 숨어 있었다** — `Using IAM Access Analyzer - 기능 6종과 리전 축` 이라 본문만 고치면 가드가 레드로 남는다(2026-11-06 AIF 「M2 메모가 출처 제목에도 숨는다」와 같은 자리이고, `allText` 가 `sources[].title` 을 포함해서 잡혔다). 같은 식으로 `15종` 이 `t4-2-q15` 의 **오답 근거 두 곳**에 남아 있었다. ⚠️⚠️ **`section` 값을 추측해 가드를 쓰면 열여섯 자리가 틀린다** — `requirements`·`scope`·`verified-access`·`controls`·`least-privilege`·`unintended`·`enforce-tls`·`private-access`·`encrypt-at-rest`·`secrets`·`multi-region`·`root-credentials`·`tags` 를 각각 `strategy`·`correlate`·`remote` 같은 이름으로 적었고(`t2-2-q7` 은 정답 인덱스까지 틀렸다) 전체 스위트가 잡았다.
~~~

### Part 178

~~~text
**보존 필드는 덤프해서 붙인다.** ⚠️ **영문 병기는 해설에 둔다** — `t4-1-q2` 의 「계정 액세스 관리자(account access manager)」를 정답 보기에 넣으면 그 보기가 최장이 되어 **방금 고친 길이 단서를 다시 만든다**(같은 문항이 P-2 대상이었다). ⚠️ **`t1-3-q13` 만 `difficulty` 를 바꿨다** — 보고 🟢 의 「자체 프레임 의존 문항은 foundational 전용」 셋 가운데 `t1-1-q1`·`t1-2-q1` 은 이미 foundational 이었다. ⚠️ **5-B 로 넘긴 🟢**: 보강 5건(역할 세션 취소 · 클라이언트 인증서 해지 목록 · IAM 데이터베이스 인증 · 허용된 AMI · SSE-S3 기준 — 전부 **새 출처가 필요해 G-84 선작업**이 든다) · 첨부 한도 숫자 잔여(`t3-1-q8`·`t6-1-q8`) · Cohasset 잔여(`t5-2-q6`) · 코어 규칙 세트 수치(`t3-1-q3`·`q8`) · App Runner 최신성 메모(`t3-1-q2`·`q8`) · `t2-1-q6`·`q7` 의 SRT 문항 교체. 🏁 **6단계 배치 5-B — 🟢 잔여 가드 9건**(`scs_s6_review_fix_test.dart` 여섯째 그룹 — 대조군 1 + 보존 1 + SRT 교체 1 + **보강 전수 1 + 그 범위 단정 1** + 개수·세부 전수 1 + 그 대조군 1 + App Runner 메모 1 + **md 프런트매터 ↔ 「출처」 절 동기 1**)으로 **3,502** — 🏁 **이로써 2026-11-11 보고 §4 의 🔴·🟡·🟢·보류·중복이 전부 닫혔다**(1~6단계, 손댄 문항 누계 **214개**).
~~~

### Part 179

~~~text
⚠️⚠️ **🟢 보강 4건은 모두 새 출처가 필요했다** — G-84(문항 출처 ⊆ md 출처)에 걸리므로 md 의 **프런트매터 `sources:` 와 본문 「출처」 절을 둘 다** 늘리고 `lastVerified:` 를 올렸다(6편). ⚠️ 삽입은 **`lastVerified:` 바로 앞**(목록의 끝)이다 — 목록 중간에 최상위 키가 끼면 **파서가 뒤쪽 출처를 조용히 버린다**(2026-11-11 수선한 라이브 결함). ⚠️⚠️ **md 가 CRLF 라 정규식 앵커를 전방탐색으로 둬야 했다** — `\r?$` 로 **소비**하면 삽입이 `\r\r\n` 을 만들고(출처 줄) 치환이 CR 을 하나 지운다(`lastVerified`). **둘 다 CR−LF 불변식 단정이 쓰기 전에 막았다.** ⚠️⚠️ **히어독으로 스크립트를 고치다 소스에 리터럴 CR 이 두 곳 박혔다** — 중첩 히어독이 백슬래시를 한 단계 벗겨 `\\r` 이 **CR 바이트**가 됐고 파일이 `SyntaxError` 로 깨졌다(메모리의 규율대로 **파일 편집은 Edit 도구로** 한다). 복구 스크립트의 `assert n == 2` 가 **두 곳임을 알려 줘** 하나만 고치고 넘어가는 것을 막았다. ⭐ **보강 네 건의 비자명한 공식 사실** — 이미 나간 세션을 실제로 끊는 수단은 **역할 세션 취소**이고 IAM 이 `AWSRevokeOlderSessions` 인라인 정책을 붙여 **취소 시점 이전에 수임한 사용자**에게만 전체 거부를 걸며(필요 권한 `PutRolePolicy`, 임의 시점은 `aws:TokenIssueTime`), 그 조건 키는 **임시 자격 증명으로 서명된 요청에만 있어** IAM 사용자의 장기 자격 증명에는 걸리지 않고 **서비스 연결 역할의 세션은 취소할 수 없으며** Identity Center 권한 세트로 만든 역할은 **Identity Center 쪽에서** 취소한다 · Client VPN 인증서 폐기의 실제 수단은 **해지 목록**이고 생성은 **OpenVPN 소프트웨어**, 가져오기·내보내기는 콘솔이나 CLI 이며 ⚠️ **목록이 만료되면 아무도 접속할 수 없다** · **IAM 데이터베이스 인증**은 MariaDB·MySQL·PostgreSQL 에서 암호 대신 **SigV4 로 만든 수명 15분 토큰**을 쓰고 ⚠️ **CloudWatch·CloudTrail 이 그 인증을 로깅하지 않으며** 300~1000 MiB 여유 메모리가 필요하고 **RDS on Outposts 미지원** · **허용된 AMI**는 계정 수준 설정이라 리전마다 구성하지만 **선언적 정책으로 여러 리전·계정에 동시에** 걸리고(그 동안 계정 안에서 직접 못 바꾼다) **감사 모드**로 미리 보며 ⚠️ **퍼블릭·공유 AMI 만 통제하고 내 계정 소유 AMI 는 항상 보인다**.
~~~

### Part 180

~~~text
⭐ **SRT 교체는 보고가 지목한 두 문항 중 `q6` 을 골랐다** — `q7` 은 「켜기 전에 미리 알아야 할 것」이라 2.1.2 「인시던트 대비」 성격이 남아 있다. 새 문항은 **사전 교전**(큰 L7 공격을 탐지하면 SRT 가 먼저 연락해 분류·완화 규칙을 만들고 **내 동의를 받아** 적용)과 **CloudFront 자동 완화**가 공격 전에 켜는 둘이고, AWS 는 **L3·L4 를 자동 완화**하며(Shield Advanced 로 EC2 를 보호하면 공격 중 **내 VPC 네트워크 ACL 을 AWS 네트워크 경계에 자동 배포**) **L7 은 정상 트래픽을 잘못 막지 않으려고 기본적으로 자동 완화하지 않는다**. ⚠️ **App Runner 유지 관리는 실측으로 확인했다** — `maintenance_services.html` 에 `AWS App Runner` **March 31, 2026** 이 있고 sunset·full shutdown 목록에는 없다(대조군 `Simple AD` 가 같은 추출에서 2건). 상태 문구는 **해설에만** 둔다(배치 3 의 전역 단정과 같은 규율). ⚠️ **`코어 규칙 세트` 두 문항은 대상이 아니라고 판정했다** — `t3-1-q3` 은 **정답의 실질**(추가 요금 대상이 아니다)이고 `t3-1-q8` 은 **묻는 축**(본문 검사)이다. 지운 것은 「쿼리 문자열 2,048바이트」 같은 **크기 제한 수치**뿐이다. ⚠️ **md 본문은 손대지 않았다** — 레포 선례(2026-11-10 `t1-2-q13`)가 「문항이 인용하는 URL 을 md 출처에 더해 닫는다」이고 보강 내용은 보고가 요구한 대로 **문항 해설**에 둔다.
~~~

### Part 181

~~~text
대신 **프런트매터 ↔ 「출처」 절 URL 집합이 같다**를 SCS 16편 전수 가드로 굳혔다(저작 배치들이 손으로 대조해 온 것이다). . ⚠️⚠️ **2026-11-13 검수자의 첫 SCS flip(`scs-t1-1`)이 이 기준선을 깨뜨렸다 — 3,498 통과 · 4 실패.** 세 가드의 대조군이 **그때의 상태**(전 문항 `verified: false`)를 단정하고 있었고 flip 은 바로 그 상태를 바꾼다(`scs_length_cue_test` 1 · `scs_s6_review_fix_test` 2 · `scs_source_fix_test` 1). ⚠️⚠️ **flip 도구는 그 레드를 보지 못했다** — `CERTS.scs.tests` 의 세 파일만 돌려 「통과」로 끝났고 터진 넷은 그 목록에 없었다. 그래서 `review.mjs` 에 **`flipTestFiles()`** 를 신설해 `test/<cert>_*_test.dart` 를 **디렉터리에서 유도**하고 `cert.tests` 와 합쳐 돌린다(`review.test.mjs` 32 → **33**). ⚠️ **범위는 레드 4건이 아니라 `verified` 를 false 로 단정하는 전수 8곳**이고, 그중 둘은 다음 flip 에서 터질 자리였다 — `scs_questions_test` 의 네 문항(**이 파일은 flip 도구가 직접 돌려 파일을 다 쓴 뒤 레드가 된다**, MLA #246 함정)과 `aif_p1b_a4_fix_test` 의 `aif-t4-1-q11`(**AIF 게이트가 D4 에 요구하는 Task 가 바로 `aif-t4-1`**).
~~~

### Part 182

~~~text
⚠️ **2026-11-10 「검수 준비」가 flip 선결을 0건으로 실측했는데도 남았다** — 그 배치가 센 일곱 자리는 그때 존재한 가드이고 이 대조군들은 그 뒤 11-11~12 배치에서 생겼다. **선결 목록은 그 시점의 목록일 뿐이다.** ⚠️ 단정을 지우면 루프 변수가 떠서 `flutter analyze` 가 `unused_local_variable` 로 잡는다 — **가드를 걷을 때 분석 게이트도 함께 본다.** 대조군의 값은 **구조 단정**(보기 4개 · Task 당 15문항 · 합계 240)으로 남겼고, flip 을 아는 계약은 각 자격증 `*_questions_test.dart` 의 `flipApprovedTaskIds` 가 갖는다. **단정만 줄었고 `test()` 블록 수는 그대로라 기준선은 3,502 불변이다, **AIP-C01 P-04 Phase 3 선결 가드 6건**(`aip_questions_test.dart` 신설 5(대조군 2 + 선언 ↔ 디스크 1 + 부분집합 2) + `mock_exam_test` AIP 배분 1 — 문항·학습문서를 쓰기 **전에** 게이트 인프라를 세웠다: readiness 정책 5키 · `CERTS.aip` + `flipAllowlist` · `preAuthoring` 에 `aip` · `assets/content/aip/` 빈 디렉터리(`review.test.mjs` 가 `readdirSync(cert.dir)` 를 돌려 디렉터리 자체는 있어야 한다).
~~~

### Part 183

~~~text
⚠️⚠️⚠️ **이 자격증만 연습 세트가 75문항이다 — 레포에서 유일하다.** `practiceQuestionCount` 는 가이드 `overview` 의 `scoredQuestions + unscoredQuestions` 이고(`content_index_test` 의 동기화 루프가 단정한다) **AIP 는 `65 + 10 = 75`** 인데 **나머지 일곱은 전부 `50 + 15 = 65`** 다(여덟 가이드 전수 실측). 그래서 **배분이 전부 다르다** — 31·26·20·12·11 을 75 에 적용하면 **23·20·15·9·8**(floor 합 74 · 잔여 한 자리가 .50 인 D2)이고 65 에 적용한 20·17·13·8·7 이 아니다. **Phase 1 노트가 65로 적고 있었고 P-04 에서 정정했다** — 다른 자격증 줄을 베끼지 않고 **그 자격증의 가이드에서 다시 읽는다**(`mock_exam_test` 가 두 N 의 배분을 함께 고정해 그 실수를 잡는다). ⚠️ **D3 이 정확히 15** 라 Task 하나(15문항)로 간신히 충족돼 게이트는 **2·2·1·1·1 = 7 Task 105문항**이면 열린다. ⚠️ **선결 목록에 없던 자리가 또 있었다** — `review.test.mjs` 의 「자격증 7종이 등록돼 있다」 하드코딩 선언(AIF 가 2026-11-05 에 겪은 것과 같은 계열이고 **CI 가 node 단계를 Flutter 앞에 둬서 1초 만에 레드**다).
~~~

### Part 184

~~~text
**등록 뒤 node 도구 테스트를 먼저 돌려** 무엇이 깨지는지 본다. ⚠️ `content_index_test` 의 그룹 이름 「앱의 **65문항** 연습 세트에 적용」이 AIP 로 **거짓이 돼** 이름을 고쳤다(단정이 아니라 통과하지만 문서가 거짓을 말하는 자리다). ⚠️ `tests` 에 `aip_doc_format_test.dart` 를 적지 않았다 — **아직 없는 파일**을 적으면 「tests 에 적힌 파일이 실재한다」가 레드다. 학습문서 배치가 만들면 `flipTestFiles()` 가 디렉터리에서 유도해 flip 이 함께 돌린다)와 **AIP-C01 P-02 가이드 동기화 가드 14건**(`aip_guide_sync_test.dart` 신설 — 구조 3(5 도메인·20 Task·기술 98 유도 / **`knowledge` 합 0 · `skills` 합 98** / **`기술 N.M.K:` 접두사 ↔ 위치 번호 일치**) + 전수 4(도메인 이름 5 · 비중 5 + 합 100 · Task 제목 20 · overview 5) + 교체 4건 + 접두사 관계 대조군 1 + 전수 금지 2. 레포 JSON 4곳을 공식 현행 전문으로 교체했다 — 교체 직전 재측정에서 차이는 **정확히 그 4건**(일치 124 · 공백만 차이 0)이었다. ⚠️⚠️ **이 자격증의 `skills` 본문은 `기술 N.M.K: ` 접두사를 포함한다** — 레포 12종 중 이 파일만 그렇고(SCS·SOA 는 없고 AIF 는 `knowledge` 를 쓴다) 접두사를 떼지 않은 대조가 **「98건 전부 불일치」**를 돌려줬다.
~~~

### Part 185

~~~text
**「전부 불일치」는 데이터가 아니라 파서를 의심할 신호다.** ⚠️⚠️ **Task 제목 20줄을 손으로 적었다가 17개가 틀렸다**(테스트가 잡았고, 기계 추출로 교체했다) — 반면 Phase 1 에서 기계 추출한 구조 수치는 전부 통과했다. **전사는 기계로 한다.** ⚠️ `기술 4.3.1` 은 **공식 ko 가 괄호를 닫지 않아** 공식 문구가 레포 옛 문구의 **접두사**다 — 금지형 가드를 쓰면 교체한 공식 문구가 스스로 걸리므로 **정확한 일치**로 고정하고 접두사 관계를 대조군으로 단정한다(AIF `Amazon Q` ⊂ `Amazon Quick` · SCS `기술 6.2.4` 와 같은 형태). ⚠️ `Amazon Q Business` **자체를 금지하면 안 된다**(지금도 범위 내다) — 걷어낸 구절 하나만 센다)와 **AIP-C01 P-01 은퇴 URL 등재 2건**(`source_url_retired_test.dart` 의 `retiredUrls` — **항목 하나가 테스트 하나**다. 범위 내 106개 서비스 상태 전수 확인에서 실측한 죽은 슬러그 둘이고 **레포 콘텐츠에는 0건**이라 되살림 방지용이다. 정본은 `docs/content-research/AIP-C01/96-service-status-audit.md`. ⚠️⚠️ **측정 신호 규칙을 두 개 고쳐야 했다** — ① **`.md` 404 는 「페이지 없음」이 아니다**(`.md` 렌디션이 보편적이지 않아 `quicksight/…/welcome.md` 는 404 인데 `.html` 은 200·16KB다.
~~~

### Part 186

~~~text
`.md` 가 404 면 **반드시 `.html` 로 다시 잰다**) ② **「`200` 이고 2.5KB 이하면 측정이 공허」는 `r >= 1` 일 때만 맞다**(`r=0` 인 짧은 `.md` 9편을 전수로 열어 전부 정상 페이지임을 확인했다). ⭐ 인덱스로 튕긴 2.2~2.5KB stub 은 버릴 것이 아니라 **`myDefaultPage` 로 현행 기본 페이지를 알려 주는 오라클**이다. ⚠️⚠️ **대조군은 자기가 덮는 층만 보증한다** — lifecycle 표 대조의 1차 매처가 행 이름을 `서비스 – 기능` 꼴로 가정해 **기능 단위 24건을 놓쳤는데 대조군 7개가 전부 통과하고 있었다**(전부 서비스 단위였다). 표는 같은 표 안에서 en dash·복합 이름(`AWS Systems Manager Change Manager`)·**서비스 이름이 뒤에 오는 형태**(`Fleet Hub for AWS IoT Device Management`)·정식명+괄호 약칭을 섞어 쓴다 — **경계 인식 포함 관계로 세고 기능 단위 알려진 양성을 대조군에 넣는다**. ⚠️ 그리고 **별칭에 길이 제한을 걸면 `A2I` 가 조용히 사라진다**(G-07 이 경고한 자리가 그것을 반영한 코드에서 다시 비켜 갔다), **접두사를 뗀 한 낱말 변이형은 쓰지 않는다**(`Amazon Connect` 의 `connect` 가 **`AWS Direct Connect`** 에 걸린다 — 경계 규칙으로도 막히지 않는다))으로 3,524, **AIP-C01 도메인 1 배치 1 가드 19건**(`aip_doc_format_test.dart` 신설 16 = Task별 4 × 3 + 「시험 형식은 `aip-t1-1`에만」 1 + **저작 규율 3** + `all_content_parse_test`가 디렉터리를 순회해 자동으로 늘어난 3.
~~~

### Part 187

~~~text
⚠️ **새 자격증의 첫 배치는 포맷 가드를 직접 만든다** — `content_enrichment_test`는 **명시 허용 목록**(clf·saa·soa)이라 신규 자격증을 강제하지 않는다(MLA·DVA·AIF·SCS도 각자 뒀다). AIP 판은 SCS 판 다섯 줄에 **저작 규율 3건**을 더했다 — `Data Wrangler`→`Canvas` · `Well-Architected Agent`→`프리뷰` · **D-03 용어**(「생성형 AI」 0건 + `GenAI` 사용 대조군). ⚠️⚠️ **도메인 1은 작업이 6개**라 이 배치는 앞의 **3편**(1.1~1.3)이고 AIP 전체는 **20 Task**(6·5·4·3·2)다. ⚠️⚠️ **내가 쓴 D-03 가드가 내 문서를 잡았다** — 용어 표에서 `GenAI`를 정의하며 「생성형 AI」를 썼고, 공식 ko 가이드 본문에 「생성형」이 **0건**이라 **가드를 느슨하게 하지 않고 그 표현을 영문 `Generative AI`로 바꿨다**. ⚠️⚠️ **마크다운 링크를 29건 썼다가 전역 가드 위반이었다** — 레포 관례는 **백틱 URL + `(날짜 확인)`**이고 `content_format_test`가 `assets/content/**.md` 전수에서 `[텍스트](링크)`를 0건으로 고정한다. **기존 문서(`scs-t1-1`)의 출처 절을 먼저 읽어** 형식을 확인하고, 치환은 **파일로 쓴 스크립트 + 횟수 단정**으로 했다(출처 28 + 상호참조 1 = 29 → 잔여 0).
~~~

### Part 188

~~~text
⚠️ **저작 직후 구조를 기계로 셌다**(SCS 도메인 4의 Write 절단 사고 뒤 규율) — 프런트매터 `sources` ↔ 「출처」 절 **개수와 백틱 URL 짝**, 학습 목표 ≤8, 요약 불릿 ≤10, 자가 점검 질문/열림/닫힘 일치(6·7·8), CRLF 0. ⚠️ **출처 28개를 `curl -sL`로 전수 실측**(전부 `200 r=0`)하고 **추정 슬러그 4개는 본문까지 읽어** 「URL은 200인데 그 페이지에 그 사실이 없다」를 막았다. ⚠️ **`py -`(stdin 스크립트)는 REPL로 떨어져 멈추고** 이 환경의 콘솔은 **cp949**라 진단 출력이 죽는다 — **스크립트는 파일로 쓰고 결과도 파일로 받는다**. 비자명한 공식 사실 여섯: **Generative AI Lens는 모델 훈련·고급 사용자 지정을 명시적으로 제외**한다(⭐ 시험 가이드의 「범위에 해당하지 않는 작업」과 같은 선이다) · **Lens Catalog의 렌즈는 설치가 필요 없고 WA Tool은 무료**이며 **검토는 감사가 아니라 건설적 대화**다(⚠️ `Well-Architected Agent`는 **프리뷰**) · **지능형 프롬프트 라우팅은 같은 모델 패밀리 안에서만** 라우팅하고 **영어 프롬프트에만 최적화**돼 있다 · **추론 프로필은 프로비저닝 처리량을 지원하지 않고**, 크로스 리전은 **계정에서 수동 활성화하지 않은 리전으로도** 가며 CloudTrail은 **소스 리전에 `additionalEventData.inferenceRegion`**으로 남긴다(글로벌 프로필은 **약 10% 절감**이고 SCP에 **`"aws:RequestedRegion": "unspecified"`**가 필요하다) · **사용자 지정 모델 추론 경로는 둘**(PT 구매 / 온디맨드 배포)이고 **온디맨드 배포는 버지니아 북부·오리건 두 리전만**이다 · **Step Functions Catcher는 `Task`·`Parallel`·`Map`에만** 있고 **최상위 실행 실패에는 없으며**(중첩 자식 워크플로나 EventBridge `TIMED_OUT`으로 다룬다) **`States.ALL`은 `States.DataLimitExceeded`·`Runtime`을 못 잡는다**.
~~~

### Part 189

~~~text
⚠️ **`Data Wrangler`는 닫힌 것이 아니라 접근 경로가 `Canvas`로 접혔다**(새 Studio가 클래식 UI 미지원 + 권한 필요) — 트리거를 **기능으로 좁혀** 규율 가드로 고정했다. ⚠️ **Comprehend는 전체가 아니라 세 기능만 유지 관리**다(주제 모델링·이벤트 탐지·프롬프트 안전 분류, 2026-03-31) — **엔터티 탐지는 그 목록에 없어** `기술 1.3.4`의 경로가 유효하다)으로 3,543, **pubspec 자산 선언 누락 수선 가드 2건**(`content_index_test.dart` 마지막 그룹 — 대조군 1 + 「등재 ↔ 선언」 대조 1. ⚠️⚠️ **실제 라이브 결함에서 생겼다** — 위 배치가 `kContentIndex`에 AIP 엔트리 3건을 등재하고 학습문서 3편을 `assets/content/aip/`에 넣었는데 **`pubspec.yaml`에 그 디렉터리를 선언하지 않아** 자산이 번들에 들어가지 않았다. 결과는 **라이브에서 세 문서가 404**이고 앱은 **열 수 없는 문서를 목록에 보여 주는** 상태였다(main `0881bb2` 배포 뒤 **라이브 md5 대조로 발견** — 세 파일 모두 `http=404`이고 live md5가 오류 페이지의 것이었다). ⚠️⚠️ **그때 전 테스트가 초록이었다** — 기존 가드(`all_content_parse_test`·자격증별 포맷 가드)는 전부 `File(...)`로 **파일 시스템**을 읽고 자산 번들은 **`pubspec.yaml` 선언**이 정한다.
~~~

### Part 190

~~~text
**「파일이 있다」와 「앱이 읽을 수 있다」가 다른 사실**이고 그 사이를 재는 가드가 없었다. ⚠️ **한 방향만 단정한다** — 「등재된 것은 전부 선언돼야 한다」이고 그 역은 아니다(`assets/content/dva/`는 **미등재라 선언이 없는 것이 정상**이다). ⭐ **민감도를 측정으로 증명했다** — 선언을 지우면 그 테스트가 **정확히 레드**가 되고(33 통과 · 1 실패) 복원하면 그린이다. ⚠️ **등재는 `content_index.dart`·`pubspec.yaml`·포맷 가드 목록 셋을 함께 늘리는 일**이다)으로 3,545, **AIP-C01 도메인 1 배치 2 가드 15건**(`aip_doc_format_test.dart`의 `aipTaskIds`에 3편 추가 = Task별 4 × 3 = 12 + `all_content_parse_test`가 디렉터리를 순회해 자동으로 늘어난 3. ⚠️ **집계형 넷**(시험 형식 중복 금지 + 저작 규율 3)은 편수와 무관하게 고정이라 **배치당 증가가 「편수 × 5」**다 — 배치 1의 19는 가드 파일을 **신설한 몫**이 더해진 것이다(SCS의 「첫 배치 `편수 × 5 + 신규 집계 수`」와 같은 모양). 🏁 **이로써 AIP 도메인 1의 작업 6개가 전부 저작**됐다(공식 20 Task 중 **6편**). ⚠️⚠️ **`1.4`·`1.5`는 깊이 노트 `95`가 이미 측정해 둔 축이라 출처를 재측정만 했고**(G-12대로 배치마다 다시 센다 — **33개 전수 `200 r=0`**) **`1.6`은 깊이 노트가 없어 새로 측정**했다(Prompt management · Flows 노드 · Guardrails · Comprehend 사용자 지정 분류).
~~~

### Part 191

~~~text
⚠️ **등재는 세 곳이다** — 배치 1의 라이브 404 뒤로 `content_index.dart` · `pubspec.yaml` · 가드 목록을 함께 본다(`pubspec`은 **디렉터리 단위 선언**이라 이 배치에선 변경이 없고 **새 「등재 ↔ 선언」 가드가 그것을 확인**한다). 비자명한 공식 사실 여섯: ⚠️⚠️ **지식 베이스 동기화는 증분이고 「콘텐츠 또는 메타데이터」가 바뀌면 재수집**된다(파싱 → 청킹 → **재임베딩** → 색인 — 메타데이터 대량 수정이 임베딩 비용을 다시 부른다) · ⚠️⚠️ **S3 데이터 소스에 `IngestKnowledgeBaseDocuments`로 직접 색인한 변경은 S3 위치에 반영되지 않는다**(즉시 반영되지만 뒤이어 S3를 맞춰야 한다) · ⚠️⚠️ **동기화한 데이터는 `bedrock:Retrieve` 권한이 있는 누구나 검색할 수 있고**(소스 쪽에서 권한이 제어되던 데이터까지) **관리형 KB의 검색 시점 ACL 문서 수준 필터링은 Web Crawler 데이터 소스에 적용되지 않는다** · ⚠️ **반환 결과 수가 요청보다 적어지는 경로가 둘**이다(**계층형 청킹** · **표·그림 맥락 교체**) — **오류 없이** 적게 온다 · ⚠️⚠️ **단순 프롬프트 최적화는 평가 데이터를 쓰지 않고 한 모델만** 본다(**약 1k 토큰 이하**에서 가장 잘 동작 · **영어 권장**, 평가 주도 최적화는 **Advanced Prompt Optimization**이라는 **다른 기능**) · ⚠️⚠️ **Flows 조건 노드는 조건을 순서대로 평가하고 둘 이상 만족하면 앞 조건이 우선**한다(**플로 입력 노드는 정확히 하나**이고 출력은 **분기가 있으면 여러 개**, `>`·`>=`·`<`·`<=`는 **숫자 전용**).
~~~

### Part 192

~~~text
⚠️ **`Prompt Flows` → `Flows` 개명은 단정하지 않고**(G-26) 현행 표기만 쓴다. ⚠️ **Comprehend 사용자 지정 분류는 분석할 문서 유형으로 훈련한 모델이 가장 정확**하고(평문 ↔ 네이티브 문서) **프롬프트 안전 분류는 유지 관리 상태**라 의도 인식에 새로 고르지 않는다. ⚠️ **G-23의 「벡터 DB를 갖춘 DynamoDB」는 문항 축으로 쓰지 않되 「DynamoDB에 벡터 검색이 없다」로도 단정하지 않는다** — 학습문서가 그 판정을 그대로 적는다)으로 3,560, **AIP-C01 도메인 2 배치 1 가드 12건**(`aip_doc_format_test.dart`의 `aipTaskIds`에 2편 추가 = Task별 4 × 2 = 8 + **새 저작 규율 2** + `all_content_parse_test`가 디렉터리를 순회해 자동으로 늘어난 2 — 예측 +12가 **정확히** 맞았다. ⚠️⚠️ **도메인 2를 한 배치로 쓰지 않고 둘로 갈랐다** — 기술이 **25개**(7·3·5·4·6)인데 깊이 노트 `94`가 **`2.1`(7)·`2.5`(6)만** 측정해 뒀고, 그 둘은 **같은 프레임워크를 양쪽에서 인용**한다(`기술 2.1.1`·`2.5.5`가 둘 다 Strands·Agent Squad를 든다). SCS 도메인 3에서 네 편을 병렬로 쓰다 서로 어긋난 서술이 같은 PR에 들어온 선례가 있어 **같은 프레임워크를 인용하는 편을 한 PR에 묶어 교차 대조**했다.
~~~

### Part 193

~~~text
남은 `2.2`·`2.3`·`2.4`는 새 측정 배치다. ⚠️⚠️⚠️ **`grep -c $'\r'`가 빈 패턴으로 먹혀 「전부 CRLF」라는 거짓 측정을 돌려줬다** — 작업 트리의 기존 6편은 **CRLF**인데 `Write`가 만든 새 두 편은 **LF**였고, 두 파일 모두 「CR행 = 총행」으로 보였다(`wc -l`과 같은 수가 나오는 것이 신호였다). **줄 끝은 Python `rb`로 바이트를 센다**(git blob은 autocrlf로 전부 LF이므로 blob만 보면 차이가 안 보인다). ⚠️ **저작 직후 구조 기계 단정 83건이 그것을 첫 줄에서 잡았고** 요약 불릿 11개(상한 10)도 함께 잡았다 — SCS 도메인 4의 Write 절단 사고 뒤로 둔 규율이 세 번째로 값을 했다. ⚠️ 그 단정의 정규식은 **CRLF에서 `(\S+)$`가 `\r` 때문에 안 맞는다** — `\r?$`로 닫아야 하고, 안 그러면 「프런트매터 출처 0개」 같은 거짓 실패가 난다. ⚠️ **`py -`(stdin 스크립트)가 또 REPL로 떨어져 멈췄다** — 스크립트는 파일로 쓴다. 새 규율 가드 둘은 **`Agents Classic` → 「신규 고객」**(⚠️ 트리거를 `Bedrock`으로 넓히면 거짓 — 같은 페이지 Note가 Bedrock 본체·모델·지식 베이스·Guardrails는 영향 없다고 적는다. ⚠️ **날짜는 요구하지 않는다** — 집계표 2026-06-30 ↔ 전용 페이지 2026-07-30이 어긋난다)과 **`Q Developer` + `IDE 플러그인` → 「지원 종료」·`Kiro`**(⚠️ **콘솔 쪽은 개명됐을 뿐**이라 트리거를 `Q Developer`로 넓히면 멀쩡한 서술이 걸린다 — 기능 이름으로 좁힌다)다.
~~~

### Part 194

~~~text
⚠️ **작업 2.5는 작업 2.4와 축이 겹쳐 소유권을 선언했다** — 이 문서가 **API 계층의 계약**(전송 모드·토큰 한도·재시도)을 소유하고 **모델 쪽 스트리밍 API와 WebSocket·SSE 자체**는 작업 2.4가 본다. 비자명한 공식 사실 여섯: ⚠️⚠️ **패턴을 고르기 전에 「도구냐 하위 에이전트냐」를 먼저 정한다**(`AGENTPERF05-BP02` — 도구는 **결정적·스테이트리스·단일 단계·2~3초 미만**, 하위 에이전트는 **자기 추론·자기 컨텍스트·독립 실패 격리**. 애매하면 **도구로 시작해 승격**한다. 협업 모델 넷은 **수퍼바이저-워커 / 파이프라인 / 피어 투 피어·블랙보드 / 스웜**이고 ⚠️ **모든 워크플로에 수퍼바이저-워커를 쓰는 것이 병목 안티패턴**이며 스웜은 **수렴 기준과 토큰 예산**이 필수다) · ⚠️⚠️ **API Gateway 응답 스트리밍은 REST API 전용이고 `HTTP_PROXY`·`AWS_PROXY`만**이며 **요청 스트리밍은 지원되지 않는다**(기본 `BUFFERED` → `STREAM`. **29초 타임아웃과 10MB 응답 한도를 증액 없이 넘지만** ⚠️⚠️ **엔드포인트 캐싱·콘텐츠 인코딩·VTL 응답 변환을 포기**한다. 최대 **15분**, 유휴 타임아웃 **리전·프라이빗 5분 / 엣지 30초**, 첫 10MB 무제한·초과분 **2MB/s**, ⚠️ **연결이 닫혀도 Lambda는 계속 실행될 수 있다**) · ⚠️⚠️ **Step Functions 캐처는 `Task`·`Parallel`·`Map`에만 있고 최상위 실행 실패에는 없다**(자식 워크플로 중첩 또는 **EventBridge `TIMED_OUT`**.
~~~

### Part 195

~~~text
⚠️ **`States.ALL`은 혼자 있어야 하고 `States.DataLimitExceeded`·`States.Runtime`을 못 잡으며** `States.Runtime`은 **재시도도 안 된다**. `States.TaskFailed`는 **`States.Timeout`을 뺀** 와일드카드고 **중첩 상태 머신의 Timeout은 부모에 `States.TaskFailed`로** 온다) · ⚠️⚠️ **메모리 전략을 지정하지 않으면 장기 메모리 레코드가 추출되지 않는다**(⚠️ **이벤트 메타데이터는 고객 관리 키로 암호화되지 않는다**. Runtime 세션 종료 조건은 **비활성 15분 · 최대 8시간 · 비정상 판정**이고 종료되면 **메모리가 소거**돼 같은 세션 ID로도 이어지지 않는다) · ⚠️⚠️ **Gateway의 MCP 서버 타깃은 정의가 바뀌면 `SynchronizeGatewayTargets`를 불러야 새 도구를 발견한다**(이유가 문서에 있다 — **의미 검색용 벡터 임베딩을 미리 계산**한다. ⚠️ `ListingMode` **`DYNAMIC`은 의미 검색과 아웃바운드 3LO와 상호 운용되지 않는다**. 의미 검색은 **게이트웨이 생성 시 켜 둬야** 하고 Runtime MCP는 **`serverProtocol`을 `MCP`로** 설정하지 않으면 HTTP로 동작한다) · ⚠️⚠️ **Logs Insights는 로그 그룹 생성 시각보다 앞선 타임스탬프의 이벤트에 접근할 수 없다**(요금은 **언어와 무관하게 스캔한 비압축 데이터 양** · 동시 **QL 100 / PPL·SQL 각 15** · `filterIndex`와 비교 쿼리는 **QL 전용** · 쿼리 **60분 타임아웃**·결과 **7일**.
~~~

### Part 196

~~~text
X-Ray는 ⚠️ **SDK가 직접 보내지 않고 UDP 데몬이 큐에 버퍼링해 배치 업로드**한다). ⚠️ **토큰 쿼터는 요청 시작 시점에 「입력 토큰 + `max_tokens`」를 선차감**하므로 짧게 답해도 큰 `max_tokens`가 쿼터를 먹고, 사전 계산은 **`CountTokens`**(응답은 `inputTokens`뿐)다. ⚠️ **AWS docs의 Amplify 사용자 안내서는 Hosting 범위**이고 코드 우선 백엔드·UI 라이브러리는 **Amplify 문서**를 가리킨다(D-12와 같은 계열). ⚠️ **`lambda/latest/dg/configuration-function-common.html`은 `r=1`로 `lambda-functions.html`로 간다** — 도착지가 인덱스가 아니라 **특정 페이지**라 슬러그 이름 변경이다)으로 3,572, **AIP-C01 도메인 2 배치 2 가드 11건**(`aip_doc_format_test.dart`의 `aipTaskIds`에 2편 추가 = Task별 4 × 2 = 8 + **새 저작 규율 1** + `all_content_parse_test` 자동 2 — 예측 +11이 또 정확히 맞았다. ⚠️ **도메인 2를 셋으로 갈랐다** — 배치 2는 작업 **2.2·2.4**(모델 서빙 + API 계층, 이미 쓴 `2.5`와 API Gateway를 공유)이고 남은 **작업 2.3**은 서비스 집합이 완전히 달라(하이브리드·엣지·ID·CI/CD) 배치 3이다.
~~~

### Part 197

~~~text
⚠️⚠️⚠️ **AIF가 세 번 고쳤다고 보고한 「사용자 지정 모델은 PT 필수」가 공식 세 번째 페이지에서 또 나왔다** — `prov-throughput.html`이 `If you customized a model, you must purchase Provisioned Throughput to be able to use it.`로 적는데 같은 레포의 **라이브 `aip-t1-2.md:176`은 그 서술을 「거짓」으로 가르친다.** AIF 판 가드는 **리터럴 금지**였고 「프로비저닝**된** 처리량」의 「된」 한 글자로 뚫렸으므로, AIP 판은 **금지가 아니라 요구로 뒤집었다** — 두 주제를 함께 다루는 문서는 **경로가 둘임을 적어야** 한다(어형에 둔감하고 옛 문구를 인용해 정정하는 줄을 죽이지 않는다). ⚠️ 트리거를 `프로비저닝`만으로 넓히면 **서버리스의 프로비저닝된 동시성**까지 걸려 `사용자 지정 모델`과의 동시 등장으로 좁혔고, **민감도를 측정으로 증명했다**(문구를 임시로 빼면 그 파일을 수치와 함께 집어내고 복구하면 바이트 단위로 같다). ⚠️⚠️ **`200 r=0`이 「본문이 있다」를 뜻하지 않는다** — `bedrock/latest/userguide/inference-invoke.html`은 `200 r=0`인데 본문이 **「(moved)」 두 줄짜리 스텁**이다(116바이트). 리다이렉트도 아니어서 세 갈래 신호로는 안 걸리므로 **새 페이지는 본문을 읽고 인용한다**.
~~~

### Part 198

~~~text
⚠️ 죽은 슬러그 넷을 함께 실측했다 — `apigateway/…/request-validation.html`·`api-gateway-basic-request-validation.html`·`request-validator.html`·`SQS/…/sqs-basic-architecture.html`이 전부 `r=1`로 **가이드 인덱스**로 간다(정본은 `api-gateway-method-request-validation.html`). ⚠️ **cp949 콘솔이 또 em dash에서 죽었다** — 쓰기를 print보다 앞에 둬서 파일은 멀쩡했다(**stdout은 ASCII만**). 비자명한 공식 사실 여덟: ⚠️⚠️ **SageMaker AI 실시간 추론의 페이로드 상한이 공식 안에서 갈린다**(추론 옵션 페이지 **최대 25MB**·스트리밍 응답 8분 ↔ 지원 기능 표 **6MB 미만**) → **수치를 묻지 않고** 옵션 사이의 상대적 경계(서버리스 **4MB·60초** ↔ 비동기 **1GB·1시간**)로 가른다 · ⚠️⚠️ **비동기 추론은 페이로드를 S3에 두고 포인터를 넘기고** 호출이 **식별자와 출력 위치를 즉시 반환**하며 통지는 **SNS**다(⚠️ **`AsyncInferenceConfig`가 있으면 그 엔드포인트는 비동기 호출만 받는다**) · **서버리스 추론은 AWS Lambda와 통합**돼 0으로 축소되고 **콜드 스타트 감내가 적용 조건**이며 예측 가능한 급증에는 **프로비저닝된 동시성**이 엔드포인트를 웜으로 유지한다(⚠️ 지원 기능 표의 **GPU 열이 서버리스에만 비어 있다**) · **PT 가격은 모델·MU 수·약정 기간이 정하고** MU 1개가 **1분당 처리할 입력·생성할 출력 토큰 수**를 정하며 약정은 **없음·1개월·6개월**(⚠️ 약정 중 **삭제 불가**이고 **삭제할 때까지 과금**, 약정 모델은 **먼저 Support에 MU 증액 요청**, GovCloud는 **약정 없는 사용자 지정 모델만**) · ⚠️⚠️ **LMI 컨테이너의 상세 문서는 AWS docs 밖(Deep Java Library)에 있다** — AWS docs가 적는 것은 **양자화·텐서 병렬 처리·연속 배칭**이라는 최적화 이름과 **인스턴스 유형·백엔드**라는 결정 축까지다(D-12·Amplify와 같은 계열) · ⚠️⚠️ **배치 추론은 프로비저닝된 모델에서 지원되지 않고** `Converse` 호출 유형에서는 **도구 호출을 지원하지 않는다**(`toolConfig`가 든 레코드는 **400** · **구조화된 출력은 두 유형 모두** 지원 · 폴링 대신 **EventBridge 상태 변경 알림**) · ⚠️⚠️ **`ConverseStream`의 권한은 `bedrock:InvokeModelWithResponseStream`**이고 추론을 완전히 막으려면 **`InvokeModel`과 함께 둘 다 거부**해야 한다(스트리밍 지원 여부는 **`GetFoundationModel`의 `responseStreamingSupported`** · ⚠️ **AWS CLI는 Bedrock 스트리밍 작업을 지원하지 않는다** · Prompt management 프롬프트를 쓰면 **`inferenceConfig`·`system`·`toolConfig`·`additionalModelRequestFields`를 요청에 넣을 수 없다**) · ⚠️⚠️ **API Gateway 요청 검증은 필수 파라미터의 존재만 확인하고 유형·형식은 확인하지 않으며**, 페이로드 검증은 **일치하는 콘텐츠 유형이 없으면 수행되지 않는다**(`$default`로 두면 무관해진다).
~~~

### Part 199

~~~text
⚠️ **WebSocket API는 유휴 10분 또는 최대 2시간 연결 수명에서 `1001`로 닫히고 바이너리 미디어 유형을 지원하지 않는다**(`1003`), 비JSON 메시지는 **`$default` 라우트**로 간다. ⚠️⚠️ **SDK 재시도의 이 동작은 `AWS_NEW_RETRIES_2026=true` 옵트인이 필요하다**(없으면 2026 이전 동작) — `max_attempts` 기본 **3**은 **초기 1 + 재시도 2**이고 **1이면 재시도 없음**, **adaptive는 초기 요청까지 지연·차단**하고 **클라이언트 인스턴스 단위**라 여러 리소스를 쓰는 클라이언트에는 **권장되지 않는다**(공식이 쓰는 예로 **한 API를 고용량으로 부르는 AI 워크로드**를 든다). ⚠️⚠️ **API Gateway 스로틀·쿼터는 최선 노력이고 보장된 상한이 아니며** 적용 순서는 **사용량 계획(클라이언트·메서드) → 스테이지 메서드 → 계정 수준 → AWS 리전**이다(클라이언트별 한도는 **계정별 한도를 넘을 수 없다**))으로 3,583, **AIP-C01 도메인 2 배치 3 가드 6건**(`aipTaskIds`에 1편 추가 = Task별 4 + **새 저작 규율 1** + `all_content_parse_test` 자동 1 — 예측 +6이 또 맞았다. 🏁 **이로써 AIP 도메인 2의 작업 5개가 전부 저작**됐고 누계 **11/20편**이다. ⚠️ **도메인 2를 세 배치로 가른 기준은 「같은 서비스를 인용하는 편을 한 PR에 묶어 교차 대조한다」**였다 — 배치 1(2.1·2.5, 프레임워크 공유) · 배치 2(2.2·2.4, 모델 서빙 + API 계층) · 배치 3(2.3, 하이브리드·엣지·ID·CI/CD).
~~~

### Part 200

~~~text
⚠️⚠️ **작업 2.3은 소재가 GenAI 전용 서비스가 아니다** — 공식 가이드가 「시험에 출제될 수 있는 기술 및 개념」에 **엔터프라이즈 통합·이벤트 기반 아키텍처·API 설계·CI/CD·하이브리드 클라우드**를 나란히 적고 **「범위에 해당하지 않는 작업」은 셋뿐**(모델 개발·훈련 / 고급 ML / 데이터 엔지니어링)이라, **일반 개발 주제를 범위 밖으로 다루면 안 되고 FM과 엮이는 축으로만** 쓴다(G-13). 새 규율 가드는 **`Classic 이벤트 버스` → 「`Custom Event Bus`로 시작」 권고 병기**다(⚠️ **닫힌 서비스가 아니라 권고가 바뀐 것**이라 상태 메모가 아니라 **권고**를 요구하고, 트리거를 `Classic`만으로 넓히면 `Agents Classic`·`Inspector Classic`이 걸려 **이벤트 버스 문맥으로 좁혔다**). 비자명한 공식 사실 여덟: ⚠️⚠️ **EventBridge 기본 재시도는 24시간·최대 185회·지수 백오프와 지터**이고 **소진되면 이벤트가 드롭돼 더 처리되지 않는다**(유실 방지는 **DLQ** · 그 185회가 그대로 **멱등성 요구**다) · ⚠️⚠️ **이벤트가 여러 규칙에 일치할 수 있고 각 규칙은 최대 다섯 개 대상**이며 **규칙은 특정 버스에 연결**돼 그 버스가 받은 이벤트에만 적용된다(아무 규칙에도 안 맞으면 **아무 일도 일어나지 않는 조용한 실패**다. **Pipes는 점대점**으로 단일 소스 → 단일 대상 + 고급 변환·강화) · ⚠️⚠️ 공식이 **새 애플리케이션에는 `Custom Event Bus`로 시작하라**고 적는다(그 장이 다루는 것은 **기본 버스와 `Custom Event Bus - Classic`**이고, `Custom Event Bus`는 **소비자가 만드는 구독자**에게 라우팅하며 **리플레이용으로 이벤트를 보존**한다) · ⚠️⚠️ **페더레이션 유형 셋이 계정 구조로 갈린다** — **Identity Center**(Organizations의 여러 계정 · 워크포스 · SAML 2.0·Managed AD·Identity Center 디렉터리) / **IAM**(**단일 독립 계정** · 단기·소규모 + **머신 사용자** · SAML 2.0·OIDC) / **Cognito ID 풀**(앱 사용자).
~~~

### Part 201

~~~text
⭐ **OIDC의 공식 용례가 「AWS에서 돌지 않는 애플리케이션(예: GitHub Actions)을 AWS 리소스에 연결」**이고, **account access manager**로 기존 IAM 역할을 조직 계정들에 걸쳐 Identity Center 사용자·그룹에 할당한다(권한 세트와 함께 또는 단독) · ⚠️⚠️ **Bedrock 콘솔에는 최소 권한 집합이 필요하고 그보다 제한적이면 콘솔이 의도대로 동작하지 않는다** — ⭐ 반대로 **CLI·API만 부르는 주체에게는 콘솔 권한이 필요 없다**(모범 사례는 **관리형 정책으로 시작해 고객 관리형으로 좁히고** **Access Analyzer의 100개 이상 검사**로 검증) · ⚠️⚠️ **Outposts는 고객 사업장으로, Wavelength는 통신사(CSP) 네트워크 엣지로 확장한다**(전자는 온프레미스 데이터, 후자는 모바일 사용자 지연. ⚠️ **Outpost를 같은 VPC의 다른 Outpost·Local Zone에 연결할 수 없고** 폼 팩터에 따라 온프레미스 연결 수단이 다르다 — **랙은 로컬 게이트웨이(LGW)**, **서버는 로컬 네트워크 인터페이스**. ⚠️ **컴퓨팅 랙 4개 이상이면 ACE 랙 필수**) · ⚠️ **Wavelength에서 돌리는 것은 EC2·컨테이너이고 추론은 부모 리전**이다(**캐리어 게이트웨이는 인바운드·아웃바운드 두 목적** · **ALB는 일부 존에서만** · 인터페이스는 **부모 리전**을 쓴다) · ⚠️⚠️ **CodePipeline은 여러 실행을 동시에 처리하지만 스테이지는 한 번에 하나**만 처리해 **잠긴다**(대기 중인 **인바운드 실행**은 **실패·대체·수동 중지** 가능 · 상태에 **`Superseded`** · **실패하면 스테이지가 잠금 해제돼 더 최신 실행이 따라잡는다** · **비활성 전환에 쌓이면 활성화 시 최신 하나만** 계속 · 액션 유형 여섯 `source·build·test·deploy·approval·invoke`))으로 3,589, **AIP-C01 도메인 3 배치 1 가드 12건**(`aipTaskIds`에 2편 추가 = Task별 4 × 2 = 8 + **새 저작 규율 2** + `all_content_parse_test` 자동 2 — 예측 +12가 또 맞았다.
~~~

### Part 202

~~~text
⚠️ **도메인 3은 Guardrails가 거의 모든 Task에 걸쳐** 서비스 집합으로 가르면 **배치 1 = 작업 3.1·3.2**(막는 통제: Guardrails·Comprehend·Macie) · **배치 2 = 3.3·3.4**(증명하는 통제: Glue 계보·CloudTrail·모델 카드·평가)다. ⚠️⚠️ **G-29 규율이 전체 종료 기능을 찾았다** — `기술 3.2.1`이 「Lake Formation으로 세분화된 데이터 액세스」를 드는데 **`Governed Tables in AWS Lake Formation`이 full shutdown 목록에 있다**(2024-12-31. maintenance·sunset 목록에는 없다). **Lake Formation 본체는 정상**이라 트리거를 `Governed Tables`로 좁혔고(D-13), 현행 수단은 **TBAC·행·셀 수준 보안·하이브리드 액세스 모드**다. 두 번째 규율은 **`프롬프트 안전 분류` → 「유지 관리」**(`기술 3.1.5`의 「안전 분류기」 자리 — ⚠️ **Comprehend 전체가 아니라 세 기능만**이라 트리거를 `Comprehend`로 넓히면 정상인 **PII 탐지** 서술이 걸린다. ⭐ 대조군이 **둘**이다 — `aip-t1-6`의 의도 인식과 `aip-t3-1`의 안전 분류기). **민감도를 측정으로 증명했다**(문구를 빼면 그 파일을 집어내고 복구가 바이트 동일). ⚠️ **lifecycle 하위 세 페이지는 curl 추출로 읽힌다**(랜딩 페이지만 용어 정의뿐이다 — 2026-11-10 정정의 재확인).
~~~

### Part 203

~~~text
비자명한 공식 사실 여덟: ⚠️⚠️ **프롬프트 공격은 별 필터가 아니라 콘텐츠 필터의 한 범주**이고 **탈옥·프롬프트 인젝션·프롬프트 누출**을 덮으며 **누출 탐지는 Standard tier 전용**이다(유해 범주는 Hate·Insults·Sexual·Violence·Misconduct · **텍스트와 이미지**를 고르고 **프롬프트와 응답에 다른 수준** 가능 · ⭐ **`Block` 대신 `Detect`(조치 없음)**도 있다) · ⚠️⚠️ **콘텐츠 필터와 민감 정보 필터가 도구 사용 경로를 평가하지 않는다**(`toolResult`·`toolSpec`·`toolUse.input`) · ⚠️⚠️ **tier를 지정하지 않으면 Classic**이고(영·프·스) **Standard는 크로스 리전 추론을 쓰며** 거부 주제 정의가 **1,000자 ↔ 200자**이고 **코드 요소 안의 유해 콘텐츠**까지 본다 · ⚠️⚠️ **문맥 근거 확인은 청크마다 관련성을 보고 하나라도 관련되면 전체를 관련으로** 봐서 **스트리밍에서는 무관한 응답이 사용자에게 간 뒤에야 표시**될 수 있다(근거 ↔ 관련성 두 축 · **응답에 도입된 새 정보는 전부 미근거** · 임계 **0~0.99**, **1은 무효** · 소스 100,000자·질의 1,000자·응답 5,000자 · **Classic은 합리적 추론·대화형 표현까지 점수를 낮춘다**) · ⭐ **`ApplyGuardrail`은 FM을 호출하지 않고** 임의 텍스트를 평가한다(`source` **`INPUT`·`OUTPUT`** · `action` **`GUARDRAIL_INTERVENED`|`NONE`** · PII 조치 **`BLOCKED`|`ANONYMIZED`** · ⭐ **RAG라면 검색 전에** 입력을 검사한다) · ⚠️⚠️ **구조화된 출력은 모든 `object`가 `additionalProperties: false`를 명시**해야 하고(아니면 400) **재귀 스키마·외부 `$ref`·수치 제약·문자열 제약이 미지원**이며 **첫 컴파일 최대 약 90초·24시간 캐시·선택 속성 12개**다(`output_format`은 **폐지** → `output_config.format`) · ⚠️⚠️ **Bedrock 데이터 보존은 모드 넷**(`none`·`default`·`aws_review`·레거시 `provider_data_share`)이고 **리전별**이며 미구성 리전은 **`inherit`**로 모델 기본값에 폴백한다.
~~~

### Part 204

~~~text
**`none`인데 보존을 요구하는 모델을 호출하면 요청이 차단**되고 ⚠️ **`store=false`는 제로 보존을 보장하지 않는다**(안전 검토용으로 보존되되 **고객이 가져올 수 없다**) · ⚠️⚠️ **남용 탐지 보존분은 크로스 리전 추론이 켜져 있으면 목적지 리전에 저장**된다(ZOA 모델 · **3자 공급자와 비공유** · CSAM은 **차단 + `ValidationException` 400** · 모델별 보존 목록은 바뀌니 묻지 않는다). ⚠️ **기본 VPC 엔드포인트 정책은 전체 허용**이고 접미사가 **컨트롤 플레인·런타임·에이전트 빌드타임·에이전트 런타임**으로 갈려 **어느 접미사를 만들지가 통제**다(FIPS 엔드포인트는 일부 리전만). ⚠️ **Lake Formation은 IAM을 대체하지 않고 증강**하는 별 권한 모델이고(grant·revoke가 RDBMS 같다) **하이브리드 액세스 모드**로 한 용례씩 점진 도입한다. ⚠️ **태그·`Name` 자유 형식 필드에 민감 정보를 넣지 말라**(공식이 **청구·진단 로그에 쓰일 수 있다**고 적는다). ⚠️ **버킷 정책으로 S3 수명 주기의 삭제·전환을 막을 수 없고** 수명 주기 구성은 **기존 객체에도** 적용된다. ⚠️ **가드레일이 차단한 콘텐츠는 모델 호출 로그를 켜 뒀다면 평문으로 남는다** — 안전·감사·프라이버시가 충돌하는 자리다), **AIP-C01 도메인 3 배치 2 가드 12건**(`aip_doc_format_test.dart`의 `aipTaskIds`에 2편 추가 = Task별 4 × 2 = 8 + **새 저작 규율 2** + `all_content_parse_test` 자동 2 — 예측 +12가 **네 배치 연속** 맞았다.
~~~

### Part 205

~~~text
🏁 **이로써 AIP 도메인 3의 작업 4개가 전부 저작**됐다(공식 20 Task 중 **15편**). ⚠️⚠️ **상호참조를 마크다운 링크로 썼다가 레포 전역 가드 위반이었다** — 8건을 **백틱 문서 id + §절 번호**(레포 관례)로 고쳤다. `content_format_test`가 `assets/content/**.md` 전수에서 `[텍스트](링크)`를 0건으로 묶는다 — 같은 날 배치 1의 출처 절 29건에 이어 **하루에 두 번 밟았다**(새 자격증의 첫 문서들을 쓸 때는 기존 문서의 같은 자리를 먼저 읽는다). ⚠️⚠️ **그 과정에서 앵커 둘을 추측해 썼고 둘 다 실재하지 않았다** — `aip-t1-4#retrieval`·`aip-t1-6#prompt-management`로 적었는데 실제는 `aip-t1-5`의 `{#deploy}`와 `aip-t1-6`의 `{#governance}`다. **앵커는 `grep '^### [0-9]'`로 세고 쓴다.** ⚠️⚠️⚠️ **curl HTML 에 대한 grep 이 유효한 측정인지 대조군으로 먼저 확인한다** — `docs.aws.amazon.com`은 본문이 얇은 셸 HTML 을 주는 자리가 있어 「0건」이 **추출 실패**일 수 있다. 이 배치는 **본문 문구 대조군**(`generator model` 7 · `variant` 8 · `node` 12 · `metric` 6)이 양성인 것을 확인한 뒤에야 `fairness`·`bias` 0건을 사실로 썼다.
~~~

### Part 206

~~~text
⚠️ **`py -`(stdin 스크립트)가 또 REPL 로 떨어져 멈췄다**(이 트랙에서 세 번째) — 스크립트는 **파일로** 쓴다. ⚠️ **Python 문자열에 `'\$taskId'`를 쓰면 Dart 보간이 죽는다** — `SyntaxWarning`이 났고 파일에 `\$taskId`가 박혀 reason 이 리터럴이 됐다(민감도 측정의 레드 메시지에 `aip-t3-3:`이 찍히는 것으로 수정을 확인했다). 비자명한 공식 사실 여덟: ⚠️⚠️ **모델 카드는 승인 상태 업데이트를 제외한 모든 편집이 새 버전을 만들어** 모델 변경의 **불변 기록**이 된다(위험 등급 `unknown`·`low`·`medium`·`high` 넷 · 공식 예가 **대출 승인 > 이메일 범주 탐지** · 「의도된 용도」에 **의도되지 않은 용례와 개발 시 가정**까지 적는다 · 평가 세부는 JSON 이고 **Clarify·Model Monitor 가 낸 보고서를 S3 URI 로 주면 자동 파싱**되는데 ⚠️ **그 둘이 닫혀 새 설계는 그 경로를 전제하지 않는다**) · ⚠️⚠️ **CloudTrail 은 요청 메타데이터, 모델 호출 로깅은 프롬프트·응답 본문**이라 하나로 둘을 대신할 수 없다(로깅은 **기본 비활성** · **같은 계정·리전 대상만** · 네 작업만 · **`bedrock-runtime` 엔드포인트만** — 같은 API 를 `bedrock-mantle` 로 부르면 캡처되지 않는다) · ⚠️⚠️ **Bedrock 은 `InvokeModel`·`InvokeModelWithResponseStream`·`Converse`·`ConverseStream`·`ListAsyncInvokes`를 관리 이벤트로** 로깅하고 `InvokeModelWithBidirectionalStream` 류는 **데이터 이벤트라 기본 비로깅**이다 · ⚠️ **Glue 데이터 계보 전용 페이지는 없다**(`data-lineage.html`은 `r=1`로 가이드 인덱스) — 공식이 추적 수단으로 적는 것은 **카탈로그 등록·크롤러 자동 검색·스키마 버전 관리 + CloudTrail·Lake Formation 조합**이고 ⭐ 그 세 조합을 **포괄적 감사·거버넌스**로 명시한다(Data Catalog 는 **계정·리전당 하나**) · ⚠️⚠️ **AI 서비스 옵트아웃은 설정 전 공유된 과거 콘텐츠까지 삭제**하되 **서비스 기능 제공에 필요한 것은 삭제하지 않고**, 선호는 **기본 비활성 리전까지 포함해 모든 리전이 독립 저장**한다 · ⚠️⚠️ **Clarify 와 Model Monitor 가 둘 다 신규 고객에게 열려 있지 않다**(기존 고객 계속 사용 · **새 기능 도입 계획 없음**) — ⭐⭐ **편향 지표는 라이브러리가 아니라 공개된 산술**이라 DPL·DPPL·DI·CI 를 **레이블 수와 혼동 행렬**에서 pandas·scikit-learn 으로 재현할 수 있고 **SHAP 은 Clarify 가 내부에서 쓰던 같은 엔진**이다.
~~~

### Part 207

~~~text
⚠️⚠️ 다만 **Bedrock Evaluations·Guardrails 는 FM 평가의 대체이고 예측(표형) 편향 탐지·설명 가능성의 대체가 아니다** · ⚠️⚠️ **Agents Classic 은 2026-07-30부터 신규 고객 비개방**이고 **Bedrock 본체·모델·지식 베이스·Guardrails 는 영향 없다** — 추적 종류 일곱 중 **`FailureTrace`만 `ModelInvocationInput`이 없고** `callerChain`이 다중 에이전트에서 **요청을 전달한 모든 에이전트의 별칭 ARN**을 담는다 · ⚠️⚠️ **Bedrock 평가의 판정 모델 경로는 생성자가 Bedrock 모델이 아니어도 된다**(내 응답 데이터를 데이터세트에 주면 **호출 단계를 건너뛴다**) — 작업 유형 넷 중 **RAG 평가만 그라운드 트루스가 필수**이고 **내장 지표와 사용자 지정 지표의 지원 평가자 모델 목록이 다르다**. ⚠️⚠️ **공식 기술 3.4.2 의 「Prompt Management·Flows 의 사전 정의된 공정성 지표」는 공식 문서에서 확인되지 않는다** — 그 셋이 주는 것은 **A/B 테스트의 틀**(버전·변형 + 조건 노드 + 지표 집계)이고 **무엇을 공정성 지표로 쓸지는 설계자가 정한다**. ⚠️ 같은 이유로 **「신뢰도 점수」를 Bedrock 이 표준 필드로 준다고 적지 않았다** — 쓸 수 있는 공식 점수는 **문맥 근거 확인의 근거·관련성 점수**다), **AIP-C01 도메인 4 배치 1 가드 12건**(`aip_doc_format_test.dart`의 `aipTaskIds`에 2편 추가 = Task별 4 × 2 = 8 + **새 저작 규율 2** + `all_content_parse_test` 자동 2 — 예측 +12가 **다섯 배치 연속** 맞았다.
~~~

### Part 208

~~~text
⚠️ **배치를 가른 기준은 측정 상태다** — 작업 4.3은 깊이 노트 `93`이 이미 측정해 뒀고(4.3.1·4.3.2·4.3.3·4.3.6 소유 · 4.3.4는 `94` · 4.3.5는 `95`) **4.1·4.2는 노트가 없어** 새로 재야 했으며, 그 둘이 **토큰·캐싱·배치·PT·오토 스케일링을 양쪽에서 인용**해 교차 대조가 필요했다. ⚠️⚠️ **G-29 규율이 프로파일링 수단의 상태를 잡았다** — `기술 4.2.6`이 「API 호출 프로파일링」을 드는데 **`Amazon SageMaker Profiler`가 2027-06-30 지원 종료**이고 **그 뒤 콘솔·리소스에 접근할 수 없다**(공식이 역량 매핑으로 대체를 지정한다 — 커널 수준은 **프레임워크 네이티브 프로파일러 + TensorBoard**, 시스템 수준은 **CloudWatch**). ⚠️ 트리거를 `Profiler`로 넓히면 **PyTorch Profiler·TensorBoard 플러그인 같은 대체 수단 서술이 전부 걸려** 제품 이름으로 좁혔고, 둘째 가드는 **`지연 최적화` → 「프리뷰」**다(공식 첫 줄이 `in preview release`다). 민감도는 **문구를 깨면 둘 다 레드 · 복구 sha256 동일**로 증명했다. ⚠️⚠️ **검증 스크립트에 날짜를 리터럴로 박아 날이 바뀌자 거짓 실패했다** — `lastVerified: 2026-11-14`와 `(2026-11-14 확인)`을 단정하던 두 줄이 **멀쩡한 문서를 FAIL로** 보고했다(실패 4건).
~~~

### Part 209

~~~text
**프런트매터에서 유도**하도록 고쳤다(레포의 「상태 숫자를 테스트에 박지 않는다」와 같은 계열이고, 저작 스크립트에도 같은 함정이 있다). ⚠️⚠️ **같은 셸 함정을 또 밟았다** — `py -`(stdin 스크립트)가 **네 번째**로 REPL에 떨어져 멈췄고, Python 문자열의 **`'\$taskId'`**가 **두 번째**로 Dart 보간을 죽였다(`SyntaxWarning`이 났고 파일에 `\$taskId`가 박혔다). ⭐ **민감도 측정의 플레이스홀더가 원문을 품어 제 단정에 걸렸다** — `프리뷰` → `ZZ프리뷰ZZ`로 쓰면 「0건이 되었는가」 단정이 실패한다(파일은 쓰기 전에 막혔다). 비자명한 공식 사실 여덟: ⚠️⚠️⚠️ **쿼터 소진과 과금이 다른 수치다** — 공식 예로 입력 1,000 + 출력 100에 출력 번다운 5배면 **쿼터는 1,500**(1,000 + 100 × 5) 빠지고 **과금은 1,100**이다. 쿼터 계산은 **세 단계**이고(요청 시작에 **`입력 + max_tokens` 선차감** → 처리 중 주기적 조정 → 종료에 `InputTokenCount + CacheWriteInputTokenCount + (OutputTokenCount × 번다운)`으로 확정하고 **쓰지 않은 토큰 환원**) ⭐⭐ **`CacheReadInputTokenCount`는 그 계산에 들어가지 않고 쿼터에 세지 않는다**(= 캐싱이 그대로 처리량 확대다) · ⚠️⚠️ **`max_tokens` 최적화의 정의가 공식 시나리오에 있다** — 같은 실제 사용량에 32,000이면 **초기 선차감 36,000**(최종 9,000)이고 1,250이면 **5,250**이다.
~~~

### Part 210

~~~text
기준은 **초기 선차감이 최종 조정분보다 약간만 높은 상태**이고 근거는 **CloudWatch 자동 대시보드의 Bedrock → `Token Counts by Model`**이다 · ⭐ **`CountTokens`는 과금되지 않고** 반환값이 **실제 과금될 토큰 수와 일치**한다(모델별). ⚠️ 일부 Claude 모델(특히 `bedrock-runtime`에 **CRIS로만** 출시된 것)은 그 엔드포인트에서 지원하지 않아 **`bedrock-mantle`의 `count_tokens`**를 쓴다 · ⚠️⚠️ **지능형 프롬프트 라우팅은 같은 모델 패밀리 안에서만** 라우팅하고 **요청마다 각 모델의 응답 품질을 예측**한다. 기준은 **응답 품질 차이**이고 **폴백 모델이 앵커**다(10%면 다른 모델이 **폴백보다 10% 넘게 좋을 때만** 전환). 제약 셋: **영어 전용 최적화** · **애플리케이션별 성능 데이터로 라우팅을 조정할 수 없다** · **고유·전문 용례에서는 최적이 아닐 수 있다**(효과가 초기 훈련 데이터에 달렸다) · ⚠️⚠️ **프롬프트 캐싱은 유형이 둘**이고(암시적은 **최선 노력**이라 동일 프롬프트 반복이 히트를 보장하지 않는다 — **정적 콘텐츠를 앞에, 동적을 뒤에**) 명시적 체크포인트의 최소는 **모델별 512~4,096**이며 **각 체크포인트 앞의 전체 접두사에 누적**된다. ⚠️⚠️ **미달 상태로 넣으면 추론은 성공하고 접두사만 캐시되지 않는 조용한 실패**다.
~~~

### Part 211

~~~text
**TTL은 히트마다 리셋**(많은 모델 5분) · **캐시 항목은 그 요청을 처리한 서버에 저장**돼 다른 서버·다른 리전은 새로 쓴다 · 과금 요율 셋(**캐시 쓰기가 표준 입력보다 비쌀 수 있다**) · ⚠️⚠️ **온디맨드 전용이라 배치 추론 API에서는 쓸 수 없다**. Claude는 체크포인트 **최대 4개**이고 **자동 캐싱이 한 슬롯을 쓰며**, **되돌아보기가 체크포인트 앞 약 20개 블록까지**다. ⭐ **캐시 히트는 요청 한도에서 차감되지 않는다** · ⚠️⚠️ **시맨틱 캐싱은 유사도 임계값이 히트율과 품질의 절충을 직접 정한다** — 공식 표가 **0.95 엄격(히트 ~25% · 의료·법률·금융)** ~ **0.75 느슨(~90% · 대량 반복)**을 수치로 적고, 운영 순서는 **0.90~0.95에서 시작해 정확도를 보며 낮추고 A/B 테스트**다. 이점은 벤치마크 기준 **비용 최대 86% · 지연 최대 88% 감소**이고 ⭐ **같은 모델 처리량 한도 안에서 용량을 늘리지 않고 더 많은 요청**을 처리한다. ⚠️ **다중 턴은 원시 대화를 임베딩하지 않고** 「현재 메시지 + 메모리가 꺼내 온 컨텍스트」에 적용한다. TTL은 데이터 종류로 정하고(정적 24시간 ~ 실시간 5~15분) **지터**를 더하며, 용량은 **항목당 약 4~6 KB**다 · ⚠️⚠️ **Top K는 후보의 개수**(고정 크기 풀)이고 **Top P는 누적 확률 분포의 비율**이라 **풀 크기가 토큰마다 변한다**(Temperature는 분포의 **모양**).
~~~

### Part 212

~~~text
공식 예 — `{"horses":0.7,"zebras":0.2,"unicorns":0.1}`에서 **Top K=2는 둘**, **Top P=0.7은 horses만**, **0.9는 둘**이다. ⚠️ 기본값·범위는 **모델마다 다르다** · ⚠️⚠️ **오토 스케일링 지표가 두 급이고 비대칭이다** — 표준 `InvocationsPerInstance`는 **1분**, 고해상도 `ConcurrentRequestsPerModel`·`ConcurrentRequestsPerCopy`는 **10초**마다 데이터를 낸다. ⭐⭐ 고해상도는 **컨테이너 안에 큐잉된 요청까지 세고 토큰 스트림 응답은 마지막 토큰까지 추적**한다 — GenAI 워크로드에 결정적이다. ⚠️⚠️ 그런데 **스케일 아웃만 훨씬 빨라지고 스케일 인은 표준 지표와 같은 속도**라 비용 쪽으로 기울어 있다(쿨다운 공식 예도 **아웃 300초·인 600초**로 비대칭이다). ⚠️ **사용자 지정 지표는 프로덕션 전에 그 지표로 오토 스케일링을 테스트**해야 한다 · ⚠️⚠️ **지연 최적화 추론은 프리뷰**이고 **쿼터에 도달하면 표준 지연으로 서빙을 시도하며 그 요청은 표준 요율로 과금**된다(확인은 **API 응답·CloudTrail**, 지표는 **`model-id+latency-optimized`**). **Llama 3.1 405B는 입출력 합계 11K 초과 시 표준 폴백**이고 ⚠️ **추가 설정·미세 조정이 필요하지 않다**.
~~~

### Part 213

~~~text
⚠️ 그 밖에 **배치 추론은 프로비저닝된 모델 미지원**이고 **`Converse` 유형은 도구 호출 미지원**(400)이며 **임베딩 모델은 TPM이 아니라 RPM**, **추론 엔드포인트 둘의 쿼터가 별 집계**이고 **문서의 기본 쿼터가 내 계정 값보다 높을 수 있다**(증액은 비자동)), **AIP-C01 도메인 4 배치 2 가드 6건**(`aip_doc_format_test.dart`의 `aipTaskIds`에 1편 추가 = Task별 4 + **새 저작 규율 1** + `all_content_parse_test` 자동 1 — 예측 +6이 또 맞았다. 🏁 **이로써 AIP 도메인 4의 작업 3개가 전부 저작**됐고 누계 **18/20편**이다. ⚠️ **배치당 증가 공식이 셋이다** — 가드 파일을 신설하는 첫 배치는 `편수 × 4 + 1 + 편수`, 둘째부터는 **편수 × 5**, 규율 가드를 더하는 배치는 **편수 × 5 + 신규 집계 수**다(이 배치는 1 × 5 + 1). ⚠️⚠️ **`기술 4.3.5`는 깊이 노트의 소유 선언을 믿으면 안 되는 자리였다** — 노트 `93`의 경계 표가 「`4.3.5` 벡터 저장소 운영 → `95`」로 적지만 **`95` 자신의 범위 표에는 `4.3.5`가 없고**(주변으로 `4.2.2`·`4.2.6`만 든다) 실제로 그 노트가 가진 것은 **성능 사실뿐**이다. 그래서 **운영 모니터링·인덱스 최적화·데이터 품질 검증 셋을 이 배치에서 새로 측정**했다.
~~~

### Part 214

~~~text
**착수 전에 소유 선언과 그 노트의 실제 범위 표를 둘 다 본다**(G-38). ⚠️⚠️ **G-29 규율이 감사 저장소의 상태를 잡았다** — `기술 4.3.3`이 「포렌식 추적성 및 감사 로깅」을 요구하는데 **`AWS CloudTrail Lake`가 2026-05-31부터 신규 고객에게 열려 있지 않다**(치명적 버그 수정·보안 업데이트만 받는다). ⚠️ 트리거를 `CloudTrail`로 넓히면 **본체 서술이 전부 걸린다** — 공식이 같은 페이지에서 **본체는 완전히 지원되고 Trails·Insights·Aggregated Events는 영향이 없다**고 명시하므로 **기능 이름으로 좁혔다**(Glacier 저장소 잠금 ↔ 스토리지 클래스와 같은 판정). 민감도는 **문구를 깨면 그 문서를 집어내 레드 · 복구 sha256 동일**로 증명했다(G-39). ⚠️⚠️ **집계표와 전용 페이지가 다른 날짜를 적고 그것이 어긋남이 아니었다** — 노트 `96`의 lifecycle 표는 `March 31, 2026`인데 전용 페이지는 `May 31, 2026`이다. 앞은 **공지일**이고 뒤는 **신규 고객 차단일**이라 다른 사실이다. **전용 페이지를 정본으로 쓰고 날짜를 두 가지로 적지 않는다**(G-35 규율의 재적용). ⚠️ **추측 슬러그가 `r=1`이어도 「소멸」이 아닐 수 있다** — `knowledge-base-ingest.html`은 `r=1`로 가지만 **도착지가 가이드 인덱스가 아니라 특정 페이지**(`kb-data-source-sync-ingest.html`)라 **이름 변경**이고 그쪽이 정본이다.
~~~

### Part 215

~~~text
`num_redirects`만 보지 말고 **도착지를 본다**(G-40). 대조군 셋 전부 재현 — 있는 가이드의 없는 슬러그 `200 r=1` → 인덱스 · 없는 가이드 접두사 진짜 `404 r=0` · `aws.amazon.com` 없는 경로 진짜 `404 r=0`. 비자명한 공식 사실 여덟: ⚠️⚠️ **관찰성은 「켜면 다 오는」 것이 아니다** — 기본으로 오는 것은 AgentCore Runtime의 **세션 수준 지표**와 메모리·게이트웨이·내장 도구의 기본 지표이고(⭐ **메모리 리소스는 로그와 스팬도 기본**) **트레이스 데이터는 ADOT로 코드를 계측해야** 모인다. 그리고 ⚠️⚠️ **계측만으로도 평가되지 않는다**(관찰성을 켜서 CloudWatch로 내보내야 평가 서비스가 읽는다) · ⚠️⚠️ **Bedrock 런타임 지표 셋이 서로 다른 집합을 센다** — `InvocationThrottles`는 **`Invocations`·`ClientErrors`·`ServerErrors` 어디에도 들어가지 않고**(보이는 수는 **SDK 재시도 설정에 따라 달라진다**) 반대로 **서비스 쿼터 초과로 거부된 요청은 `InvocationClientErrors`**에 들어간다. `Invocations`는 **나중에 오류로 실패한 요청은 포함하지만 스로틀·입력 검증 거부는 포함하지 않는다**. ⚠️⚠️ **`ModelId` 차원으로 필터하면 오류를 적게 센다**(어느 모델을 겨냥하는지 판정되기 전에 실패하면 **차원 없이** 발행된다 — 전수는 차원 없이 질의한다).
~~~

### Part 216

~~~text
⛔ **`EstimatedTPMQuotaUsage`를 쿼터 사용의 단독 근거로 쓰는 것은 공식이 금지한다** · ⚠️⚠️ **모델 호출 로깅은 기본이 꺼져 있고** 켜면 **로깅 구성을 삭제할 때까지** 저장된다. 대상은 **같은 계정·같은 리전**의 S3·CloudWatch Logs뿐이고 **`bedrock-runtime` 엔드포인트로 들어온 호출만 캡처**된다. ⚠️ S3는 **버킷 ACL이 비활성**이어야 버킷 정책이 효력을 갖고, 전달 자체를 보는 지표가 **넷** 따로 있다 · ⚠️⚠️ **CloudWatch 이상 탐지 모델은 지표 하나 + 통계 하나에 고유하다**(`AVG`로 켜면 `AVG` 전용이다). **최대 2주 데이터로 학습**하고 ⭐ **2주가 다 차지 않아도 켤 수 있으며** ⭐ **특정 기간을 학습에서 제외**할 수 있다(배포 같은 이례적 사건). ⚠️ **알람에 쓰면 과금된다** · ⚠️⚠️ **성능 지표(지연·오류율)는 필요하지만 충분하지 않다** — 드리프트는 **행동 지표**에서 먼저 나타난다(천천히 오르는 에스컬레이션 비율 · 조용히 늘어나는 할루시네이션 빈도 · **덜 유능한 도구로 쏠리는 선택 패턴**). 심각도 라우팅이 셋이고(**성능=자동 조사 / 행동=사람 검토 / 보안=즉시 에스컬레이션**) 드리프트도 셋이다(**데이터·개념·성능**). KPI는 **네 차원**(운영·품질·효율·비즈니스)이고 **하나라도 빠지면 「완성돼 보이지만 오해를 만드는」 대시보드**가 된다 · ⚠️⚠️ **`AWS CloudTrail Lake`의 계속 지원 수준이 EDS 유형마다 다르다** — **조직 이벤트 데이터 스토어**는 신규 멤버 계정·추가 리전까지 그대로 동작하지만 **계정 EDS만 있으면 조직에 새로 추가된 계정의 수집을 지원하지 않는다**.
~~~

### Part 217

~~~text
권장 이전 대상은 **CloudWatch**이고 근거로 **OCSF·OTel 내장 지원 · OpenSearch 기반 네이티브 분석 · Apache Iceberg API**를 든다 · ⚠️⚠️ **도구 호출 관찰성이 세 층**이고 **내장 도구 지표는 코드 인터프리터·브라우저 둘에만** 있다(1분 간격 배치). ⚠️ `Latency`는 **첫 응답 토큰을 보내기 시작할 때까지**이고 전체 처리 시간이 아니며, ⚠️⚠️ **리소스 사용 데이터는 최대 60분 지연**될 수 있다(「실시간 CPU로 스케일」이 성립하지 않는다). ⭐ 도구 열화는 **복합 알람**으로 잡는다 — 지연이 오르면서 타임아웃 비율도 오르는 도구는 단일 임계로는 어느 쪽도 울리지 않아도 **차단에 가까워진** 상태다 · ⚠️⚠️ **벡터 쪽 용량 한계는 「느려짐」이 아니라 「거부」로 나타난다** — `KNNGraphMemoryUsagePercentage`가 **100%에 닿으면 서킷 브레이커가 발동해 새 `knn_vector` 색인이 거부된다**. 용량 산술도 공식에 있다 — **RAM의 절반이 Java 힙(최대 32 GiB)이고 k-NN이 남은 절반의 50%**라 **RAM 32 GiB 인스턴스는 그래프 8 GiB**다(32 × 0.5 × 0.5). ⭐ `KNNCircuitBreakerTriggered`는 클러스터 단위이고 **어느 노드든 `KNNCacheCapacityReached`가 1이면 이 값도 1**이며 `KNNEvictionCount`는 **인덱스 삭제로 생긴 축출을 세지 않는다**.
~~~

### Part 218

~~~text
⚠️ OpenSearch Service에서 **바꿀 수 없는 k-NN 설정이 둘**이고 **warm 인덱스에서는 캐시 정리·웜업 API가 차단**된다(첫 쿼리가 S3에서 적재하고 TTL 만료 시 자동 축출) · ⚠️⚠️ **같은 「결과가 적다」가 두 원인에서 온다** — Aurora pgvector는 **반복 인덱스 스캔**(`pgvector` 0.8.0+)이 없으면 **선택적 메타데이터 필터가 기대보다 적은 결과를 조용히** 돌려준다(필터가 HNSW 스캔 **뒤에** 적용된다). 그리고 **Bedrock이 질의에 쓰는 인덱스가 셋**(HNSW · 텍스트 GIN · 메타데이터 GIN)이라 **벡터 인덱스만 만들면** 텍스트 검색·메타데이터 필터가 제 성능을 못 낸다. `ef_construction` **256** 권장의 조건은 **병렬 인덱스 빌드를 쓰는 `pgvector` 0.6.0 이상**이고 HNSW 자체는 **0.5.0 이상**이다. ⚠️ **샤드 수는 첫 문서를 색인하기 전에** 정한다(검색 지연 **10–30 GiB** ↔ 쓰기 중심 **30–50 GiB**) · ⚠️⚠️ **KB 동기화의 메타데이터 전용 최적화는 조건 셋을 모두 만족할 때만** 임베딩 호출을 피한다(**`metadata.json`만 수정** · **CSV 아님** · **사용자 지정 변환 Lambda 없음**). ⚠️ **CSV는 메타데이터만 바뀌어도 항상 재수집**되고(`documentStructureConfiguration`을 재처리 없이 판정할 수 없다), **OpenSearch Serverless 인덱스가 `nmslib`이면 메타데이터가 무시**되며(`faiss`여야 한다), ⚠️⚠️ **동기화 `COMPLETE`가 곧 검색 가능은 아니다** — **Aurora(RDS) 외의 벡터 스토어는 몇 분** 걸릴 수 있다.
~~~

### Part 219

~~~text
실패 이유는 **`GetIngestionJob`의 `statistics`**와 콘솔 **Sync history → View warnings**에서 본다 · ⚠️ 그 밖에 **`stopReason`이 아홉 값**이라 **「잘림」(`max_tokens`)과 「컨텍스트 창 초과」(`model_context_window_exceeded`)가 다른 신호**이고, **429가 둘**이며(`ThrottlingException` ↔ `ModelNotReadyException` — 뒤는 **SDK가 최대 5회 자동 재시도**) **400·408·424는 재시도 대상이 아니다**. 골든 데이터세트 기반 할루시네이션 탐지는 **`Builtin.Faithfulness`**(프롬프트에 없는 정보가 응답에 있는지)와 **`Builtin.Correctness`**(참조 응답을 주면 평가자가 고려)이고, ⭐ **내 응답 데이터를 데이터세트에 넣으면 모델 호출 단계를 건너뛴다**), **AIP-C01 도메인 5 가드 15건**(`aip_doc_format_test.dart`의 `aipTaskIds`에 2편 추가 = Task별 4 × 2 = 8 + **새 저작 규율 5** + `all_content_parse_test` 자동 2 — 예측 +15가 맞았다. 🏁 **이로써 AIP-C01 공식 Task 20개 전부 저작**이고(도메인별 6·5·4·3·2) 남은 것은 Phase 4 문항 저작(20 Task × 15 = **300문항**)이다.
~~~

### Part 220

~~~text
⚠️ `기술 5.1`은 **기술이 9개**라 서브섹션 9개 문서가 됐다(이 자격증에서 가장 두꺼운 Task). ⚠️⚠️ **G-38 교훈을 적용해 소유 선언과 범위 표를 둘 다 봤고 이번에는 셋 다 일치했다** — `기술 5.1.5`·`5.1.6`·`5.2.4`가 노트 `95`의 범위 표에, `5.1.7`이 `94` §12-3에 실재한다(`4.3.5`와 달랐다). 다만 **공식 기술의 예시 항목 일부**(주석 워크플로 · 카나리 테스트 · 보고 시각화 · 등급 방법)는 어느 노트에도 없어 **이 배치에서 새로 측정**했다 — **소유가 확인돼도 예시 항목 단위로 한 번 더 센다**(G-41). ⚠️⚠️⚠️ **새 가드의 1차 트리거가 틀렸고 그것이 이 배치의 핵심이다** — `Evidently` 한 낱말로 걸자 **라이브 `aip-t3-3.md`가 레드**가 됐는데 그 문서의 `Evidently`는 **오픈소스 `Evidently AI`**(3자 ML 모니터링 라이브러리, AWS가 발행한 오픈소스 모니터링 솔루션의 구성요소)이고 **`Amazon CloudWatch Evidently`와 완전히 다른 제품**이다. **문구가 아니라 트리거가 틀린 것**이라 `CloudWatch Evidently`로 좁히고 그 가름을 **이름 충돌 대조군**으로 고정했다(`Evidently AI`만 적는 문서가 실재한다). **AWS 서비스 이름과 3자 오픈소스 이름이 충돌하는 자리를 이 레포에서 처음 만났다**(G-42).
~~~

### Part 221

~~~text
⚠️⚠️ **요구형 가드 하나를 보존 가드로 뒤집었다** — `QuickSight` → 「`AWS Quick` 병기」 요구가 **과잉**이었다. QuickSight는 닫힌 것이 아니라 **편입**이고 공식이 **`QuickSight continues as AWS Quick Sight`**와 **기존 API·SDK·통합이 변경 없이 동작**한다고 적는다. 1차 가드는 `aip-t3-3.md`의 `QuickSight 추론 모니터링`(**AWS가 발행한 솔루션 이름을 공식 페이지에서 인용한 것**)을 레드로 잡았고 고치면 인용이 거짓이 된다(레포 전수로 clf·dea·mla·saa·aif 열 파일 이상이 그 이름을 쓴다). 그래서 **금지·요구가 아니라 보존**으로 두어 편입 사실이 사라지는 것만 막는다 — 거짓 양성 0이다(G-43). ⚠️⚠️ **G-29 규율이 넷을 찾았다** — `기술 5.1.3`의 「주석 워크플로」가 가리키는 **`Amazon SageMaker A2I`와 `Ground Truth`가 신규 고객에게 열려 있지 않고**(둘 다 같은 문구: `no longer open to new customers` + 기존 고객 계속 + **새 기능 도입 계획 없음**. ⚠️ **`Ground Truth Plus`는 완전 종료**라 본체와 상태가 다르다), `기술 5.1.2`의 「A/B·카나리」 자리의 **`CloudWatch Evidently`는 완전 종료**이며 `기술 5.1.8`의 「시각화 도구」는 **`AWS Quick Sight`로 편입**됐다.
~~~

### Part 222

~~~text
⚠️⚠️ **`CloudWatch-Evidently.html`은 `200 r=1`로 가이드 인덱스로 간다** — **틀린 슬러그 대조군과 같은 신호**라 페이지 소멸이다. 그래서 상태는 적되 **URL을 인용하지 않았다**(근거는 lifecycle 목록이다). ⚠️ **`evaluation-human.html`은 본문 606자 목차 페이지**라 세부 사실의 출처로 쓸 수 없어 **작업 팀·등급 방법·작업 생성의 하위 세 페이지를 따로 측정**했다(2026-11-10 lifecycle 랜딩 페이지 함정과 같은 계열 — **목차만 담은 페이지를 사실 출처로 쓰지 않는다**). ⚠️ **`py -`가 이 트랙에서 다섯 번째로 REPL에 떨어졌다** — 스크립트는 파일로 쓰고 **기존 스크립트 수정은 Edit 도구로** 한다(히어독 안에서 `py -`를 쓰면 또 걸린다). 비자명한 공식 사실 여덟: ⚠️⚠️ **사람 평가의 등급 방법은 다섯이고 JSON 키와 시각화가 각각 다르다** — Likert 비교(`comparisonLikertScale`, **선호 강도 히스토그램**) · 선택 버튼(`comparisonChoice`, **모델별 선호 비율**) · 순위(`comparisonRank`, 히스토그램, ⭐ 데이터 유형 이름은 **Preference Rank**) · Thumbs up/down(`thumbsUpDown`, **비율**) · Likert 단일(`individualLikertScale`, 히스토그램).
~~~

### Part 223

~~~text
⭐ **Thumbs와 단일 Likert는 모델이 여럿이어도 각 모델 응답마다 제시되고 보고서가 모델별로 집계**한다. ⚠️ 다섯 모두 공식이 **척도의 중요 지점·순위 1의 의미·「수용 가능」의 기준을 지시문에 정의하라**고 반복한다 · ⚠️⚠️ **작업 팀 운영 제약 넷** — **작업 팀당 최대 50명**(이메일 필드도 한 번에 50개) · **작업자 포털은 계정·리전당 하나** · **처음 작업 팀에 추가될 때만 알림이 가고** 새 작업은 **내가 직접 포털 URL을 줘야** 한다 · ⚠️⚠️ **평가 작업 생성 중 작업자를 삭제하면 그가 할당된 모든 평가 작업의 접근을 잃는다**. ⭐ 작업 팀은 **Ground Truth가 관리하는 프라이빗 워크포스**에 넣을 수 있고 **Cognito·Ground Truth·A2I에서 만든 작업 팀이 보인다** — 그 둘이 닫혀 **신규 고객의 콘솔 경로는 Cognito 쪽**이다 · ⚠️⚠️ **보고서 응답 수가 「프롬프트 수 × 프롬프트당 작업자 수(1·2·3)」보다 적으면** S3 출력 파일을 확인한다 — **모델 오류로 추론이 없었거나 작업자가 평가를 거절**한 경우이고 ⭐ **사람 작업자의 응답만 지표 계산에 쓰인다**. 보고서 카드는 **지표·설명·등급 방법 + 데이터 시각화**를 함께 보여 준다 · ⚠️⚠️ **추론 소스는 최대 둘이고 둘이 같은 유형일 필요가 없다**(Bedrock 모델 하나 + 내 추론 응답 하나).
~~~

### Part 224

~~~text
내 응답을 쓰면 **Source Name이 프롬프트 데이터세트의 `modelIdentifier`와 일치**해야 하고 ⚠️ **모델에 대한 모든 지시는 프롬프트 자체에 포함**돼야 한다 · ⚠️⚠️ **카나리는 2단계 · 선형은 n개의 선형 간격 단계**이고 **둘 다 블루/그린의 트래픽 전환 모드**다(**한 번에 전부**가 셋째이고 **롤링은 별 배포 유형**이다). ⭐ **베이킹 기간 동안 사전 지정한 CloudWatch 알람이 새 플릿을 모니터링하고 울리지 않으면 옛 플릿을 종료**하며 **자동 롤백**이 내장이다(추적은 **`DescribeEndpoint`** 또는 **CloudWatch Events**). ⚠️⚠️ **비동기 추론과 실시간 추론 엔드포인트에만** 적용되고 ⚠️ **Exclusions 페이지의 기능을 쓰면 배포 가드레일도 CloudWatch Events도 쓸 수 없다** · ⚠️ **자동 평가는 한 작업에 작업 유형 하나**이고 ⭐ **`delta…` 지표는 강건성 축**이다(섭동 입력과 원 입력의 점수 차이). 작업 유형 넷의 계산 지표는 **RWK 점수·단어 오류율 / BERTScore·deltaBERTScore / NLP-F1·F1·deltaF1 / 이진·분류 정확도**다. ⭐ **평가 대상 모델 유형 여섯에 프롬프트 라우터와 PT를 구매한 모델**이 든다 · ⚠️⚠️ **AgentCore 평가 유형 셋의 역할이 다르다** — **온라인**(라이브 트래픽 · **비율 기반 또는 조건 필터 샘플링**) · **온디맨드**(스팬·트레이스 ID 지정 · **빌드 시점 테스트**) · **배치**(⭐ **세션 발견·스팬 수집·채점을 서비스가 하고** 평가자별 평균과 세션 수를 돌려주며 세션별 상세는 CloudWatch Logs에 쓴다).
~~~

### Part 225

~~~text
⭐ **배치만 그라운드 트루스**(기대 응답·어서션·**기대 도구 궤적**)를 받고 **통찰 평가자도 배치만** 지원한다. ⛔ **내장 평가자 개수는 묻지 않는다**(Lens 13 ↔ 프롬프트 템플릿 17 ↔ 개요 페이지는 미기재) — 가르칠 것은 **세 수준**(세션·트레이스·도구)과 **ID 형식**이고, **세션 수준은 대화 끝까지 사용자가 여전히 원하는 목표만** 센다 · ⚠️⚠️ **RAG 평가는 작업 유형 둘이고 지표 수가 2 ↔ 10**이다(⚠️ **ContextCoverage만 그라운드 트루스 필수**). ⚠️ **반환 결과 수가 요청보다 적어지는 경로가 둘**이고 **오류 없이** 적게 온다(계층형 청킹 · 표·그림 맥락 교체, `numberOfResults`는 **최대치**) — 검색 품질 테스트에서 그것을 결함으로 읽으면 오진이다 · ⚠️ 그 밖에 **테스트 네 계층**(단위·통합·E2E·**섀도는 응답을 서빙하지 않는다**)과 ⚠️⚠️ **정확 일치 단정이 비결정적 출력을 깨뜨린다**, **API Gateway 요청 검증은 필수 파라미터의 존재만 확인하고 유형·형식은 보지 않는다**(콘텐츠 유형 불일치 시 페이로드 검증 미수행), **구조화된 출력은 모든 `object`에 `additionalProperties: false`가 필요**하고 **재귀 스키마·외부 `$ref`·수치 제약·문자열 제약이 미지원**이며, **프롬프트 버전 비교는 JSON을 나란히 놓고 `+`·`-`로 표시하며 테스트 변수로 두 버전의 응답까지 비교**한다)으로 **3,646**, **AIP-C01 도메인 1 문항 배치 23건**(`aip_questions_test.dart` — Task별 가드 4 × 3 Task = 12 + **집계형 11**.
~~~

### Part 226

~~~text
문항 45개(작업 1.1~1.3, 기술 11개 전부 커버)가 전부 드래프트다. ⚠️ **배치당 증가는 「Task 수 × 4」**이고 집계형 11건은 `authoredTaskIds`를 순회하는 한 테스트씩이라 편수가 늘어도 수가 변하지 않는다 — 이 배치의 23은 **집계형을 신설한 몫**이 더해진 것이다. ⚠️ 선결은 설계대로 둘이다 — `authoredTaskIds`에 3 Task 추가 + `review.test.mjs`의 `preAuthoring`에서 `aip` 제거(안 지우면 CI node 단계가 1초 만에 레드다). `content_index.dart`·`pubspec.yaml`은 **무변경**(`questionCount`는 verified 수이고 전 문항이 드래프트라 0 == 0으로 불변식이 통과한다). ⚠️⚠️⚠️ **저작 품질 가드를 첫 배치에서 세운 것이 이 배치의 핵심이다** — SCS-C03은 같은 결함을 **240문항을 다 쓴 뒤에** 발견해 **일곱 배치**를 들여 되돌렸고(길이 단서 227 → 0), AIP는 생성 단계에서 같은 규율을 걸어 **prescreen 품질 신호가 0/45문항(0%)**으로 들어왔다(AIF 92% · SCS 90% · SOA 60% · DEA 46% · SAA 42% · CLF 30% · MLA 23%). ⚠️⚠️ **길이 단서는 양방향으로 본다** — 「정답 ÷ 최장 오답 ≤ 1.3」만 두면 **「정답만 깎는」 반대 방향 결함**을 통과시킨다(생성기에서 실제로 **세 번** 걸렸다: `t1-1-q14` 46 < 51 · `t1-3-q14` 36 < 48 · 크러치를 걷고 짧아진 `t1-1-q12` 47 < 49).
~~~

### Part 227

~~~text
되돌아오는 횟수를 줄이려면 실패 줄에 **「정답 ÷ 1.3」= 필요한 최장 오답 길이**를 함께 찍는다. ⚠️⚠️ **자기 프레임 크러치가 1차 저작에서 26/45(58%)였다** — 「공식 서술에 비추어 …」가 지문 26건·정답 보기 5건이고 **실질 질문은 이미 다 들어 있어** 크러치만 걷었다. **해설의 출처 귀속은 정당한 층**이라 그대로 두고(prescreen의 `META_PHRASES`도 지문·정답 보기만 본다) **그 층 분리가 공허하지 않다는 대조군**(해설 29/45)을 함께 뒀다. ⚠️⚠️ **치환 앵커는 생성기 소스의 한 줄 안에 있어야 한다** — 긴 문장은 소스에서 여러 줄로 쪼개져 있어 줄바꿈을 넘는 앵커가 **0회 일치**하고, 횟수 단정이 그것을 잡아 파일을 쓰기 전에 멈췄다(33개 앵커 중 6개가 그 경우였다). ⚠️⚠️ **민감도 측정에서는 금지 문구를 그대로 넣는다** — 자리표시자 회피 규율은 「그 문구가 0건이 되었는가」를 단정할 때의 것이고, `ZZ관식ZZ`로 넣었더니 가드가 아니라 **내 치환을 재서 거짓 GREEN**이 나왔다(진짜 문구로 다시 재니 일곱 종류 전부 레드 · 복구 sha256 동일). ⚠️ **`containsAll`은 기대값을 서로 다른 원소에 맞춘다** — 「라벨이 두 값 중 하나다」는 `everyElement(anyOf(...))`로 쓴다(두 원소 리스트에 15개 라벨을 `containsAll`로 물어 레드가 났다).
~~~

### Part 228

~~~text
⚠️ **기술별 배분은 균등하지 않다** — 하위 절의 두께에 맞춘다(1.1.1 → 6 · 1.1.2 → 5 · 1.1.3 → 4 / 1.2.1 → 3 · 1.2.2 → 4 · **1.2.3 → 5** · 1.2.4 → 3 / 1.3.1 → 5 · 1.3.2 → 4 · 1.3.3 → 3 · 1.3.4 → 3). ⚠️ **상태 표기는 그 문항 안에서 요구한다** — `authoredTextOf`처럼 md와 문항을 합쳐 읽는 파일 수준 가드는 문항 쪽 누락을 통과시키므로, 생성기가 **가르치는 층**(`skill`·지문·정답 보기·해설)에서 Data Wrangler → `Canvas`, 프롬프트 안전 분류 → 「유지 관리」를 문항 단위로 다시 본다. ⭐ 측정: 출처 고유 URL **28개 전수 `200 r=0`**(대조군 셋 재현) · 문항 출처 27개 전부 md 출처의 **부분집합** · 교차 Task 675쌍 최고 자카드 **0.087** · prescreen 구조·정합성 플래그 **0건**)으로 **3,669**, **AIP-C01 도메인 1 배치 2 가드 12건**(`aip_questions_test.dart`의 `authoredTaskIds`에 3 Task 추가 = **Task 수 × 4** — 집계형 11건은 편수와 무관하게 고정이라 예고대로 12였다. 문항 45개(작업 1.4~1.6, 기술 17개 전부 커버)로 **도메인 1의 작업 6개가 전부 문항 저작**됐고 누계 90문항이 전부 드래프트다.
~~~

### Part 229

~~~text
⚠️⚠️⚠️ **배치 1에서 세운 가드가 배치 2 초안에서 바로 일곱 건을 잡았고 그것이 이 배치의 핵심이다** — `aip-t1-4`에서 길이 상한 3건(1.54·1.35·1.38배) · **길이 하한 1건**(정답 44 < 최단 오답 45 — **상한만 보는 가드였다면 통과했을 자리**) · 자기 프레임 「공식」 2건(지문 1 · 정답 보기 1) · **정답 인덱스 배분 1건**(0이 5개·3이 2개로 계획표와 어긋났다 — 손으로는 지켜지지 않는다는 것이 두 배치 연속 확인됐다). ⭐ **실효 수단은 「네 보기를 처음부터 비슷한 길이로 쓰는 것」이다** — 그렇게 쓴 `aip-t1-5`·`aip-t1-6`은 **한 번에 통과**했고 그러지 않은 `aip-t1-4`만 두 번 되돌아왔다. ⚠️ 그래도 **한국어 길이 추정은 체계적으로 짧다** — `t1-4-q4`를 64자로 추정했는데 실제 73자였고 두 번째 교정에서야 들어왔다(G-48). ⚠️ **조사 노트의 ⛔ 판정을 문항에서도 지킨다** — 「DynamoDB에 벡터 검색이 없다」고 단정하지 않고(G-23, 쓴 사실은 「지원 벡터 스토어 여덟에 없다」까지) 청킹 전략 개수·Guardrails 유해 범주 개수를 출제하지 않고 Flows 개명을 사실로 단정하지 않는다. ⚠️ **스토어를 속도로 서열화하지 않는다**는 제약 때문에 `기술 1.4.3`은 2문항이다(공식이 값과 **조건부** 지연을 함께 적는다). ⭐ 측정: 출처 고유 URL **33개 전수 `200 r=0`**(대조군 셋 재현) · 도메인 1 전수 90문항에서 정답 인덱스 **24/24/24/18** · `foundational` **18/90(20.0%)** · 교차 Task **3,375쌍 최고 자카드 0.125**(임계 이상 0쌍) · 문항 출처 55개 전부 md 출처 61개의 부분집합 · **prescreen 품질 신호 0/90문항(0%)**)으로 3,681, **AIP-C01 도메인 2 배치 1 가드 12건**(`aip_questions_test.dart`의 `authoredTaskIds`에 3 Task 추가 = **Task 수 × 4** — 집계형 11건은 편수와 무관하게 고정이라 예고대로 12였다.
~~~

### Part 230

~~~text
문항 45개(작업 2.1~2.3, 기술 15개 전부 커버)가 전부 드래프트이고 누계 **9 Task 135문항**이다. 기술 배분은 하위 절의 두께에 맞춰 균등하지 않다 — `2.1`(기술 7개) 3·2·3·2·2·1·2 / `2.2`(기술 3개) 7·3·5 / `2.3`(기술 5개) 4·2·3·3·3. ⚠️⚠️⚠️ **같은 가드의 「앵커 ≥ 5」 대조군이 멀쩡한 문서를 거짓으로 거부했다** — `aip-t2-2`가 앵커 4개(`deploy-paths`·`llm-deploy`·`balance`·`pitfalls`)라 레드가 됐고, 그 하한에 근거가 없었다(도메인 1의 여섯 편이 5~7개였을 뿐이다). **aip 20편을 실제로 세면 최솟값이 4**다(`aip-t2-2`·`aip-t3-2`·`aip-t3-4`가 4, 최대는 `aip-t5-1`의 10. 출처 수는 최솟값 8이라 그쪽 하한은 맞았다). ⚠️⚠️ **같은 하한이 두 곳에 복제돼 있었다** — 생성기와 Dart 가드가 각자 `>= 5`를 들고 있어 생성기만 고치면 **전체 스위트에서야** 터진다(실제로 그 순서로 터졌다). **대조군 하한을 고칠 때 같은 단정이 복제된 곳을 함께 센다.** ⭐ 하한은 지운 것이 아니라 **실측값으로 내렸다** — 0으로 두면 「추출이 깨졌다」를 못 잡고 추측값으로 두면 멀쩡한 문서를 막는다(G-49). ⚠️⚠️⚠️ **중복 지표가 하한이라는 것이 이 배치에서 증명됐다** — 교차 대조에서 `aip-t2-1-q9`가 **이미 저작된** `aip-t1-2-q5`와 같은 사실(지능형 프롬프트 라우팅의 **같은-패밀리 제약**)을 물어 자카드 **0.278**이었고 **임계 0.33 아래라 자동으로는 걸리지 않았다**.
~~~

### Part 231

~~~text
두 문항은 「이 설명에서 무엇이 틀렸나」와 「되는지와 대안은」으로 **각도만 달랐다**. ⭐ 교체 방향은 **「어느 목표가 그 사실을 소유하나」**로 가르고(`기술 1.2.2`는 코드 수정 없이 동적 모델 선택이 가능한 **아키텍처 패턴** · `기술 2.1.4`는 **모델 조정 시스템**), 돌릴 축은 **그 Task 의 md 에서 아직 안 쓴 것**으로 골랐다 — 모델 조정 표가 경로를 셋으로 적는데(라우팅 · 게이트웨이 규칙 · **harness 의 공급자 전환**) 앞의 둘만 쓰고 있었다. harness 쪽으로 돌려 **0.167**로 내려갔다(G-50). ⚠️ **교체는 출처도 함께 바꾼다** — 그 과정에서 `aip-t2-1-q5`의 출처가 **제목과 다른 URL**을 들고 있던 것이 드러났다(`AGENTREL05-BP01 모듈형 추론 단계` 제목에 `agentsec06-bp02` 주소). 단서는 교차 대조의 **「문항이 쓰지 않은 md 출처」 목록**에 `agentrel05-bp01.html`이 떠 있던 것이고 — **그 목록은 누락이 아니라 오기의 신호일 수 있다.** ⭐ 측정: 문항 출처 **고유 36개 전부 `200 r=0`**(대조군 셋 재현) · G-84 전수(문항 출처 88개 ⊆ md 출처 101개, md 밖 0건) · 교차 Task **8,100쌍 최고 자카드 0.167**(임계 이상 0쌍) · Task 내 0쌍 · 평문 위반 0건 · prescreen 구조 플래그 0건 · **품질 신호 0/135문항(0%) 유지** · 전수 정답 인덱스 36/36/36/27 · `foundational` 27/135(20.0%))으로 3,693, **AIP-C01 도메인 2 배치 2 가드 8건**(`aip_questions_test.dart`의 `authoredTaskIds`에 2 Task 추가 = **Task 수 × 4**.
~~~

### Part 232

~~~text
문항 30개(작업 2.4~2.5, 기술 10개 전부 커버)로 **도메인 2의 작업 5개가 전부 문항 저작**됐고 누계 **11 Task 165문항**이 전부 드래프트다. 기술 배분은 `2.4`(기술 4개) 4·4·4·3 / `2.5`(기술 6개) 4·2·3·2·2·2. ⚠️⚠️ **가드가 문구를 요구하는데 생성기가 그 규칙을 모르면 문항만 새어 나간다** — `aip_doc_format_test`의 「IDE 플러그인 → 지원 종료 + `Kiro`」 규칙이 **Dart 가드에만** 있었고 그 가드는 `authoredTextOf`로 **md와 문항을 합쳐** 읽어 학습문서가 조건을 만족하면 문항 쪽 누락을 통과시킨다. 문항을 쓰기 **전에** `qcommon.py`의 `PAIR_RULES`에 옮겼다. ⚠️ **트리거를 `Q Developer` 하나로 두면 안 된다** — **콘솔 쪽은 개명**(`AWS assistant`)됐을 뿐이라 멀쩡한 서술이 걸린다(G-51). ⚠️⚠️⚠️ **중복은 배치마다 전수로 다시 센다 — 이 배치에서 임계 아래 중복이 셋 나왔다**: `t2-4-q12`↔`t2-1-q10`(0.200 스트리밍 폴백) · `t2-5-q3`↔`t2-2-q14`(0.190 토큰 선차감) · `t2-4-q13`↔`t2-1-q4`(0.158 상태 머신 경로 정의). **셋 다 임계 0.33 아래**라 자동으로는 걸리지 않고 **전부 이미 릴리스된 문항과의 쌍**이다 — G-50에서 한 건을 잡은 방법을 그대로 썼더니 다음 배치에서 세 건이 나왔다.
~~~

### Part 233

~~~text
⭐ **같은 서비스를 양쪽에서 인용하는 배치일수록 중복이 많고**(도메인 2는 API Gateway·Step Functions·X-Ray를 다섯 Task가 나눠 쓴다) 그 공유가 배치를 가른 기준이기도 했다 — **묶은 보람이 중복 탐지로 돌아온다**. 릴리스된 파일을 건드리지 않는 쪽을 골라 세 문항을 **그 Task의 md에서 아직 쓰지 않은 축**으로 돌렸다(재시도 쿼터와 2026 옵트인 · `CountTokens` 계약 · 정적 라우팅의 적용 조건) → 최고 자카드 0.200 → **0.167**(이 배치와 무관한 기존 쌍, G-52). ⚠️ **정답 인덱스가 계획표를 적어도 어긋나는 것이 네 배치 연속**이다. ⭐ 측정: 문항 출처 **고유 26개 전부 `200 r=0`**(대조군 셋 재현) · G-84 전수(문항 출처 107개 ⊆ md 출처 117개, md 밖 0건) · 교차 Task **12,375쌍 최고 0.167**(임계 이상 0쌍) · Task 내 0쌍 · 평문 위반 0건 · prescreen 구조 플래그 0건 · **품질 신호 0/165문항(0%) 유지** · 전수 정답 인덱스 44/44/44/33 · `foundational` 33/165(20.0%))으로 3,701, **AIP-C01 도메인 3 배치 1 가드 8건**(`aip_questions_test.dart`의 `authoredTaskIds`에 2 Task 추가 = **Task 수 × 4**.
~~~

### Part 234

~~~text
문항 30개(작업 3.1~3.2, 기술 8개 전부 커버)가 전부 드래프트이고 누계 **13 Task 195문항**이다. 도메인 3은 작업이 4개라 학습문서 저작 때와 같은 기준으로 갈랐다 — 배치 1은 **막는 통제**(3.1·3.2), 배치 2는 증명하는 통제(3.3·3.4). 기술 배분은 `3.1`(기술 5개) 3·2·4·3·3 / `3.2`(기술 3개) 6·6·3. ⭐⭐ **생성기가 두 파일 모두 첫 실행에서 통과한 첫 배치다** — 길이 상한·하한·정답 인덱스 배분·자기 프레임이 한 번도 걸리지 않았다(이전 배치는 1~4회 되돌아왔다). 「네 보기를 처음부터 비슷한 길이로 쓴다」(G-48)가 자리를 잡으면 생성기 왕복이 사라진다. ⚠️⚠️⚠️ **저작 전 중복 예방 grep 은 서비스 이름만 세면 「같은 주장」을 놓친다** — 문항을 쓰기 **전에** 릴리스된 165문항을 낱말로 전수 grep 해 두 주제를 걷어냈는데(`States.ALL`이 `t1-2`에 8개소 → Step Functions 캐처 미사용 · `요청 검증`이 `t2-4`에 5개소 → API Gateway 요청 검증 미사용) **같은 grep이 두 건을 놓쳤다**: `t3-1-q15`↔`t1-3-q15`(0.136 Comprehend 프롬프트 안전 분류 판정)와 `t3-2-q4`↔`t2-3-q9`(0.130 CLI·API 역할에 콘솔 권한 불필요). 뺀 낱말이 **서비스 이름**이어서 주제 충돌만 잡혔고 **같은 주장**은 걸러지지 않았다 — 그래서 grep은 **정답이 말하게 될 문장의 핵심 낱말**로도 센다(G-53).
~~~

### Part 235

~~~text
두 문항을 그 Task의 md에서 아직 쓰지 않은 축으로 돌렸다(결정적 규칙과 의미 판정의 층 분담 · 기본 무권한과 예제 묶음) → 이 배치 최고 자카드 **0.167**(`t1-6-q3`↔`t3-1-q3` — 단어 필터 일치 방식 ↔ 도구 경로 미평가로 **다른 사실**). ⭐ **교차 점검에 「이 배치 출처 제목이 md와 다른 항목」 검사를 상설화했다**(G-50의 오기 발견에서 왔다 — 이번 배치 0건). ⚠️ **API Gateway 요청 검증과 Step Functions 캐처는 t2-4·t1-2가 소유하므로 쓰지 않았다**(G-50). ⭐ 측정: 문항 출처 **고유 16개 전부 `200 r=0`**(대조군 셋 재현) · G-84 전수(문항 출처 122개 ⊆ md 출처 132개, md 밖 0건) · 교차 Task **17,550쌍 임계 이상 0쌍** · Task 내 1,365쌍 0쌍 · 평문 위반 0건 · prescreen 구조 플래그 0건 · **품질 신호 0/195문항(0%) 유지** · 전수 정답 인덱스 52/52/52/39 · `foundational` 39/195(20.0%))으로 3,709, **AIP-C01 도메인 3 배치 2 가드 8건**(`aip_questions_test.dart`의 `authoredTaskIds`에 2 Task 추가 = **Task 수 × 4**, 다섯 배치 연속 예측 일치. 문항 30개(작업 3.3~3.4, 기술 7개 전부 커버)로 **도메인 3의 작업 4개가 전부 문항 저작**됐고 누계 **15 Task 225문항**이 전부 드래프트다.
~~~

### Part 236

~~~text
기술 배분은 `3.3`(기술 4개) 4·3·4·4 / `3.4`(기술 3개) 6·6·3. ⭐⭐ **G-53을 적용하니 저작 후 중복이 0건이 됐다 — 예방이 교체보다 싸다**(G-54). 쓰기 **전에** 릴리스된 195문항을 **서비스 이름과 주장 단위 낱말 둘로** 전수 grep 해 **여덟 축을 걷어냈다**(CloudTrail ↔ 모델 호출 로깅 두 층 `t1-6-q6` · 로깅 기본 꺼짐과 같은 계정·리전 `t1-6-q7` · 데이터 이벤트 기본 비로깅 `t1-6-q8` · Flows 조건 노드 `t1-6-q13` · 변수·변형·버전 구분 `t1-6-q2` · 판정 모델 = 설명 붙는 채점 `t1-2-q1` · Agents Classic 상태와 새 경로 `t2-5-q12` · ApplyGuardrail 모델 호출 없이 평가 `t3-1-q11`). 그 결과 **임계 아래 실제 중복 0건**이다(배치 1은 둘, 도메인 2 배치 2는 셋). ⚠️⚠️ **문장 패턴이 겹치는 것은 중복이 아니다** — 최고 쌍 **0.222 `t2-5-q12`↔`t3-3-q12`**는 서비스가 다르고(Agents Classic ↔ Clarify·Model Monitor) 대체 경로도 달라 같은 주장이 아니고, 겹친 것은 「신규 고객에게 열려 있지 않다 → 대체로 간다」는 **레포의 정직성 메모 문장 패턴**이다(그 관례가 유지되는 한 0.2 대 쌍이 계속 나온다). ⚠️⚠️ **Dart 가드의 요구형 규칙은 문항이 그 이름을 처음 쓰는 배치 전에 생성기로 옮긴다**(G-55) — `aip_doc_format_test`의 `Clarify`·`Model Monitor`·`A2I`·`CloudWatch Evidently`·`Ground Truth` 다섯이 생성기에 없었고 그 가드는 **md와 문항을 합쳐** 읽어 md가 조건을 만족하면 문항 누락을 통과시킨다.
~~~

### Part 237

~~~text
이 배치가 그 이름들을 문항에서 **처음** 쓰므로 옮기지 않았다면 구멍을 통과한 첫 배치가 됐다. ⚠️ **트리거를 그대로 베끼지 않는다** — `Evidently` 한 낱말은 오픈소스 `Evidently AI`와 충돌하고(G-42) **영문 `Ground Truth`만 서비스 이름**이라 한글 음차 「그라운드 트루스」(RAG 평가의 정답지)는 트리거가 아니다. ⭐ 추적 문항 넷은 그 기능이 올라탄 `Agents Classic` 상태를 **해설에** 함께 적었다. ⚠️ `사용자 지정 모델`+`프로비저닝`+`처리량`이 한 문항에 모이면 「경로가 둘」을 적어야 하므로 `t3-4-q12`는 **`사용자 지정 FM`**으로 쓰고 PT는 해설에만 뒀다. ⚠️ 금지 문구 「확인되지 않」이 `t3-4-q5`의 오답 근거에 들어가 생성기가 한 번 되돌려 보냈다(「근거를 얻지 못한」으로 고쳤다) — `t3-3`은 첫 실행 통과. ⭐ 측정: 문항 출처 **고유 19개 전부 `200 r=0`**(대조군 셋 재현) · G-84 전수(문항 출처 132개 ⊆ md 출처 142개, md 밖 0건) · 이 배치 출처 제목이 md와 다른 항목 0건 · 교차 Task **23,625쌍 임계 이상 0쌍** · Task 내 1,575쌍 0쌍 · 평문 위반 0건 · prescreen 구조 플래그 0건 · **품질 신호 0/225문항(0%) 유지** · 전수 정답 인덱스 60/60/60/45 · `foundational` 45/225(20.0%))으로 3,717, **AIP-C01 도메인 4 배치 1 가드 8건**(`aip_questions_test.dart`의 `authoredTaskIds`에 2 Task 추가 = **Task 수 × 4**, 일곱 배치 연속 예측 일치.
~~~

### Part 238

~~~text
문항 30개(작업 4.1~4.2, 기술 10개 전부 커버)가 전부 드래프트이고 누계 **17 Task 255문항**이다. 작업 4.1·4.2 를 한 PR 에 묶은 것은 둘이 **토큰·캐싱·배치·전용 용량·오토 스케일링을 양쪽에서 인용**해 교차 대조가 필요했기 때문이다. 기술 배분(실측)은 `4.1`(기술 4개) 4·3·4·4 / `4.2`(기술 6개) 3·3·1·4·3·1 — ⚠️ **`4.2.3`이 1문항인 것은 그 기술이 얇아서가 아니라 도메인 1·2가 그 축을 이미 소유해서다**(`t2-2-q14` 선차감 · `t2-5-q3` `CountTokens` 계약 · `t1-5-q5` 임베딩 RPM · `t2-2-q12`·`q13` 배치-프로비저닝·Converse 400). ⚠️⚠️⚠️ **예방 grep 은 같은 배치 내부를 보지 못한다 — 묶어 쓴 두 파일끼리 겹쳤다**(G-56). G-52 에서 잡힌 셋은 모두 **이미 릴리스된 문항과의 쌍**이었는데, 이번에는 `t4-2-q7` 초안의 정답이 **같은 PR 의** `t4-1-q9` 와 「증액은 자동 승인되지 않습니다」를 **글자 그대로** 공유해 자카드 **0.222**였다(임계 아래라 자동으로는 걸리지 않고 상위 쌍 본문을 읽어 찾았다). **저작 전 예방 grep 의 대상은 이미 저작된 파일**이고 형제 파일은 그 시점에 없으므로 구조적으로 못 본다 — **배치를 묶는 이유가 그대로 위험이 된다**(같은 소재를 나눠 쓰는 두 Task 가 서로를 베낄 자리가 가장 많다).
~~~

### Part 239

~~~text
처리는 소유 판정이다: 「문서 기본값 ≠ 내 계정 값 → Service Quotas」는 `기술 4.1.3`, 「세 수단의 순서」는 `기술 4.2.3`이 소유하므로 q7 을 **순서와 최적화 지렛대 둘**(`max_tokens`는 선차감을 줄여 동시 요청 수를 늘리고 **캐시 읽기는 쿼터 계산에 들어가지 않아** 같은 쿼터로 처리할 양 자체를 늘린다)로 좁히고 증액 비자동은 해설로 내렸다 → **0.143**(그 새 쌍도 선차감 기제 ↔ 세 수단의 순서로 **다른 사실**이고 겹친 것은 `max_tokens` 어휘뿐이다). **두 Task 를 묶었으면 교차 대조에서 그 둘끼리의 쌍을 먼저 읽는다.** ⚠️⚠️ **파생 수치를 커밋 메시지에 손으로 적었다가 두 Task 모두 틀렸다**(G-57) — 4.1 을 `4·4·4·3`, 4.2 를 `3·3·1·4·2·2`로 적었고 실측은 위와 같다. 생성기의 단정은 **콘텐츠**를 지키지만 **그 콘텐츠를 설명하는 문장**은 아무도 검사하지 않는다(「보존 필드는 추측하지 말고 덤프해서 붙인다」의 문서 쪽 확장이고, 정답 인덱스를 추측해 14건 중 6건이 틀렸던 선례가 있다). 배분·분포·개수는 `Counter`로 덤프해 붙인다. ⚠️ 생성기가 1차 초안에서 **길이 상한 4건**(`t4-1-q4` 55자 > 53 · `t4-2` 셋)·**금지 문구 `외우지 않` 1건**·**정답 인덱스 배분 3건**(`t4-1-q8` · `t4-2-q8`·`q14`)을 잡았다 — 배분 드리프트가 **일곱 배치 연속**이라 손으로는 지켜지지 않는다(G-81 재확인).
~~~

### Part 240

~~~text
⭐ 측정: 문항 출처 **고유 15개 전부 `200 r=0`**(대조군 셋 재현) · G-84 전수(문항 출처 141개 ⊆ md 출처 154개, md 밖 0건) · 이 배치 출처 제목이 md 와 다른 항목 0건 · 교차 Task **30,600쌍 임계 이상 0쌍** · Task 내 1,785쌍 0쌍 · 평문 위반 0건 · prescreen 구조 플래그 0건 · **품질 신호 0/255문항(0%) 유지** · 전수 정답 인덱스 68/68/68/51 · `foundational` 51/255(20.0%))으로 3,725, **AIP-C01 도메인 4 배치 2 가드 4건**(`aip_questions_test.dart`의 `authoredTaskIds`에 1 Task 추가 = **Task 수 × 4**, 여덟 배치 연속 예측 일치. 문항 15개(작업 4.3, 기술 6개 전부 커버)로 **도메인 4의 작업 세 개가 전부 문항 저작**됐고 누계 **18 Task 270문항**이 전부 드래프트다. 기술 배분(실측 `Counter` 덤프)은 3·3·2·2·2·3 — ⚠️ 균등하지 않은 이유는 **소유 경계**이고 저작 전 255문항 전수 grep(G-53)으로 **아홉 축**을 걷어냈다(복합 알람 `t2-3-q15` · 샤드 10~30 GiB `t1-4-q8` · 반복 인덱스 스캔 `t4-2-q5` · 「결과가 요청보다 적다」 `t1-5-q2` · CloudTrail 추적 ↔ Event history `t3-3-q7` · CloudTrail ↔ 모델 호출 로깅 두 층 `t1-6-q6` · 로깅 기본 꺼짐·같은 계정 `t1-6-q7` · 데이터 이벤트 기본 비로깅 `t1-6-q8` · `CountTokens` 계약 `t2-5-q3`·`t4-1-q4`).
~~~

### Part 241

~~~text
⚠️⚠️⚠️ **중복 지표는 양방향으로 틀린다 — 0.167이 중복이고 0.294가 중복이 아니었다**(G-59). `t4-3-q8`↔`t3-3-q12`의 **0.294는 이 트랙 최고치인데 중복이 아니다**(서비스와 대체 경로가 다르고 겹친 것은 정직성 메모 문장 패턴이다 — 그래도 임계에 가까워 정답을 **범위 비대칭**으로 좁혔다). 반대로 `t4-3-q15`↔`t3-4-q8`의 **0.167은 수치가 임계의 절반인데 같은 주장**이었다 — 정답의 실질이 둘 다 「응답 데이터를 넣으면 호출 단계를 건너뛴다」였고 표현이 달라 토큰만 겹치지 않았다. **G-54가 「높아도 중복이 아닐 수 있다」였다면 이 배치는 그 반대이고, 상위 쌍은 수치와 무관하게 0.15 대까지 본문을 읽는다.** 그 축은 `기술 3.4.2`가 소유하므로 문항을 `기술 4.3.6`이 소유하는 **골든 데이터세트와 판정 지표의 대응**(충실성 = 프롬프트에 없는 정보 / 정확성 = 참조 응답 고려 / **유창성 내장 지표 부재**)으로 좁혔다 → 최고 쌍 0.294 → **0.222**(기존 쌍). ⚠️⚠️⚠️ **인접 Task를 저작하다 이미 릴리스된 문항의 사실 결함을 찾아 같은 PR에서 고쳤다**(G-60 · 루브릭 T6). 공식 동기화 페이지는 시나리오 표(「콘텐츠 또는 메타데이터 변경 → 재수집」) **옆에 별 절 `Metadata-only optimization`**을 두고 조건 셋을 적는다(`metadata.json`만 수정 · 콘텐츠 파일이 CSV 아님 · 변환 Lambda 미사용)이고 그 경우 **임베딩 모델 호출을 피한다**.
~~~

### Part 242

~~~text
`aip-t1-4-q12`는 지문이 첫 조건만 만족하고 둘·셋을 배제하지 않아 **오답 보기가 공식과 일치해 정답이 둘**이었고, 그 보기의 근거가 「임베딩이 재사용된다는 서술은 없습니다」로 **거짓**이었다 — ⚠️⚠️ **그 서술이 그 문항이 인용한 바로 그 페이지에 있다.** 「URL은 200인데 그 페이지에 그 사실이 없다」의 **변형**이고, 이번에는 **그 페이지가 정답을 반증**했다: **「인용 페이지가 그 사실을 담는다」로는 부족하고 그 페이지가 다른 보기도 지지하지 않는지 함께 본다.** 처리는 지문을 **CSV 데이터 소스**로 한정하는 것이고(공식이 「CSV는 메타데이터가 갱신되면 항상 재수집」으로 적는다) **정답 인덱스·보기 문구 불변**이며 `aip-t1-4.md`의 표와 자가 점검 Q3도 같은 결함이라 함께 고쳤다(문항 가드는 `.md`를 보지 않는다). ⚠️⚠️ **prescreen `explanation-long`이 이 트랙에서 처음 걸렸다**(G-61 — 451자·411자 > 임계 **400자**). **조건 셋이나 목록을 해설에 넣으면 넘는다**는 신호이고, 걷어낼 후보는 **오답 근거가 이미 다루는 문장**이다(`t1-4-q12`의 마지막 문장은 `W0`·`W2`가 적고 있어 중복만 사라졌다 — 451 → 389). 걷기 전에 그 내용이 오답 근거에 남아 있는지 단정한다. 둘을 줄여 **0/270문항(0%)로 복귀**했다. ⚠️ 생성기가 1차 초안에서 **길이 하한 2건**(`q4` 39 < 43 · `q7` 41 < 43 — **상한만 보는 가드였다면 통과했을 자리**)과 **정답 인덱스 배분 1건**(`{0:5,1:4,2:4,3:2}`)을 잡았다 — 배분 드리프트가 **여덟 배치 연속**이다.
~~~

### Part 243

~~~text
⭐ 측정: 문항 출처 **고유 13개 전부 `200 r=0`**(대조군 셋 재현) · G-84 전수(문항 출처 152개 ⊆ md 출처 167개, md 밖 0건) · 이 배치 출처 제목이 md 와 다른 항목 0건 · 교차 Task **34,425쌍 임계 이상 0쌍** · Task 내 1,890쌍 0쌍 · 평문 위반 0건 · prescreen 구조 플래그 0건 · 전수 정답 인덱스 72/72/72/54 · `foundational` 54/270(20.0%))으로 3,729, 🏁 **AIP-C01 도메인 5 배치 가드 8건**(`aip_questions_test.dart`의 `authoredTaskIds`에 2 Task 추가 = **Task 수 × 4**, 아홉 배치 연속 예측 일치. 문항 30개(작업 5.1·5.2)로 **AIP-C01 공식 Task 20개 전부 문항 저작**이고 누계 **300문항**이 전부 드래프트다 — AI가 할 저작은 없고 남은 것은 **사람의 검수·flip**이다. 기술 배분(실측 `Counter` 덤프)은 `5.1` 2·1·2·2·2·1·2·1·2 / `5.2` 3·3·2·3·4 — ⚠️ **균등이 아닌 이유가 절 두께가 아니라 소유 경계다**(G-101 과 다른 원인이다). 저작 전 270문항 전수 grep(G-53)에서 **51개 축이 이미 가르치는 층에 있었다** — 도메인 5가 다른 Task를 전부 교차 참조하기 때문이고, 중단 사유의 잘림 ↔ 컨텍스트 창 초과(`t4-3-q13`) · 429 둘과 400·408·424 재시도 비대상(`t4-3-q14`) · 유창성 지표 부재와 골든 데이터세트 대응(`t4-3-q15`) · 평가 네 종류(`t3-4-q7`) · 판정 모델 둘과 S3 보고서(`t3-4-q9`) · 토큰 수 세기(`t2-5-q3`·`t4-1-q4`) · 로깅 기본 꺼짐과 소급(`t1-6-q7`) · 버전 비교 화면(`t1-6-q10`) · 반복 인덱스 스캔(`t4-2-q5`) · 필터 연산자(`t4-2-q6`) · 결과가 적어지는 두 경로(`t1-5-q2`) · 리랭커(`t1-5-q10`·`t4-2-q4`) · Logs Insights(`t2-5-q14`) · X-Ray 데몬(`t2-5-q15`) · 드리프트(`t3-3-q15`·`t4-3-q7`)를 걷어냈다.
~~~

### Part 244

~~~text
⚠️⚠️⚠️ **중복 지표가 한국어 조사 때문에 과소 측정된다 — 이 배치의 가장 큰 발견이다**(G-63). `qcommon`의 토크나이저가 조사를 토큰에 붙여 세므로 `인덱스와` ≠ `인덱스를` ≠ `인덱스`가 되고, **`t5-2`는 파일 내부 105쌍이 전부 0.000**이었다. 교차 대조에 **조사를 벗긴 변형**을 더해 둘 중 큰 값으로 상위 쌍을 고르자 **원형이 놓친 실제 중복 둘**이 잡혔다 — `t5-1-q4`↔`t3-4-q12`(원형 0.167 / **조사벗김 0.357**, 둘 다 「평가 대상 모델 유형에 라우터와 전용 용량 모델이 든다」)와 `t5-2-q5`↔`t2-4-q3`(원형 **0.000** / 조사벗김 0.235, 둘 다 「요청 검증은 존재만 확인하고 유형·형식은 애플리케이션이 맡는다」). **G-59가 「지표는 양방향으로 틀린다」였다면 이번은 「지표의 토크나이저가 한국어에서 구조적으로 눈이 멀다」다.** ⚠️⚠️ **두 건 모두 예방 grep이 🔴로 표시한 축인데도 「그 주장은 비어 있다」고 판정한 오판이었다**(G-64) — **예방 grep은 「어느 문항에 그 낱말이 있다」만 알려 주고 「그 문항의 정답이 무슨 주장인지」는 알려 주지 않는다.** 🔴 축을 쓰려면 **그 문항의 정답 본문을 읽고** 판정한다(이 배치는 28문항을 읽어 소유 경계를 가렸다). 교체는 소유 판정으로 했다 — `q4`를 `기술 5.1.5`의 외부 RAG 소스 비교로, `q5`를 `기술 5.2.2`의 「지표는 얼마나를 주고 무엇이 잘렸는지는 중단 사유와 로그 본문이 준다」로 돌렸다.
~~~

### Part 245

~~~text
⚠️ 생성기가 1차 초안에서 **금지 문구 1건**(`묻지 않습니다`)과 **길이 하한 1건**(정답 34 < 최단 오답 35 — **상한만 보는 가드였다면 통과했을 자리**, 다섯 배치 연속)을 잡았다. ⭐ 측정: 문항 출처 **고유 23개 전부 `200 r=0`**(대조군 셋 재현) · G-84 전수(문항 출처 24개 ⊆ md 출처 40개, md 밖 0건) · 출처 제목이 md와 다른 항목 0건 · 교차 Task **8,535쌍 임계 이상 0쌍**(최고 0.200, 상위 6쌍 본문 확인) · Task 내 0쌍 · 평문 위반 0건 · prescreen 구조 플래그 0건 · **품질 신호 0/300문항(0%) 유지** · 전수 정답 인덱스 80/80/80/60 · `foundational` 60/300(20.0%))으로 **3,737**, **AIF 은퇴 URL 등재 2건**(`source_url_retired_test.dart` 의 `retiredUrls` — 2026-11-17 AIF 결함 정리에서 `vector-databases/`·`framework/sus_sus_region_a2.html` 를 등재했다. ⚠️ **그 배치가 이 줄을 올리지 않아 기준선 정본이 이틀 동안 3,737 에 멈춰 있었다** — 테스트 수가 바뀌면 **같은 PR 에서** 이 줄을 고친다)으로 **3,739**, **WA 문서 재구성 출처 교체 11건**(`retiredUrls` 11항목 — 항목 하나가 테스트 하나다.
~~~

### Part 246

~~~text
⚠️⚠️ **2026-11-16 에 AWS 가 Well-Architected 문서 세트를 재구성해** `framework/welcome.html`·`the-pillars-of-the-framework.html`·`framework/sec_permissions_emergency_process.html`·`framework/rel_planning_network_topology_…` 가 **404** 가 되고 pillar 가이드의 `welcome.html` 넷이 `framework/<pillar>.html` 로 넘어갔다. prescriptive-guidance 는 **개명 1 · 소멸 4**이고 `aws.amazon.com/security-agent/` 는 **제품 개명**(f.k.a. AWS Security Agent → AWS Continuum)이다. 손댄 콘텐츠 19파일이 대부분 **라이브**이고 정답 인덱스·보기·`verified` 는 전부 불변이다. ⚠️⚠️ **살아 있는 가이드 안에서도 지워진 페이지는 진짜 `404 r=0`** 이고 같은 가이드의 **없던** 슬러그는 `200 r=1`(인덱스)이라 **대조군을 함께 재야** 가른다. ⚠️⚠️ **framework 가이드는 BP 번호를 재배정했다** — `framework/sec03-bp03.html` 은 이제 「Analyze public and cross-account access」라 **번호로 매핑하면 멀쩡한 URL 로 엉뚱한 페이지를 인용한다**(비상 접근 BP 정본은 `security-pillar/` 판이다).
~~~

### Part 247

~~~text
⚠️ 같은 BP 라도 **본문이 재작성되면 인용 문장이 사라진다** — `framework/rel02-bp02.html` 에는 레포가 인용하는 「cost-effective backup」 이 없어 `reliability-pillar/` 판을 썼다. ⚠️ **URL 을 바꾸면 그 URL 이 업고 있던 사실을 하나씩 다시 센다** — 새 `framework.html` 에 「WA Tool 무료」가 **0건**이라 요금 페이지를 따로 달았다. ⚠️ **수집기가 URL 을 발명하지 않아야 한다** — 1차 전역 수집이 `audio/**/script.json` 의 `sourceExcerpt` 에서 각주 번호를 URL 에 붙여 가짜 **223건**을 만들었다. 실측·판정의 정본은 `docs/saa-review/2026-11-17-wa-restructure-source-audit.md`)으로 3,750, **백서 재소싱 가드 15건**(`whitepaper_resourcing_test.dart` 신설 — 대조군 3 + 되살아난 URL 2 + 재소싱 3 + 문항 삭제 2 + 유지 판정 1 + 귀속 짝 1 + 귀속 대조군 1 + 재작성 문장 1 + QPS 단위 1 + 구조 불변 1. 2026-11-17 WA 재구성 감사가 분류한 **백서 33자리** 가운데 **인용을 유지할 이유가 없던 자리만** 옮겼고 **백서를 추방하지 않았다**(고유 URL 31개 유지). ⚠️⚠️ **「백서」 토큰은 귀속 탐지기가 아니다** — 전수로 재니 `clf/t4-3` 의 **8자리가 걸렸고 전부 정당했다**(그 문항들은 **자료 종류로서의 백서**를 블로그·포럼과 나란히 묻는다).
~~~

### Part 248

~~~text
「기술」을 말하기 동사로 넣으면 **「기술 자료」·「기술 리소스」가 또 걸린다**(실측 3건). 최종 트리거는 **백서 + 조사 + 말하기 동사**이고 **거짓 양성 0 · 백서 출처가 있는 쪽에서 5건**(`aif-t2-3-q4` · `aif-t3-2-q12` · `saa-t2-5-q4`×3)을 찾는다 — 그 5건이 좁힘이 공허하지 않다는 대조군이다. ⚠️⚠️ **쓰는 자리의 수와 상태 메모가 달린 자리의 수는 다르다** — 되살아난 `aws-vpc-connectivity-options/` 두 페이지를 **2건**으로 보고했는데 메모가 달려 있던 자리는 **하나뿐**이었다(`aws-privatelink.html` 은 처음부터 메모가 없었다). ⚠️⚠️ **기존 가드 둘이 레드가 됐고 그것이 정상이다** — `mla_aif_p2_review_fix_test`·`saa_p2_review_fix_test` 가 「참인 인용을 지우는 것이 더 나쁘다」며 **그 백서 URL 을 리터럴로 묶어** 뒀다. 「상태를 적는다」는 **사람이 열 수 있는 정본이 없을 때**의 처리이고 있으면 그쪽이 낫다 — 판정이 바뀌었으니 **가드를 먼저 뒤집고**(지움이 아니라 옮김임을 정본 실재 단정으로 고정) 콘텐츠를 고쳤다. ⚠️ **URL 을 바꾸면 그 URL 이 업고 있던 사실을 하나씩 다시 센다**(G-67) — QPS 를 백서 줄에서 떼어 공식 쿼터 페이지로 옮겼더니 **본문이 아직 「ENI당」으로 적어** 참고자료와 단위가 어긋났다(공식은 **IP 주소당 UDP DNS 10,000 QPS** · **엔드포인트당 IP 6개** · 용량 **50%** 초과 시 인터페이스 추가 · ⚠️ **NLB 경유나 연결 추적 강제면 인바운드 1,500까지**).
~~~

### Part 249

~~~text
⚠️ 민감도는 **콘텐츠만 `git stash`** 해서 8건 레드로 확인했고 `verified` 는 보지 않는다. 실측·판정의 정본은 `docs/saa-review/2026-11-17-wa-restructure-source-audit.md` §5)로 3,765, **전 콘텐츠 검증 2단계(보정) 가드 411건**(자격증별 `<cert>_v2_fix_test.dart` 여덟 파일 신설 — clf 55 · saa 62 · soa 53 · scs 61 · dea 55 · mla 44 · aif 47 · aip 34. ⚠️ **합산은 세션 보고가 아니라 전체 스위트 실측으로 확정한다** — 보고 합이 411 인데 실측 총계는 **4,176**(3,765 + 411)로 맞았지만, 그룹 생성형 테스트가 섞이면 `test(` 수와 어긋난다. ⚠️⚠️ **1단계(검증) 세션은 콘텐츠를 한 글자도 고치지 않는다** — 그래야 2단계가 무엇이 검증 결과이고 무엇이 수정인지 가른다. 1단계 8편(`docs/audits/2026-11-17-full-verify/`)이 공개 문항 🔴 **17건**을 찾았고 **정답 인덱스를 바꿔야 하는 문항은 0건**이었다. ⚠️⚠️ **여덟 세션이 한 워킹트리를 공유하므로 파일 소유를 못박았다**(`01-PHASE2-CONTRACT.md`) — 자기 자격증 콘텐츠 + 새 가드 파일 하나만 고치고 **기준선 줄·전역 가드 등재·교차 자격증 수정·날짜 고정 맵은 컨트롤러가 한 곳에서** 한다.
~~~

### Part 250

~~~text
실측 결과 `verified` 변경 **0** · `correct` 변경 **0** · 금지 공유 파일 변경 **0**(문항 2,034개를 HEAD blob 과 대조). ⚠️⚠️ **공유 파일 레드 7건이 전부 설계대로 울린 것이었다** — 트립와이어 셋(`mla_aif_`·`scs_`·`soa_dea_question_propagation_test`)에 새 가드를 등재하고(네 가드 모두 **md 와 문항을 함께** 읽는 것을 실측 확인한 뒤 — 규칙을 옮길 이유가 없다), `soa_facts_test`·`soa_v11_topics_test` 의 **날짜 고정 맵**을 **요청서가 아니라 실제 md 프런트매터를 읽어** 맞췄다(요청은 `soa-t1-1` 을 손대지 않는다고 적었지만 파일은 갱신돼 있었다). ⚠️⚠️⚠️ **가드가 공식에 더 이상 없는 인용문을 굳히고 있었다** — `aif_facts_test` 의 G-40 단정이 `model-independent, single API access` 를 요구했는데 결정 가이드 2026-11-14 개정판에는 **그 결합형이 0건**이고 `through a single API` **2건** · `model-independent API access` **1건**으로 갈려 있다. **가드를 그대로 두고 콘텐츠를 되돌렸다면 거짓 인용을 복원**했을 자리다(대조군 `Bedrock` 168 로 추출 유효성을 먼저 확인). ⚠️ **`grep -iF` 가 그 페이지에서 제목 문자열조차 0건을 돌려준다** — 판정은 Python 으로 센다(메모리의 같은 함정이 재현됐다).
~~~

### Part 251

~~~text
⭐ **반대로 보고의 「없다」가 거짓이어서 고치지 않은 자리도 있다** — AIP 가 `aif-t4-1.md` 의 「미지정 시 Classic」 인용이 사라졌다고 적었지만, 그 문장은 가드 주석이 지목한 **`guardrails-contextual-grounding-check.html` 에 1건 실재**하고 AIP 가 본 `guardrails-tiers.html` 은 **다른 페이지**다(대조군 `Guardrails` 25 통과). 그 보존 가드가 바로 그 함정을 막으려고 2026-11-06 에 세워진 것이고 **또 막았다**. ⚠️ 계약 파일이 **다른 브랜치에만 커밋돼 새 브랜치 작업 트리에서 사라졌고** 보고 둘이 그것을 집어냈다 — 브랜치를 갈아타면 **공유 지시 문서가 따라오는지** 먼저 센다. ⚠️ **CLF 대본 5개 세그먼트는 텍스트만 고쳤다** — 재합성·`sourceHash`·`reviewStatus`·`audioApproved` 처리는 **같은 날 다음 PR 에서 했고**(바로 뒤 재합성 가드 항목) **청취 재승인·R2 발행만 사람 몫**이라 그때까지 라이브 mp3 는 옛 발화를 낸다)으로 4,176, **clf-t4-3 재합성 가드 10건**(`clf_t4_3_resynth_test.dart` 신설 — 대조군 2 + 해시 짝 2 + 문구 쌍 6. 2026-11-17 검증 2단계가 고친 발화 5세그먼트를 **Polly neural Seoyeon 으로 재합성**했다(loudnorm −16 LUFS · ID3 1개 · 7,971,789 bytes · sha8 `fe7d6e11` · speechChars 9,792 → 9,974) — 게이트가 **hard 2 → 0 (PASS)** 으로 닫혔다.
~~~

### Part 252

~~~text
⚠️⚠️ **「전 19편이 이미 stale」이 실측으로 확인됐고 범위가 더 넓다** — 대본 43편 중 `script.sourceHash` · `audio_meta.source.sha256` · 현재 md 의 sha256 **세 값이 일치하는 것은 이제 `clf-t4-3` 한 편뿐**이다(나머지 42편은 합성 이후 md 가 여러 배치에서 바뀌었다). `clf-t4-3` 의 해시는 **2026-07-03 판본**의 것이었고(커밋 이력 역추적) 그 뒤 평문화 두 배치·P1·P2·검증 2단계가 md 를 고쳤다 — **Python 게이트만 그것을 보고** `HARD stale` 두 건으로 막고 있었다. 전수 freshness 는 자격증별 재합성 배치가 와야 닫힌다. ⚠️⚠️ **md 의 sha256 을 Dart 가 계산하면 작업트리(CRLF)와 CI(LF)가 다른 값을 낸다** — `Path.read_text` 는 줄끝을 정규화하지만 Dart `readAsStringSync()` 는 하지 않고, 이 레포에는 `crypto` 의존이 없다(실측: pubspec 0건, Dart 는 저장된 해시 문자열만 비교한다). 그래서 freshness 를 해시가 아니라 **문구 쌍**(현행 문구가 md·excerpt **양쪽**에 있다 + 옛 문구가 excerpt 에 없다)으로 센다 — ①만 보면 excerpt 에 손으로 덧붙여도 통과하고 ②만 보면 지워도 통과한다. ⚠️⚠️ **`reviewStatus`·`audioApproved` 를 가드에 박지 않았다** — `approved` 는 사람의 청취 서명이라 상태를 단정하면 **사람의 재승인이 레드로 끝난다**(문항 `verified` flip 과 같은 함정).
~~~

### Part 253

~~~text
승인 ↔ 메타 정합은 `content_index_test` 의 동기화 단정이 **양방향으로** 지켜 승인 전·후 모두 녹색이다. ⚠️ **`sourceExcerpt` 는 보고서가 요구한 6개가 아니라 12개를 갱신했다** — 나머지 6개(seg001·009·012·017·027·046)는 **2026-10-26·27 평문화 배치부터 이미 낡아** 있었다(이탤릭·링크 평문화 · 표 · 참고자료). `sourceHash` 가 「현재 md 에서 왔다」고 선언하는 순간 나머지 excerpt 도 그 md 의 것이어야 하므로 전수로 맞췄다(범위 확장). ⚠️ **soft 가 6 → 7 로 하나 늘었고 그것이 정상이다** — `seg031: 수치 누락: 01` 은 md 가 「2027-01-01」로 적고 발화가 「2027년 1월 1일」로 읽는 **기존 seg014·seg030 과 같은 패턴**이다. ⚠️⚠️ **seg026 은 손대지 않았다** — 1단계가 든 자리지만 2단계 보고서가 「학습 조언이고 AWS 사실에 대한 서술이 아니다」로 **기각**했다(2026-11-06 사용자 판정 「재합성 범위는 **거짓인 곳**」). md 가 바뀌었으니 excerpt 만 맞추고 발화는 그대로 뒀다 — **보고서가 이미 판정한 것을 「놓친 자리」로 다시 고치지 않는다.** ⚠️ **발화 본문 54세그먼트가 한 글자도 바뀌지 않았음을 기계로 증명**했다(`sourceExcerpt`·`sourceHash`·`reviewStatus` 를 뺀 깊은 비교가 동일 + 발화 우선순위(table→`audioSummary`, 그 외 `enrichedScriptText`→`scriptText`)로 뽑은 목록이 동일).
~~~

### Part 254

~~~text
전수로 세니 2단계가 발화를 고친 대본은 **43편 중 clf-t4-3 한 편**이었다(보고서와 일치). ⚠️ 민감도는 변이 **5종 전부 레드 · 복구 sha256 3파일 일치**로 확인했다(excerpt 2 · meta 해시 · script 해시 · md 문구). ⚠️ **발행 게이트는 막히지 않는다** — `publish_audio.py --verify-all` 이 `find_approved()` 전수만 돌아 **37/37 PASS**(미승인 `clf-t3-8`·`clf-t4-3` 는 대상에서 빠진다). **이제 청취 재승인·R2 발행만 사람 몫이고 그때까지 라이브는 그 두 편을 노출하지 않는다**(`audioApproved: false` → 오디오 허브·재생 큐·학습문서 플레이어에서 모두 빠진다). ⭐ **같은 날 사용자가 청취 승인해 그 자리에서 R2 에 발행했다** — `reviewStatus` 3자리 `approved` + `audioSha8: 'fe7d6e11'` · 불변 키 `clf/clf-t4-3/fe7d6e11/lecture.mp3` 공개 URL **200 · Content-Length 7,971,789** 실측 · 발행 게이트 **37 → 38/38 PASS**. ⚠️⚠️ **순서가 중요하다** — `audioSha8` 을 기재한 채 R2 에 그 키가 없으면 **라이브가 그 mp3 에서 404** 를 낸다. 그래서 **발행이 main 릴리스보다 먼저**다(정순: 청취 → `reviewStatus` 3자리 → `publish --verify` → `content_index` → 릴리스.
~~~

### Part 255

~~~text
`publish_audio.py` 가 `approved` 만 발행하므로 승인이 발행보다 앞이라는 제약과 맞물린다). ⚠️ **R2 발행은 사람 몫이 아니었다** — wrangler OAuth 토큰이 이미 살아 있어(`r2 bucket list` 로 시도해 확인) AI 가 돌렸다. 「사람 몫」이던 것은 **청취 서명 하나**다(작업 소유권 원칙 2: 실행 가능 여부는 시도 후에만 판정한다). 남은 미승인은 **`clf-t3-8` 한 편**(2026-11-06 §P2-G)이었고 **같은 날 그것도 승인·발행했다**(`47d376c4` · 공개 URL 200 · Content-Length 10,885,053 · Range 206 · 발행 게이트 **38 → 39/39 PASS**) — 이로써 **CLF 19편 · SAA 20편 전부 승인 상태**다. ⚠️⚠️ **그 편은 재합성이 아니라 승인만 했으므로 `sourceHash` 를 올리지 않았다** — 2026-11-06 합성 이후 2단계 C-Y10 이 md 를 고쳤으니 해시를 현재 md 로 올리면 「이 대본이 현재 md 에서 왔다」는 **거짓 선언**이 된다(발화는 그 변경 전 판본의 것이다). 재합성할 때만 해시를 맞춘다. ⚠️⚠️ **보고서 범위 밖에서 한 건을 찾아 기록했다** — 2단계 보고서의 「발화 판정」 절은 **`clf-t4-3` 만** 읽었고 C-Y10(`t3-8.md` 에서 CloudShell 을 범위 외로)이 그 편의 발화에 닿는지는 보지 않았다.
~~~

### Part 256

~~~text
실측하면 `clf-t3-8` seg042 가 CloudShell 을 **「범주만 매칭해서 알아 두시면 되는 것들」 목록**에 넣고(공식 「범위 외」 목록에 있는 이름이다) 같은 음성 seg034 는 **「이 표에는 공식 범위 내 목록에 있는 이름만 남겼습니다」**라고 말한다 — **거짓은 아니지만 음성 내부에서 어긋난다.** 2026-11-06 사용자 판정(재합성 범위는 거짓인 곳)에 따라 고치지 않고 `content_index` 주석·인계문서에 남겼다. ⚠️ **md 의 범위 외 콜아웃은 애초에 대본에 들어가지 않았다** — `cf0e0a3` 이 md 에 그 줄을 **추가**했지만 그 배치는 `audioSummary` 만 손으로 고쳤고 `generate` 를 다시 돌리지 않았다(돌리면 풍부화가 날아간다). **md 에 새 블록을 더하면 그것은 대본에 자동으로 생기지 않는다** ⚠️⚠️⚠️ **그 승인이 기존 가드 하나를 레드로 만들었고 그것이 이 묶음의 가장 큰 교훈이다** — `clf_p2_review_fix_test` 의 「재합성 대기」 테스트가 `expect(meta['reviewStatus'], 'needs_human_review')` 를 **리터럴로 박아** 둬서 사람이 청취·승인하자 레드로 끝났다. 의도(「AI 가 approved 를 쓰지 않는다」)는 옳지만 그것은 **과정 규칙이고 파일로 검사할 수 없다.** 승인 전·후 모두 녹색이면서 의미가 남는 불변식으로 바꿨다 — **top 과 `script` 의 `reviewStatus` 가 같은 값이고 허용된 두 값 중 하나다**(반쪽만 올리면 `find_approved()` 와 `content_index_test` 동기화가 **동시에** 어긋나므로 그것이 진짜 결함이다).
~~~

### Part 257

~~~text
⚠️ **재합성 PR 에서 내 새 가드만 상태 단정을 피했고 같은 계열의 옛 가드는 보지 않았다** — 승인을 반영하기 전에 `grep -rn "needs_human_review\|audioApproved" test/` 로 그 자격증 가드 전수에서 상태 단정을 먼저 찾는다. ⚠️ **`flutter test | tail > file; echo EXIT=$?` 는 파이프 때문에 `tail` 의 종료 코드를 적어 실패를 `EXIT=0` 으로 보고한다** — 진짜 신호는 출력 안의 `Failing tests:` 줄이고, 리다이렉션은 **파이프 없이** 걸어야 `REAL_EXIT` 가 맞는다.)으로 4,186, **clf-t3-8 seg042 범위 외 정정 가드 1건**(`clf_p2_review_fix_test.dart` — 「잔여 범위 기록」 1건 신설 + seg042 대조군을 **판정 역전에 맞춰 다시 썼다**(테스트 수는 그 하나만 늘었다). 2026-11-18 사용자 지시 「고쳐」로 `clf-t3-8` 의 발화 한 자리를 고쳐 재합성했다 — CloudShell 을 「범주만 매칭해서 알아 두면 되는 것들」에서 빼고 **공식 범위 외 목록에 있다**고 말하게 했다(mp3 sha8 `65ebad6e` · 10,922,061 bytes · 30분 20초 · −16.4 LUFS · speechChars 13,741 · 발행 게이트 39 → **38/38 PASS**). ⚠️⚠️⚠️ **이 한 자리의 판정이 세 번 바뀌었고 그 경위가 요점이다** — ① 2026-11-06 보고서가 「seg042 가 CloudShell 을 범위 내로 말한다」고 적었지만 실측하면 **「범위 내」라고 말하지 않아** 과대 판정이었다(손대지 않음) ② 2026-11-17 2단계가 C-Y10 으로 md 를 고쳤는데 **그 보고서의 「발화 판정」 절은 `clf-t4-3` 만 읽어** 이 편의 발화가 범위 밖이었고, 실측하니 seg042 와 seg034 가 **음성 내부에서 어긋나** 있어 「재합성 범위는 거짓인 곳」 판정대로 기록만 했다 ③ 2026-11-18 **사용자 지시가 ②의 판정보다 앞서므로** 가드를 먼저 뒤집고 콘텐츠를 고쳤다.
~~~

### Part 258

~~~text
⚠️⚠️ **`sourceHash` 를 올리지 않은 것이 clf-t4-3 과 갈린 지점이다** — 그 편은 47/47 이 1:1 로 정렬해 해시를 맞출 수 있었지만, 이 대본은 현재 md 와 **블록 수가 다르다**(대본 60 seg ↔ `generate` 61 seg). `cf0e0a3` 이 md 에 더한 **범위 외 콜아웃이 새 `seg036` 이 되어 그 뒤가 한 칸씩 밀리고**(게다가 평문화 배치들 때문에 앞쪽도 거의 다 달라 「앞에서 excerpt 가 같은 구간」이 **seg000 하나뿐**이다) id 로 이식할 수 없다. 번호 재배정은 `test/` 가 세그먼트 id **13개**를 참조해 불가다. 해시를 올리면 **「이 대본이 현재 md 에서 왔다」가 거짓 선언**이 되므로, **재합성이라도 블록이 대응할 때만** 해시를 맞춘다. ⚠️ **이름을 지우지 않았다** — CloudShell 을 목록에서 빼면서 **범위 외임을 말하게** 했다(보기에서 그 이름을 만났을 때 가를 수 있어야 한다 — md 의 범위 메모와 같은 처리다). 그래서 가드가 **「클라우드셸 유지 + 「범위 외」 추가 + 「범위 내」 없음」 셋을 함께** 지킨다. ⭐ **「범위 외」는 CLF 발화 전체에 0건이었다** — 승인된 음성이 범위 외를 한 번도 말하지 않았다. 「」 괄호는 발화 43곳에 이미 쓰이지만 같은 음성 seg034 의 어투에 맞춰 **괄호 없이** 썼다. ⚠️⚠️⚠️ **고치다 같은 결함이 라이브 음성 세 편에 더 있는 것을 찾았다** — 2026-11-06 **C-Y9** 가 `t3-1`(CodeDeploy)·`t3-2`(Wavelength)·`t3-7`(Personalize) **md** 에 범위 메모를 달았지만 **음성 13세그먼트에는 전파되지 않았다**(md 는 네 편 전부 적고 음성은 네 편 전부 적지 않았다 — 「md 를 고치면 발화에 전파되지 않는다」의 네 번째 확인이다).
~~~

### Part 259

~~~text
**불변식으로 걸 수 없어**(지금 13건이 걸린다) **현재 수 13 을 대조군으로 고정**했다 — 누가 한 편을 고치거나 범위 외 이름을 새로 넣으면 양쪽으로 알린다. 세 편을 고치려면 **편당 재합성 + 사람의 청취 재승인**이 들고 그 동안 그 편이 비노출이 되므로 **사용자 판단 범위**다(지시받은 것은 seg042 하나였다). ⚠️ 게이트는 **hard 2 · soft 8 이 변경 전과 동일**하다 — 일부러 남긴 stale 둘이고 **HEAD 블롭으로 대조군을 돌려** 내가 늘린 것이 없음을 확인했다. ⚠️ 기계 증명 둘: **seg042 의 `enrichedScriptText` 와 `reviewStatus` 외에는 아무것도 바뀌지 않았다**(그 둘을 뺀 깊은 비교 + `sourceExcerpt`·`sourceHash` 리스트 동일) · **발화가 바뀐 세그먼트는 69개 중 seg042 하나**다)으로 4,187, **CLF 라이브 음성 세 편 범위 메모 전파 가드 1건**(`clf_p2_review_fix_test.dart` — 「잔여 범위 기록 13건」 대조군을 **불변식 둘로 교체**했다: 「각 이름의 **첫 언급** 세그먼트가 범위 메모를 단다」(개수 자리를 대체) + 「메모가 공식 목록 근거와 **남는 축**을 함께 말한다」(신규 1건). 2026-11-18 사용자 지시로 `clf-t3-1`(CodeDeploy)·`clf-t3-2`(Wavelength)·`clf-t3-7`(Personalize) **승인된 라이브 음성 세 편**을 고쳐 재합성했다(sha8 `cb128115`·`714840d0`·`382f716e` · 30분 45초·26분 12초·26분 42초 · 전부 −16.4 LUFS · id3 1개).
~~~

### Part 260

~~~text
⚠️⚠️ **13곳에 다 달지 않았다 — 문서당 한 자리다.** md 자신이 CodeDeploy 를 **8회** · Wavelength 를 **10회** · Personalize 를 **14회** 적으면서 범위 메모는 **표 바로 뒤 한 번**만 단다. 음성은 **선형**이라 그 편을 듣는 사람은 뒤의 언급 전에 이미 메모를 들었고, 13곳에 다 달면 한 편에서 같은 메모를 다섯 번 읽으며 **md 보다 더 말하게** 된다(문항은 각각 독립이라 반대로 **문항마다** 단다 — 2026-11-06 AIF Model Monitor·MLA Clarify 배치와 갈리는 지점이다). 그래서 발화 수정은 **세 자리**(seg035·seg033·seg029 의 `audioSummary` 끝)이고 가드도 **「언급마다」가 아니라 「첫 언급 세그먼트」**를 본다 — 개수를 박지 않으므로 뒤쪽 언급이 늘어도 깨지지 않고 **메모 없는 더 앞선 언급**이 생기면 깨진다. ⚠️⚠️ **`\uXXXX` 로 손으로 적은 한글 토큰이 넷 중 셋이 틀려 덤프가 조용히 0건을 돌려줬다**(「플」을 `\ud3c4`(포)로 적는 식으로 코드디플로이·웨이브렝스·퍼스널라이즈가 전부 깨졌다). 「알려진 양성 대조군 없는 0건은 결과가 아니다」가 그대로 재현됐다 — **한글은 리터럴로 쓰고 가드와 같은 수(mentions 14 · missing 13)를 먼저 단정**해 탐지기가 먹었는지 본다. ⚠️⚠️ **내 민감도 기대 행렬이 틀렸고 단정이 그것을 잡았다** — 메모를 통째로 지우면 「범위 외」가 든 세그먼트가 없어져 **A·B 가 함께** 레드인데 B 를 녹색으로 적어 뒀다.
~~~

### Part 261

~~~text
격리 결과는 ①②③ A·B 레드 · ④ **더 앞선 언급 삽입 → A 레드 · B 녹색**(배치 인식) · ⑤ **남는 축만 축약 → A 녹색 · B 레드**(내용 요구)로 두 가드가 서로 다른 것을 지킴이 증명됐다. ⚠️ **md 언급 개수도 추측해 주석에 적었다가 고쳤다**(7·7·8 → **8·10·14**) — 파생 수치는 세어서 적는다. ⚠️ `sourceHash` 는 세 편 모두 올리지 않았다 — 대본이 생성본보다 세그먼트가 **많고**(71↔63 · 61↔54 · 61↔54, `connectors` 가 넣은 연결문) 앞에서 같은 구간이 **1개**뿐이라 어느 md 판본과도 블록 단위로 대응하지 않는다(**재합성이라도 블록이 대응할 때만** 맞춘다 — clf-t3-8 규율의 두 번째 적용). ⭐ 게이트는 **hard·soft 줄이 기준선과 글자 단위로 같다**(added=0 removed=0, HEAD 블롭 대조군) · 발행 게이트 38 → **35/35 PASS**(미승인 세 편은 `find_approved()` 에서 빠져 릴리스가 막히지 않는다) · 대본 **43편 전수** HEAD 대조로 발화가 바뀐 세그먼트가 **정확히 셋**이고 `sourceExcerpt`·`sourceHash` 변경이 0건임을 증명했다. ⏳ **청취 재승인·R2 발행 대기 네 편**(clf-t3-1·t3-2·t3-7·t3-8 — 그때까지 비노출). ⭐ **같은 날 사용자가 네 편을 청취 승인해 R2 에 발행했다** — `reviewStatus` 3자리 `approved` + `audioSha8` `cb128115`·`714840d0`·`382f716e`·`65ebad6e`(clf-t3-8 은 하루 전 `47d376c4` 를 대체) · 불변 키 4개 공개 URL 전부 PASS · 발행 게이트 35 → **39/39 PASS** · 기준선·analyze 불변(4,188 · 0).
~~~

### Part 262

~~~text
이로써 **CLF 19 · SAA 20 전부 승인**이고 청취 대기는 0편이다. ⚠️ 승인 전에 `grep -rn "needs_human_review\|audioApproved" test/` 로 상태 단정을 먼저 찾았고 **CLF 승인 편수를 박은 단정은 0건**이었다(2026-11-17 설계대로 — `approvedAudioEntries` 가 `audioApproved` 로 걸러 `every` 단정이 자명하게 참이고, 숫자를 박은 것은 SAA 20편 하나뿐이다). ⚠️ 디스크 mp3 의 sha256·크기가 `audio_meta.audio` 와 일치하는지 단정한 뒤에야 상태를 올렸다(다른 파일을 승인한 것으로 만들지 않는다) · diff 는 **audio 12줄(4편 × 3자리) + content_index 4엔트리**뿐이다. ⭐ **같은 날 작업 문서를 정리하다 `docs/audio-content-review-guide.md`의 운영 지시 셋이 거짓인 것을 찾아 고쳤다** — ① 「재승인 전에는 `flutter test`가 실패해 라이브 노출이 막힌다」는 동기화 단정이 `e.audioApproved != metaApproved`로 **양방향**이라 틀렸다(미승인 4편 상태에서 4,188 녹색 실측 — 라이브를 막는 것은 **`audioApproved: false` 그 자체**이고 테스트가 잡는 것은 **반쪽 flip**뿐이다) ② §5 승인 절차가 `reviewStatus` **2자리**만 적어(top-level 누락) 그대로 따르면 가드가 결함으로 잡는 반쪽 flip이 된다 — 3자리 + **청취 → 3자리 → R2 발행 → `content_index` → 릴리스** 순서로 고쳤다 ③ §6이 **R2 분리 호스팅 이전 시대**라 `git add … lecture.mp3`·「pubspec에 경로 등록」을 적는데 mp3는 `.gitignore:42`로 **추적 0건**이고 pubspec이 선언하는 것은 `script.json`·`audio_meta.json`·`review_checklist.md` 셋이다.
~~~

### Part 263

~~~text
**가드가 없는 문서는 거짓이 오래 남는다** — 테스트 수는 불변이다)으로 4,188, **모의고사 라우트 자격증 전환 가드 2건**(`cert_exam_route_identity_test.dart` 신설 — 2026-11-18 라이브 점검에서 `/cert/SCS-C03/exam` 의 코드만 `AIF-C01` 로 바꾸면 **AIF 화면에 SCS 값(풀 240개·170분·6도메인)이 남던** 결함. `CertExamPage` 가 `_future = _load()` 를 State 생성 때 한 번만 부르고 라우트 빌더가 key 를 주지 않아 **같은 경로 패턴에서 State 가 재사용**됐다. `StudyDocPage` 라우트가 이미 쓰던 방식대로 두 모의고사 라우트에 `ValueKey(code/exam…)` 를 줬다. ⭐ **라우터 경유 렌더가 이제 된다** — `app_router_test` 의 「CertDetailPage 스택이 SelectionArea assert 로 깨진다」 주석과 달리 `ThemeScope` 로 감싸고 `runAsync` 로 에셋을 기다리면 `/cert/:code/exam` 이 렌더돼, 실제 증상 경로(라우터로 두 자격증 오가기)를 그대로 밟았고 수정 전 「AIF 90분이 보여야 한다」에서 정확히 레드였다(대조군 SCS 170분은 통과). ⚠️ **`ReviewListPage`·`ReportPage` 도 `late Future _future = _load()` 에 key 가 없는 같은 모양**이라 같은 결함 후보다(미검증))으로 4,190, **경로 파라미터 State 재사용 전수 가드 4건**(`route_param_identity_test.dart` 신설 — 위 후보를 실측해 **오답 목록·약점 리포트·Task 퀴즈·Task 시험 네 라우트 모두** 같은 결함임을 확인했다(렌더 대조군은 통과하고 정확히 「State 가 새로 만들어져야 한다」에서 레드).
~~~

### Part 264

~~~text
네 라우트에 `ValueKey(code/…)`·`ValueKey(code/taskId/…)` 를 줬다. ⚠️ **`PlanPage` 는 `didUpdateWidget` 으로, `CertDetailPage` 는 `build` 마다 `_load()` 를 불러 이미 안전했다** — 같은 모양인지는 `late Future _future = _load()` + key 없음으로 센다. ⚠️ **자격증 오디오 라우트(`cert/:code/audio`)는 테스트로 재현할 수 없다** — `audio_lecture` dart-define 이 꺼진 테스트 환경에서 redirect 가 홈으로 보낸다(그 페이지는 `build` 에서 `widget.cert` 를 직접 읽고 `initState` 에서 재생 큐만 바꾼다 — 미검증))으로 4,194, **굵게 안 인라인 코드 렌더 가드 5건**(`bold_inline_code_test.dart` 신설 — 파서 3(굵게 안 코드가 굵은 코드 스팬으로 갈라진다 · 코드로만 된 굵게 · 대조군: 기존 동작 불변) + 실제 콘텐츠 전수 1(굵은 스팬에 백틱 0 + 굵은 코드 스팬 > 1,000 대조군) + 렌더러 1(모노 · 700). 2026-11-18 라이브 점검에서 `aip-t5-2` 「시험 직전 요약」의 백틱이 글자로 보였고, 원인은 `markdown_parser.dart` 의 `\*\*([^*]+)\*\*` 가 굵게 구간 안을 **다시 파싱하지 않던** 것이다(전 자격증 md 약 2,400 구간 — 이번 flip 과 무관한 오래된 한계).
~~~

### Part 265

~~~text
굵게 안쪽만 코드·URL 로 다시 가르고 렌더러는 코드 스팬에 굵기를 유지한다(JetBrainsMono 700 번들). ⚠️ **콘텐츠는 한 글자도 바꾸지 않았다** — 고친 것은 파서·렌더러뿐이다)으로 4,199, **릴리스 플래그 동기 가드 2건 + 오디오 라우트 가드 1건(플래그 켠 CI 단계 전용)**(`release_flag_sync_test.dart` 신설 2 — 대조군 1 + 「릴리스가 켜는 dart-define 마다 CI 에 그 플래그로 테스트를 돌리는 단계가 있고 대상 파일이 실재한다」 1. `audio_route_identity_test.dart` 신설 1 — **`skip: !audioLectureEnabled`** 라 일반 `flutter test` 에서는 건너뛰고(**기준선에 세지 않는다**, 출력의 `~1`) CI 의 새 단계 `flutter test --dart-define=audio_lecture=true test/audio_route_identity_test.dart` 가 돌린다. ⚠️⚠️ **테스트 환경과 릴리스가 달랐다** — `pages.yml` 은 `--dart-define=audio_lecture=true` 로 빌드하는데 CI `flutter test` 는 플래그 없이 돌아 **라이브의 오디오 경로가 CI 에서 한 번도 검사되지 않았고**, `audio_runtime.dart` 주석도 「프로덕션 빌드는 미노출」로 낡아 있었다. 그 사이 **`CertAudioPage` 라우트의 State 재사용 결함**이 숨어 있었다 — `initState` 에서만 재생 큐를 바꾸므로 `/cert/CLF-C02/audio` → `/cert/SAA-C03/audio` 에서 큐가 CLF 로 남고 SAA 목록의 i 번째 행이 **CLF 의 i 번째 강의를 재생**한다(`pl.select(i)`).
~~~

### Part 266

~~~text
라우트에 `ValueKey` 를 줬다. ⚠️ **「테스트로 재현할 수 없다」는 시도 없이 내린 판정이었고 틀렸다** — `--dart-define` 은 `flutter test` 에도 그대로 먹는다. ⚠️ 플래그를 켠 채 **전체 스위트를 돌리면 안 된다** — 「기본은 꺼짐」을 단정하는 테스트(`audio_runtime_test`)와 충돌하므로 대상 파일을 명시한다(가드가 그것을 요구한다). ⚠️ 재생 큐는 웹 전용이라 VM 에서 `null` 이어서 큐 자체가 아니라 **State 가 새로 만들어진다(=`initState` 가 다시 돈다)** 를 단정한다)으로 4,201, **외부 리뷰 후속 가드 129건**(2026-11-18 — 판정 정본 `docs/saa-review/2026-11-18-external-review-followup-triage.md`. `question_structure_invariant_test.dart` 신설 5(대조군 1 + 뱅크 Task ID 1 + ID 전역 유일·접두사 1 + 필수 필드·보기 4개·정답 범위·`verified` bool·출처 1 + `wrongExplanations` 키 1) · `section_anchor_link_test.dart`를 CLF 19 Task에서 **`kContentIndex` 등재 전 자격증 142 Task**로 넓혀 +124(대조군 1 포함). ⚠️ **자격증별 구조 가드의 범위가 제각각이었다** — CLF 는 `clf_supplement_questions_test` 가 19 Task 중 **7개만** 봤고 문항 모델은 `correct` 누락을 **예외 없이 −1** 로 읽는다.
~~~

### Part 267

~~~text
새 가드는 **디렉터리에서 유도**해 드래프트까지 전 파일을 같은 규칙으로 센다(민감도: 범위 밖이던 CLF `t1-1` 의 `correct` 를 7로 깨자 정답 범위·오답 근거 키 두 단정이 함께 레드). ⚠️ **CLF 파일명에만 자격증 접두사가 없다**(`t1-1.questions.json` → `clf-t1-1`) — 그 분기가 실제로 쓰였는지 대조군이 단정한다. ⚠️⚠️ **SAA 360·SOA 300문항은 `section` 이 0개다** — 해설에서 학습문서 절로 가는 딥링크가 그 두 자격증에 없다. 콘텐츠 작업이라 가드는 「section 을 쓰는 자격증 집합」을 고정하고(달기 시작하면 깨져 알린다) Task별 단정은 그때부터 자동으로 앵커를 본다. ⚠️ 규칙은 **2,288문항 전수로 위반 0건을 먼저 확인한 것만** 넣었다(성립하지 않는 규칙을 넣으면 첫 실행이 거짓 레드다))으로 4,330, **SAA·DEA·MLA 가이드 동기화 가드 12건**(`guide_sync_saa_dea_mla_test.dart` 신설 — 자격증별 대조군·도메인/비중/overview·Task 제목과 지식·기술 수 각 1 = 9 + 교체 항목 2 + `QuickSuite` 0건 1. 가이드 동기화 가드가 CLF·SOA·AIF·SCS·AIP 에만 있던 것을 등재 8종 전부로 채웠다. 공식 ko 도메인 페이지 12개(전부 `200 r=0`)와 **바이트 대조**: SAA 189항목 중 4곳 · DEA 120 중 8곳 · MLA 133 중 0곳 → 교체 후 셋 다 0.
~~~

### Part 268

~~~text
⚠️ **SAA 4곳은 2026-11-17 검증 Y20 이 이미 찾고 공유 파일이라 넘긴 것**이었다(`Amazon QuickSuite` 는 공식에 없는 이름 — 공식은 `Amazon Quick`). DEA 8곳은 공식이 **약어로 줄인 서비스 이름**을 레포가 풀어 쓴 옛 판이었다. ⚠️ **페이지 형식이 둘이다** — DEA 는 `기술 1.1.1:` 번호 접두사, SAA·MLA 는 `관련 지식:`·`관련 기술:` 소제목 아래 무번호 목록이라 접두사만 보는 추출기가 SAA·MLA 에서 **0항목**을 돌려줬다(0건은 결과가 아니라 파서 의심 신호). ⚠️ 공식 DEA `기술 1.1.1` 은 **마침표로 끝난다** — 공식 그대로 넣었다. ⚠️ ALB 표기는 공식 세 곳 중 **한 곳이 이미 맞아** 「교체 뒤 개수 = 기존 + 교체 수」로 단정했다. ⚠️ DEA 문항 `skill` 태그 일부가 옛 문구를 인용하지만 **원래부터 256개 중 77개가 줄인 라벨**이라 공개 문항은 고치지 않았다. ⚠️ MLA-C02 가이드가 공개돼 있지만(한국어 응시 2027-01-14) 이 가드는 C01 을 본다)으로 4,342, **배포 기준점 가드 2건**(`deploy_version_stamp_test.dart` 신설 — 대조군 1 + 「빌드 뒤·업로드 앞에 `build/web/version.json`을 커밋 SHA·빌드 시각·실행 번호로 쓴다」 1. 외부 리뷰 후속 §6-2. 그동안 라이브가 어느 커밋인지 사이트에서 알 수 없어 콘텐츠 자산 md5 대조로 판정해 왔다.
~~~

### Part 269

~~~text
콘텐츠는 같은 커밋에 번들되므로 `commit` 이 곧 콘텐츠 버전이다. ⚠️ 워크플로는 VM 에서 돌릴 수 없어 `pages.yml` 을 문자열로 읽는 소스 가드다 — **단계 순서**(빌드가 `build/web` 을 다시 만들므로 빌드 뒤, 업로드에 들어가려면 업로드 앞)까지 단정한다)으로 4,344, **검수 원장 동기화 가드 11건**(`review_ledger_test.dart` 신설 — 대조군 1 + `assets/content` 의 자격증 디렉터리마다 「원장의 Task·문항 수 == 디스크의 verified 상태」 1 = 10(공개 문항이 없는 DVA 는 「원장이 없거나 비어 있다」로 통과). 외부 리뷰 후속 §3-3 을 **사용자 선택으로 Task 단위 원장**으로 해소했다 — `docs/review-ledger/<cert>.json` 에 Task별 **최초 공개일(`verifiedAt`)·공개 문항 수**를 두고 `review.mjs flip` 이 항목을 더한다(`node tool/review.test.mjs` 33 → **38**). 과거분 **142 Task 는 git 이력에서 복원**했다 — 각 문항 파일에 `"verified": true` 가 처음 들어온 커밋의 날짜이고(`ledger <cert> --init`, 이미 항목이 있으면 거부) 합계가 디스크 공개 문항 **2,288**과 같다. ⚠️⚠️ **CI 는 얕은 클론이라 git 이력을 볼 수 없다**(`actions/checkout` 기본 fetch-depth 1) — 그래서 가드는 이력을 계산하지 않고 **커밋된 원장**을 본다.
~~~

### Part 270

~~~text
⚠️ **git 에서 매번 바뀌는 값은 저장하지 않는다** — flip 커밋 해시·공개 후 수정 횟수는 저장하면 다음 커밋에서 조용히 낡으므로 `node tool/review.mjs ledger <cert>` 가 로컬에서 계산해 보여 준다. ⚠️ **「누가」도 저장하지 않는다** — flip 은 사람만 하는 규율이고 원장의 `reviewer` 값은 검증할 수단이 없다. ⚠️ **문항 JSON 2,288개는 그대로다**(명세서가 제안한 문항별 `review` 객체는 전 문항 diff + `verified` 와 같은 무게의 서명 필드를 하나 더 만든다). ⚠️ CLF 19 Task 의 공개일은 모두 **2026-06-06** 이다 — 초기 저작 때부터 `verified: true` 로 들어온 이력이고 git 이 그렇게 말한다)으로 **4,355**, **Android 플랫폼 골격 가드 8건**(`android_release_config_test.dart` 신설 — 대조군 1 + applicationId·namespace 1 + targetSdk 1 + minSdk 1 + 서명 1 + `.gitignore` 1 + manifest 1 + Kotlin 경로 1. 제품화 로드맵 **A1** 로 `flutter create --platforms=android --org kr.ai.leva .` 를 더했다. Android 빌드 구성은 VM 테스트로 실행할 수 없어 `web_hardening_test.dart`·`release_flag_sync_test.dart` 선례대로 **소스 문자열 가드**이고, 대조군으로 「파일을 실제로 읽었다」를 먼저 단정해 추출이 깨져 0건이 되는 거짓 통과를 막는다.
~~~

### Part 271

~~~text
⚠️ **`applicationId` 는 Play 에서 영구다**(삭제·재사용 불가) — `kr.ai.leva.awsdocs` 로 확정했고(2026-11-18) 바뀌면 Firebase 안드로이드 앱 등록과 구글 로그인 SHA 지문까지 어긋나므로 정확한 일치로 못박는다. **템플릿은 프로젝트 이름에서 `kr.ai.leva.aws_docs` 를 만들므로**(밑줄) `namespace`·Kotlin 소스 경로까지 함께 옮겨야 한다. ⚠️ **`minSdk 24`·`targetSdk 36` 은 리터럴로 고정한다** — 템플릿 기본값인 `flutter.minSdkVersion`·`flutter.targetSdkVersion` 을 두면 가드가 수치를 확인할 수 없고 제출 시점의 대상 API 수준을 소스에서 감사할 수도 없다. 실측값은 `FlutterExtension.kt` 의 **compileSdk 36 · minSdk 24 · targetSdk 36 · ndk 28.2.13676358** 이다(로드맵 §8-⑨ 해소). ⚠️ **릴리스 서명은 `android/key.properties`(gitignore)에서 읽고 없으면 debug 로 폴백**한다 — 폴백이 없으면 키 없는 환경(CI·새 클론)에서 `flutter build appbundle --release` 가 깨져 빌드 구성 자체를 검증할 수 없다(디버그 키로 서명된 AAB 는 Play 에 올릴 수 없으니 업로드할 빌드는 키가 있는 곳에서 만든다).
~~~

### Part 272

~~~text
⚠️ **main manifest 에 INTERNET 권한을 넣어야 한다** — 템플릿은 그 권한을 debug·profile manifest 에만 넣어서, 그대로 두면 설치된 릴리스 빌드가 Firestore·R2 에 닿지 못한다. ⚠️ **`flutter create` 는 범위 밖 둘을 건드린다** — `pubspec.lock` 을 대규모로 갱신하고(cloud_firestore 6.5.0 → 6.10.2 · firebase_core_platform_interface 7.0.1 → **8.2.0** 메이저, 반대로 meta·vector_math 는 내려간다) `.metadata` 에서 `platform: web` 항목을 지운다. 둘 다 원복했고, 이후 `flutter pub get` 은 lock 을 그대로 지킨다(= `create` 가 upgrade 에 준하게 동작한다는 뜻이다). `analysis_options.yaml` 의 `android/**` exclude 는 유지한다(`web/**` 을 제외하는 관례와 같고, 덕분에 `flutter analyze` 가 0건으로 남는다). ⚠️⚠️ **빌드 exit 1 이 「스트립 실패」가 아니라 「검증 도구 부재」일 수 있다** — Flutter 는 `apkanalyzer`(Android SDK `cmdline-tools`)로 심볼 분리를 확인하고, 없으면 `_isAabStrippedOfDebugSymbols` 가 false 를 돌려주며 `throwToolExit` 한다(`gradle.dart:659-669`, **건너뛰는 플래그가 없다**).
~~~

### Part 273

~~~text
AAB 를 직접 열면 세 아키텍처 전부에 `libapp.so.sym`·`libflutter.so.sym` 이 `BUNDLE-METADATA/` 아래 있어 **AGP 는 제대로 스트립했다**. cmdline-tools rev 23.0 을 **공식 매니페스트의 크기·sha1 과 대조해** 설치하니 같은 빌드가 **exit 0** 이 되고 **AAB 크기가 변하지 않았다**(62,487,524 바이트). 같은 부재가 `flutter doctor` 의 「Android license status unknown」 도 설명한다(`sdkmanager` 가 거기 있다). ⚠️⚠️ **로드맵 §8-⑥ 해소 — `PretendardVariable.woff2` 가 Android 에서 렌더된다**: 에뮬레이터 실측에서 폰트·자산 로드 실패 로그가 **0건**이고(대조군: 같은 추출에서 `I flutter` 15줄이 잡힌다 — 추출 실패가 아니다) 굵기가 단계별로 다르게 그려진다. 번들 폰트가 그 하나뿐이고 굵기를 `fontVariations(wght)` 로 주므로 디코드 실패면 나올 수 없는 그림이다. ⭐ 로그가 **`Using the Impeller rendering backend (OpenGLES)`** 라 적어, `pubspec.yaml` 주석의 「canvaskit 의 FreeType 이 woff2 를 디코드한다」는 **웹 엔진 근거와 다른 경로인데도** 양쪽이 모두 이 woff2 를 렌더한다는 것이 처음 확인됐다.
~~~

### Part 274

~~~text
⚠️ **에뮬레이터 함정 둘** — 헤드리스는 `-gpu swiftshader_indirect` 가 없으면 `sys.boot_completed=1` 인데도 `system_server` 가 뜨지 않아(서비스 목록에 `package`·`activity` 가 없다) 설치가 `Can't find service: package` 로 실패한다. **준비 판정은 `sys.boot_completed` 가 아니라 `service check package` 로 한다.** 그리고 `hw.ramSize=2048` 로는 API 36 + Play Store 이미지가 버티지 못해 `doCommitSession` 안에서 `ServiceNotFoundException: No service published for: persistent_data_block` 이 터지고 클라이언트에는 `Broken pipe (32)` 로 보인다 — AVD 설정을 고치지 말고 명령줄 **`-memory 4096`** 으로 올린다(`MemTotal 4,013,812 kB` 실측 후 설치 `Success`). ⚠️ **Firebase 미구성에서도 앱은 죽지 않는다** — `firebase_bootstrap.dart` 가 잡아 「cloud sync init 실패 — 로컬 전용으로 동작」 으로 뜬다(A3 가 끝나면 사라진다). 다만 `local_kv.dart:28` 이 네이티브에서 `MemoryBackend` 를 돌려줘 **기록이 남지 않으므로 A2 가 진짜 선결이다**)으로 **4,363**, **Android 로컬 저장소 가드 11건**(`file_kv_backend_test.dart` 신설 9 + `android_release_config_test.dart` 핀 가드 2.
~~~

### Part 275

~~~text
로드맵 **A2** — `local_kv.dart` 의 `defaultBackend()` 가 네이티브에서 `MemoryBackend` 를 돌려줘 **앱을 닫으면 학습 기록이 사라지던** 것을 파일 백엔드로 닫았다. ⚠️⚠️ **`shared_preferences` 를 쓰지 않는다** — 공식 문서가 "there is no guarantee that writes will be persisted to disk after returning, so this plugin must not be used for storing critical data" 라고 적는데 A2 의 완료 기준이 바로 **앱 강제 종료 뒤 기록 유지**다. 게다가 단일 저장소라 **매 탭 일어나는 progress 쓰기가 143KB 스냅샷까지 함께 다시 쓰게** 된다(문항 평균 **1,957바이트** 실측 — 15문항 29KB · 65문항 124KB · 75문항 143KB). ⚠️ **쓰기 패턴이 둘로 갈린다** — 스냅샷은 시험 시작 **1회**, progress 는 **매 탭**이다. 그래서 키마다 파일 하나를 두고, 열 때는 **파일 목록만** 읽고 내용은 첫 `read` 에서 읽는다(시작 비용이 저장량이 아니라 파일 수에 비례한다). 쓰기는 **임시 파일 → rename** 이라 중간에 죽어도 반쪽 파일이 남지 않는다(⚠️ **Windows 의 rename 은 기존 파일을 덮지 못해** 폴백이 필요하다 — Android 는 첫 시도가 성공한다).
~~~

### Part 276

~~~text
파일명은 키의 **base64url** 이다 — 세션 키에 `:` 가 들어가는데 **Android 파일명에 콜론을 쓸 수 없고**, `keys()` 가 원본 키를 주려면 되돌릴 수 있어야 한다. 빈 문자열은 **그대로 저장한다**(레포의 「지움」이 빈 문자열 쓰기이고 `sync_service` 의 `read(key) != value` 가 null 과 구별한다). ⚠️⚠️ **`defaultBackend()` 를 무조건 싱글턴으로 바꾸면 안 된다** — 초기화 전에는 지금처럼 **호출마다 새 `MemoryBackend`** 여야 한다. `home_page`·`cert_exam_page`·`exam_page` 의 주입구 주석이 그 성질에 기대고 있어(「VM의 defaultBackend()는 호출마다 별도 MemoryBackend라 주입구 없이는 심은 것을 페이지가 볼 수 없다」) 싱글턴이면 테스트 간 상태가 샌다. 그래서 `persistentBackendOrNull()` 이 **초기화된 경우에만** 인스턴스를 준다. ⚠️⚠️ **`path_provider_android` 를 2.2.23 에 고정했다** — 2.3.0(2026-04-06)부터 JNI 경로를 쓰는데 최신 2.3.1 에서 `ClassNotFoundException: Didn't find class "Landroid/content/Context;"` 로 디렉터리 조회가 실패한다(JNI **시그니처** 형식을 클래스 이름 자리에 넘긴다).
~~~

### Part 277

~~~text
**릴리스·디버그 양쪽에서 재현되므로 R8 축소가 아니라 상류 버그**이고 2.3.1 뒤로 수정판이 없다. 2.2.23 은 `path_provider: ^2.1.6` 의 제약 **`^2.2.5` 안**이라 `dependency_overrides` 가 필요 없다. 깨지면 `initLocalStorage()` 가 degrade 해 **A2 가 고친 바로 그 증상으로 조용히 되돌아가므로** 핀과 「lock 에 jni 계열 없음」을 쌍으로 고정한다(민감도 실측: 핀을 `^` 로 바꾸면 그 테스트만 레드). ⚠️ **의존성은 전부 추가뿐이다** — 기존 패키지 버전 변경 0 · 제거 0(핀 전 21개 → 핀 후 16개, `jni`·`jni_flutter`·`jni_util` 이 빠진다). `crypto` 가 전이로 들어왔지만 직접 의존이 아니라 import 하면 `depend_on_referenced_packages` 가 잡는다. ⚠️ **`main()` 이 `runApp` 앞에서 await 한다** — 네이티브에서 `defaultBackend()` 가 영속 백엔드를 주려면 이것이 먼저여야 하고, 뒤로 미루면 홈이 한 번 「기록 없음」으로 그려졌다 바뀐다. ⚠️⚠️ 그 대가를 **분해 측정했고 결과가 예상을 뒤집었다** — 비용은 **설치 직후 첫 실행에만 488ms 이고 그 뒤로는 3ms** 다. 분해하면 `ensureInitialized` 0.98ms · **첫 `getApplicationSupportDirectory()` 487ms** · 같은 호출 2차 0.8ms · 디렉터리 읽기 0.26ms(파일 0개)이고, 두 번째 실행에서는 **그 첫 호출마저 2.3ms**다(파일 2개에서 `open` 0.11ms).
~~~

### Part 278

~~~text
즉 범인은 `path_provider` 도 파일 읽기도 아니고 **첫 플랫폼 채널 왕복에 딸린 일회성 준비 비용**(플러그인 Java 클래스 최초 로딩)이라, 초기화를 첫 프레임 뒤로 옮겨도 **사라지지 않는다** — 옮기면 그 0.5초 동안 스플래시 대신 **빈 홈**이 보여 「기록이 사라졌나」로 읽히므로 지금 구조가 낫다. ⚠️ 측정은 헤드리스 에뮬레이터이고 실기기 측정은 아직 하지 않았다(`ensureInitialized` 가 1ms 인 것은 에뮬레이터가 전반적으로 느리지는 않다는 뜻이다). 계측 코드는 일회성이라 커밋하지 않았다. ⭐ **완료 기준을 문구 그대로 검증했다** — 에뮬레이터에서 SAA-C03 통합 모의고사(65문항) 시작 → 1문항 답 → `am force-stop`(프로세스 0) → 재실행에서 홈에 「진행 중인 SAA-C03 통합 모의고사 · 남은 2시간 9분 — 이어서 풀기」 배너가 떴다. 다크 모드 토글도 강제 종료를 건너 유지되고 **스크린샷이 sha256 픽셀 단위로 동일**했다)으로 **4,374**, **네이티브 외부 링크·복귀 신호 가드 10건**(`native_link_and_resume_test.dart` 신설 9 + `android_release_config_test.dart` 1. 로드맵 **A5** — 둘 다 네이티브에서 **아무 동작도 하지 않았다**: `open_link_stub.dart` 가 `void openLink(String url) {}`, `app_resume_stub.dart` 가 `const Stream<void>.empty()` 라 Android 에서 히어로 출처 칩을 눌러도 반응이 없고 복귀 시 동기가 돌지 않았다.
~~~

### Part 279

~~~text
⚠️ **조건부 분기는 순서가 계약이다** — `dart.library.js_interop` 이 먼저여야 웹이 web 판을 고르고, 네이티브가 `dart.library.io` 판을 고른다. io 판이 웹 빌드에 들어가면 `url_launcher` 의 플랫폼 코드가 끌려와 빌드가 깨지므로 가드가 **인덱스 순서까지** 본다. ⚠️ **`LaunchMode.externalApplication` 을 명시한다** — 기본 모드는 플랫폼이 정해 앱 내 웹뷰가 될 수 있는데 완료 기준이 「**브라우저로** 열린다」다. ⚠️ **동기 `void` 계약을 지킨다** — 호출부가 `onTap: () => openLink(widget.href)` 라 `unawaited` 로 띄우고 실패는 `appLog` 에 남긴다(조용히 삼키면 링크가 안 열리는 것을 아무도 모른다). VM 테스트에는 플랫폼 구현이 없어 `MissingPluginException` 이 나는데, 그 **예외가 전파되지 않되 기록은 남는다**는 것을 동작 테스트가 고정한다. ⚠️ 복귀 신호는 **`AppLifecycleListener`(의존성 0)**이고 **broadcast 여야 한다** — single-subscription 이면 두 번째 구독에서 「Stream has already been listened to」로 깨진다. `tester.binding.handleAppLifecycleStateChanged` 로 **inactive → resumed 전이를 실제로 일으켜** 신호 수를 센다(소스 가드가 아니라 동작 가드다).
~~~

### Part 280

~~~text
⚠️ `url_launcher` 는 **핀하지 않았다** — `url_launcher_android 6.3.35`(2026-11-17)가 `jni` 의존 없이 `flutter`·`meta`·`platform_interface` 뿐이라 A2 의 path_provider 와 다르다(lock 변경도 기존 버전 변경 0 · 제거 0 · 추가 8). ⚠️⚠️ **`kotlin.incremental=false` 를 켰다** — `:url_launcher_android:compileReleaseKotlin` 이 Windows 에서 `Could not close incremental caches ... *.tab` 로 **세 번 연속 재현 가능하게** 실패한다(캐시 디렉터리 삭제 · Gradle 데몬 정지 · 에뮬레이터 종료를 모두 해도 동일). 증분 캐시를 쓰지 않으면 그 파일 핸들 자체가 생기지 않아 같은 빌드가 **exit 0** 이 된다 — 증상을 덮는 것이 아니라 핸들이 생기는 지점을 없앤 것이다. ⚠️ **Linux CI 에서도 같은 문제가 나는지는 확인하지 않았다**(Windows 파일 잠금 문제로 보인다) — 지우기 전에 먼저 잰다. ⭐ **완료 기준을 실기기로 확인했다** — 에뮬레이터에서 히어로 칩을 눌러 `START u0 {act=android.intent.action.VIEW dat=https://aws.amazon.com/... cmp=com.android.chrome/…IntentDispatcher}` 가 뜨고 **Chrome 이 전면으로** 왔다(앱 내 웹뷰가 아니다).
~~~

### Part 281

~~~text
앱으로 돌아와도 크래시가 없다. ⚠️ **탭 좌표를 추측하면 엉뚱한 것을 누른다** — 진행 중 세션 배너가 홈 레이아웃을 밀어 내 첫 탭이 「이어서 풀기」로 갔다. `adb shell uiautomator dump` 로 접근성 트리에서 `AWS Certification (공식 자료, 새 탭으로 열기) -> [63,2139][475,2252]` 를 읽어 중심을 계산하는 쪽이 싸고 정확하다(Flutter 의 `Semantics` 가 `content-desc` 로 나온다). ⚠️ 에뮬레이터는 `service check package` 가 found 여도 **부팅 10초 시점이면 설치가 빈 오류로 실패**한다 — `package`·`activity`·`settings` 셋이 모두 뜨고 서비스 수가 300대로 안정된 뒤에 설치한다)으로 **4,384**, **런처 아이콘·스플래시 가드 7건**(`app_icon_splash_test.dart` 신설 — 대조군 1 + 스플래시 2 + 적응형 아이콘 1 + 픽셀 크기 1 + 기본 복귀 금지 1 + 생성기 존재 1. 로드맵 **A6-3·A6-4**. ⚠️⚠️ **브랜드 아이콘이 아예 없었다** — Android 뿐 아니라 `web/icons/*` 4종도 Flutter 기본(파란 F)이라 웹에서 「홈 화면에 추가」해도 파란 F 가 떴다. 둘을 **같은 자산**으로 맞췄다. ⚠️ **DESIGN.md 에 정사각 마크 규정이 없어**(워드마크 규정만) 사용자 승인을 받고 `home_header.dart` 의 헤더 마크를 그대로 확대했다 — 26×26 · 반지름 7(26.9%) · 글자 14px(53.8%) · accent `0xFF0E8175` · 흰 A Pretendard **w800**.
~~~

### Part 282

~~~text
⚠️ PIL 은 woff2 를 읽지 못하고 가변 축도 못 고른다 — `fontTools`+`brotli` 로 **wght=800 인스턴스 TTF** 를 뽑아 쓴다. 생성기 `tool/make_app_icon.py` 를 커밋해 재현 가능하게 두고 가드가 그 존재를 단정한다(재현 불가 바이너리를 레포에 두지 않는다). ⚠️ 적응형 아이콘 foreground 는 108dp 캔버스이고 마스크가 중앙 72dp(66.7%)만 남기므로 **그 72dp 를 헤더의 컨테이너로 보고** 글자 비율을 적용한다(그냥 확대하면 잘린다). ⚠️⚠️ **점검 문서의 A6-4 서술이 틀려 같은 PR 에서 정정했다** — 「다크에서도 흰색」이라 적었는데, `drawable/launch_background.xml`(흰색)만 보고 단정한 것이었다. **minSdk 24 라 실제로 쓰이는 것은 `drawable-v21/`** 이고 그쪽은 `?android:colorBackground` 라 `Theme.Black` 부모에서 **검정**이 나온다. 같은 이름의 파일이 둘일 때 하나만 읽으면 이렇게 된다. 실제 결함은 「앱 배경과 다르다」였다(라이트 `#FFFFFF` vs `#FBFAF8` · 다크 `#000000` vs `#14181F`). ⚠️ 색은 **웹 `theme-color` 와 `app_theme.dart` 의 accent 에서 읽어 비교**한다 — 숫자를 양쪽에 적어 두면 한쪽만 바뀌어도 아무도 모른다.
~~~

### Part 283

~~~text
⭐ 실측: 다크에서 첫 실행 스플래시 최빈색이 **(20,24,31)=#14181F 로 94%** 였고(고치기 전은 검정), 런처 서랍 스크린샷에서 **틸 원 안의 흰 A** 가 원형 마스크로 정상 렌더됐다. ⚠️ **남은 불일치를 문서에 적었다** — 스플래시는 **시스템** 테마를, 앱은 `ThemePrefStore` 저장값(키 없으면 **라이트**)을 따라 「시스템 다크 + 앱 라이트」에서 전환이 남는다. 웹은 `index.html` 의 JS 가 같은 키를 읽어 이미 닫혀 있다)으로 4,391, **터치 타깃 48dp 가드 19건**(`touch_target_test.dart` 신설 — 단위 5(48 박스 · 자식 도색 불변 · 띠 탭이 자식에 전달 · **48 밖은 거부** · 래퍼 없는 대조군) + 공통 위젯 9(**탭 영역 ≥48과 도색 불변을 쌍으로**) + 헤더 2(56 셸 수용 · 도색 간격 16px 보존) + 예외 2(GridChip 34 유지 · 그리드 간격 8dp 소스 가드). ⚠️⚠️ **점검 문서가 적은 미달 수치가 실제 탭 영역이 아니었다** — `uiautomator` 접근성 노드는 `FocusRing`의 4px 패딩을 포함하고 **그 띠는 `InkWell` 밖이라 눌리지 않는다**(헤더 아이콘 43.8 → 실제 **36**, 뒤로 버튼 38×42 → **30×34**). **접근성 트리 좌표는 스크린리더가 보는 노드이고 손가락이 닿는 영역이 아니다** — 레이아웃만 차지하고 히트테스트는 받지 않는 래퍼가 있으면 갈린다.
~~~

### Part 284

~~~text
⚠️⚠️ **처방은 도색 확대가 아니다** — Material 3 자신이 도색 40 + 타깃 48을 쓰고(`MaterialTapTargetSize.padded`) 그 구현 `_InputPadding`이 private이라 같은 렌더 객체(`RenderShiftedBox` + 중앙 강제 히트테스트)를 `lib/widgets/touch_target.dart`에 뒀다. **44는 간격 스케일에 없고 48은 있지만**, 그 44가 「정확하려고 길어진」 텍스트를 담은 버튼 5곳에 리터럴로 박혀 있어 일률 확대는 웹 레이아웃을 흔든다. ⚠️⚠️ **Material 원본의 `hitTest` 폴백에는 경계 검사가 없다** — 자기 영역 **밖**의 포인터도 자식 중앙으로 돌려보내므로 `size.contains`로 한정하고 「48 밖은 눌리지 않는다」를 단정했다. ⚠️⚠️ **간격은 쌍으로 바꾼다** — 래퍼가 요소마다 2px/side를 더하므로 인접 토큰을 한 단 내려(`Gap.sm`→`Gap.xs`) 도색 사이 16px을 보존하고, 헤더 collapse 예산은 `48 + Gap.xs == 44 + Gap.sm`이라 **값이 변하지 않았다** — 그래서 **기존 4,391건 중 깨진 것이 0**이다(스냅샷·collapse 테스트 포함). ⚠️ **`TouchTarget`은 `FocusRing` 바깥**이다(링은 도색 경계에 붙어야 하고 48+4=52 < 56이라 헤더 셸에 들어간다 — 안쪽에 두면 링이 48 박스를 감싸 56을 꽉 채운다).
~~~

### Part 285

~~~text
⚠️⚠️ **내 가드 하네스가 두 번 틀렸다** — 위젯 클래스를 주면 래퍼는 **자손**이라 `find.ancestor`가 0건이고(둘 다 받게 고쳤다), 단위 테스트의 `GestureDetector`는 **`deferToChild`라 빈 자식에서 히트테스트가 실패**해 `HitTestBehavior.opaque`가 필요하다. 그리고 `HeaderIconButton`의 **루트가 이제 TouchTarget**이라 그 rect는 48 박스여서 간격 보존은 **한 겹 안의 링(44)**을 재야 한다. ⚠️ **`py -c` 문자열에 백틱을 쓰면 bash가 명령 치환으로 삼킨다** — DESIGN.md 로그 행의 한 구간이 조용히 빈 문자열로 들어갔다(복구 후 단정으로 확인). 메모리 규율대로 **스크립트는 파일로 쓴다**. ⚠️ 문항 번호 그리드는 **34dp 유지 + 간격 4→8dp**다 — 2026-10-30 밀도 결정(65칩을 360px 9행에 맞춘 설계)을 되돌리지 않고 Material의 완화 조건(48 미만이면 최소 8dp 간격)을 맞추는 쪽이다)으로 4,410, **스크롤 끝 시스템 바 인셋 가드 19건**(`scroll_bottom_inset_test.dart` 신설 — 헬퍼 단위 4 + 렌더 3(러너 · 결과 · **인셋 0 대조군**) + 적용 전수 12(대조군 1 + 라우트별 10 + 제외 1). ⚠️⚠️ **점검 문서의 A6-2 판정이 두 곳 틀렸다** — 「큰 글자에서만 생긴다」는 **최상단 한 위치만** 본 결과이고(기본 글자 크기에서도 **스크롤 중간이면** 생긴다) **침범 자체가 결함이 아니다**: 침범량이 조건과 무관하게 **늘 정확히 inset 전체**인 것은 **스크롤 콘텐츠가 뷰포트 바닥까지 그려지는 정상 동작**이고, **제스처 바 안쪽을 눌러도 탭이 먹는다**(실측 — 시스템은 **스와이프만** 가로챈다.
~~~

### Part 286

~~~text
드래그 조작은 `AudioProgressBar` 하나이고 그것이 놓인 트랜스포트 바는 이미 `SafeArea(top:false)`다). 그래서 목표를 **「침범 0건」에서 「스크롤 끝 여백」으로** 바꿨다. ⚠️⚠️ **기준은 제스처 24dp가 아니라 3버튼 내비 48dp다** — 제스처 바는 반투명 핸들이지만 **3버튼은 실제 바가 화면을 가린다**(실측 inset **126px**, `overrideNonDecorFrame` y=2274). 그 기준으로 세면 **`Gap.xl4`(64)인 세 라우트만 안전**하고 `Gap.xl`(24) 다섯 · `Gap.lg`(16) 하나 · **0 하나**가 미달이었다 — 원인은 하나다: 레포가 **상단** 인셋을 `headerScrollInset`으로 여덟 파일에서 일관되게 처리하는데 **하단 짝이 없었다**. ⚠️⚠️ **`viewPadding`이 아니라 `padding`을 쓴다** — Scaffold가 `bottomNavigationBar` 있는 페이지에서 `padding.bottom`을 소비해 주므로 트랜스포트 바처럼 이미 `SafeArea`로 처리한 곳에서 **이중 여백이 생기지 않는다**(가드가 자격증 오디오의 **제외**를 단정한다). ⚠️ **`SafeArea`로 스크롤 영역을 자르지 않는다** — 스크롤 가능 높이가 줄고 바 위에 죽은 띠가 생긴다(고정 요소만 `SafeArea`). ⚠️⚠️ **`ExamView` 테스트에 `now`를 넘기지 않으면 결과 화면이 렌더된다** — `startedAt`이 과거라 제한 시간이 이미 지나 **자동 제출**되고, 그래서 내 「러너」 테스트가 실은 **결과 화면을 재고 있었다**(보기 탭이 0건으로 실패해 드러났다.
~~~

### Part 287

~~~text
기존 `exam_view_test`는 `now`를 고정한다). ⚠️ **uiautomator는 시스템 내비게이션 바도 노드로 보고한다** — `[0,2274][1080,2400]`를 콘텐츠로 세면 **「여백 0」이라는 거짓 측정**이 나온다(1차 before가 그랬다. 폭이 전체이고 `y1 >= navbar`면 제외한다). ⭐ 실측 before/after(3버튼 내비, 홈 맨 아래): 콘텐츠 끝 **2232 → 2106**, 하단 여백 **64dp → 112dp**(navbar 위로 42px → 168px)로 **정확히 inset 48dp가 늘었다**)으로 4,429, **Firebase Android 등록 가드 7건**(`firebase_android_options_test.dart` 신설 — 같은 프로젝트 1 + appId 플랫폼 세그먼트 1 + apiKey 가 web 과 다름 1 + web 전용 필드 부재 1 + **`currentPlatform` 이 android 에서 던지지 않음** 1 + **미등록 플랫폼은 여전히 던짐(대조군)** 1 + `cloudConfigured` 플랫폼 무관 1. A3 — 웹 전용으로 출발한 레포라 `firebase_options.dart` 에 web 엔트리만 있어 안드로이드에서 `UnsupportedError` 가 났다. ⭐ **사람 몫이 콘솔 여러 단계가 아니라 터미널 한 줄이었다** — firebase CLI 15.1.0 이 이미 설치·로그인돼 있었고(리프레시 토큰만 만료, `oauth2/v3/token` 400 → API 401) `apps:create ANDROID`·`apps:sdkconfig`·`apps:android:sha:create` 가 전부 있어서 **재인증 뒤 등록·설정 획득·SHA 등록을 AI 가 했다**.
~~~

### Part 288

~~~text
⚠️⚠️ **`google-services.json` 과 `com.google.gms.google-services` 플러그인은 쓰지 않는다** — 공식 문서가 `flutterfire configure` 는 **Crashlytics·Performance 를 쓸 때만** 그 플러그인을 넣는다고 적고, `firebase_core` 는 `initializeApp(options:)` 로 값을 코드에서 받는다. 그래서 A3 는 **파일 한 개**로 닫혔고, 네이티브 `FirebaseInitProvider` 경고 2건은 **설계대로 남는다**(json 을 넣는 쪽은 `.gitignore` 관례와 충돌해 다른 환경의 빌드를 깨뜨린다). ⚠️ **`firebase_options.dart` 의 키는 비밀이 아니다** — 공식이 "unique, but non-secret identifiers" 로 명시하고 레포가 web 키를 이미 커밋해 왔다(비밀은 키스토어·`key.properties` 이고 `.gitignore` 에 있다). ⚠️⚠️ **성공 경로에는 로그가 없다** — `initCloudSync` 는 실패만 `appLog` 하므로 완료 기준을 **「실패 줄이 사라졌는가」 + 「네이티브 로그가 늘었는가」** 두 축으로 쟀다: `have not been configured for android` **1 → 0**, 그리고 **`FirebaseApp: Device unlocked: initializing all Firebase APIs for app [DEFAULT]` 가 after 에만** 나타난다(`[DEFAULT]` 앱이 생성돼야 찍히는 줄 = `initializeApp` 성공의 직접 증거).
~~~

### Part 289

~~~text
⚠️ **`apps:android:sha:create` 가 SHA-1 에서 실패를 보고했는데 실제로는 등록됐다** — 판정은 `apps:android:sha:list` 로 하고, firebase CLI 는 **성공한 다음 명령에서 `firebase-debug.log` 를 지우므로** 원인을 사후에 볼 수 없다. ⚠️ **cp949 콘솔이 em dash 에서 또 죽었다** — 파일 쓰기를 stdout 보다 **앞에** 둔 구조라 결과는 멀쩡했다(stdout 은 ASCII 만))으로 4,436, **Android Google 로그인 가드 16건**(`android_google_signin_test.dart` 신설 — serverClientId 1 + 흐름 5(순서·idToken 부재·취소·전파·UnsupportedError) + `OnceInitializer` 3 + 플랫폼 분기 소스 가드 1 + **웹 번들 보호 2** + 로그인 실패 노출 4. A4 — `signInWithPopup` 은 웹 전용이라 **안드로이드에서는 로그인이 되지 않았다**. ⚠️⚠️⚠️ **의존성 하나가 라이브 웹에 3자 요청을 심을 뻔했다 — 이 배치의 핵심이다.** 앱 대면 패키지 `google_sign_in` 의 웹 구현(`google_sign_in_web`)은 **플러그인 등록 시점**에 생성자에서 `loadWebSdk()` 를 불러 `accounts.google.com/gsi/client` `<script>` 를 **조건 없이** 주입한다(패키지 소스 실측 — `init()` 을 부르지 않아도 받는다).
~~~

### Part 290

~~~text
웹은 Firebase 팝업 경로라 그 SDK 가 필요 없는데도 **모든 페이지 로드가 구글에 요청**을 하게 된다. 그래서 웹 구현이 없는 `google_sign_in_android`(`platforms: android`) + `google_sign_in_platform_interface` 만 의존하고 호출은 **그 패키지의 예제 앱이 쓰는** `GoogleSignInPlatform.instance` 직접 호출로 바꿨다(앱 대면 패키지를 쓰라는 federated 관례에서 **의도적으로** 벗어난 것이고 그 이유를 pubspec 에 적었다). ⭐ **판정을 번들로 실측했다** — `main.dart.js` 가 A4 이전 **3,263,238** → 앱 대면안 **3,271,818**(+8,580 B · GIS 마커 **3건**) → 채택안 **3,264,055**(+817 B · GIS 마커 **0건** · 웹 플러그인 등록기의 google import **0건**). 「웹이 안 바뀐다」를 추측으로 적지 않으려면 **A4 이전 트리에서 한 번 더 빌드**해야 했다. ⚠️ **분기는 `kIsWeb`이다** — `supportsAuthenticate()` 로 하면 공식이 요구하는 「`initialize` 를 다른 메서드보다 먼저, 정확히 한 번」을 어기게 되고 웹에서 초기화하려면 쓰지도 않을 clientId 설정이 필요해진다(`kIsWeb` 은 컴파일 시점 상수라 네이티브 분기가 웹에서 **죽은 코드로 제거**된다 — +817 B 가 그 증거다).
~~~

### Part 291

~~~text
⚠️ **초기화는 `OnceInitializer` 로 한 번만** 한다 — 공식이 "calling this method more than once will result in undefined behavior" 로 적고 `initialize` 가 **플랫폼 인증 이벤트 스트림까지 구독**하므로 버튼을 두 번 누르면 두 번 구독된다. **실패는 캐시하지 않는다**(캐시하면 한 번 실패한 기기는 앱을 다시 켜야 로그인할 수 있다) — 진행 중 호출은 공유해 동시 탭도 한 번이다. ⚠️ **`idToken` 은 `String?` 이다** — 없는데 조용히 끝내면 화면은 「동기 켜짐」인데 자격 증명이 없는 상태가 되므로 던진다. ⚠️⚠️ **로그인 실패가 화면에 닿지 않고 있었다** — 호출부가 Future 를 버려(`onPressed: ctrl.signIn`) 컨트롤러가 던지면 **unhandled async error** 가 되고 아무 변화가 없다. before 측정이 그것을 글자 그대로 보여 줬다: `UncaughtError: UnimplementedError: signInWithPopup() is only supported on web based platforms`. 취소는 실패가 아니라 null 이고, 문구 색 `warningText`/`surface2` 는 `theme_contrast_test` 가 이미 AA 로 단정하는 쌍이라 새 토큰이 없다. ⚠️ **로그아웃은 양쪽에서** 한다 — 공식이 "clients should not call authenticate to obtain a new GoogleSignInAccount instance until after a call to signOut" 로 적는다.
~~~

### Part 292

~~~text
⭐ **에뮬레이터 실측이 네이티브 경로를 증명했다** — `UnimplementedError` **1 → 0** · `CredentialManager` **0 → 11** · `TYPE_GOOGLE_ID_TOKEN_CREDENTIAL meets all filtering condition` · `GoogleSignInActivity` **표시됨(+457ms)** · 취소하면 내 코드의 **`Google 로그인 취소`** 줄이 찍힌다(크래시·UncaughtError 0건). ⏳ 계정이 없는 에뮬레이터는 시스템이 **자격 증명 입력 화면**까지 띄우고 거기서부터는 사람만 진행할 수 있다 — 로그인 성공·기록 내려옴은 사람 몫이다. ⚠️ **MSYS 가 `adb shell uiautomator dump /sdcard/ui.xml` 의 경로를 변형한다** — Git Bash 에서 `/sdcard/...` 가 `C:/Program Files/Git/sdcard/...` 로 바뀌어 **0바이트 파일**이 나오고 노드가 0건이 된다(`--base-href` 와 같은 계열). Python `subprocess` 로 부르면 bash 를 거치지 않아 멀쩡하다. ⚠️ **폰 폭에서는 헤더에 `설정` 기어가 없다** — 접근성 트리에 있는 것은 `메뉴`·`다크 모드` 둘뿐이고 동기 항목은 메뉴 시트 안에 있다(좌표·경로를 추측하면 엉뚱한 것을 누른다). ⚠️ `testWidgets` 본문에서 `debugPrint` 를 바꾸면 안 된다 — `debugAssertAllFoundationVarsUnset` 이 `addTearDown` 보다 **먼저** 돌아 실패한다)으로 4,452, **계정 삭제 가드 14건**(`account_deletion_test.dart` 신설 — 컬렉션 목록 2(비중복 + **드리프트**) + 흐름 9(순서·전수·로컬·사이드카·로그아웃·취소·클라우드 실패·Auth 실패·비로그인) + **watch 끼어들기 1** + 플랫폼 분기 소스 가드 1 + 진입점 1.
~~~

### Part 293

~~~text
규칙 테스트도 **3 → 5건**(node 쪽이라 이 수에 들지 않는다). A7 — Play 는 앱 안에서 계정과 관련 데이터를 지울 수 있어야 한다고 요구하는데 그 경로가 없었다. ⚠️⚠️ **Firestore 클라이언트 SDK 는 서브컬렉션을 나열할 수 없다**(`listCollections` 는 서버 SDK 전용) — 그래서 삭제는 **알려진 목록**(`kSyncedCollections` 여섯)을 돌 수밖에 없고 **목록이 낡으면 데이터가 조용히 남는다**. 컬렉션 이름이 `sync_service.dart` 에 리터럴로 24곳 흩어져 있어 가드가 **그 소스에서 집합을 뽑아 목록과 맞댄다**(새 컬렉션을 쓰면 먼저 깨진다). ⚠️⚠️ **순서가 안전 설계다** — 규칙이 `request.auth.uid == uid` 를 요구하므로 **Auth 를 먼저 지우면 그 문서를 영원히 지울 수 없다**(고아 데이터). 문서 → Auth 면 중간 실패에도 계정이 남아 재시도된다. ⚠️⚠️⚠️ **순서 가드가 실제 결함을 잡았다** — 문서를 지우면 `watchCollection` 이 변경을 내보내고 그 구독이 `sync()` 를 돌려 **삭제 도중에 reconcile 이 끼어든다**(로컬을 클라우드에 다시 써서 **방금 지운 문서를 되살린다**). 첫 단계를 `_onUser(null)` 로 바꿔(동기적 `_teardownTriggers()`) 닫고, **watch 를 켠 전용 테스트**가 그 회귀를 지킨다 — 켠 채로는 seed 가 reconcile 을 깨워 테스트 본문과 섞이므로 `sync()`+`pumpEventQueue()` 로 가라앉힌 뒤 로그를 비운다(나머지 테스트는 `liveWatch: false` 로 결정적이다).
~~~

### Part 294

~~~text
⚠️⚠️ **끝에 사이드카를 비운다** — `resetAll()` 이 남기는 삭제 표식이 그대로 있으면 **다음에 다른 계정으로 로그인할 때 그 계정의 클라우드 기록을 지운다**. 계정 삭제는 이 기기를 **동기 미경험 상태**로 되돌려야 한다. ⚠️⚠️ **내 테스트의 거짓 통과를 내가 잡았다** — `start()`·`signIn()` 을 부르지 않아 `ctrl.user` 가 처음부터 null 이었고 「성공 뒤 로그아웃 상태가 된다」가 **자명하게 통과**하고 있었다(setUp 에 로그인을 넣어 고쳤다). ⚠️⚠️ **대비 계산을 처음 틀렸고 레포 가드가 대조군이 돼 드러났다** — `0xAARRGGBB` 에서 **알파를 R 로 읽어** 이미 AA 로 단정된 `wrong`/`surface` 가 1.63(FAIL)으로 나왔다. 바로잡으면 `wrong`/`surface2` 가 **다크 4.40 으로 AA 미달**(라이트 4.82 통과)이라 패널의 「계정 삭제」는 **중립 톤**(`textMuted`/`surface2`, 이미 AA 가드에 있는 쌍)으로 두고 위험 톤은 다이얼로그 확인 버튼이 쓴다(레포 관례). ⚠️ **인터페이스를 넓히면 모든 fake 가 깨진다** — `AuthService` 에 `reauthenticate`·`deleteAccount` 를 더하자 A4 테스트의 `_ScriptedAuth` 가 컴파일 실패했고, 그 실패가 **Dart 컴파일러를 죽여 무관한 `accent_on_surface2_test` 까지 「loading 실패」로 보고**됐다(단독 실행은 통과 — 「전체 스위트의 로드 실패는 재현 전에 결함으로 보고하지 않는다」가 또 확인됐다).
~~~

### Part 295

~~~text
⭐ **규칙 테스트가 에뮬레이터 로그로 증명했다** — 타인 경로 삭제 시도에 `PERMISSION_DENIED: false for 'delete' @ L7` 이 찍혀 **규칙 7줄이 거부**함을 줄 번호까지 보여 준다(규칙은 `write` 만 적고 delete 를 따로 적지 않으므로 **삭제가 실제로 허용·거부되는지**를 못박아 둔다). ⚠️ `py -` 가 또 REPL 로 떨어져 멈췄다(이 레포에서 여섯 번째) — **스크립트는 파일로 쓰고 기존 파일 수정은 Edit 도구로** 한다)으로 4,466, **개인정보처리방침·계정 삭제 안내 가드 19건**(`legal_pages_test.dart` 신설 — 처리방침 11 + 삭제 안내 4 + 앱 안 링크 4. 로드맵 **A8** 1차. Play 는 처리방침 **공개 URL**(PDF·지역 제한·편집 가능 문서 불가)과 **앱 안 링크**, 그리고 앱을 다시 설치하지 않고 지우는 **웹 삭제 리소스**를 요구한다 — 둘 다 `web/` 의 정적 HTML 로 두어 빌드가 `build/web/` 에 그대로 복사한다(바이트 동일 실측). ⚠️⚠️ **처리방침이 코드와 어긋나는 것을 가드로 막는다** — 클라우드 기록 목록(`data-record`)을 `kSyncedCollections` 와 **집합으로** 맞대고, `lib/` 의 서비스 호스트가 처리방침에 적혀 있는지 보며, **`pubspec.lock` 에 Analytics·Crashlytics·Messaging·Installations·광고 SDK 가 없음**을 고정한다(넣으면 Data safety 답이 거짓이 되므로 이 테스트가 먼저 깨진다).
~~~

### Part 296

~~~text
⚠️⚠️ **민감도 측정이 거짓 통과 둘을 잡았다** — ① 메뉴 테스트가 **라벨만** 봐서 항목 값을 다른 동작으로 바꿔도 녹색이었고(그래서 `plugins.flutter.io/url_launcher` 채널을 가로채 **실제로 넘어간 URL** 을 센다. ⚠️ `appLog` 를 세면 0건이다 — 핸들러 없는 채널 응답이 fake async 안에서 끝나지 않는다) ② 삭제 페이지의 웹 경로 단정 `contains(kSiteBase)` 가 **canonical 태그가 그 문자열을 부분 문자열로 품어 자명하게** 통과했다(`href="$kSiteBase"` 로 좁혔다). ⚠️ **검증하지 않은 주장은 쓰지 않았다** — Google 로그인의 표시 이름은 「담길 수 있는」, Firebase Auth 의 IP 보관·180일 삭제는 「Google 이 밝힌다」로 귀속했다. ⚠️ 연락처는 `info@leva.ai.kr` 이고 **수신 여부는 DNS(MX `smtp.google.com`)로 확인할 수 없어 사람 몫**이다)으로 4,485, **Play 스토어 그래픽 가드 7건**(`store_assets_test.dart` 신설 — 대조군 2 + 아이콘 2 + 기능 그래픽 1 + 스크린샷 2. 로드맵 **A8-2**. Pillow 없이 Dart 로 PNG 의 IHDR·tRNS 를 읽고 아이콘은 **첫 픽셀**을 복원한다(첫 행 첫 픽셀은 어떤 필터 유형이든 원시 바이트와 같다). ⚠️⚠️ **`adb exec-out screencap -p` 는 RGBA PNG 를 낸다** — Play 는 스크린샷에 「24-bit PNG (no alpha)」를 요구하고, 가드가 6장 전부를 잡았다.
~~~

### Part 297

~~~text
알파가 전부 255 인지 확인한 뒤 RGB 로 바꿔 픽셀은 그대로다. ⚠️ **스토어 아이콘은 웹 `Icon-512.png` 로 대신할 수 없다** — 모서리를 둥글게 그린 RGB 이고 Play 는 「Full square」에 30% 마스크·그림자를 직접 씌운다("Don't round the edges of your final asset"). 그래서 PNG 리더 대조군이 그 웹 아이콘의 첫 픽셀이 accent 가 **아님**을 음성 대조군으로 단정한다. ⚠️ **IARC 설문 질문 문장은 공식 도움말에 없고 콘솔에서만 보인다** — 질문을 추측해 답하지 않고 답의 근거가 되는 앱 사실(텍스트 입력 필드 0건 · 권한 `INTERNET` 하나 · 결제·위치·광고·웹뷰 패키지 0건)을 실측해 표로 뒀다)으로 4,492, **앱 이름 「구름사다리」 일관성 가드 11건**(`brand_name_test.dart` 신설 — 이름 상수 2 + 옛 이름 부재 2(대조군 포함) + 층별 일치 6 + 헤더 워드마크 1. 로드맵 **A0** 의 앱 이름이 사용자 확정으로 닫혔다: Play 등록명 「구름사다리 — AWS 자격증 학습·모의고사」(23자, Play 한도 30자는 전각·반각 공통 — `answer/9859152`) · 런처·`short_name`·헤더 「구름사다리」 · 대상 18세 이상. ⚠️⚠️ **이름은 10개 파일 27곳에 흩어져 있었다** — Android `android:label` · `main.dart` 의 `title` · 웹 `<title>`·OG·Twitter·JSON-LD·`apple-mobile-web-app-title`·noscript `h1` · PWA 매니페스트 · 스플래시·헤더 워드마크 · 두 정책 페이지 · 테스트.
~~~

### Part 298

~~~text
하나만 남겨도 같은 제품이 두 이름으로 보이고 Play 는 삭제 페이지에 **스토어 등록명**을 요구하므로, `lib`·`web`·Android 매니페스트 전수에서 옛 이름 0건을 고정했다. ⚠️ **이름을 바꾸면 조사가 바뀐다**(「AWS Docs Roadmap은」 → 「구름사다리는」, 「…이」 → 「…가」) — 이름만 치환하면 문장이 틀리므로 구절 단위로 바꿨고, 메일 제목은 **URL 인코딩된 채** 링크에 있어 새로 인코딩했다. ⚠️ **공유 미리보기 `og-image.png` 에 옛 이름이 그림으로 박혀 있었고 생성기가 없었다** — `tool/make_og_image.py` 를 새로 만들어 같은 배치·같은 문구로 다시 그렸다. 그 과정에서 `instanced_font` 가 **PIL 이 열어 둔 TTF 를 Windows 에서 덮어쓰다** `OSError: [Errno 22]` 로 실패해 굵기별 캐시로 고쳤다. ⚠️ **헤더 워드마크는 단색이었다**(스플래시만 두 톤) — 사용자 확정대로 「구름」 본문색 + 「사다리」 accent 로 맞췄고 accent/bg 는 이미 AA 로 단정된 쌍이다. ⚠️ 스토어 스크린샷도 헤더에 옛 이름이 보여 재촬영했고, **앱 데이터를 비우지 않으면 앞선 촬영의 제출(정답률 2%)이 자격증 상세에 「최고 정답률」·「오답」으로 남는다**(`pm clear` 후 촬영). ⚠️ 연락처 `info@leva.ai.kr` 는 사용자 승인으로 시험 메일을 보내 **수신을 확인했다**(2026-11-20))으로 4,503, **한국어 어절 단위 줄바꿈 가드 37건**(`keep_all_test.dart` 신설 27 — 규칙 단위 · 조각 경계 · `Text.rich` 트리 · `Text` 위젯 · lib 전수 import · 실제 렌더 · 자간 보정 + `korean_line_break_survey_test.dart` 신설 10 — 주요 10개 화면을 라우터로 폰 폭(412dp)에 렌더하고 **화면의 모든 문단**을 줄 단위로 걸어 어절 중간 줄바꿈 0건).
~~~

### Part 299

~~~text
⚠️⚠️ **Flutter 3.47.2 에는 CSS `word-break: keep-all` 에 해당하는 설정이 없다**(`dart:ui` `ParagraphStyle` 실측) — 그래서 앱 전체가 한국어를 글자 단위로 끊었다(「덤|프」). 한글이 낀 글자 쌍 사이에 U+2060 을 넣고, lib 의 `Text(` 42개 파일 205곳은 **같은 이름의 `Text`(lib/widgets/text.dart)** 로 import 만 바꿔 돌렸다(호출부 불변). **하위 클래스로 만들면 안 된다** — `find.text` 가 바깥·안쪽 둘 다 `widget is Text` 로 잡는다. ⚠️ **테스트 환경은 `flutter_test_config.dart` 가 처리를 끈다** — 켜 두면 기존 `find.text` 244곳이 보이지 않는 문자 때문에 깨진다. ⚠️⚠️ **실측이 설계를 세 번 고쳤다**: ① 모든 비공백 쌍을 막으면 URL 「/」 뒤처럼 원래 끊던 자리까지 막혀 긴 덩어리가 엉뚱한 곳에서 잘렸다(「….com|/ko…」) → CSS keep-all 처럼 **한글이 낀 글자·숫자 쌍만** ② 「A · B」 구분자는 다음 줄이 「·」 로 시작했다 → 앞 공백만 U+00A0 ③ **넣은 문자도 자간을 받는다**(SkParagraph 가 글자마다 더한다 — ZWJ 도 같다, 실측) → 음수 자간 제목이 당겨져 끝 쉼표가 잘렸고, 자간이 0이 아니면 넣은 문자만 자간 0 조각으로 뗀다.
~~~

### Part 300

~~~text
⚠️ **테스트 환경 글꼴은 Ahem(상자)이라 한국어 폭 측정이 무의미하다** — 실제 폭은 `FontLoader` 로 Pretendard woff2 를 올려 쟀다. ⚠️ 조사 테스트의 민감도: 처리를 끄면 10개 중 9개 화면이 레드가 되고 **591곳**을 잡는다. ⚠️ **Python `write_text` 는 Windows 에서 줄끝을 CRLF 로 쓴다** — 바이트 앵커가 어긋났다(`autocrlf=true` 라 커밋은 LF 로 정규화된다). ⚠️ **편집 도구가 `\u2060` 이스케이프를 실제 문자로 바꿔 넣는다** — 소스에 보이지 않는 문자가 생겨 스크립트로 이스케이프를 지켰다)으로 **4,540**, **A6 체크리스트 가드 14건**(`android_ui_audit_tool_test.dart` 신설 9 — 대조군 1 + 판정/참고 가름 2 + 임계값 1 + 스크롤·고정 구분 1 + 회전 1 + 도달 대조군 1 + self-test 1, 그리고 `touch_target_test.dart`에 **A6-5~7 그룹 5건**. 2026-11-19 감사가 쓴 판정 스크립트가 **레포에 커밋되지 않아**(전수 검색 0건) 재점검이 막혀 있던 것을 `tool/android_ui_audit.py`로 되살리고 미점검 5화면·3조건을 돌았다. ⚠️⚠️ **무엇을 판정하고 무엇을 판정하지 않는지가 이 도구의 설계다** — 판정은 노드 좌표로 참·거짓이 갈리는 셋(화면 밖·클릭 겹침·상태바 침범)뿐이고 **터치 타깃과 내비 침범은 `INFO_KEYS`로 기록만** 한다(A6-1·A6-2 정정).
~~~

### Part 301

~~~text
가드가 그 가름을 단정하므로 누가 터치 타깃을 판정으로 올리면 먼저 깨진다. ⚠️⚠️⚠️ **측정 방법에서 고친 거짓 양성이 다섯이고 전부 「정상 동작을 결함으로 세던」 것이었다** — ① 스크롤 카드가 **글래스 헤더 뒤를 지나는** 겹침(그 영역을 탭하면 **헤더가 받는다**를 실측 → `scrollable` 컨테이너 소속 `in_scroll`로 레이어를 가른다) ② 같은 이유의 상태바 침범(고정 요소만 센다) ③ **`wm size`는 물리 크기만 줘서** 가로에서 오른쪽 요소가 전부 「화면 밖」이 된다(XML 루트의 `rotation`으로 교환) ④ **`navigationBarBackground`를 콘텐츠로** 세면 「여백 −48dp」가 나온다 ⑤ **`input swipe` 200ms는 fling이라 구간을 통째로 건너뛴다** — CLF 상세의 일정·리포트 카드를 세 번 놓치고 「그 화면에 없다」고 잘못 추정했다(**700ms로 끌면 끌린 만큼만** 움직인다). ⭐ **`--expect` 도달 대조군이 두 번 일을 했다** — 엉뚱한 화면의 「위반 0건」을 결과로 기록할 뻔한 것을 막았다(**도달하지 않은 화면의 0건은 결과가 아니라 측정 실패다**). ⚠️ **글래스 헤더 뒤의 노드를 탭하면 헤더가 받는다** — 자동 순회는 탭 전에 노드가 헤더 아래로 내려왔는지 봐야 한다(그러지 않아 엉뚱한 화면을 측정한 적이 두 번). ⭐ 16화면 전부 **판정 위반 0건**이고 3버튼 내비에서 홈 스크롤 끝 여백이 **+64dp**(A6-2의 after 값 y2=2106과 일치), 가로 914dp는 **768dp 임계를 넘어 헤더가 non-compact로 펼쳐지는 미점검 경로**이며(태블릿 800dp는 헤더 패딩 때문에 compact다), 문항 그리드는 칩 **33.9dp·간격 8.0dp**로 설계값과 같고 65칩 겹침 0이다)으로 **4,549**, **A6-5~7 터치 타깃 결함 6종 수정**(위 5건이 그 가드다 — 테스트 수는 가드 신설분에 이미 들어 있다).
~~~

### Part 302

~~~text
⚠️⚠️ **A6-1이 공통 위젯 9종을 고쳤지만 페이지가 직접 만든 표면은 그 목록 밖이라 그대로였다** — 아젠다 **체크박스 32×32dp**·텍스트 버튼 21.3dp·아이콘 버튼 40dp, 리포트 학습문서 링크 21.7dp·개념 칩 30dp, 결과 복기 링크 46.1dp. ⚠️⚠️ **체크박스는 노드가 아니라 손가락으로 확정했다** — ① 중심 탭은 먹고(대조군) ② **32dp 밖·48dp 안은 먹지 않았고** ③ 48dp 밖도 안 먹는다. 29개 항목을 지워 나가는 화면에서 가장 자주 눌리는 요소다. ⚠️ **전수 grep으로 범위를 확정**했다 — Material 기본 48dp를 끄는 세 설정(`MaterialTapTargetSize.shrinkWrap`·`minimumSize: Size.zero`·`VisualDensity.compact`)은 **`plan_agenda.dart` 한 파일**에만 있고, 그 설정은 도색을 줄이려는 것이므로 **그대로 두고 `TouchTarget` 래퍼만** 씌웠다. ⚠️⚠️ **수정 뒤 노드 수치가 한 글자도 바뀌지 않는다** — 아젠다의 48dp 미달 목록이 전후 모두 13건에 크기까지 같다(`Semantics`가 래퍼 안쪽이면 노드는 도색 크기로 남는다). **그래서 이 수정은 노드로 검증할 수 없고** 같은 지점을 눌러 비교해야 한다(위 ②가 먹는 것으로 확인). ⚠️ **레이아웃은 커진다** — 체크박스가 48dp를 차지해 항목 텍스트가 **8dp 밀렸고**(노드 x1 97 → 118) 인접 간격 토큰이 없어 보정하지 않았다(**웹에도 같은 8dp**).
~~~

### Part 303

~~~text
⚠️ `ReportPage`에 **`backend` 주입구**를 더했다(`HomePage`와 같은 사정 — VM의 `defaultBackend()`는 호출마다 별도 `MemoryBackend`라 심은 응시 기록을 페이지가 보지 못한다). ⚠️ 가드를 쓰며 배운 둘: **`examId`만 주면 `resolvePresented`가 그 Task 전 문항을 출제로 잡아** 13/15 = 87%가 되어 weak가 되지 않는다(`presentedQuestionIds`를 함께 준다) · **개념 처방 큐는 `!isCorrect && q.skill.isNotEmpty`**일 때만 그려진다)으로 **4,554**, **A6-4 잔여 — 네이티브 스플래시가 저장 테마를 읽는다 가드 9건**(`splash_theme_sync_test.dart` 신설 — 대조군 1 + 파일명 1 + 값·폴백 1 + 디렉터리 계약 1 + 테마 이름 1 + 고정색 1 + 웹 대조 1 + 측정 도구 1 + 버전·토글 1. A6-4 1차가 스플래시 **색**을 앱 배경에 맞췄지만 그 색이 `values-night/` 한정자로 **시스템** 다크를 따라서, 앱의 **저장** 테마와 어긋나는 조합이 남아 있었다. ⚠️⚠️ **`screencap` 루프로는 이 결함을 못 잡는다** — raw 전송이 캡처당 ~800ms 라 세 점만 찍히고 구간 경계가 보이지 않는다. **`screenrecord` + ffmpeg 로 30fps 전 프레임**을 훑어 「시스템 다크 + 앱 라이트」에서 **`#14181F` 가 1,867ms** 보인 뒤 `#FBFAF8` 로 튀는 것을 확정했다.
~~~

### Part 304

~~~text
⚠️⚠️ **구간이 셋이고 하나는 코드로 바꿀 수 없다** — 시스템 스플래시는 **프로세스가 시작되기 전에** WindowManager 가 그린다. 공식 `SplashScreen.setSplashScreenTheme` javadoc 이 "overrides and **persists** the theme"로 적는 대로 그것은 **다음** 콜드 스타트에 적용되므로, `onCreate` + **`onPause`** 둘 다에서 부른다(토글 **직후**가 어긋남이 가장 눈에 띄는데 `onCreate` 만 보면 토글 후 첫 재시작이 옛 테마로 뜬다). ⭐ **측정이 수정 범위를 줄였다** — `NormalTheme`(`?android:colorBackground`, 흰색·검정) 구간은 **30fps 전 프레임에서 관측되지 않아**(시스템 스플래시가 Flutter 첫 프레임까지 유지된다) `window.setBackgroundDrawable` 을 **넣지 않았다**. ⚠️⚠️⚠️ **1차 구현이 틀린 디렉터리를 봤고 가드가 그 틀린 판정을 굳히고 있었다** — `path_provider_android` 2.2.23 `PathProviderPlugin` 을 grep 한 결과가 `52: getApplicationSupportPath() {` / `58: return PathUtils.getDataDirectory(context);` 로 나와 **6줄 차이라 한 메서드로 읽었는데**, 실제로는 두 메서드가 붙어 있고 **`support` 는 `getFilesDir()`(= `<dataDir>/files`)** 이고 `getDataDirectory()`(= `<dataDir>/app_flutter`)는 **`documents` 쪽**이다.
~~~

### Part 305

~~~text
네이티브가 빈 디렉터리를 보고 **항상 라이트로 폴백**했는데 가드는 「`getDir("flutter"` 를 쓴다」를 단정해 **초록이었다** — 가드를 먼저 뒤집고 구현을 고쳤다. **grep 조각의 줄 번호로 함수 경계를 추론하지 않는다.** ⚠️⚠️ **1차 실측의 해석도 틀렸다** — 「앱이 라이트」라고 읽었지만 앱은 다크였고 **스플래시만** 라이트였다. 원인은 측정 스크립트가 **토글 결과를 확인하지 않은 것**이고, 토글 버튼 라벨은 **현재 상태의 반대**를 가리키므로(라이트면 「다크 모드」) **라벨로 상태를 추정하면 안 되고 배경색으로 확인**해야 한다. ⚠️ **파일명은 Kotlin 상수로 두고 Dart 가드가 `base64Url.encode(utf8.encode(ThemePrefStore._key))` 와 맞댄다** — 에뮬레이터가 production 이미지라 `adb root`·`run-as` 가 둘 다 거부돼 저장 파일을 직접 볼 수 없고, 런타임 계산을 하면 그 계산이 Dart 와 같은지 아무도 검증하지 못한다. ⚠️ **주석이 자기 가드에 두 번 걸렸다**(night colors.xml 의 「이 둘을 여기 두면 안 된다」 · Kotlin 의 「`getDir(…)` 가 아니다」) — 선례대로 가드를 풀지 않고 금지를 `name="…"` 정의로 좁히거나 문구를 바꿨다. ⚠️ 공식 javadoc 이 **"the theme name must be stable across versions"** 라고 경고하므로 `SplashThemeLight`·`SplashThemeDark` 두 이름을 가드가 고정한다(바꾸면 **이미 설치된 기기**가 업데이트 후 스플래시를 못 찾는다).
~~~

### Part 306

~~~text
⭐ **민감도 변이 7종 전부 레드**, 복구 후 sha256 전부 일치. ⭐ **다섯 조합 실측 전부 OK**이고 가장 강한 증거는 **「시스템 라이트 + 앱 다크 → 스플래시 다크」** 다 — 리소스 한정자만으로는 나올 수 없는 결과다. 남는 한계 둘은 고칠 수 없다(설치 직후 **첫 실행** 한 번 · **API 31 미만**). 측정 도구는 `tool/android_splash_trace.py` 로 커밋했다(`--self-test` 포함 — 스플래시는 **노드가 없는 단색 화면**이라 `android_ui_audit.py` 의 접근성 노드 판정으로는 아무것도 보이지 않는다))으로 **4,563**, **D1-a Android 오디오 재생 가드 10건**(`native_audio_backend_test.dart` 신설 — 대조군 1 + 이벤트 매핑 5 + 플랫폼 게이트 2 + 조건부 import 계약 2. 로드맵 D1 의 앞 절반으로, Android 에서 **승인된 강의 39편이 통째로 숨어 있던** 것을 재생 가능하게 했다. ⭐ **기존 경계가 그대로 재사용됐다** — `AudioBackend`·`MediaSessionBackend` 가 추상 인터페이스이고 `AudioController`·`MediaSessionBinder`·`LecturePlaylist` 가 순수 Dart 라 **한 줄도 바뀌지 않았다**(새로 쓴 것은 `NativeAudioBackend` 와 `audio_runtime_io.dart` 둘뿐이다).
~~~

### Part 307

~~~text
⭐ URL 도 공짜였다 — `lectureAudioSrc` 가 승인분을 **R2 절대 URL** 로 주므로 네이티브가 그대로 `setUrl` 한다. ⚠️⚠️ **`dart.library.io` 분기는 VM 테스트도 고른다** — 지금까지 비웹은 stub(→ `audioRuntime == null`)이었고 그 성질에 기대는 가드가 있어서, 게이트 없이 io 판을 넣으면 **Windows·CI 의 `flutter test` 가 `AudioPlayer()` 를 만들어** 깨진다(민감도 변이에서 **전체 스위트 3건 레드 + 컴파일 에러**로 확인). 그래서 런타임 getter 가 플랫폼을 먼저 보고, 판정은 **순수 함수**로 뺐다 — `Platform.isAndroid` 를 직접 쓰면 **VM 에서 영원히 false 라 한쪽 분기만 증명된다**(`shouldShowLecturePlayer`·`flip_allowlist.dart` 와 같은 관례). ⚠️⚠️ **`just_audio` 의 `play()` 는 「재생이 끝날 때까지」 완료되지 않는 Future 다**(공식 문서) — `AudioController.play()` 가 그것을 await 하므로 그대로 두면 **트랙 하나가 끝날 때까지 호출이 매달린다.** 웹의 `<audio>.play()` 는 "재생 시작" Promise 라 **같은 인터페이스 뒤에서 의미가 갈리는 자리**이고, await 하지 않고 실패를 이벤트로 알린다.
~~~

### Part 308

~~~text
⚠️ **`completed` 를 `playing` 보다 먼저 본다** — just_audio 의 `playing` 은 재생 "의도"라 끝난 뒤에도 true 로 남을 수 있어, 순서를 뒤집으면 **끝난 트랙이 계속 재생 중으로 보이고 `PlayMode.autoAll` 의 자동 전환이 돌지 않는다**. ⭐⭐ **웹 번들 오염은 A4 와 질적으로 달랐다** — A4 의 `google_sign_in` 은 웹 구현이 **등록 시점에** 3자 스크립트를 조건 없이 주입했지만 `just_audio_web` 의 `registerWith` 는 **대입 한 줄**이고 `document.createElement('audio')` 는 `Html5AudioPlayer` 의 **필드**라 플레이어를 만들 때만 실행된다(우리 웹은 만들지 않는다). 실측 `main.dart.js` **3,280,274 → 3,281,641(+1,367 B · 0.04%)** · just_audio 마커 **0건** · 대조군(`aws-audio.leva.ai.kr` 1건)으로 grep 유효성 확인 · APK 61.0 → **63.5MB**. ⚠️⚠️ **백그라운드 재생이 포그라운드 서비스 없이도 유지됐다**(에뮬레이터 — 홈 키 15초 뒤 `state:started`, 서비스 0개) — **D1-b 의 근거는 「멈춘다」가 아니라** ① 메모리 압박 시 우선 회수 ② 잠금화면·미디어 버튼 부재다. ⚠️⚠️ **측정 방법에서 두 번 틀렸고 둘 다 「화면은 멀쩡한데 스크립트가 못 본」 경우다** — ① uiautomator XML 속성 순서가 `index,text,…,content-desc` 라 `(?:content-desc|text)` 로 쓰면 **앞의 빈 `text=""` 를 먼저 잡아** Flutter 노드가 전부 걸러진다(0건) ② 탭 대상이 **글래스 헤더 뒤**(상단 ~210px)면 헤더가 받는다(A6 에 적힌 함정인데 이 스크립트에만 필터를 빠뜨렸다).
~~~

### Part 309

~~~text
⭐⭐ **그리고 재생 위치는 접근성 트리에 아예 없다** — Flutter `Text` 가 Semantics 로 올라가지 않아 `0:00` 만 잡혔고 실제 화면은 **`3:53 / 30:08` 에 「재생 중입니다」**였다. **스크린샷이 유일한 판정 수단이다**(A6 의 「접근성 노드는 손가락이 닿는 영역이 아니다」와 같은 계열). ⭐ 재생 증거 셋: `ExoPlayerImpl Init [AndroidXMedia3/1.4.1]` · `MediaCodec adapter for track type audio` · `dumpsys audio` 가 우리 pid 를 **`state:started` `USAGE_MEDIA` 24kHz** 로 인식. ⚠️ Android 빌드의 `audio_lecture` 플래그는 **D1-b 의 마지막 단계**라 아직 켜지 않았다 — 검증은 플래그를 켠 **로컬 전용** APK 로 했다)으로 **4,573**, **D1-b 백그라운드·잠금화면 가드 38건**(`audio_service_session_test.dart` 신설 27 + `android_audio_service_manifest_test.dart` 신설 11. `_NoopMediaSession` 을 `audio_service` 구현으로 갈아끼웠고 **`AudioController`·`MediaSessionBinder`·`LecturePlaylist` 는 또 한 줄도 바뀌지 않았다**. Android 릴리스 빌드 스크립트(`flutter_app/tool/build_android_release.ps1`)를 커밋해 `audio_lecture` 를 켜는 단일 출처로 뒀다 — 웹은 `pages.yml` 이 켜고 그 동기는 새 가드가 `pages.yml` 과 맞댄다.
~~~

### Part 310

~~~text
⚠️⚠️⚠️ **릴리스 빌드에서만 잠금화면이 통째로 없었고 그것이 이 배치의 핵심이다** — Flutter 의 Gradle 플러그인이 릴리스에 `isShrinkResources = true` 를 켜는데 audio_service 는 알림 아이콘을 **런타임 이름 조회**(`getResources().getIdentifier`)로 찾아 축소기가 드로어블 7개를 전부 지웠고, SDK 33+ 에서 `MediaControl.stop` 은 **CustomAction** 이라 `IllegalArgumentException: You must specify an icon resource id` 가 **`setState` 전체를 중단**시켰다. 증상은 「오디오는 재생되는데 알림도 포그라운드 서비스도 잠금화면도 없다」(`state=NONE(0)` · `metadata: null` · `startForegroundCount=0`)라 **재생만 보면 성공으로 보인다**. `res/raw/keep.xml` 로 고정했다. ⚠️⚠️ **파일 이름으로는 가를 수 없다** — 축소기가 경로를 `res/-B.png` 꼴로 줄여 **지워진 것과 이름만 바뀐 것이 같아 보인다.** 판정은 `aapt2 dump resources` 의 **자원 테이블**이고 대조군이 필수다(audio_service 0 → 7 · ic_launcher 3 불변). ⚠️⚠️ **디버그 빌드에는 축소가 없어 이 결함이 보이지 않는다** — 미디어 세션 검증은 반드시 릴리스로 한다.
~~~

### Part 311

~~~text
⚠️ **우리가 만든 알림 아이콘도 같은 경로로 찾는다**(`androidNotificationIcon` → `getIdentifier`)라 keep 규칙에 함께 넣어야 한다. 가드는 **우리가 내보내는 모든 `MediaControl.androidIcon` + 알림 아이콘이 keep 규칙에 덮이는지**를 기계로 맞댄다(플러그인이 아이콘 이름 규칙을 바꾸면 먼저 깨진다). ⚠️⚠️ **잠금화면 제목이 비어 있었다** — `nowPlaying` 을 부르는 곳이 `study_doc_page` **하나뿐**이라 오디오 허브·자격증 오디오 페이지로 재생을 시작하면 `metadata: null` 이었다(웹도 같은 구멍이고 네이티브만 눈에 띈다). `audio_runtime.dart` 의 `bindNowPlaying` 이 플레이리스트의 현재 트랙 제목을 민다 — **트랙 자동 전환(`autoAll`)도 여기서 따라온다**(화면 쪽 한 번의 호출로는 못 한다). ⚠️⚠️ **앱 배지가 글리프 없는 단색 원이었다** — 안드로이드는 small icon 의 **알파 채널만** 쓰고 강조색으로 칠하는데 런처 아이콘은 사각형 전체가 불투명하다. 배경 없는 흰 'A' 를 `tool/make_app_icon.py --notification` 으로 5개 밀도에 생성했다(적응형 foreground 와 같은 그림, 캔버스만 작다). ⚠️⚠️ **stop 뒤 알림이 되살아났다** — stop 이 부른 일시정지는 just_audio 를 거쳐 **비동기로** `paused` 를 돌려주므로 방금 실은 idle 을 덮어써 **소리는 멈췄는데 치울 수 없는 알림이 `PAUSED` 로 남았다.** `onStop` 래치로 **다시 재생될 때까지** 막는다.
~~~

### Part 312

~~~text
⚠️⚠️ **`BaseAudioHandler.stop()` 을 그냥 부르면 영원히 매달린다** — 기본 구현이 `playbackState.firstWhere(idle)` 을 await 하는데 우리 바인더에는 **idle 을 내보내는 경로가 없다**(컨트롤러 상태는 playing·paused·none 뿐). idle 을 **먼저 싣고** super 를 부른다. ⚠️ **`androidStopForegroundOnPause` 는 양쪽을 다 실측했고 관측 차이가 없었다** — `true`(패키지 기본값)로 바꿔도 일시정지·정지 뒤 `isForeground=true` · `NO_CLEAR` 가 그대로다. 플러그인의 `stop()` 이 `stopSelf()` 만 부르는데 **Flutter 엔진이 서비스에 바인딩돼 있어 `onDestroy()`(거기서 `stopForeground` 한다)가 돌지 않기** 때문이다. 구별이 안 되므로 **문서 권장값 `false`**(재개 시점 예외 위험이 없는 쪽)를 쓴다. ⭐ **웹 번들 오염은 A4 와 질적으로 다르다** — `audio_service_web.registerWith` 는 **대입 한 줄**이고 지원 여부 검사는 지연 클로저다(소스 실측). `main.dart.js` 3,281,641 → **3,282,537(+896 B · 0.027%)** · `audio_service`·`flutter_cache_manager`·`sqflite` 마커 0건(대조군 `aws-audio.leva.ai.kr` 1건) · 전이 의존 `flutter_cache_manager`·`sqflite` 는 `AudioService.init` 이 쓰는 아트워크 캐시라 웹에서 트리 셰이킹된다.
~~~

### Part 313

~~~text
⭐ 실측 증거: `ServiceRecord{… AudioService}` `isForeground=true types=0x00000002`(MEDIA_PLAYBACK) · `media-session … active=true state=PLAYING(3) custom actions=[Stop, mIcon=2131230815]` · `metadata: size=4, description=AWS 클라우드의 이점, 구름사다리` · **홈 키로 보낸 뒤에도 포그라운드 유지** · `KEYCODE_MEDIA_PAUSE` 로 **오디오 트랙 수 0**, `KEYCODE_MEDIA_PLAY` 로 복귀(= 버튼이 리시버 → 핸들러 → 바인더 → 플레이어까지 왕복한다) · 잠금화면 카드에 **A 글리프 배지 + 제목 + 구름사다리 + 일시정지·정지**. ⚠️ 측정 함정 둘 재발 — **없는 문자열로 폴링하면 무한 루프다**(`mDreamingLockscreen` 은 이 버전에 없다 → `KeyguardStateMonitor` 의 `mIsShowing`), **cp949 콘솔은 `PYTHONIOENCODING=utf-8` 없이 한국어를 깨뜨린다**)으로 **4,611**, **D2 공지·피드백 가드 79건**(`notices_test` 15 + `notices_page_test` 14 + `feedback_service_test` 17 + `feedback_page_test` 18 + `question_report_test` 8 + `app_version_sync_test` 1 + 기존 가드 확장 6 — `legal_pages_test` 2 · `account_deletion_test` 1 · `scroll_bottom_inset_test` 2 · `korean_line_break_survey_test` 2는 라우트 둘이 한 묶음이다.
~~~

### Part 314

~~~text
합이 80으로 보이지만 **실측 증가는 79**이고 그 수를 쓴다). ⚠️⚠️ **공지는 Firestore 가 아니라 번들 자산이고 피드백은 기존 규칙이 이미 허용하는 `users/{uid}/feedback/{id}` 다** — 그래서 **Firestore 규칙을 한 줄도 바꾸지 않았고** 사용자의 콘솔 배포(사람 몫)가 생기지 않았다(규칙 회귀 가드 4건을 `rules.test.mjs` 에 더해 에뮬레이터로 **9/9** 확인). ⚠️⚠️ **동기 범위와 삭제 범위를 두 상수로 갈랐다** — `account_deletion_test` 가 `kSyncedCollections` 를 `sync_service.dart` **소스의 컬렉션 리터럴**과 대조하므로 `feedback` 을 그 목록에 더하면 그 가드가 깨지고, 삭제 목록에서 빠뜨리면 사용자가 지웠다고 믿는 데이터가 남는다 → `kUserOwnedCollections` 신설. 처리방침의 `data-record` 집합도 이 쪽과 맞댄다. ⚠️⚠️ **위젯 단위 테스트는 배선 공백을 구조적으로 보지 못한다** — `HomeHeader` 에 파라미터를 더하면서 `home_page` 가 넘기는지 보지 않아 **라이브에서만 메뉴 두 항목이 사라지는** 상태였고, 홈을 렌더해 메뉴를 여는 가드를 쓰자 「공지 0건」으로 바로 드러났다. ⚠️⚠️ **`testWidgets` 안에서 `rootBundle` 을 직접 await 하면 두 번째 호출이 캐시된 Future 에 묶여 멈춘다**(실측 10분 타임아웃) — 자산 **내용** 검증은 `dart:io File` 로 읽는다(`all_content_parse_test` 관례).
~~~

### Part 315

~~~text
⚠️ **전송 결과가 셋이고 `queued`(ack 타임아웃)가 성공이다** — Firestore 오프라인 큐는 앱을 닫아도 유지되므로 「네트워크가 연결되면 올라갑니다」가 참인 서술이고, 실패로 보면 오프라인 사용자가 끝나지 않는 스피너를 본다. ⚠️ **`q.options` 는 이미 셔플이 적용된 보기**라 신고에 그대로 담으면 사용자가 본 순서가 된다(원본 인덱스로는 「2번 보기」를 복원할 수 없다). ⚠️ **`flutter analyze && git commit` 체인은 경고에서 멈추지 않는다** — 경고도 exit 0 이라 analyze 1건을 남긴 채 커밋이 진행됐다(수선 커밋으로 0 복귀). analyze 는 `No issues found!` 를 눈으로 확인한 뒤 커밋한다)으로 **4,690**, **리뷰 수정 패스 9건**(`web_hardening_test` 3 — 웹 32비트 시프트 전역 소스 가드 · `feedback_page_test` 3 — 예외에서 버튼 복구 · 로그인 실패 문구 · `notSignedIn` 에 네트워크 조언 없음 · `notices_page_test` 3 — 안 읽은 표식)으로 4,699, **SOA-C03 앵커 규칙 가드 22건**(`section_anchor_link_test.dart` — 대조군 2 + 문서별 20. 2026-11-21 C 트랙 배치 0으로 SOA 20편에 앵커 **185개**를 달았다(그전 0개라 문항이 가리킬 절이 없었다).
~~~

### Part 316

~~~text
규칙은 SAA가 쓰는 **`## 📖 핵심 개념` + 그 아래 `###` 전부 + `## ⚠️ 흔한 함정`**이다. ⚠️ **중복 앵커는 표기 문제가 아니라 렌더 예외다** — `buildAnchorKeys` 가 앵커 하나에 `GlobalKey` 하나를 주므로 같은 앵커가 두 제목에 붙으면 학습문서가 깨진다. ⚠️ 앵커가 붙은 제목에는 `headingTrailing` 슬롯이 열리지만 그 슬롯을 채우는 것은 **오디오 승인 문서뿐**이라 오디오 없는 SOA의 화면은 그대로다)으로 4,721, **SAA D1·D2 `section` 완비 가드 11건**(`section_anchor_link_test.dart` — 대조군 1 + Task 10. C 트랙 배치 1로 SAA 150문항이 학습문서의 해당 절을 가리킨다. ⚠️ **앵커 존재 단정은 빈 `section` 을 통과시키므로** 「전 문항이 구체적인 절을 가리킨다」를 따로 걸었고 `core-concepts` 는 번호 절 전체를 덮는 상위 제목이라 인정하지 않는다. ⚠️ 매핑은 **그 절 본문에 근거어가 있는지** 기계로 대조했는데 **대소문자를 무시하면 `NAT` 가 `Destinations` 에 걸린다** — 구분해서 센다)으로 4,732, **SAA D3 `section` 완비 가드 9건**(`section_anchor_link_test.dart` 의 `completeTaskIds` 에 9 Task — **항목 하나가 테스트 하나**다.
~~~

### Part 317

~~~text
C 트랙 배치 2로 SAA 135문항이 해당 절을 가리킨다)으로 4,741, **SAA D4 `section` 완비 가드 5건**(`section_anchor_link_test.dart` 의 `completeTaskIds` 에 5 Task. C 트랙 배치 3으로 **SAA 360문항 전부**가 학습문서의 해당 절을 가리킨다)으로 4,746, **SAA EFS 정정 가드 22건**(#654 `saa-t3-2` 표 3 · #655 `saa-t4-1` 전환 경로 3 · #656 두 강의 발화 16. ⚠️ 세 PR 이 이 줄을 건드리지 않아 통합 뒤 전체 스위트로 재서 올렸다)으로 4,768, **SOA D1·D2 `section` 완비 가드 9건**(`section_anchor_link_test.dart` 의 `completeTaskIds` 에 9 Task. C 트랙 배치 4로 SOA 135문항이 해당 절을 가리키고 「section 을 쓰는 자격증 집합」에 `SOA-C03` 이 들어갔다)으로 4,777, **SOA D3·D4 `section` 완비 가드 7건**(`section_anchor_link_test.dart` 의 `completeTaskIds` 에 7 Task. C 트랙 배치 5로 SOA 105문항이 해당 절을 가리킨다)으로 4,784, **SOA D5 `section` 완비 가드 4건**(`section_anchor_link_test.dart` 의 `completeTaskIds` 에 4 Task.
~~~

### Part 318

~~~text
C 트랙 배치 6으로 **SOA 300문항 전부**가 학습문서의 해당 절을 가리킨다)으로 4,788, **`soa-t4-1` IAM 정책 시뮬레이터 가드 4건**(`soa_facts_test.dart` F-9 — #660)으로 4,792, **전 자격증 `section` 불변식 3건**(`section_anchor_link_test.dart` — 대조군 1 + 예외 밖 전 문항 1 + 예외 문항의 사실 부재 1. C 트랙 배치 7로 CLF 19문항을 연결해 **2,288문항 중 2,276문항**이 절을 가리키고, 정답 사실이 그 Task 학습문서에 없는 **CLF 12문항**만 예외 목록으로 남겼다. ⚠️ 예외 문항을 가까운 절로 연결하면 학습자가 답이 없는 곳에 도착하므로 빈 값으로 둔다 — 문서에 그 낱말이 생기면 가드가 깨져 「section 을 달고 목록에서 빼라」고 알린다)으로 4,795, **SOA D5 커버리지 공백 보강 가드 8건**(`soa_t5_coverage_test.dart` 신설 — 대조군 2 + 문항별 사실 4 + 출처 2. C 트랙 배치 6 이 찾은 공개 문항 4건의 정답 사실을 `soa-t5-3`·`soa-t5-4` 에 넣었다. ⚠️⚠️ **사실을 파일이 아니라 그 문항의 `section` 이 가리키는 절 안에서 센다** — 같은 문장이 옆 절에 있으면 딥링크가 빗나가는데 파일 단위 검사는 통과한다. 그래서 새 `###` 절을 만들지 않고 기존 절(`cloudfront`·`vpc-flow-logs`·`flow-log-fields`)에 넣었다.
~~~

### Part 319

~~~text
⚠️⚠️ **이 줄의 기준선은 CI 의 `통과 + 건너뜀` 수다** — CI 는 `4802 passed, 1 skipped` 이다. 메인 체크아웃에서는 gitignore 된 `assets/content/.omc/` 를 `review_ledger_test` 가 자격증 디렉터리로 세어 테스트가 하나 늘므로 `+4803 ~1` 로 보이고, 깨끗한 워크트리와 CI 는 `+4802 ~1` 이다)으로 4,803, **CLF 공개 문항 12건 학습문서 보강 가드 순증 19건**(`clf_doc_coverage_test.dart` 신설 20 — 대조군 2 + 문항별 12 + 문서별 6, `section_anchor_link_test.dart` 의 예외 단정 1건 제거. C 트랙이 예외로 남긴 12문항의 정답 사실을 `t2-4`·`t3-3`·`t3-4`·`t3-5`·`t3-8`·`t4-3` 에 `(보강)` 절로 넣고 연결해 **2,288문항 전부**가 구체적인 절을 가리킨다. ⚠️ 가드는 문서 전체가 아니라 **문항이 가리키는 절 안**에서 정답 사실을 센다.)으로 4,822, **시험 결과 도메인별 정답률 가드 10건**(`exam_domain_score_test.dart` 신설 — 계산 5 + Task ID 전수 1 + 결과 화면 2 + Task 시험 미표시 1 + 통합 모의고사 배선 1. ⚠️ 도메인을 모르는 문항이 하나라도 섞이면 **일부만 보여 주지 않는다**(합계가 총점과 어긋나는 표는 틀린 정보다).
~~~

### Part 320

~~~text
⚠️ 합격·불합격 색을 쓰지 않는다 — AWS 실제 점수는 환산 점수다)으로 4,832, **약점 리포트 「잠정」 표시 가드 6건**(`report_provisional_test.dart` 신설 — 경계 2 + 판정 불변 1 + 화면 3. 응시 **5문항 미만**인 Task 는 `표본 적음 · 잠정`으로 적고 빨간 강조를 하지 않는다. ⚠️ **표시만 바꾼다** — `TaskStatus` 는 그대로라 학습문서 처방과 약점 모의고사 가중이 변하지 않는다)으로 4,838, **상세 화면 가이드 버전·대조일 표시 가드 10건**(`guide_provenance_test.dart` 신설 — 모델 2 + 가이드 JSON 2 + 대조일·문구 4 + 화면 2. ⚠️ 버전은 **공식 한국어 개정 페이지**의 값만 적는다(SOA·DEA·AIF·SCS). 앱 본문이 한국어 판의 전사라 영문 판 번호를 적으면 본문과 어긋난다. ⚠️ 대조일은 `lastVerified` 최댓값이 아니라 `content_audit.dart` 의 전수 대조일이고, 전수 대조를 다시 했을 때만 올린다. ⚠️ `assets/exam_guides/` 에도 gitignore 된 `.omc` 폴더가 있어 디렉터리를 돌 때는 `.json` 파일만 센다)으로 4,848, **오디오 대본 검수 파생 학습문서 정정 가드 64건**(`study_doc_preflight_fix_test.dart` 신설 — 대조군 1 + 치환 61 + 출처 1 + 메모 모순 1.
~~~

### Part 321

~~~text
CLF·SAA 22편의 채택 41항목이다. ⚠️ **가드가 낡은 사실을 굳히고 있던 자리가 또 나왔다** — `saa_gaps_b8b_test` 가 「TGW 경유 보안 그룹 참조 불가」를 지켰지만 공식 `tgw-vpc-attachments` 는 양쪽 활성화 시 인바운드 규칙에서 지원한다. ⚠️ 판정 교체 문장이 다른 줄과 새 모순을 만들 수 있으니 적용 뒤 그 주제를 문서 전체에서 다시 센다)으로 4,912, **Lambda 타임아웃 30분 정정 가드 12건**(`lambda_timeout_30min_test.dart` 신설 — 2026-11 공식 개발자 안내서·쿼터·API 참조가 표준 함수 상한을 **1,800초(30분)** 로 적고 FAQ 만 15분이다. 학습문서 10편 · 공개 문항 10개를 고쳤고 **정답 인덱스·`verified` 불변**이다. ⚠️ 지문의 「20분 작업」은 새 상한 안이라 **40분**으로 바꿔야 정답이 유지된다. ⚠️ Managed Instances 90분 예외에서 **MQ·DocumentDB 는 제외**되어 표준 상한을 따른다. ⚠️ `15분`·`900초` 는 API Gateway 스트림·Firehose 버퍼·토큰 수명 등 **다른 한도가 131자리**라 일괄 치환하면 안 된다. ⏳ 승인된 음성 일부는 재합성 전까지 15분을 말한다)으로 4,924, **문서 정정 후속 공개 문항 가드 11건**(`saa_question_doc_followup_test.dart` 신설 — 학습문서 정정과 어긋난 SAA 공개 문항 11건을 판정해 **9건 수정 · 2건 수정 불필요**.
~~~

### Part 322

~~~text
정답 인덱스·`verified` 불변. ⚠️ 문항 가드는 `.md` 를 보지 않으므로 **문서를 정정하면 같은 주장을 문항에서 다시 센다**)으로 4,935, **NAT 전송 요금·발음사전 정정 가드 5건**(`saa_nat_transfer_doc_test.dart` 신설 — 공식 VPC 요금 예시는 **같은 리전 S3 로 가는 NAT 경유 트래픽에 데이터 전송 요금이 없다**고 적고 붙는 것은 NAT 시간·처리 요금뿐이다. `saa-t4-4` 표 두 줄이 「아웃바운드 요금」으로 적고 있었다. 발음사전의 `TB` 는 「티비」가 텔레비전처럼 들려 **테라바이트**로 바꿨다)으로 4,940, **자격증 수명 안내 가드 14건**(`cert_lifecycle_test.dart` 신설 — 판정 8 + 화면 5 + noscript 1. `SAP-C02`·`DVA-C02`·`ANS-C01`·`MLA-C01` 의 공식 수명을 `cert_lifecycle.dart` 한 곳에 두고 날짜로 문구를 계산한다. ⚠️ 마지막 응시일은 **당일까지 유효**하다. ⚠️ `MLA-C01` 의 2027-01-14 는 블로그의 예정일이고 인증 페이지는 TBD 라 **날짜가 지나도 종료로 단정하지 않는다**)으로 4,954, **처리방침 Android 음성 가드 1건**(`legal_pages_test.dart` — D1 로 Android 도 R2 에서 음성을 받는데 공개 처리방침이 「웹만」으로 남아 있었다)으로 4,955, **일정 데이터 보전 가드 6건**(`plan_page_test.dart` 2 · `plan_progress_store_test.dart` 4 — 2026-11-30 UI/UX 리뷰 AG-02·AG-03·CL-02.
~~~

### Part 323

~~~text
재분배가 `id` 등을 빠뜨린 일정을 넘겨 날짜가 저장되지 않고 이후 체크가 빈 planId 에 쌓이며 삭제도 먹지 않았다. ⚠️ 빈 키는 동기가 빈 문서 id 로 쓰게 하므로 항목 id 접두사로 원래 일정에 되돌린다. 일정 삭제는 확인을 받는다)으로 4,961, **시험 진행 보전 가드 순증 3건**(`exam_jump_submit_test.dart` +2 · `exam_snapshot_review_fixes_test.dart` +1 — 2026-11-30 리뷰 AG-01·AG-15a. 미답이 있으면 플래그가 없어도 제출을 확인받고, 「새로 시작」도 확인받는다. ⚠️ 「플래그가 없으면 확인 없이」를 단정하던 테스트는 판정을 뒤집어 교체했다)으로 4,964, **사실과 다른 표기 가드 11건**(`honest_labels_test.dart` 신설 — 2026-11-30 리뷰 AG-08·10·15b·19·29. 실제 출제 수·정답/응시 구분·초기화 범위·Task 번호·재생 환경 문구. ⚠️ 학습문서 버튼은 자격증별 시간을 모르므로 분을 적지 않는다)으로 4,975, **길 찾기 가드 7건**(`app_router_test.dart` 4 · `app_header_test.dart` 1 · `plan_page_test.dart` 2 — 2026-11-30 리뷰 AG-04·07·09b. 공지·의견·오디오를 홈의 하위 라우트로 옮기고, 헤더 폭을 실제 상속 스타일로 재고, 일정의 폼·어젠다 뒤로가기와 「다시 만들기」 교체를 고쳤다.
~~~

### Part 324

~~~text
⚠️ 헤더 폭 결함은 테스트 글꼴로 재현되지 않아 상속 자간으로 만들었다)으로 4,982, **접근성 가드 19건**(`a11y_review_2026_11_30_test.dart` 신설 — 2026-11-30 리뷰 AG-16·17·28·CL-01. 채점 아이콘과 SVG 원본 대조, surface2 대비 3곳, 버튼 의미, 48dp·포커스 링. ⚠️ 카드 안의 `LinearProgressIndicator` 는 역할이 카드 노드에 합쳐져 웹에서 버튼으로 나오지 않으므로 의미에서 뺀다)으로 5,001, **일정 id 재사용 가드 7건**(`plan_id_uniqueness_test.dart` 신설 — 순번이 목록 길이라 같은 날 지우고 다시 만든 일정이 남은 일정과 id 를 나눠 쓰고, 동기에서는 삭제 표식에 걸려 사라지고, 두 기기가 같은 날 만든 일정이 서로를 덮었다. 순번을 생성 시각으로 바꾸고 이미 겹친 id 는 완료 체크와 함께 푼다)으로 5,008, **모바일 가독성 가드 10건**(`mobile_reading_test.dart` 신설 — 2026-11-30 리뷰 AG-06·09a·12a·21. 좁은 화면의 표는 열마다 가장 긴 낱말을 재서 맞추고 안 들어가면 안내·스크롤바와 함께 스크롤한다. 출처 URL 을 누를 수 있고, 일정 머리글의 버튼을 접고, 풀이 화면을 위에서 시작한다)으로 5,018, **자격증 상세 도구 모음 가드 순증 13건**(`cert_tools_section_test.dart` 신설 14 − 옮긴 1 — 2026-11-30 리뷰 AG-05.
~~~

### Part 325

~~~text
도구 여섯의 길·잠금 이유·배치 순서·SVG 원본 대조)으로 5,031, **약점 리포트·오답노트 가드 9건**(`report_review_order_test.dart` 신설 — 2026-11-30 리뷰 AG-10·22. 약점을 낮은 정답률부터 먼저 보이고 미응시를 접으며, 열린 처방만 보이고, 여러 Task 의 오답을 한 번에(최대 20문항, 오래된 것부터) 복습한다)으로 5,040, **화면 폭 가드 11건**(`layout_width_test.dart` 신설 — 2026-11-30 리뷰 AG-14·24b·30. `lib/pages` 의 폭은 `Layout` 토큰만 쓴다)으로 5,051, **홈 가드 16건**(`home_learning_test.dart` 신설 — 2026-11-30 리뷰 AG-11·18. 학습 중인 자격증 묶음·돌아왔을 때 갱신·추천 순서와 로드맵의 링크·카드 격자. ⚠️ 추천 순서의 단계는 자격증 제목으로 맞춘다 — 코드는 시험 개정으로 바뀐다)으로 5,067, **오답 복습 결과 9건 + 풀이 스크롤 3건**(`review_result_test.dart`·`runner_scroll_reset_test.dart` 신설 — 2026-11-30. 복습을 마치면 졸업 현황을 보인다. ⚠️ 같은 자리의 스크롤 뷰는 위치를 물려받는다 — 문항·결과마다 키를 다르게 준다)으로 5,079, **DVA-C03 전환 순증 20건**(`dva_c03_switch_test.dart` 신설 9 + `all_content_parse_test` 자동 12 − DVA-C02 수명 테스트 1.
~~~

### Part 326

~~~text
⚠️ 가이드 JSON 은 공식 한국어 도메인 페이지에서 **기계 추출**했고 시험 시간 130분의 근거는 인증 페이지다(G-03). ⚠️ `DVA-C02` 를 「콘텐츠 없는 표본」으로 쓰던 `content_index_test` 2건은 코드가 사라져도 **조용히 통과**하므로 `DOP-C02` 로 옮겼다. ⚠️ 이 변경은 **2026-12-01 이후에만** main 에 들어간다)으로 5,099, **한글 글꼴 누락 수정 가드 4건**(`text_theme_font_test.dart` 신설 — 테마의 글자 스타일 15칸이 모두 Pretendard 이고 `bodySmall` 을 정의한다. 정의하지 않은 다섯 칸이 글꼴 없이 남아 웹에서 한글이 네모로 보였다. #713 으로 2026-11-30 먼저 릴리스했고 이 줄은 #687 머지 때 고쳤다)으로 5,103, **일정·동기 시트 하단 여백 가드 10건(`scroll_bottom_inset_test.dart` — 어젠다 목록·월 보기·만들기 폼·동기 시트를 인셋 48·0 으로 재고, 적용 전수 표에 두 파일을 더했다. 리뷰 AG-23)**으로 5,113, **문항 백틱 코드 글꼴 가드 10건(`question_inline_code_test.dart` 신설 — 공개 문항 77개의 백틱을 지문·보기·해설·오답 근거·결과 카드에서 코드 글꼴로 그리고 낭독 라벨에서 뺀다. 문항 JSON 무변경)**으로 5,123, **일정 세부 가드(`plan_details_test.dart` 신설 + `theme_contrast_test` 의 `warningWeak` 짝 둘 — 밀림을 빨강 대신 주의색으로, 유형별 미리보기, 빈 상태 `EmptyView`, 해요체 문구.
~~~

### Part 327

~~~text
리뷰 AG-23·29·30)**으로 5,134, **화면 세부 가드(`screen_details_test.dart` 신설 — 첫 문항 플래그 들여쓰기, 총점 본문색·고정폭 숫자, 신고를 처방과 한 줄에, 모의고사 시작의 도메인 이름·약점 Task·모바일 전폭 버튼, 로그인 전 신고 대상 안내, 메뉴 위치·초기화 아이콘, 공지 배지, 할 일 배너, 모바일 상세 제목. 리뷰 AG-24a·25·26·27·29·31·32·33)**으로 5,151, **연습 마침·오디오 가드 5건(`practice_finish_test.dart` 신설 — 결과의 「다시 풀기」·「학습문서로」, 오디오 처음·끝·이전·다음 아이콘, 현재 강의 제목 두 줄. 리뷰 AG-13·AG-16)**으로 5,156, **로그인 실패 원인 노출 가드 5건(`android_google_signin_test.dart` — 2026-12-03 Play 설치본에서 서명 SHA-1 미등록이 Credential Manager 를 거쳐 「취소」로 와 앱이 아무 말도 하지 않았다. 완료되지 않은 로그인은 실패로 단정하지 않되 알리고, 실패에는 원인 코드를 붙이며, 취소 로그에 플러그인 설명을 남긴다. ⚠️ 재인증의 「취소는 false」 계약은 계정 삭제를 멈추는 데 쓰여 그대로다)**으로 5,161, **정지 시 포그라운드 해제·재생 버튼 가드 7건(`audio_service_session_test.dart` 5 · `lecture_playlist_test.dart` 2 — 2026-12-03 Play 설치본 리허설에서 알림의 정지를 눌러도 포그라운드 서비스와 **지울 수 없는 알림**이 남았다.
~~~

### Part 328

~~~text
`androidStopForegroundOnPause: true` 로 바꾸고 설정을 `kLectureAudioServiceConfig` 한 곳에 뒀다. ⚠️⚠️ **2026-11-21 의 「양쪽 다 차이 없음」 판정을 뒤집었다** — 이번에도 처음엔 같은 결론이 나왔는데 에뮬레이터 저장 공간 부족으로 `adb install -r` 가 `INSUFFICIENT_STORAGE` 로 실패해 **옛 설치본을 잰 것**이었다. A/B 전에 `dumpsys package` 의 `lastUpdateTime` 으로 설치를 확인한다. 함께 자격증 오디오 화면의 하단 재생 버튼이 소스 없는 `play()` 라 반응하지 않던 것을 고쳤다)**으로 5,168, **브랜드 마크 「구름사다리」 가드 9건(`cloud_ladder_mark_test.dart` 신설 — 생성기·위젯 도형 수치 대조 5 + 기능 그래픽 SVG 1 + 「A」 잔존 금지 2 + 페인터 픽셀 표본 1. 앱 아이콘이 흰 「A」 글자였던 것을 Antigravity CLI 세 안 중 사용자가 고른 A안(틸 바탕 흰 구름 + 3단 사다리)으로 바꾸고 런처·적응형·알림·웹·스토어·OG·헤더 마크에 같은 도형을 썼다. ⚠️ 같은 그림을 파이썬 생성기와 Dart `CustomPainter` 두 곳에서 그리므로 수치 드리프트를 가드가 맞댄다)**으로 **5,177****이 줄이 기준선 수치의 정본이다: 다른 문서는 여기를 가리키고 숫자를 복사하지 않는다)
~~~

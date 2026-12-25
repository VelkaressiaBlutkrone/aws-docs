# 학습 문서 154편의 슬라이드 강의 적용 결과

후속 [P2 문제 정리와 검사](../2026-12-24-slide-p2/README.md)에서 MLA 판본과 전용 음성 시범본, [후속 153편의 동기화와 검사](../2026-12-24-slide-p2/voice-results.md), 실기기 보류 범위를 다룬다. 아래 수치는 P2 전의 적용 결과다.

2026-12-24 KST · [적용 계획](../../plans/2026-12-23-slide-exams.md) · [전체 문서별 상태](../2026-12-23-slide-lecture-review/coverage.md) · [P1 87편의 절과 문항](../2026-12-24-slide-p1/README.md)

로컬 Flutter 앱에서 학습 문서가 있는 9개 시험의 154편 모두에 대표 절 강의를 하나씩 연결했다. 142편은 같은 절의 검증 문항 하나로 확인하고 DVA 12편은 채점 없이 원문 복습으로 마친다. 오디오는 승인된 SAA 20편과 CLF 19편만 제공한다.

| 시험 | 기존 | 추가 | 적용 / 문서 | 확인 문제 | 승인 음성 | 화면 예시 |
|---|---:|---:|---:|---:|---:|---|
| SAA-C03 | 1 | 23 | 24 / 24 | 24 | 20 | [IAM 역할 조건 실험 · PC](saa-t1-1-1366-lab.png) |
| CLF-C02 | 1 | 18 | 19 / 19 | 19 | 19 | [설계 원칙 · 390px](clf-t1-2-390-start.png) |
| DVA-C03 | 1 | 11 | 12 / 12 | 0 | 0 | [Lambda와 사설 DB · 320px](dva-t1-2-320-lab.png) |
| MLA-C01 | 0 | 12 | 12 / 12 | 12 | 0 | [저장 형식 조건 실험 · 390px](mla-t1-1-390-lab.png) |
| SOA·DEA·AIF·SCS·AIP | 87 | 0 | 87 / 87 | 87 | 0 | [P1 검증 기록](../2026-12-24-slide-p1/README.md) |
| 합계 | 90 | **64** | **154 / 154** | **142** | **39** | 9개 시험 |

이번에 추가한 64편에는 조건 실험 192개가 있다. 같은 절의 검증 문항이 있는 53편은 15단계, DVA 11편은 13단계로 구성했다. 총 938단계다. 각 강의의 조건별 비교표와 실험은 같은 사례 3개의 결과를 공유한다. 모의고사 이력과 점수에 기록하지 않는다.

**배포 범위**는 그대로다. [Play 내부 테스트 코드 6](../2026-12-24-slide-flutter/README.md)은 기존 P0 세 편만 포함한다. 이후의 151편은 로컬에서 검증했다. SAP·DOP·ANS는 학습 문서가 없고, MLA-C02에는 C01의 문항과 강의를 연결하지 않는다. 기존의 [Fold6 정지 알림 문제](../2026-12-24-android-stop-notification.md)와 전용 음성 검수는 별도 작업이다.

### 내용 및 동작 검토

- SAA의 조직 정책 강의에서는 [SCP가 정하는 권한의 범위](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies_scps.html)와 실제 작업을 허용하는 정책을 구분했다. [DynamoDB 보조 인덱스](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/SecondaryIndexes.html)는 파티션 키와 일관성 조건으로 비교한다. 도메인 이름과 ALB에 한정된 경로·실험 문구·오디오 주의사항은 `saa-t3-7`에만 표시한다.
- CLF는 [AWS Support의 기본 제공 범위](https://aws.amazon.com/premiumsupport/plans/)를 기준으로 결제 문의, 계정 상태 확인과 기술 지원 요청을 나눴다. 기존 유료 플랜의 이름이나 요금 암기에 의존하지 않는다.
- DVA는 비동기 접수와 실행 결과, 접근 권한과 통신 경로를 별도 사례로 보여 준다. 원문에 검증 문항이 없는 12편 모두 문제 파일을 요청하지 않는다.
- MLA는 파일 형식, 데이터 정제, 훈련과 지표, 배포와 모니터링을 다룬다. 총 반복 수를 계산할 때는 장치별 배치와 글로벌 배치를 구분하고 분류 임계값은 실제 정답이 다른 표본으로 비교한다.

## 추가한 64편

기존 문서 상단의 **슬라이드 강의** 또는 해당 절의 강의 아이콘으로 진입한다. 강의 제목을 누르면 원문으로, 문항 ID를 누르면 해당 문서의 문제 파일로 이동한다. CLF는 앱의 문서 ID에만 `clf-`가 붙는다. MLA는 학습 문서가 등록된 C01에 적용했다.

| 시험 | 도메인 | 강의와 원문 | 절 ID | 확인 문항 | 오디오 |
|---|---:|---|---|---|---|
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 1 | [워크로드별 IAM 역할](../../../flutter_app/assets/content/saa/saa-t1-1.md) | `iam-roles-sts` | [`saa-t1-1-q2`](../../../flutter_app/assets/content/saa/saa-t1-1.questions.json) | 승인 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 1 | [조직의 권한 상한](../../../flutter_app/assets/content/saa/saa-t1-2.md) | `scp` | [`saa-t1-2-q2`](../../../flutter_app/assets/content/saa/saa-t1-2.questions.json) | 승인 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 1 | [웹 요청의 왕복 경로](../../../flutter_app/assets/content/saa/saa-t1-3.md) | `sg-vs-nacl` | [`saa-t1-3-q4`](../../../flutter_app/assets/content/saa/saa-t1-3.questions.json) | 승인 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 1 | [WAF 웹 요청 판단](../../../flutter_app/assets/content/saa/saa-t1-4.md) | `waf` | [`saa-t1-4-q5`](../../../flutter_app/assets/content/saa/saa-t1-4.questions.json) | 승인 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 1 | [KMS 키 사용 권한](../../../flutter_app/assets/content/saa/saa-t1-5.md) | `kms` | [`saa-t1-5-q4`](../../../flutter_app/assets/content/saa/saa-t1-5.questions.json) | 승인 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 2 | [SQS 처리 실패와 격리](../../../flutter_app/assets/content/saa/saa-t2-1.md) | `sqs` | [`saa-t2-1-q4`](../../../flutter_app/assets/content/saa/saa-t2-1.questions.json) | 승인 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 2 | [Lambda와 DB 연결](../../../flutter_app/assets/content/saa/saa-t2-2.md) | `lambda` | [`saa-t2-2-q6`](../../../flutter_app/assets/content/saa/saa-t2-2.questions.json) | 승인 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 2 | [Auto Scaling 용량 경계](../../../flutter_app/assets/content/saa/saa-t2-3.md) | `asg-components` | [`saa-t2-3-q7`](../../../flutter_app/assets/content/saa/saa-t2-3.questions.json) | 승인 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 2 | [단일 장애 지점 찾기](../../../flutter_app/assets/content/saa/saa-t2-4.md) | `single-point-of-failure` | [`saa-t2-4-q11`](../../../flutter_app/assets/content/saa/saa-t2-4.questions.json) | 승인 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 2 | [재해 복구 준비 수준](../../../flutter_app/assets/content/saa/saa-t2-5.md) | `dr-strategies` | [`saa-t2-5-q6`](../../../flutter_app/assets/content/saa/saa-t2-5.questions.json) | 승인 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 3 | [S3 보관과 조회 지연](../../../flutter_app/assets/content/saa/saa-t3-1.md) | `storage-classes` | [`saa-t3-1-q4`](../../../flutter_app/assets/content/saa/saa-t3-1.questions.json) | 승인 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 3 | [EBS 성능과 볼륨 크기](../../../flutter_app/assets/content/saa/saa-t3-2.md) | `ebs-volume-types` | [`saa-t3-2-q2`](../../../flutter_app/assets/content/saa/saa-t3-2.questions.json) | 승인 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 3 | [EC2 배치 그룹](../../../flutter_app/assets/content/saa/saa-t3-3.md) | `placement-strategies` | [`saa-t3-3-q11`](../../../flutter_app/assets/content/saa/saa-t3-3.questions.json) | 승인 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 3 | [Lambda 지연 구간 분석](../../../flutter_app/assets/content/saa/saa-t3-4.md) | `lambda-performance` | [`saa-t3-4-q5`](../../../flutter_app/assets/content/saa/saa-t3-4.questions.json) | 승인 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 3 | [Aurora의 확장 범위](../../../flutter_app/assets/content/saa/saa-t3-5.md) | `aurora` | [`saa-t3-5-q7`](../../../flutter_app/assets/content/saa/saa-t3-5.questions.json) | 승인 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 3 | [DynamoDB 보조 인덱스](../../../flutter_app/assets/content/saa/saa-t3-6.md) | `gsi-vs-lsi` | [`saa-t3-6-q3`](../../../flutter_app/assets/content/saa/saa-t3-6.questions.json) | 승인 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 3 | [Direct Connect의 가상 인터페이스](../../../flutter_app/assets/content/saa/saa-t3-8.md) | `direct-connect` | [`saa-t3-8-q15`](../../../flutter_app/assets/content/saa/saa-t3-8.questions.json) | 승인 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 3 | [스트림 소비와 관리형 전달](../../../flutter_app/assets/content/saa/saa-t3-9.md) | `kinesis-family` | [`saa-t3-9-q1`](../../../flutter_app/assets/content/saa/saa-t3-9.questions.json) | 승인 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 4 | [S3 객체별 비용 비교](../../../flutter_app/assets/content/saa/saa-t4-1.md) | `s3-storage-classes` | [`saa-t4-1-q3`](../../../flutter_app/assets/content/saa/saa-t4-1.questions.json) | 승인 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 4 | [사용 약정과 용량 확보](../../../flutter_app/assets/content/saa/saa-t4-2.md) | `ri-vs-savings-plans` | [`saa-t4-2-q4`](../../../flutter_app/assets/content/saa/saa-t4-2.questions.json) | 없음 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 4 | [DB 수요와 과금 단위](../../../flutter_app/assets/content/saa/saa-t4-3.md) | `serverless-on-demand` | [`saa-t4-3-q9`](../../../flutter_app/assets/content/saa/saa-t4-3.questions.json) | 없음 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 4 | [전송 경로별 비용](../../../flutter_app/assets/content/saa/saa-t4-4.md) | `data-transfer-cost-structure` | [`saa-t4-4-q15`](../../../flutter_app/assets/content/saa/saa-t4-4.questions.json) | 없음 |
| [SAA-C03](../../../flutter_app/lib/data/slide_topics/saa.dart) | 4 | [Cost Explorer 조회 방식](../../../flutter_app/assets/content/saa/saa-t4-5.md) | `cost-explorer` | [`saa-t4-5-q15`](../../../flutter_app/assets/content/saa/saa-t4-5.questions.json) | 없음 |
| [CLF-C02](../../../flutter_app/lib/data/slide_topics/clf.dart) | 1 | [설계 원칙의 여섯 기둥](../../../flutter_app/assets/content/clf/t1-2.md) | `six-pillars` | [`clf-t1-2-q4`](../../../flutter_app/assets/content/clf/t1-2.questions.json) | 승인 |
| [CLF-C02](../../../flutter_app/lib/data/slide_topics/clf.dart) | 1 | [DB 이전과 변경 복제](../../../flutter_app/assets/content/clf/t1-3.md) | `migration-tools` | [`clf-t1-3-q15`](../../../flutter_app/assets/content/clf/t1-3.questions.json) | 승인 |
| [CLF-C02](../../../flutter_app/lib/data/slide_topics/clf.dart) | 1 | [고정비와 총소유비용](../../../flutter_app/assets/content/clf/t1-4.md) | `capex-opex` | [`clf-t1-4-q8`](../../../flutter_app/assets/content/clf/t1-4.questions.json) | 승인 |
| [CLF-C02](../../../flutter_app/lib/data/slide_topics/clf.dart) | 2 | [서비스별 패치 책임](../../../flutter_app/assets/content/clf/t2-1.md) | `service-responsibility` | [`clf-t2-1-q12`](../../../flutter_app/assets/content/clf/t2-1.questions.json) | 승인 |
| [CLF-C02](../../../flutter_app/lib/data/slide_topics/clf.dart) | 2 | [작업·설정·지표 기록](../../../flutter_app/assets/content/clf/t2-2.md) | `audit-trio` | [`clf-t2-2-q8`](../../../flutter_app/assets/content/clf/t2-2.questions.json) | 승인 |
| [CLF-C02](../../../flutter_app/lib/data/slide_topics/clf.dart) | 2 | [IAM 암호 정책의 범위](../../../flutter_app/assets/content/clf/t2-3.md) | `mfa-password` | [`clf-t2-3-q9`](../../../flutter_app/assets/content/clf/t2-3.questions.json) | 승인 |
| [CLF-C02](../../../flutter_app/lib/data/slide_topics/clf.dart) | 2 | [두 단계의 VPC 방화벽](../../../flutter_app/assets/content/clf/t2-4.md) | `sg-vs-nacl` | [`clf-t2-4-q6`](../../../flutter_app/assets/content/clf/t2-4.questions.json) | 승인 |
| [CLF-C02](../../../flutter_app/lib/data/slide_topics/clf.dart) | 3 | [배포와 운영 자동화](../../../flutter_app/assets/content/clf/t3-1.md) | `deployment-ops-tools` | [`clf-t3-1-q18`](../../../flutter_app/assets/content/clf/t3-1.questions.json) | 승인 |
| [CLF-C02](../../../flutter_app/lib/data/slide_topics/clf.dart) | 3 | [가용 영역과 리전 선택](../../../flutter_app/assets/content/clf/t3-2.md) | `multi-region` | [`clf-t3-2-q7`](../../../flutter_app/assets/content/clf/t3-2.questions.json) | 승인 |
| [CLF-C02](../../../flutter_app/lib/data/slide_topics/clf.dart) | 3 | [EC2 인스턴스 선택](../../../flutter_app/assets/content/clf/t3-3.md) | `ec2` | [`clf-t3-3-q13`](../../../flutter_app/assets/content/clf/t3-3.questions.json) | 승인 |
| [CLF-C02](../../../flutter_app/lib/data/slide_topics/clf.dart) | 3 | [관계형 DB 읽기 확장](../../../flutter_app/assets/content/clf/t3-4.md) | `relational` | [`clf-t3-4-q15`](../../../flutter_app/assets/content/clf/t3-4.questions.json) | 승인 |
| [CLF-C02](../../../flutter_app/lib/data/slide_topics/clf.dart) | 3 | [서브넷의 외부 연결](../../../flutter_app/assets/content/clf/t3-5.md) | `vpc` | [`clf-t3-5-q9`](../../../flutter_app/assets/content/clf/t3-5.questions.json) | 승인 |
| [CLF-C02](../../../flutter_app/lib/data/slide_topics/clf.dart) | 3 | [EBS 데이터의 보존과 이동](../../../flutter_app/assets/content/clf/t3-6.md) | `ebs` | [`clf-t3-6-q13`](../../../flutter_app/assets/content/clf/t3-6.questions.json) | 승인 |
| [CLF-C02](../../../flutter_app/lib/data/slide_topics/clf.dart) | 3 | [수집과 변환, 직접 조회](../../../flutter_app/assets/content/clf/t3-7.md) | `analytics` | [`clf-t3-7-q14`](../../../flutter_app/assets/content/clf/t3-7.questions.json) | 승인 |
| [CLF-C02](../../../flutter_app/lib/data/slide_topics/clf.dart) | 3 | [한 번 발행한 주문을 여러 팀에 전달하기](../../../flutter_app/assets/content/clf/t3-8.md) | `messaging` | [`clf-t3-8-q10`](../../../flutter_app/assets/content/clf/t3-8.questions.json) | 승인 |
| [CLF-C02](../../../flutter_app/lib/data/slide_topics/clf.dart) | 4 | [EC2 요금과 중단 허용 조건](../../../flutter_app/assets/content/clf/t4-1.md) | `purchase-options` | [`clf-t4-1-q3`](../../../flutter_app/assets/content/clf/t4-1.questions.json) | 승인 |
| [CLF-C02](../../../flutter_app/lib/data/slide_topics/clf.dart) | 4 | [예상 비용과 실제 청구액](../../../flutter_app/assets/content/clf/t4-2.md) | `cost-tools` | [`clf-t4-2-q5`](../../../flutter_app/assets/content/clf/t4-2.questions.json) | 승인 |
| [CLF-C02](../../../flutter_app/lib/data/slide_topics/clf.dart) | 4 | [기본 지원으로 해결할 수 있는 일](../../../flutter_app/assets/content/clf/t4-3.md) | `support-plans` | [`clf-t4-3-q1`](../../../flutter_app/assets/content/clf/t4-3.questions.json) | 승인 |
| [DVA-C03](../../../flutter_app/lib/data/slide_topics/dva.dart) | 1 | [Lambda에서 사설 DB에 연결하기](../../../flutter_app/assets/content/dva/dva-t1-2.md) | `vpc` | 문서 복습 | 없음 |
| [DVA-C03](../../../flutter_app/lib/data/slide_topics/dva.dart) | 1 | [S3 수명 주기의 두 가지 작업](../../../flutter_app/assets/content/dva/dva-t1-3.md) | `s3-lifecycle` | 문서 복습 | 없음 |
| [DVA-C03](../../../flutter_app/lib/data/slide_topics/dva.dart) | 2 | [Cognito 로그인과 AWS 접근](../../../flutter_app/assets/content/dva/dva-t2-1.md) | `cognito` | 문서 복습 | 없음 |
| [DVA-C03](../../../flutter_app/lib/data/slide_topics/dva.dart) | 2 | [저장된 파일과 전송 경로 보호](../../../flutter_app/assets/content/dva/dva-t2-2.md) | `at-rest-in-transit` | 문서 복습 | 없음 |
| [DVA-C03](../../../flutter_app/lib/data/slide_topics/dva.dart) | 2 | [Bedrock 모델 호출 전 확인할 조건](../../../flutter_app/assets/content/dva/dva-t2-3.md) | `model-access` | 문서 복습 | 없음 |
| [DVA-C03](../../../flutter_app/lib/data/slide_topics/dva.dart) | 3 | [Lambda 배포 파일의 형식 선택](../../../flutter_app/assets/content/dva/dva-t3-1.md) | `package` | 문서 복습 | 없음 |
| [DVA-C03](../../../flutter_app/lib/data/slide_topics/dva.dart) | 3 | [테스트 범위와 실제 서비스 경계](../../../flutter_app/assets/content/dva/dva-t3-2.md) | `test-types` | 문서 복습 | 없음 |
| [DVA-C03](../../../flutter_app/lib/data/slide_topics/dva.dart) | 3 | [Lambda 버전과 별칭을 이용한 배포](../../../flutter_app/assets/content/dva/dva-t3-3.md) | `lambda-packaging` | 문서 복습 | 없음 |
| [DVA-C03](../../../flutter_app/lib/data/slide_topics/dva.dart) | 4 | [비동기 호출의 접수와 완료 추적](../../../flutter_app/assets/content/dva/dva-t4-1.md) | `debugging` | 문서 복습 | 없음 |
| [DVA-C03](../../../flutter_app/lib/data/slide_topics/dva.dart) | 4 | [Lambda 로그에서 필요한 기록만 찾기](../../../flutter_app/assets/content/dva/dva-t4-2.md) | `structured-logging` | 문서 복습 | 없음 |
| [DVA-C03](../../../flutter_app/lib/data/slide_topics/dva.dart) | 4 | [Lambda 동시성의 한도와 준비 상태](../../../flutter_app/assets/content/dva/dva-t4-3.md) | `concurrency` | 문서 복습 | 없음 |
| [MLA-C01](../../../flutter_app/lib/data/slide_topics/mla.dart) | 1 | [수집과 분석에 맞는 파일 형식](../../../flutter_app/assets/content/mla/mla-t1-1.md) | `formats` | [`mla-t1-1-q2`](../../../flutter_app/assets/content/mla/mla-t1-1.questions.json) | 없음 |
| [MLA-C01](../../../flutter_app/lib/data/slide_topics/mla.dart) | 1 | [결측값과 이상값을 다루는 기준](../../../flutter_app/assets/content/mla/mla-t1-2.md) | `cleaning` | [`mla-t1-2-q1`](../../../flutter_app/assets/content/mla/mla-t1-2.questions.json) | 없음 |
| [MLA-C01](../../../flutter_app/lib/data/slide_topics/mla.dart) | 1 | [민감 데이터의 위치 찾기](../../../flutter_app/assets/content/mla/mla-t1-3.md) | `sensitive-data` | [`mla-t1-3-q13`](../../../flutter_app/assets/content/mla/mla-t1-3.questions.json) | 없음 |
| [MLA-C01](../../../flutter_app/lib/data/slide_topics/mla.dart) | 2 | [이미지 모델이 답할 단위 정하기](../../../flutter_app/assets/content/mla/mla-t2-1.md) | `algo-selection` | [`mla-t2-1-q10`](../../../flutter_app/assets/content/mla/mla-t2-1.questions.json) | 없음 |
| [MLA-C01](../../../flutter_app/lib/data/slide_topics/mla.dart) | 2 | [배치 크기와 총 반복 수 계산](../../../flutter_app/assets/content/mla/mla-t2-2.md) | `training-elements` | [`mla-t2-2-q1`](../../../flutter_app/assets/content/mla/mla-t2-2.questions.json) | 없음 |
| [MLA-C01](../../../flutter_app/lib/data/slide_topics/mla.dart) | 2 | [분류 임계값과 두 가지 오판](../../../flutter_app/assets/content/mla/mla-t2-3.md) | `curve-metrics` | [`mla-t2-3-q6`](../../../flutter_app/assets/content/mla/mla-t2-3.questions.json) | 없음 |
| [MLA-C01](../../../flutter_app/lib/data/slide_topics/mla.dart) | 3 | [훈련을 늦추는 자원 찾기](../../../flutter_app/assets/content/mla/mla-t3-1.md) | `compute-choice` | [`mla-t3-1-q25`](../../../flutter_app/assets/content/mla/mla-t3-1.questions.json) | 없음 |
| [MLA-C01](../../../flutter_app/lib/data/slide_topics/mla.dart) | 3 | [대상 추적에 쓸 부하 지표](../../../flutter_app/assets/content/mla/mla-t3-2.md) | `scaling-metrics` | [`mla-t3-2-q6`](../../../flutter_app/assets/content/mla/mla-t3-2.questions.json) | 없음 |
| [MLA-C01](../../../flutter_app/lib/data/slide_topics/mla.dart) | 3 | [CodePipeline 실행 순서 정하기](../../../flutter_app/assets/content/mla/mla-t3-3.md) | `codepipeline` | [`mla-t3-3-q5`](../../../flutter_app/assets/content/mla/mla-t3-3.questions.json) | 없음 |
| [MLA-C01](../../../flutter_app/lib/data/slide_topics/mla.dart) | 4 | [Model Monitor가 비교할 기준 만들기](../../../flutter_app/assets/content/mla/mla-t4-1.md) | `model-monitor-flow` | [`mla-t4-1-q4`](../../../flutter_app/assets/content/mla/mla-t4-1.questions.json) | 없음 |
| [MLA-C01](../../../flutter_app/lib/data/slide_topics/mla.dart) | 4 | [추론 호출과 장비 지표의 위치](../../../flutter_app/assets/content/mla/mla-t4-2.md) | `sagemaker-namespaces` | [`mla-t4-2-q3`](../../../flutter_app/assets/content/mla/mla-t4-2.questions.json) | 없음 |
| [MLA-C01](../../../flutter_app/lib/data/slide_topics/mla.dart) | 4 | [학습 작업의 최소 권한 판단](../../../flutter_app/assets/content/mla/mla-t4-3.md) | `least-privilege-policies` | [`mla-t4-3-q9`](../../../flutter_app/assets/content/mla/mla-t4-3.questions.json) | 없음 |

## 기존 P0 3편의 회귀 검사 대상

| 시험 | 도메인 | 강의와 원문 | 절 ID | 확인 문항 | 오디오 |
|---|---:|---|---|---|---|
| [SAA-C03](../../../flutter_app/lib/data/slide_lesson.dart) | 3 | [Alias와 CNAME](../../../flutter_app/assets/content/saa/saa-t3-7.md) | `alias-vs-cname` | [`saa-t3-7-q2`](../../../flutter_app/assets/content/saa/saa-t3-7.questions.json) | 승인 |
| [CLF-C02](../../../flutter_app/lib/data/slide_lesson.dart) | 1 | [탄력성·고가용성·민첩성](../../../flutter_app/assets/content/clf/t1-1.md) | `ha-elasticity` | [`clf-t1-1-q3`](../../../flutter_app/assets/content/clf/t1-1.questions.json) | 승인 |
| [DVA-C03](../../../flutter_app/lib/data/slide_lesson.dart) | 1 | [동기와 비동기](../../../flutter_app/assets/content/dva/dva-t1-1.md) | `sync-async` | 문서 복습 | 없음 |

## 검증 기록

아래 집계는 같은 강의를 다른 방식으로 검사한 결과라 서로 합산하지 않는다.

| 검사 | 결과 |
|---|---|
| Flutter 전체 회귀 | **6,370건 통과, 실패 0건**. 기본 설정에서 건너뛴 오디오 라우트 1건은 두 기능을 켠 별도 검사에서 통과했다. |
| [위젯 검사](../../../flutter_app/test/slide_lesson_test.dart) | **154편 × 4개 화면 = 616건 통과**. 1366×820, 390×844, 320×568, 가로 844×390에서 탐색·표시·조건 3개·오답과 정답·복습·재시작을 해당 강의에 맞게 확인했다. 별도로 320×568에서 글자 150%로 자동 진행과 정지, 1024×768에서 원문 위치 보존, 390×844에서 직접 진입 뒤 원문 절 복귀도 확인했다. |
| [등록 목록과 문항](../2026-12-23-slide-lecture-review/build-exams.cjs) | 9개 시험의 학습 문서 154편과 강의가 일대일로 일치한다. 두 보고서의 시험 코드·제목·절·문항 ID를 등록 코드 및 원문과 대조했다. 같은 절에 다른 검증 문항이 있어도 선택한 ID가 다르면 검사에서 실패한다. |
| 분석·빌드·기능 설정 | Flutter 정적 분석 이상 없음. 슬라이드와 오디오를 켜고 웹 릴리스 빌드와 Android 디버그 빌드에 성공했다. 슬라이드를 끈 검사 310건에서 진입점 숨김과 문서 복귀를 확인했다. |
| [문서 오디오](../../../flutter_app/test/slide_audio_test.dart) | 강의와 오디오를 함께 켜고 83건 통과. 승인된 39편을 각각 재생 중과 일시정지 상태에서 검사했다. 장면만 넘기면 재생 위치가 바뀌지 않고 ‘이 절부터 듣기’에서 기존 구간표의 위치로 이동했다. 재생 큐와 반복 설정도 유지했다. |
| [Chromium 웹 검사](../2026-12-24-slide-p1/web.test.cjs) | **154편 × 3개 화면 = 462건 통과**. 1366×820 마우스와 390×844·320×568 터치에서 강의 제목과 단계 수, 두 번째 조건의 판단 근거, 강의 복귀 및 원문 절 주소, 문항 로드, 오디오 버튼 노출과 자동 재생 여부를 확인했다. 새 64편은 이 중 192건이다. |
| 웹 채점과 처음부터 | **네 시험 67편 × 3개 화면 = 201건 통과**. 문제 파일에서 지정한 55문항에 답을 선택하고 정답 표시와 정리를 확인했다. DVA 12편은 마무리로 이동했다. 전부 원문 복귀 버튼과 첫 단계 재시작을 확인했다. [MLA 채점 · 320px](mla-t2-2-320-graded.png) · [DVA 복습 · 390px](dva-t1-2-390-review.png) |
| Android 앱 | API 36 Pixel 6 에뮬레이터(1080×2400, 420dpi)에 x86_64 디버그 APK를 설치했다. [SAA 강의](android-saa-t1-1-start.png), CLF, DVA, MLA에서 한 편씩 직접 진입하고 시스템 뒤로 가기로 돌아갔다. ‘IAM 역할과 STS’, ‘6대 기둥’, ‘VPC 연결’, [‘데이터 형식’](android-mla-t1-1-doc.png)의 원문 제목을 확인했다. |

### 검사 중 발견하고 수정한 사항

1. 웹에서는 승인된 문서로 복귀할 때 [플레이어](../../../flutter_app/lib/data/web_audio_backend.dart)가 재생 시간을 읽으려고 오디오 메타데이터를 요청할 수 있다. 웹 검사는 요청이 승인된 해당 문서 경로인지와 브라우저에서 재생이 시작됐는지를 각각 확인한다. 외부 음원 요청은 차단했다.
2. MLA의 문항 파일 8개는 50 KiB를 넘는다. Flutter 위젯 테스트의 가상 시계가 별도 실행 환경의 UTF-8 변환보다 먼저 멈춰 최초 검사 40건에서 화면을 찾지 못했다. [테스트](../../../flutter_app/test/slide_lesson_test.dart)에서 원문과 문항이 실제로 로드될 때까지 기다리도록 했다. 문서 상단과 절에서 강의를 연 직후에도 로딩이 끝나고 강의 본문이 표시되는지 확인한다. 앱의 로딩 동작과 문항 파일은 유지했다.

### 다시 검사하기

저장소 루트에서 시작한다. 웹 검사는 Playwright와 Chromium이 필요하다. 별도 설치 경로를 쓸 때는 `playwright` 대신 모듈 경로를 첫 인수로 지정한다. 두 번째 인수는 쉼표로 구분한 문서 ID 접두사 목록이다.

```powershell
node docs/audits/2026-12-23-slide-lecture-review/build-exams.cjs --check
Set-Location flutter_app
flutter analyze --no-pub
flutter test --no-pub -r expanded
flutter test --no-pub --dart-define=slide_lecture=true --dart-define=audio_lecture=true test/slide_audio_test.dart test/audio_route_identity_test.dart test/release_flag_sync_test.dart
flutter test --no-pub --dart-define=slide_lecture=false test/slide_lesson_test.dart --name "진입하고 돌아갈 때|직접 주소에서|문서 상단|잘못된 판본"
flutter build web --no-pub --release --no-web-resources-cdn --no-wasm-dry-run --output=build/slides-p1 --dart-define=slide_lecture=true --dart-define=audio_lecture=true
node ../docs/audits/2026-12-24-slide-p1/web.test.cjs
node ../docs/audits/2026-12-24-slide-p1/web.test.cjs playwright "saa,clf,dva,mla" --review
flutter build apk --debug --no-pub --target-platform android-x64 --dart-define=slide_lecture=true --dart-define=audio_lecture=true
```

웹에서 직접 확인하려면 `flutter run -d chrome --dart-define=slide_lecture=true --dart-define=audio_lecture=true`로 실행한 뒤 학습 문서 상단이나 해당 절에서 연다. 직접 진입 경로의 예는 `/#/cert/MLA-C01/study/mla-t2-2/slides/training-elements?v=1`이다. 릴리스 빌드에서 슬라이드는 명시적으로 켜야 한다.

### 검증 범위

이 기록은 로컬 빌드, Chromium 터치 환경, Android 에뮬레이터 기준이다. 각 문서에서는 대표 절 한 곳을 다룬다. 새 강의의 Android 실기기, 모바일 Safari, 화면 낭독, 실제 음원의 구간별 청취와 잠금 화면 동작은 추가 확인이 필요하다.

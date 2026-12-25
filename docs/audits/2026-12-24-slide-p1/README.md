# P1 슬라이드 강의 적용 및 검증

2026-12-24 KST · [시험별 계획](../../plans/2026-12-23-slide-exams.md) · [P0와 Play 내부 테스트 코드 6](../2026-12-24-slide-flutter/README.md) · [강의 등록과 문항 검사](../../../flutter_app/lib/data/slide_lesson.dart)

**P1의 학습 문서 87편 모두에서 대표 절 하나씩을 슬라이드 강의로 열 수 있다.** 25개 도메인에서 먼저 구현한 25편에 나머지 62편을 추가했다. 문서마다 시작 상황 → 개념 구분 → 조건별 비교 → 조건 실험 → 판단 순서 → 확인 문제까지 6장면, 15단계다. PC는 본문 옆에서, 좁은 화면은 하단 시트에서 탐색과 실험을 진행한다.

| 시험 | 첫 적용 | 이번 추가 | 적용 문서 / 전체 | 추가 강의 화면 |
|---|---:|---:|---:|---|
| SOA-C03 | 5 | 15 | 20 / 20 | [ELB 상태 확인 절로 복귀 · 390px](soa-t1-4-390-return.png) |
| DEA-C01 | 4 | 13 | 17 / 17 | [Athena 파티션 실험 · 1366px](dea-t2-2-1366-lab.png) |
| AIF-C01 | 5 | 9 | 14 / 14 | [전이 학습과 미세 조정 · 390px](aif-t3-3-390-start.png) |
| SCS-C03 | 6 | 10 | 16 / 16 | [StackSets 자동 배포 · 320px](scs-t6-2-320-lab.png) |
| AIP-C01 | 5 | 15 | 20 / 20 | [프롬프트 구성 관리 · 390px](aip-t1-6-390-lab.png) |
| 합계 | 25 | 62 | **87 / 87** | 문서마다 한 절 |

| 구분 | 적용 범위 |
|---|---|
| Google Play 내부 테스트 코드 6 | P0의 SAA·CLF·DVA 각 1개. [Fold6 알림 잔류 문제](../2026-12-24-android-stop-notification.md)는 재현 절차만 기록했다. 이번 작업에서 정지 처리를 변경하지 않았다. |
| P1 완료 당시의 로컬 Flutter | P0 포함 8개 시험 90개 강의. 89개에 확인 문제를 연결했고 DVA는 문서 복습으로 마친다. 운영 웹과 Play에 P1을 배포하지 않았다. |
| 후속 적용 | [나머지 64편의 검증 기록](../2026-12-24-slide-all/README.md)과 [전체 학습 문서 154편의 최신 상태](../2026-12-23-slide-lecture-review/coverage.md)를 참고한다. 12월 23일 HTML 시안에서는 9편을 시범 주제로, 145편을 후보로 분류했다. |

## 절과 문항 연결

학습 문서 상단의 **슬라이드 강의** 또는 해당 절 옆의 강의 아이콘을 누른다. 시험 코드는 강의 소스, 강의 제목은 원문, 문항 ID는 해당 문서의 문제 파일로 연결된다. 예를 들어 SOA 도메인 1은 `/#/cert/SOA-C03/study/soa-t1-1/slides/alarms?v=1`로 바로 열 수 있다.

| 시험 | 도메인 | 강의와 원문 | 절 ID | 확인 문항 |
|---|---:|---|---|---|
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 1 | [CloudWatch 경보](../../../flutter_app/assets/content/soa/soa-t1-1.md) | `alarms` | [`soa-t1-1-q4`](../../../flutter_app/assets/content/soa/soa-t1-1.questions.json) |
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 1 | [EC2 내부 지표 수집](../../../flutter_app/assets/content/soa/soa-t1-2.md) | `cloudwatch-agent` | [`soa-t1-2-q10`](../../../flutter_app/assets/content/soa/soa-t1-2.questions.json) |
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 1 | [이벤트와 정기 실행](../../../flutter_app/assets/content/soa/soa-t1-3.md) | `eventbridge` | [`soa-t1-3-q8`](../../../flutter_app/assets/content/soa/soa-t1-3.questions.json) |
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 1 | [로드 밸런서 상태 확인](../../../flutter_app/assets/content/soa/soa-t1-4.md) | `elb-health-checks` | [`soa-t1-4-q10`](../../../flutter_app/assets/content/soa/soa-t1-4.questions.json) |
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 1 | [버스트와 CPU 크레딧](../../../flutter_app/assets/content/soa/soa-t1-5.md) | `ec2-instance-types` | [`soa-t1-5-q1`](../../../flutter_app/assets/content/soa/soa-t1-5.questions.json) |
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 2 | [Auto Scaling 용량](../../../flutter_app/assets/content/soa/soa-t2-1.md) | `asg-components` | [`soa-t2-1-q1`](../../../flutter_app/assets/content/soa/soa-t2-1.questions.json) |
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 2 | [RDS 대기 인스턴스](../../../flutter_app/assets/content/soa/soa-t2-2.md) | `rds-multi-az` | [`soa-t2-2-q1`](../../../flutter_app/assets/content/soa/soa-t2-2.questions.json) |
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 2 | [S3 삭제와 버전 복구](../../../flutter_app/assets/content/soa/soa-t2-3.md) | `s3-data-protection` | [`soa-t2-3-q11`](../../../flutter_app/assets/content/soa/soa-t2-3.questions.json) |
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 2 | [교차 리전 DB 복구](../../../flutter_app/assets/content/soa/soa-t2-4.md) | `rds-cross-region` | [`soa-t2-4-q10`](../../../flutter_app/assets/content/soa/soa-t2-4.questions.json) |
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 3 | [변경 세트의 수명](../../../flutter_app/assets/content/soa/soa-t3-1.md) | `stacks-change-sets` | [`soa-t3-1-q4`](../../../flutter_app/assets/content/soa/soa-t3-1.questions.json) |
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 3 | [새 버전 배포 전략](../../../flutter_app/assets/content/soa/soa-t3-2.md) | `deployment-strategies` | [`soa-t3-2-q14`](../../../flutter_app/assets/content/soa/soa-t3-2.questions.json) |
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 3 | [Session Manager 연결](../../../flutter_app/assets/content/soa/soa-t3-3.md) | `session-manager` | [`soa-t3-3-q6`](../../../flutter_app/assets/content/soa/soa-t3-3.questions.json) |
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 3 | [이벤트 규칙의 범위](../../../flutter_app/assets/content/soa/soa-t3-4.md) | `eventbridge-rules` | [`soa-t3-4-q2`](../../../flutter_app/assets/content/soa/soa-t3-4.questions.json) |
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 4 | [IAM 감사 자료](../../../flutter_app/assets/content/soa/soa-t4-1.md) | `credential-audit-tools` | [`soa-t4-1-q11`](../../../flutter_app/assets/content/soa/soa-t4-1.questions.json) |
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 4 | [Config 평가와 교정](../../../flutter_app/assets/content/soa/soa-t4-2.md) | `aws-config` | [`soa-t4-2-q15`](../../../flutter_app/assets/content/soa/soa-t4-2.questions.json) |
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 4 | [RDS 저장 암호화 전환](../../../flutter_app/assets/content/soa/soa-t4-3.md) | `encryption-at-rest` | [`soa-t4-3-q7`](../../../flutter_app/assets/content/soa/soa-t4-3.questions.json) |
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 5 | [영역형 NAT 게이트웨이](../../../flutter_app/assets/content/soa/soa-t5-1.md) | `nat-gateway-vs-instance` | [`soa-t5-1-q6`](../../../flutter_app/assets/content/soa/soa-t5-1.questions.json) |
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 5 | [전용 회선과 전송 보호](../../../flutter_app/assets/content/soa/soa-t5-2.md) | `direct-connect` | [`soa-t5-2-q8`](../../../flutter_app/assets/content/soa/soa-t5-2.questions.json) |
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 5 | [CloudFront 캐시 갱신](../../../flutter_app/assets/content/soa/soa-t5-3.md) | `cloudfront` | [`soa-t5-3-q11`](../../../flutter_app/assets/content/soa/soa-t5-3.questions.json) |
| [SOA-C03](../../../flutter_app/lib/data/slide_topics/soa.dart) | 5 | [VPC 흐름 로그 해석](../../../flutter_app/assets/content/soa/soa-t5-4.md) | `vpc-flow-logs` | [`soa-t5-4-q1`](../../../flutter_app/assets/content/soa/soa-t5-4.questions.json) |
| [DEA-C01](../../../flutter_app/lib/data/slide_topics/dea.dart) | 1 | [스트리밍 수집 방식](../../../flutter_app/assets/content/dea/dea-t1-1.md) | `streaming-choice` | [`dea-t1-1-q1`](../../../flutter_app/assets/content/dea/dea-t1-1.questions.json) |
| [DEA-C01](../../../flutter_app/lib/data/slide_topics/dea.dart) | 1 | [여러 원본의 데이터 통합](../../../flutter_app/assets/content/dea/dea-t1-2.md) | `integration` | [`dea-t1-2-q15`](../../../flutter_app/assets/content/dea/dea-t1-2.questions.json) |
| [DEA-C01](../../../flutter_app/lib/data/slide_topics/dea.dart) | 1 | [SQS 메시지 처리 시간](../../../flutter_app/assets/content/dea/dea-t1-3.md) | `notifications` | [`dea-t1-3-q13`](../../../flutter_app/assets/content/dea/dea-t1-3.questions.json) |
| [DEA-C01](../../../flutter_app/lib/data/slide_topics/dea.dart) | 1 | [Lambda 동시성과 지연](../../../flutter_app/assets/content/dea/dea-t1-4.md) | `lambda-concurrency` | [`dea-t1-4-q1`](../../../flutter_app/assets/content/dea/dea-t1-4.questions.json) |
| [DEA-C01](../../../flutter_app/lib/data/slide_topics/dea.dart) | 2 | [DynamoDB 조회 키](../../../flutter_app/assets/content/dea/dea-t2-1.md) | `dynamodb-store` | [`dea-t2-1-q9`](../../../flutter_app/assets/content/dea/dea-t2-1.questions.json) |
| [DEA-C01](../../../flutter_app/lib/data/slide_topics/dea.dart) | 2 | [Athena 파티션 발견](../../../flutter_app/assets/content/dea/dea-t2-2.md) | `partition-sync` | [`dea-t2-2-q3`](../../../flutter_app/assets/content/dea/dea-t2-2.questions.json) |
| [DEA-C01](../../../flutter_app/lib/data/slide_topics/dea.dart) | 2 | [S3 접근 빈도와 보관](../../../flutter_app/assets/content/dea/dea-t2-3.md) | `s3-classes` | [`dea-t2-3-q6`](../../../flutter_app/assets/content/dea/dea-t2-3.questions.json) |
| [DEA-C01](../../../flutter_app/lib/data/slide_topics/dea.dart) | 2 | [Redshift 데이터 배치](../../../flutter_app/assets/content/dea/dea-t2-4.md) | `redshift-table-design` | [`dea-t2-4-q2`](../../../flutter_app/assets/content/dea/dea-t2-4.questions.json) |
| [DEA-C01](../../../flutter_app/lib/data/slide_topics/dea.dart) | 3 | [Glue 잡 북마크](../../../flutter_app/assets/content/dea/dea-t3-1.md) | `service-features` | [`dea-t3-1-q9`](../../../flutter_app/assets/content/dea/dea-t3-1.questions.json) |
| [DEA-C01](../../../flutter_app/lib/data/slide_topics/dea.dart) | 3 | [Redshift 뷰 선택](../../../flutter_app/assets/content/dea/dea-t3-2.md) | `views` | [`dea-t3-2-q7`](../../../flutter_app/assets/content/dea/dea-t3-2.questions.json) |
| [DEA-C01](../../../flutter_app/lib/data/slide_topics/dea.dart) | 3 | [파이프라인 알림 경로](../../../flutter_app/assets/content/dea/dea-t3-3.md) | `notifications` | [`dea-t3-3-q5`](../../../flutter_app/assets/content/dea/dea-t3-3.questions.json) |
| [DEA-C01](../../../flutter_app/lib/data/slide_topics/dea.dart) | 3 | [Glue 데이터 품질 점수](../../../flutter_app/assets/content/dea/dea-t3-4.md) | `glue-dq` | [`dea-t3-4-q5`](../../../flutter_app/assets/content/dea/dea-t3-4.questions.json) |
| [DEA-C01](../../../flutter_app/lib/data/slide_topics/dea.dart) | 4 | [Glue의 사설 연결](../../../flutter_app/assets/content/dea/dea-t4-1.md) | `security-groups` | [`dea-t4-1-q1`](../../../flutter_app/assets/content/dea/dea-t4-1.questions.json) |
| [DEA-C01](../../../flutter_app/lib/data/slide_topics/dea.dart) | 4 | [Lake Formation 접근 범위](../../../flutter_app/assets/content/dea/dea-t4-2.md) | `lake-formation` | [`dea-t4-2-q8`](../../../flutter_app/assets/content/dea/dea-t4-2.questions.json) |
| [DEA-C01](../../../flutter_app/lib/data/slide_topics/dea.dart) | 4 | [마스킹과 재식별](../../../flutter_app/assets/content/dea/dea-t4-3.md) | `masking` | [`dea-t4-3-q4`](../../../flutter_app/assets/content/dea/dea-t4-3.questions.json) |
| [DEA-C01](../../../flutter_app/lib/data/slide_topics/dea.dart) | 4 | [CloudTrail 감사 기록](../../../flutter_app/assets/content/dea/dea-t4-4.md) | `cloudtrail` | [`dea-t4-4-q1`](../../../flutter_app/assets/content/dea/dea-t4-4.questions.json) |
| [DEA-C01](../../../flutter_app/lib/data/slide_topics/dea.dart) | 4 | [Redshift 데이터 공유](../../../flutter_app/assets/content/dea/dea-t4-5.md) | `redshift-sharing` | [`dea-t4-5-q4`](../../../flutter_app/assets/content/dea/dea-t4-5.questions.json) |
| [AIF-C01](../../../flutter_app/lib/data/slide_topics/aif.dart) | 1 | [데이터 구조 구분](../../../flutter_app/assets/content/aif/aif-t1-1.md) | `data-types` | [`aif-t1-1-q11`](../../../flutter_app/assets/content/aif/aif-t1-1.questions.json) |
| [AIF-C01](../../../flutter_app/lib/data/slide_topics/aif.dart) | 1 | [규칙과 기계 학습](../../../flutter_app/assets/content/aif/aif-t1-2.md) | `not-fit` | [`aif-t1-2-q5`](../../../flutter_app/assets/content/aif/aif-t1-2.questions.json) |
| [AIF-C01](../../../flutter_app/lib/data/slide_topics/aif.dart) | 1 | [모델 평가와 피드백](../../../flutter_app/assets/content/aif/aif-t1-3.md) | `pipeline` | [`aif-t1-3-q3`](../../../flutter_app/assets/content/aif/aif-t1-3.questions.json) |
| [AIF-C01](../../../flutter_app/lib/data/slide_topics/aif.dart) | 2 | [프롬프트 캐싱](../../../flutter_app/assets/content/aif/aif-t2-1.md) | `token-pricing` | [`aif-t2-1-q8`](../../../flutter_app/assets/content/aif/aif-t2-1.questions.json) |
| [AIF-C01](../../../flutter_app/lib/data/slide_topics/aif.dart) | 2 | [생성형 AI의 강점](../../../flutter_app/assets/content/aif/aif-t2-2.md) | `benefits` | [`aif-t2-2-q1`](../../../flutter_app/assets/content/aif/aif-t2-2.questions.json) |
| [AIF-C01](../../../flutter_app/lib/data/slide_topics/aif.dart) | 2 | [모델 개발 서비스 선택](../../../flutter_app/assets/content/aif/aif-t2-3.md) | `services` | [`aif-t2-3-q2`](../../../flutter_app/assets/content/aif/aif-t2-3.questions.json) |
| [AIF-C01](../../../flutter_app/lib/data/slide_topics/aif.dart) | 3 | [모델의 길이 제한](../../../flutter_app/assets/content/aif/aif-t3-1.md) | `model-criteria` | [`aif-t3-1-q1`](../../../flutter_app/assets/content/aif/aif-t3-1.questions.json) |
| [AIF-C01](../../../flutter_app/lib/data/slide_topics/aif.dart) | 3 | [프롬프트의 구성 요소](../../../flutter_app/assets/content/aif/aif-t3-2.md) | `constructs` | [`aif-t3-2-q1`](../../../flutter_app/assets/content/aif/aif-t3-2.questions.json) |
| [AIF-C01](../../../flutter_app/lib/data/slide_topics/aif.dart) | 3 | [전이 학습과 미세 조정](../../../flutter_app/assets/content/aif/aif-t3-3.md) | `fine-tuning-methods` | [`aif-t3-3-q8`](../../../flutter_app/assets/content/aif/aif-t3-3.questions.json) |
| [AIF-C01](../../../flutter_app/lib/data/slide_topics/aif.dart) | 3 | [모델 응답 평가 방식](../../../flutter_app/assets/content/aif/aif-t3-4.md) | `approaches` | [`aif-t3-4-q1`](../../../flutter_app/assets/content/aif/aif-t3-4.questions.json) |
| [AIF-C01](../../../flutter_app/lib/data/slide_topics/aif.dart) | 4 | [가드레일 적용 지점](../../../flutter_app/assets/content/aif/aif-t4-1.md) | `guardrails` | [`aif-t4-1-q5`](../../../flutter_app/assets/content/aif/aif-t4-1.questions.json) |
| [AIF-C01](../../../flutter_app/lib/data/slide_topics/aif.dart) | 4 | [투명성과 설명 가능성](../../../flutter_app/assets/content/aif/aif-t4-2.md) | `transparent-vs-opaque` | [`aif-t4-2-q3`](../../../flutter_app/assets/content/aif/aif-t4-2.questions.json) |
| [AIF-C01](../../../flutter_app/lib/data/slide_topics/aif.dart) | 5 | [데이터 계보](../../../flutter_app/assets/content/aif/aif-t5-1.md) | `provenance` | [`aif-t5-1-q5`](../../../flutter_app/assets/content/aif/aif-t5-1.questions.json) |
| [AIF-C01](../../../flutter_app/lib/data/slide_topics/aif.dart) | 5 | [AI 서비스 감사 자료](../../../flutter_app/assets/content/aif/aif-t5-2.md) | `services` | [`aif-t5-2-q1`](../../../flutter_app/assets/content/aif/aif-t5-2.questions.json) |
| [SCS-C03](../../../flutter_app/lib/data/slide_topics/scs.dart) | 1 | [보안 모니터링 신호](../../../flutter_app/assets/content/scs/scs-t1-1.md) | `requirements` | [`scs-t1-1-q2`](../../../flutter_app/assets/content/scs/scs-t1-1.questions.json) |
| [SCS-C03](../../../flutter_app/lib/data/slide_topics/scs.dart) | 1 | [조직 추적과 로그 전달](../../../flutter_app/assets/content/scs/scs-t1-2.md) | `configure` | [`scs-t1-2-q3`](../../../flutter_app/assets/content/scs/scs-t1-2.questions.json) |
| [SCS-C03](../../../flutter_app/lib/data/slide_topics/scs.dart) | 1 | [Lambda 로그 전송 권한](../../../flutter_app/assets/content/scs/scs-t1-3.md) | `analyze` | [`scs-t1-3-q2`](../../../flutter_app/assets/content/scs/scs-t1-3.questions.json) |
| [SCS-C03](../../../flutter_app/lib/data/slide_topics/scs.dart) | 2 | [사고 조사와 런북](../../../flutter_app/assets/content/scs/scs-t2-1.md) | `runbooks` | [`scs-t2-1-q4`](../../../flutter_app/assets/content/scs/scs-t2-1.questions.json) |
| [SCS-C03](../../../flutter_app/lib/data/slide_topics/scs.dart) | 2 | [사고 증거 보관](../../../flutter_app/assets/content/scs/scs-t2-2.md) | `capture` | [`scs-t2-2-q3`](../../../flutter_app/assets/content/scs/scs-t2-2.questions.json) |
| [SCS-C03](../../../flutter_app/lib/data/slide_topics/scs.dart) | 3 | [웹 보호 범위](../../../flutter_app/assets/content/scs/scs-t3-1.md) | `strategy` | [`scs-t3-1-q1`](../../../flutter_app/assets/content/scs/scs-t3-1.questions.json) |
| [SCS-C03](../../../flutter_app/lib/data/slide_topics/scs.dart) | 3 | [Inspector 결과 분류](../../../flutter_app/assets/content/scs/scs-t3-2.md) | `scan` | [`scs-t3-2-q5`](../../../flutter_app/assets/content/scs/scs-t3-2.questions.json) |
| [SCS-C03](../../../flutter_app/lib/data/slide_topics/scs.dart) | 3 | [보안 그룹과 네트워크 ACL](../../../flutter_app/assets/content/scs/scs-t3-3.md) | `controls` | [`scs-t3-3-q1`](../../../flutter_app/assets/content/scs/scs-t3-3.questions.json) |
| [SCS-C03](../../../flutter_app/lib/data/slide_topics/scs.dart) | 4 | [Identity Center 인스턴스](../../../flutter_app/assets/content/scs/scs-t4-1.md) | `identity` | [`scs-t4-1-q1`](../../../flutter_app/assets/content/scs/scs-t4-1.questions.json) |
| [SCS-C03](../../../flutter_app/lib/data/slide_topics/scs.dart) | 4 | [외부 업체 역할 위임](../../../flutter_app/assets/content/scs/scs-t4-2.md) | `controls` | [`scs-t4-2-q1`](../../../flutter_app/assets/content/scs/scs-t4-2.questions.json) |
| [SCS-C03](../../../flutter_app/lib/data/slide_topics/scs.dart) | 5 | [ALB 보안 정책 관리](../../../flutter_app/assets/content/scs/scs-t5-1.md) | `enforce-tls` | [`scs-t5-1-q5`](../../../flutter_app/assets/content/scs/scs-t5-1.questions.json) |
| [SCS-C03](../../../flutter_app/lib/data/slide_topics/scs.dart) | 5 | [S3 객체 보존 방식](../../../flutter_app/assets/content/scs/scs-t5-2.md) | `integrity` | [`scs-t5-2-q4`](../../../flutter_app/assets/content/scs/scs-t5-2.questions.json) |
| [SCS-C03](../../../flutter_app/lib/data/slide_topics/scs.dart) | 5 | [KMS 키 저장소 선택](../../../flutter_app/assets/content/scs/scs-t5-3.md) | `key-stores` | [`scs-t5-3-q8`](../../../flutter_app/assets/content/scs/scs-t5-3.questions.json) |
| [SCS-C03](../../../flutter_app/lib/data/slide_topics/scs.dart) | 6 | [Control Tower 제어 시점](../../../flutter_app/assets/content/scs/scs-t6-1.md) | `control-tower` | [`scs-t6-1-q4`](../../../flutter_app/assets/content/scs/scs-t6-1.questions.json) |
| [SCS-C03](../../../flutter_app/lib/data/slide_topics/scs.dart) | 6 | [StackSets 자동 배포](../../../flutter_app/assets/content/scs/scs-t6-2.md) | `iac` | [`scs-t6-2-q1`](../../../flutter_app/assets/content/scs/scs-t6-2.questions.json) |
| [SCS-C03](../../../flutter_app/lib/data/slide_topics/scs.dart) | 6 | [Config 사전 평가의 한계](../../../flutter_app/assets/content/scs/scs-t6-3.md) | `config-rules` | [`scs-t6-3-q1`](../../../flutter_app/assets/content/scs/scs-t6-3.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 1 | [워크로드와 렌즈](../../../flutter_app/assets/content/aip/aip-t1-1.md) | `architecture` | [`aip-t1-1-q5`](../../../flutter_app/assets/content/aip/aip-t1-1.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 1 | [추론 요청의 리전 범위](../../../flutter_app/assets/content/aip/aip-t1-2.md) | `resilience` | [`aip-t1-2-q10`](../../../flutter_app/assets/content/aip/aip-t1-2.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 1 | [학습 자료의 품질 규칙](../../../flutter_app/assets/content/aip/aip-t1-3.md) | `validation` | [`aip-t1-3-q2`](../../../flutter_app/assets/content/aip/aip-t1-3.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 1 | [지식 베이스 운영 범위](../../../flutter_app/assets/content/aip/aip-t1-4.md) | `architecture` | [`aip-t1-4-q1`](../../../flutter_app/assets/content/aip/aip-t1-4.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 1 | [청크와 검색 결과 수](../../../flutter_app/assets/content/aip/aip-t1-5.md) | `chunking` | [`aip-t1-5-q2`](../../../flutter_app/assets/content/aip/aip-t1-5.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 1 | [프롬프트 구성 관리](../../../flutter_app/assets/content/aip/aip-t1-6.md) | `instructions` | [`aip-t1-6-q2`](../../../flutter_app/assets/content/aip/aip-t1-6.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 2 | [도구와 하위 에이전트](../../../flutter_app/assets/content/aip/aip-t2-1.md) | `agentic` | [`aip-t2-1-q2`](../../../flutter_app/assets/content/aip/aip-t2-1.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 2 | [추론 엔드포인트 선택](../../../flutter_app/assets/content/aip/aip-t2-2.md) | `deploy-paths` | [`aip-t2-2-q3`](../../../flutter_app/assets/content/aip/aip-t2-2.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 2 | [이벤트 버스와 Pipes](../../../flutter_app/assets/content/aip/aip-t2-3.md) | `connectivity` | [`aip-t2-3-q3`](../../../flutter_app/assets/content/aip/aip-t2-3.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 2 | [응답 종료 사유 해석](../../../flutter_app/assets/content/aip/aip-t2-4.md) | `interaction` | [`aip-t2-4-q1`](../../../flutter_app/assets/content/aip/aip-t2-4.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 2 | [호출 전 토큰 계산](../../../flutter_app/assets/content/aip/aip-t2-5.md) | `api-interface` | [`aip-t2-5-q3`](../../../flutter_app/assets/content/aip/aip-t2-5.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 3 | [근거와 관련성](../../../flutter_app/assets/content/aip/aip-t3-1.md) | `grounding` | [`aip-t3-1-q6`](../../../flutter_app/assets/content/aip/aip-t3-1.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 3 | [Bedrock 사설 접근 제어](../../../flutter_app/assets/content/aip/aip-t3-2.md) | `protected-env` | [`aip-t3-2-q1`](../../../flutter_app/assets/content/aip/aip-t3-2.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 3 | [모델 카드의 용도 기록](../../../flutter_app/assets/content/aip/aip-t3-3.md) | `compliance-framework` | [`aip-t3-3-q2`](../../../flutter_app/assets/content/aip/aip-t3-3.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 3 | [검색 근거와 답변 검토](../../../flutter_app/assets/content/aip/aip-t3-4.md) | `transparency` | [`aip-t3-4-q6`](../../../flutter_app/assets/content/aip/aip-t3-4.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 4 | [토큰 사용량과 쿼터](../../../flutter_app/assets/content/aip/aip-t4-1.md) | `token-efficiency` | [`aip-t4-1-q1`](../../../flutter_app/assets/content/aip/aip-t4-1.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 4 | [다음 토큰 후보 선택](../../../flutter_app/assets/content/aip/aip-t4-2.md) | `parameters` | [`aip-t4-2-q8`](../../../flutter_app/assets/content/aip/aip-t4-2.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 4 | [에이전트 요청 추적](../../../flutter_app/assets/content/aip/aip-t4-3.md) | `observability` | [`aip-t4-3-q1`](../../../flutter_app/assets/content/aip/aip-t4-3.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 5 | [응답 품질 지표](../../../flutter_app/assets/content/aip/aip-t5-1.md) | `quality-metrics` | [`aip-t5-1-q2`](../../../flutter_app/assets/content/aip/aip-t5-1.questions.json) |
| [AIP-C01](../../../flutter_app/lib/data/slide_topics/aip.dart) | 5 | [최종 프롬프트 진단](../../../flutter_app/assets/content/aip/aip-t5-2.md) | `prompt-ops` | [`aip-t5-2-q14`](../../../flutter_app/assets/content/aip/aip-t5-2.questions.json) |

각 강의의 비교표 세 행과 조건 실험 세 개가 같은 판단 결과를 사용한다. 87개 강의에 조건 실험 261개와 원문 절의 검증 문항 87개가 있다. 강의 종료 시 표시한 문장과 선택한 답이 사라진다. 모의고사 기록, 기존 문제 은행과 AIP 75문항 연습 세트는 유지한다.

- 원문의 절 ID와 같은 절의 `verified` 문항을 연결한다. 시험·문서·절이 다르거나 문항의 선택지와 정답이 유효하지 않으면 채점하지 않는다.
- P1 문서에는 승인된 음성이 없다. 오디오 버튼을 표시하지 않고 기존 재생을 가로채지 않는다. 6초 자동 넘김은 확인 문제에서 멈춘다.
- 문서에서 들어오면 읽던 위치로 돌아간다. 강의 주소로 직접 들어오면 해당 절이 헤더 아래에 보이도록 문서로 복귀한다.

## 설명에서 구분한 조건

- SOA는 누락값이 없는 최근 5개 구간에서 위반이 1회, 3회, 2회일 때 경보 상태를 각각 OK, ALARM, OK로 표시한다. 누락값 처리에는 별도 조건이 있다. [CloudWatch 경보 평가](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/alarm-evaluation.html)
- DEA는 GSI의 별도 용량과 인덱스 쓰기 부족이 원본 쓰기에 미치는 영향을 구분한다. [DynamoDB GSI 쓰기 제한](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/gsi-throttling.html)에서 원본 테이블에 미치는 영향을 확인할 수 있다. Glue는 작업자 사이의 자기 참조 규칙과 DB 연결 포트를 분리했다. [Glue 연결 문제 해결](https://docs.aws.amazon.com/glue/latest/dg/troubleshooting-connection.html)
- AIF는 같은 주제의 표, JSON, 사진을 비교하고 입력과 응답 중 가드레일을 적용할 대상을 구분한다.
- SCS는 지원되는 리소스의 CloudFormation 배포와 서비스에서 직접 생성하는 경로를 구분한다. [Control Tower 사전 제어](https://docs.aws.amazon.com/controltower/latest/controlreference/proactive-controls.html)와 [ELB 조건 키](https://docs.aws.amazon.com/elasticloadbalancing/latest/userguide/security_iam_service-with-iam.html)를 참고했다.
- AIP는 실제 토큰 수와 모델별 쿼터 차감량을 별도로 계산한다. 출력 배수 5는 조건을 명시한 예제에만 쓴다. [Bedrock 토큰 쿼터](https://docs.aws.amazon.com/bedrock/latest/userguide/quotas-token-burndown.html)

- SCS 추가 강의에서는 [위탁 업체의 고객별 외부 ID 관리](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_common-scenarios_third-party.html)와 [사용자 지정 키 저장소의 기능 제약](https://docs.aws.amazon.com/kms/latest/developerguide/key-store-overview.html)을 대조했다. [StackSets 자동 배포](https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/stacksets-orgs-manage-auto-deployment.html)는 권한 모델과 대상 OU를 함께 확인하게 했다. [Config 사전 평가](https://docs.aws.amazon.com/config/latest/developerguide/evaluating-your-resources.html)는 결과 판정과 배포 중단 절차를 구분했다.

## 87편 확대 검사

| 대상 | 결과 |
|---|---|
| Flutter 전체 회귀 | **5,848건 통과**. 기본 설정에서 생략한 오디오 전용 1건은 오디오를 켠 별도 검사에서 통과했다. |
| [문서와 문항 연결](../../../flutter_app/test/slide_lesson_test.dart) | 앱 인덱스의 87개 문서 ID가 각각 한 번씩 등록되고 가이드 25개 도메인을 모두 포함한다. 강의마다 원문 절 ID가 하나이고 같은 절에 속한 검증 문항을 불러왔다. |
| Flutter 위젯 | **87편 × 4개 크기 = 348개 조합 통과**. 1366×820, 390×844, 320×568, 844×390에서 자동 넘김, 탐색과 문장 표시, 조건 3개, 오답 후 정답, 재시작을 검사했다. 별도로 320×568에서 글자 150%로 자동 진행과 확인 문제 앞 정지, 1024×768에서 원문 스크롤 위치 보존, 390×844에서 직접 진입 뒤 복귀를 확인했다. |
| 웹·Android 빌드 | Flutter 정적 분석 경고·오류 없음. 슬라이드와 문서 오디오를 켠 웹 릴리스 빌드 및 Android x86_64 디버그 APK 빌드 성공 |
| [Chromium 검사](web.test.cjs) | 87편 × 3개 크기 = **261개 조합 통과**. 1366×820은 마우스, 390×844와 320×568은 터치로 조작했다. 강의 제목, 확인 문제 버튼, 1→2단계 전환, 두 번째 조건과 판단 근거, 강의 복귀와 원문 절 주소, 문제 파일 로드를 확인했다. 오디오 버튼·MP3 요청·페이지 예외 0건 |
| Android 앱 · API 36 | Pixel 6 에뮬레이터에서 추가 강의 5편을 직접 열고 시스템 뒤로 가기로 복귀했다. SOA 1.2, DEA 2.2, [AIF 3.3](android-aif-t3-3-doc.png), SCS 6.2, AIP 5.2의 강의 제목과 복귀한 절 제목이 일치했다. 번호는 문서 ID 기준이다. |
| 기능 설정 | 강의를 끈 경로 검사 182건 통과. 강의와 오디오를 함께 켠 재생·오디오 경로·릴리스 설정 검사 9건 통과. 일부 검사가 전체 회귀와 겹치므로 합산하지 않는다. |

Android에서 초기 실행을 기다리는 명령이 시간 초과를 보고했고 고정 시간 뒤의 화면 판독에서 일부 제목을 읽지 못했다. 실제로 제목이 나타났는지 확인한 다음 뒤로 가기를 실행해 다섯 문서 모두 두 화면을 확인했다. 이번 결과는 화면 이동 검사이며 시작 시간의 성능 기준은 별도로 측정해야 한다.

## 첫 적용 25편 당시 검사 기록

| 대상 | 결과 |
|---|---|
| Flutter 전체 회귀 | **5,414건 통과**. 기본 설정에서 생략한 오디오 경로 1건은 두 기능을 켜고 별도 통과했다. 아래 부분 검사와 합산하지 않는다. |
| [강의와 원문 연결](../../../flutter_app/test/slide_lesson_test.dart) · [오디오 동작](../../../flutter_app/test/slide_audio_test.dart) | 슬라이드·오디오를 켜고 경로와 릴리스 설정 검사 포함 212건 통과. 슬라이드를 끈 상태에서 버튼 숨김과 직접 주소의 문서 복귀 등 58건 통과 |
| P1 위젯 | 25개 강의 × 4개 크기 = 100개 조합 통과. 1366×820, 390×844, 320×568, 844×390에서 탐색, 문장 표시와 필터, 조건 3개, 오답과 정답, 재시작 검사. 320×568에서는 글자 150%로 자동 진행과 문제 앞 정지도 확인 |
| 정적 분석과 빌드 | 분석 오류·경고 없음. 슬라이드와 오디오를 켠 Flutter Web 릴리스 빌드 및 Android x86_64 디버그 APK 빌드 성공 |
| [Chromium](web.test.cjs) | 다섯 시험의 첫 도메인과 AIF 도메인 4, AIP 도메인 5를 1366×820 PC와 390×844·320×568 터치 환경에서 검사해 **21개 조합 통과**. 1→2단계, 두 번째 조건의 근거 열기, 강의와 원문 절 복귀, 문항 파일 로드, 오디오 버튼·MP3 요청·페이지 예외 0건 확인 |
| Android 앱 · API 36 | Pixel 6 에뮬레이터에서 시험별 첫 강의 5개를 직접 열고 시스템 뒤로 가기로 해당 문서의 절 제목까지 확인했다. [SCS 강의 시작](android-scs-start.png) · [SOA 원문 복귀](android-soa-return.png) |

[SOA PC 실험](soa-t1-1-1366-lab.png) · [DEA 모바일 첫 장면](dea-t1-1-390-start.png) · [AIF 원문 복귀](aif-t4-1-390-return.png) · [SCS 320px 실험](scs-t1-1-320-lab.png) · [AIP 품질 지표](aip-t5-1-390-lab.png)

### 회귀 검사에서 찾은 버전 표기 차이

내부 테스트 앱의 실제 Android 버전 코드는 6이다. 당시 빌드에 사용한 피드백용 상수는 `1.0.0+5`여서 해당 앱에서 보내는 피드백에는 이전 버전이 기록될 수 있다. 로컬 [app_version.dart](../../../flutter_app/lib/app_version.dart)를 [pubspec.yaml](../../../flutter_app/pubspec.yaml)과 같은 `1.0.0+6`으로 수정하고 [버전 일치 검사](../../../flutter_app/test/app_version_sync_test.dart)를 통과했다. 이미 배포된 앱은 바뀌지 않았다. 다음 제출에는 새 버전 코드를 사용하고 번들 생성 전에 두 파일의 값을 맞춘다.

## 남은 검사

P1은 아직 Android 실기기와 모바일 Safari에서 검증하지 않았다. 한글 조합 입력, 화면 낭독, 회전, 접기와 펼치기, 백그라운드 복귀는 기기에서 확인한다. P0 SAA의 알림 잔류는 [별도 기록](../2026-12-24-android-stop-notification.md)에 따라 재검사한다.

## 87편 검사 실행 방법

저장소 루트에서 시작한다. 로컬 웹 검사는 Playwright와 Chromium이 필요하다. Playwright가 다른 경로에 설치돼 있으면 스크립트의 첫 인수로 모듈 경로를 준다. 일부만 다시 검사하려면 두 번째 인수로 `aif` 또는 `aif-t3-3`처럼 문서 ID의 앞부분을 지정한다. 검사 이미지는 `flutter_app/build/p1-images/`에 저장된다.

웹 검사는 이 문서와 [후속 보고서](../2026-12-24-slide-all/README.md)의 연결표를 함께 읽고 실제 원문 목록 및 문항 파일과 대조한다. [시험 상세 화면](../../../flutter_app/lib/pages/cert_detail_page.dart)에서 같은 시험의 문제 파일을 미리 읽을 수 있어 이미 받은 파일도 인정한다. 해당 강의의 확인 문제 버튼과 문항이 일치하는지는 각각 브라우저와 Flutter 위젯에서 확인한다.

```powershell
node docs/audits/2026-12-23-slide-lecture-review/build-exams.cjs --check
Set-Location flutter_app
flutter analyze --no-pub
flutter test --no-pub -r expanded
flutter test --no-pub -r expanded --dart-define=slide_lecture=true --dart-define=audio_lecture=true test/slide_audio_test.dart test/audio_route_identity_test.dart test/release_flag_sync_test.dart
flutter test --no-pub -r expanded --dart-define=slide_lecture=false test/slide_lesson_test.dart --name "진입하고 돌아갈 때|직접 주소에서|문서 상단|잘못된 판본"
flutter build web --no-pub --release --no-web-resources-cdn --no-wasm-dry-run --output=build/slides-p1 --dart-define=slide_lecture=true --dart-define=audio_lecture=true
# 현재 스크립트는 P0·P1과 후속 64편을 포함한 전체 154편을 검사한다.
node ../docs/audits/2026-12-24-slide-p1/web.test.cjs
flutter build apk --debug --no-pub --target-platform android-x64 --dart-define=slide_lecture=true --dart-define=audio_lecture=true
```

직접 확인하려면 `flutter_app`에서 `flutter run -d chrome --dart-define=slide_lecture=true --dart-define=audio_lecture=true`를 실행한다. 개발 빌드에서는 슬라이드를 기본으로 켜며, 릴리스 빌드에서는 명시적으로 켠 경우에만 제공한다.

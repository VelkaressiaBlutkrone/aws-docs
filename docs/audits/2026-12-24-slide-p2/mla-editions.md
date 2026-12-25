# MLA-C01에서 MLA-C02로 넘어갈 때 확인할 항목

2026-12-24 KST · [P2 진행 기록](README.md) · [등록된 가이드](../../../flutter_app/assets/exam_guides/MLA-C01.json)

[AWS 영문 인증 안내와 FAQ](https://aws.amazon.com/certification/certified-machine-learning-engineer-associate/)는 MLA-C01의 마지막 응시일을 **2027년 1월 13일**로 명시한다. [한국어 페이지](https://aws.amazon.com/ko/certification/certified-machine-learning-engineer-associate/)는 한국어 C01을 C02 정식 출시 전까지 제공한다고 설명한다. 영문 페이지 상단과 FAQ의 후속 코드 표기가 서로 달라 후속 코드에는 [공식 시험 가이드](https://docs.aws.amazon.com/aws-certification/latest/machine-learning-engineer-associate-02/machine-learning-engineer-associate-02.html)와 한국어 페이지의 MLA-C02를 사용했다. 등록·예약 시에는 해당 언어의 실제 시험 일정을 확인한다.

[앱 알림](../../../flutter_app/lib/data/cert_lifecycle.dart)은 마지막 응시일 당일까지 날짜를 표시하고 다음 날부터 종료 안내를 표시한다. [자바스크립트 없는 목록](../../../flutter_app/web/index.html)에도 날짜와 자료 기준을 표기한다. 마지막 응시일 이후에도 기존 학습 자료와 연습 이력은 C01에서 열람한다.

## 가이드와 원문 대조

[AWS의 판본 비교표](https://docs.aws.amazon.com/aws-certification/latest/machine-learning-engineer-associate-02/mla-02-comparison.html)에 따르면 도메인 비중은 28·26·22·24%에서 28·24·24·24%로 바뀐다. 12개 작업은 번호가 유지되지만 기술 범위에 추가·이동·삭제가 있다. 아래는 **기존 강의 소재의 검토 방향**이다. 작업 번호는 C02 가이드로, 자료명은 C01 원문으로 연결된다. 수량은 기존 C01 검증 문항 수다.

| 작업 | C01 원문 | 문항 | C02 작성 전 검토할 차이 |
|---|---|---:|---|
| [1.1](https://docs.aws.amazon.com/aws-certification/latest/machine-learning-engineer-associate-02/machine-learning-engineer-associate-02-domain1.html) | [데이터를 수집 및 저장](../../../flutter_app/assets/content/mla/mla-t1-1.md) | 22 | 행과 열 선택을 유지하고 벡터 저장소와 이미지·음성 수집 사례를 추가한다. |
| [1.2](https://docs.aws.amazon.com/aws-certification/latest/machine-learning-engineer-associate-02/machine-learning-engineer-associate-02-domain1.html) | [데이터 변환 및 특성 추출 수행](../../../flutter_app/assets/content/mla/mla-t1-2.md) | 23 | 결측 대체를 1.3과 함께 재검토한다. 임베딩·문서 분할·비식별화 예제를 추가한다. |
| [1.3](https://docs.aws.amazon.com/aws-certification/latest/machine-learning-engineer-associate-02/machine-learning-engineer-associate-02-domain1.html) | [데이터 무결성을 보장하고 모델링을 위한 데이터 준비](../../../flutter_app/assets/content/mla/mla-t1-3.md) | 24 | 민감 데이터 강의는 1.2와도 연결된다. 입력 품질과 편향, 질문·응답 쌍 검증으로 예제를 나눈다. |
| [2.1](https://docs.aws.amazon.com/aws-certification/latest/machine-learning-engineer-associate-02/machine-learning-engineer-associate-02-domain2.html) | [모델링 접근 방식 선택](../../../flutter_app/assets/content/mla/mla-t2-1.md) | 23 | 이미지 출력 단위 비교를 더 넓혀 기반 모델 선택, 검색 증강과 지연·비용 조건을 다룬다. |
| [2.2](https://docs.aws.amazon.com/aws-certification/latest/machine-learning-engineer-associate-02/machine-learning-engineer-associate-02-domain2.html) | [모델 훈련 및 개선](../../../flutter_app/assets/content/mla/mla-t2-2.md) | 28 | 배치 계산의 전제를 보존하고 도메인별 모델 조정과 검색 품질 개선을 추가한다. 기존 모델 축소 예시는 재검토한다. |
| [2.3](https://docs.aws.amazon.com/aws-certification/latest/machine-learning-engineer-associate-02/machine-learning-engineer-associate-02-domain2.html) | [모델 성능 분석](../../../flutter_app/assets/content/mla/mla-t2-3.md) | 27 | 분류 임계값과 별도로 사람 평가, 생성 결과의 품질, 검색 정확도를 구분한다. |
| [3.1](https://docs.aws.amazon.com/aws-certification/latest/machine-learning-engineer-associate-02/machine-learning-engineer-associate-02-domain3.html) | [기존 아키텍처 및 요구 사항에 따라 배포 인프라를 선택합니다.](../../../flutter_app/assets/content/mla/mla-t3-1.md) | 25 | 노드 통신 병목과 별도로 모델 호스팅·에이전트 배포를 추가한다. 엣지 최적화는 그대로 이관하지 않는다. |
| [3.2](https://docs.aws.amazon.com/aws-certification/latest/machine-learning-engineer-associate-02/machine-learning-engineer-associate-02-domain3.html) | [기존 아키텍처 및 요구 사항을 기반으로 인프라 만들기 및 스크립팅](../../../flutter_app/assets/content/mla/mla-t3-2.md) | 23 | 대상 추적과 GPU 확장 조건을 비교한다. 지식 기반과 에이전트 상태 관리에 새 사례가 필요하다. |
| [3.3](https://docs.aws.amazon.com/aws-certification/latest/machine-learning-engineer-associate-02/machine-learning-engineer-associate-02-domain3.html) | [자동화된 오케스트레이션 도구를 사용하여 지속적 통합 및 지속적 전달(CI/CD) 파이프라인 설정](../../../flutter_app/assets/content/mla/mla-t3-3.md) | 26 | 순차 배포에서 프롬프트 및 에이전트 버전 관리, 검색 자료 변경에 따른 검증으로 범위를 넓힌다. |
| [4.1](https://docs.aws.amazon.com/aws-certification/latest/machine-learning-engineer-associate-02/machine-learning-engineer-associate-02-domain4.html) | [모델 추론 모니터링](../../../flutter_app/assets/content/mla/mla-t4-1.md) | 30 | 표 데이터 기준선과 기반 모델 평가, 에이전트 간 협업 실패를 서로 다른 신호로 설명한다. |
| [4.2](https://docs.aws.amazon.com/aws-certification/latest/machine-learning-engineer-associate-02/machine-learning-engineer-associate-02-domain4.html) | [인프라 및 비용 모니터링 및 최적화](../../../flutter_app/assets/content/mla/mla-t4-2.md) | 35 | 기존 장비 지표에 토큰·임베딩·벡터 저장소 비용을 더한다. 단순 용량 장애 사례의 분류를 다시 본다. |
| [4.3](https://docs.aws.amazon.com/aws-certification/latest/machine-learning-engineer-associate-02/machine-learning-engineer-associate-02-domain4.html) | [AWS 리소스 보호](../../../flutter_app/assets/content/mla/mla-t4-3.md) | 35 | 정책 평가에서 모델 호출 자격 증명과 민감 데이터 보호, 배포 전 이미지 검사까지 별도로 검증한다. |
| 합계 | 12편 | 321 | C02 승계 확정 0문항 |

## 등록 조건

- C02 가이드와 출처, 고유한 문서·문항 ID를 별도로 만든 뒤 텍스트·정답·해설을 새 가이드에 맞춰 검수한다. C01 경로를 C02로 자동 전환하지 않는다.
- 새 가이드의 도메인 비중과 시험 형식, 문항 배정, 진도 및 오답 기록 분리, 강의 판본과 음원 구간표를 확인한다. 기존 C01 자료를 삭제하거나 승인 상태를 복사하지 않는다.
- [강의 검증](../../../flutter_app/test/slide_lesson_test.dart)과 [시험 안내 검사](../../../flutter_app/test/cert_lifecycle_test.dart)가 C02 미등록 및 종료일 경계를 확인한다.

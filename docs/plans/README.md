# 계획 문서 (Plans)

Google Play 정식 출시 목표는 **2027년 1월**입니다. [출시 조건](2026-11-18-productization-roadmap.md)과 [프레젠테이션 화면 재검토](../audits/2026-12-23-slide-lecture-review/README.md)를 분리해 관리합니다.

[P2 문제와 검증 결과](../audits/2026-12-24-slide-p2/README.md)에서 MLA 판본 대조, [시범본 이후 153편의 제작과 화면 검사](../audits/2026-12-24-slide-p2/voice-results.md), 실기기 보류 항목을 확인합니다.

[전체 Flutter 적용 결과](../audits/2026-12-24-slide-all/README.md)에서 9개 시험 154편의 적용 범위와 PC·모바일 검사, 추가한 SAA·CLF·DVA·MLA 64편의 원문 및 문항을 확인합니다. [P1 Flutter 강의 87개와 검증표](../audits/2026-12-24-slide-p1/README.md)에서 SOA·DEA·AIF·SCS·AIP 학습 문서 87편의 대표 강의를 확인합니다. Play 내부 테스트 코드 6의 범위는 [P0 SAA·CLF·DVA](../audits/2026-12-24-slide-flutter/README.md)입니다. [시험별 통합 강의 적용 계획](2026-12-23-slide-exams.md)에 12개 시험의 작업 순서, [9개 대표 시안](../audits/2026-12-23-slide-lecture-review/exams.html), [154편 작업 목록](../audits/2026-12-23-slide-lecture-review/coverage.md)을 정리했습니다.

아래 표와 착수 조건은 2026-06-05 초기 설계 기록입니다. 당시의 ‘대기’ 표시와 CLF 합격 조건은 현재 작업 상태로 사용하지 않습니다. [제품화 로드맵](2026-11-18-productization-roadmap.md), [작업 목록](../../WORKLIST.md), [코드·문서 대조 결과](../audits/2026-12-23-code-docs-review.md)에서 후속 작업을 확인하세요.

| 문서 | 내용 | 상태 |
|------|------|------|
| [2026-06-05-design-aws-cert-site.md](2026-06-05-design-aws-cert-site.md) | 설계 문서: 문제 정의, 전제, 접근(C+최소 B), 엔지니어링 리뷰 결정 D1~D16 | APPROVED |
| [2026-06-05-eng-review-test-plan.md](2026-06-05-eng-review-test-plan.md) | 테스트 플랜: 대상 라우트, 인터랙션, 엣지케이스, 크리티컬 패스 | 확정 |
| [tasks-eng-review-20260605.jsonl](tasks-eng-review-20260605.jsonl) | 구현 태스크 T1~T8 (기반: 가짜 콘텐츠 폐기, 레지스트리, 테스트 인프라) | 대기 |
| [tasks-ceo-review-20260605.jsonl](tasks-ceo-review-20260605.jsonl) | 구현 태스크 T9~T14 (학습 루프: 오답노트, 약점리포트, 타이머, 플래그, 진행률, 가중출제) | 대기 |
| [../designs/clf-learning-loop.md](../designs/clf-learning-loop.md) | CEO 플랜: 비전, E1~E6 확장 결정, 구현 사양 | PROMOTED |
| [clf-c02-task-mapping.md](clf-c02-task-mapping.md) | CLF-C02 Task/Skill 매핑표 (공식 Exam Guide 전사, 19 Tasks) — T8 데이터 원본 | 검수 대기 |

## 구현 순서
T0(기존 스테이징 작업 커밋) → T1~T8 → T9~T12 → T13 → T14. 상세 사양은 설계 문서의 ENG REVIEW DECISIONS와 CEO 플랜의 E-세트 구현 사양 참조.

## 핵심 게이트
- SAA 콘텐츠 작업은 CLF 합격 후 (코드 공통화 최소 이전은 예외)
- 검증 문항 65개 미만 자격증은 모의고사 시작 비활성
- 과제: 이번 주 CLF-C02 접수 + Task/Skill 매핑표 완성

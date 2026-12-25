# SAA-C03 문서 음성 교정 기록

2026-12-24 · [P2 진행 기록](README.md) · [학습 원문](../../../flutter_app/assets/content/saa/saa-t3-7.md) · [승인 대본](../../../flutter_app/assets/audio/saa/saa-t3-7/script.json) · [슬라이드 전용 대본과 실측 시각](scripts/SAA-C03.md)

## 사용자가 혼동할 수 있는 부분

기존 문서 강의의 `seg016`은 Alias라는 이름만 보면 쿼리가 무료이고 CNAME은 대상 IP가 바뀔 때마다 관리자가 수정해야 하는 것처럼 들린다. [AWS의 레코드 비교](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/resource-record-sets-choosing-alias-non-alias.html)와 [Route 53 요금표](https://aws.amazon.com/route53/pricing/)를 기준으로 문서와 슬라이드의 ALB 사례를 대조했다.

| 확인할 조건 | 교정본에서 설명하는 내용 |
|---|---|
| 호스팅 영역 루트 | CNAME을 만들 수 없다. ALB를 대상으로 지원되는 주소 유형에 맞춰 A 또는 AAAA Alias를 쓴다. |
| 쿼리 요금 | 지원 대상인 ALB를 직접 가리키는 Alias 쿼리에 Route 53 쿼리 요금이 없다. 같은 영역의 다른 레코드에 연결한 경우까지 무료로 일반화하지 않는다. 호스팅 영역과 ALB 자체의 사용료는 이 설명의 범위 밖이다. |
| ALB 주소 변경 | Alias 응답에는 대상의 새 주소가 반영된다. CNAME은 대상 이름을 저장하므로 그 이름이 유지되면 IP 변경만으로 CNAME을 수정할 필요가 없다. |

## 변경과 검증

[교정본 생성 도구](saa_script.py)가 기존 대본과 최신 원문을 다시 대조해 별도 검토 파일을 만든다. `seg013`에서 일반적인 쿼리 과금과 예외를 구별하고 `seg016`에서 위 조건을 다룬다. 원문과 달라진 표·코드 설명, 일부 약어 발음과 어색한 자동 요약도 고쳤다. 승인된 자산과 배포 키를 변경하지 않았다.

`flutter_app`에서 아래 명령을 실행한다. 생성 결과는 `build/p2-saa/script.json`과 `review.txt`이다.

```powershell
python -B ../docs/audits/2026-12-24-slide-p2/saa_script.py
python -B tool/gen_lecture_audio.py gate --script build/p2-saa/script.json --md assets/content/saa/saa-t3-7.md --lexicon tool/lexicon.json
```

111구간을 검사했다. 차단 오류 0건, [검토 경고 30건](saa-warnings.txt)이 남았다. 수치 경고 21건 중 14건은 Route 53의 숫자를 한국어로 풀어 읽는 부분, 7건은 원문 안의 절 번호다. 나머지 9건은 사전에 없는 약어다. 교정본에서 발음을 풀어 쓴 경우에도 기존 검사기가 내는 경고는 유지했다.

다음 검수에서는 30건을 실제 발화와 대조하고, 표 설명의 용어·숫자 및 기존 대본과 이어지는 문장을 확인한다. 전체 문서 재합성, 처음부터 끝까지 청취, 판본과 승인 메타 검증이 남아 있다. 이 문서 강의 교정본과 MLA 슬라이드 시범 음성은 별개의 산출물이다.

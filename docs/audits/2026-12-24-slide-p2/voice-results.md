# 슬라이드 강의 153편의 한국어 녹음과 동기화 검사

2026-12-24 KST · [P2 진행 기록](README.md) · [153편 검사표](voice-results.csv) · [전체 154편의 검수 목록](audio/catalog.json)

MLA-C01 시범본을 제외한 9개 시험 153편에 같은 한국어 강사 음색으로 녹음한 WAV와 MP3를 연결했다. **1,839개 발화 구간, 4시간 33분 16.7초**다. PC와 두 가지 모바일 크기에서 최종 파일 기준 459건의 재생 검사를 통과했다. 141편은 문제 앞에서 대기하고 DVA 12편은 문서 복습에서 끝난다.

전편의 음성 인식 결과를 대본과 대조하고 발음과 전환이 의심되는 구간을 선별 청취했다. 일부 약어·받침과 편집 연결부에서 발음과 음색이 불안정하다. 사람이 처음부터 끝까지 듣고 승인하는 절차는 남았다. 슬라이드 전용 공개 승인 0편이며 기존 문서 오디오 39편과 공개 빌드는 유지했다.

## 로컬 청취 방법

이 작업 공간에서 `audio/index.html`을 연다. 제목·문서 번호·대본을 검색하고 문장을 누르면 해당 시점부터 재생한다. 각 강의의 재생기 아래에서 WAV와 MP3를 각각 저장할 수 있다. 미리 확인할 13편은 **발음 확인할 강의만**을 누르고 강의를 연 뒤 시간과 표현이 적힌 버튼을 선택한다.

다른 기기에서 들을 때는 `audio/lectures-mp3.zip`을 전부 풀고 그 안의 `index.html`을 연다. 압축본에는 MP3 153개, 구간표 153개와 청취 페이지가 있다. 원본 녹음, 생성 상태 파일, 글꼴과 WAV는 넣지 않았다. 두 청취 페이지와 음원, 압축본은 Git과 일반 앱 배포에서 제외했다. 저장소를 새로 내려받은 환경에는 대본·구간표·측정값·검사표가 남는다.

[PC 조건별 비교](soa-t1-1-1366-compare.png) · [390px 확인 문제](aip-t1-1-390-finish.png) · [320px 문서 복습](dva-t1-1-320-finish.png) · [청취실 390px](gallery-390.png) · [청취실 320px](gallery-320.png)

## 시험별 결과

| 대본 | 신규 녹음 | 구간 | 길이(분:초) | 브라우저 통과 |
|---|---:|---:|---:|---:|
| [SAA-C03](scripts/SAA-C03.md) | 24 | 291 | 42:56.2 | 72 |
| [CLF-C02](scripts/CLF-C02.md) | 19 | 228 | 33:31.3 | 57 |
| [DVA-C03](scripts/DVA-C03.md) | 12 | 144 | 21:38.5 | 36 |
| [SOA-C03](scripts/SOA-C03.md) | 20 | 240 | 35:27.8 | 60 |
| [DEA-C01](scripts/DEA-C01.md) | 17 | 204 | 29:56.0 | 51 |
| [AIF-C01](scripts/AIF-C01.md) | 14 | 168 | 25:01.6 | 42 |
| [SCS-C03](scripts/SCS-C03.md) | 16 | 192 | 29:52.9 | 48 |
| [AIP-C01](scripts/AIP-C01.md) | 20 | 240 | 35:41.4 | 60 |
| [MLA-C01](scripts/MLA-C01.md) | 11 | 132 | 19:11.0 | 33 |
| 합계 | 153 | 1,839 | 273:16.7 | 459 |

일반 강의는 12개 발화로 구성한다. `saa-t3-7`은 15개다. [시범본](audio/track.json) 1편을 더하면 154편, 1,851구간, 4시간 34분 55.39초다. MLA는 C01만 포함한다.

## 발음 교정과 남은 검토

- [한국어 대본](../../../flutter_app/lib/data/slide_scripts.dart)에서 서비스명과 약어·숫자를 읽는 형태로 풀었다. 비교표의 각 행과 조건 실험이 화면 단계 순서로 발화되는지 확인했다. 문항과 정답은 읽지 않는다.
- 중단 전에 만들어진 녹음은 길이와 원본 파일을 대조해 복구했다. 두 번째 녹음을 만든 18편은 원본과 비교해 선명한 부분을 골랐다. 재녹음이 더 흐린 경우에는 원본을 유지하거나 같은 음색으로 이미 녹음한 단어를 가져왔다.
- 76편에서 ‘첫 번째 조건을 적용해 보죠’가 ‘저격’, ‘조경’ 등으로 들리거나 인식이 불안정해, 같은 문장을 선명하게 읽은 강의의 구간을 사용했다. [교체 시각과 출처](../../../flutter_app/tool/slide_voice_phrases.csv)를 남겼다. 원본과 교체본 양쪽의 쉼을 확인하고 각 강의 길이를 보존했다.
- 별도로 15편에서 녹음 전체나 일부를 교체했다. 두 작업에 모두 포함된 7편을 한 번만 세면 **84편의 음성을 편집했다**. SOA의 다이렉트 커넥트, DEA의 질의 정의, CLF의 사용자와 인증 수단, DVA의 시간 초과가 대표 사례다. [편집 위치](../../../flutter_app/tool/slide_voice_review.py)는 원본 WAV 시작부터 밀리초 단위로 기록했다.

### 우선 청취할 구간

아래는 의미를 바꿀 수 있는 발음과 수정 후 연결이 자연스러운지 확인할 구간이다. 시각은 단계 시작점이다. 13개는 우선순위로 선별한 사례이며 전체 오류 수를 뜻하지 않는다.

| 강의 | 단계 | 시작(초) | 다시 확인할 표현 |
|---|---:|---:|---|
| aif-t2-3 | 5 | 34.465 | 앱의 호출과 응답 처리에서 자음이 흐리다. |
| aif-t4-1 | 4 | 28.610 | 모델 호출 없이 입력이나 출력을 평가한다는 문장의 발음이 흐리다. |
| aip-t4-1 | 12 | 104.056 | 쿼터 차감량과 청구 대상, 출력의 받침을 구분해 듣는다. |
| scs-t3-1 | 2 | 14.760 | HTTP 요청과 규칙 관리에 대한 구절을 다시 확인한다. |
| scs-t4-1 | 7 | 66.366 | 격리된 앱과 계정 로그인 관리의 발음이 고르지 않다. |
| scs-t5-3 | 8 | 61.092 | 대칭 암호화 키, 키 저장소와 클러스터 설명이 불명확하다. |
| saa-t1-1 | 12 | 101.253 | 실행 역할을 연결하는 설명에서 음색이 바뀐다. |
| saa-t3-7 | 1 | 0.000 | ALB 약어에서 ‘연결하려면’으로 이어지는 지점을 확인한다. |
| saa-t3-8 | 4 | 30.802 | 퍼블릭 VIF의 마지막 음절을 확인한다. |
| clf-t2-3 | 2 | 11.314 | ‘사용자와 인증 수단’을 구분하는 문장의 편집 경계를 듣는다. |
| dea-t3-2 | 8 | 53.081 | ‘질의 정의를 공유하면’의 연결이 자연스러운지 듣는다. |
| dva-t1-2 | 1 | 0.000 | ‘시간 초과되는 이유’의 발음과 문장 끝을 확인한다. |
| dva-t2-2 | 9 | 74.788 | SSE-KMS와 ‘사용할 키’가 이어지는 지점을 확인한다. |

[검사표](voice-results.csv)의 `asr_similarity`는 로컬 Whisper small의 인식문과 대본에서 공백·문장부호를 제외해 계산한 문자 유사도다. `lowest_step`은 일치하는 글자 비율이 가장 낮은 단계다. 약어의 영문 표기와 숫자 변환도 값에 영향을 준다. 발음 정확도나 공개 승인 점수로 사용하지 않는다.

## 동기화와 재생 검사

1. [측정 도구](../../../flutter_app/tool/slide_voice_review.py)로 실제 WAV의 쉼과 발화 시작을 측정했다. 첫 단계는 0ms이며 이후에는 다음 발화 직전의 쉼 안에서 최대 180ms 먼저 화면을 전환한다. MP3 전체를 디코딩했다. 허용 오차는 150ms이며 153편 모두 밀리초 단위로 측정한 WAV와 MP3의 길이가 같았다.
2. 예정 시각과 실제 발화 시작이 750ms 넘게 벌어진 8편 10곳의 시작 부분을 들어 다음 문장에 해당하는지 확인했다. SOA 4.2·5.2, SCS 2.1, AIP 3.3은 10단계, AIF 5.1은 8~10단계, SCS 3.1과 DVA 2.1은 8단계, CLF 3.5는 3단계다. CLF 3.5의 짧은 호흡을 제외하고 다음 설명 전 20.375초에 전환한다. 측정 경고는 검사표에 보존했다.
3. [Flutter 검사](../../../flutter_app/test/slide_narration_test.dart)로 전체 154편의 경로·판본·대본·구간표와 목록의 해시를 대조했다. 로컬 MP3가 있으면 실제 바이트와 각 시작점 직전·직후의 단계도 확인한다. 목록과 구간표가 함께 빠져도 실패하도록 보강했다.
4. [Chromium 검사](catalog.test.cjs)에서 1366×820은 마우스, 390×844와 320×568은 터치를 사용했다. 자동 재생 금지, 일시정지·재개, 모든 발화 단계의 순차 전환, 실제 음원 종료와 문제 또는 복습 대기를 확인했다. 강의별 구간표 해시가 같은 성공 결과만 재사용했다. 이 해시는 대본·화면과 MP3의 해시를 포함한다. 5배속 304건, 4배속 150건, 3배속 5건을 확인했다. 초기 고배속 실행에서 짧은 단계가 관측되지 않아 검사 간격을 줄이고 해당 건을 다시 실행했다.
5. [청취 페이지 검사](gallery.test.cjs)는 WAV판과 압축을 푼 MP3판에서 각각 세 화면으로 진행했다. 매번 153편의 파일 링크와 구간 수를 검사하고, 시험·대본 검색, 발음 구간 이동, 탐색, 강의 숨김 시 일시정지와 가로 넘침을 점검했다. 320px에서 필터가 세 줄로 꺾이던 현상을 수정했다.

Flutter 전체 6,376건 통과, 기본 설정 7건과 슬라이드·오디오 활성 설정 112건 통과, 정적 분석 지적 0건이다. 전체 실행에서 건너뛴 오디오 전용 1건은 활성 설정에서 검사했다. 최종 교정 후 대본·구간표 검사와 설정별 검사를 다시 실행했다. 중복 건수는 합산하지 않았다. 모바일은 Chromium 화면 모의 검사다. 사용자 요청대로 실기기·모바일 Safari는 보류했다. Play 업로드와 운영 웹 배포는 하지 않았다.

## 같은 작업 공간에서 재현

`flutter_app`에서 실행한다. 저장소의 대본·메타데이터 검사는 [공통 명령](README.md)을 따른다. 아래 전수 검사는 로컬 음원, FFmpeg, Playwright와 Chromium이 있어야 한다. 대본 내보내기는 강의 정의에 맞춰 문서를 다시 쓰므로 변경 내용을 확인한다.

```powershell
$audit = '../docs/audits/2026-12-24-slide-p2'
flutter test --no-pub --dart-define=export_slide_scripts=true test/slide_narration_test.dart
if ($LASTEXITCODE -ne 0) { throw '대본 또는 구간표 불일치' }
$hash = (Get-FileHash "$audit/audio/catalog.json").Hash.ToLowerInvariant()
flutter build web --no-pub --release --no-web-resources-cdn --no-wasm-dry-run --output=build/slides-p3 --dart-define=slide_lecture=true --dart-define=audio_lecture=true --dart-define=slide_voice_catalog=$hash
if ($LASTEXITCODE -ne 0) { throw '검수 빌드 실패' }
python -B tool/slide_voice_review.py --stage
if ($LASTEXITCODE -ne 0) { throw '음원 등록 실패' }
$env:REVIEW_ALL = '1'
$env:REVIEW_RATE = '3'
$env:REVIEW_RESUME = '0'
node "$audit/catalog.test.cjs" playwright
python -B tool/slide_voice_gallery.py
node "$audit/gallery.test.cjs" playwright
python -m zipfile -e "$audit/audio/lectures-mp3.zip" build/p3-review/portable
node "$audit/gallery.test.cjs" playwright build/p3-review/portable
```

[음성 인식](../../../flutter_app/tool/slide_voice_speech_check.py)은 로컬에 준비한 faster-whisper small과 `audio/masters/plan.json`을 사용한다. `python -B tool/slide_voice_speech_check.py --version final`로 WAV가 달라진 항목을 갱신한다. [최종 대조 도구](../../../flutter_app/tool/slide_voice_report.py)를 `python -B tool/slide_voice_report.py`로 실행하면 WAV·전사 결과·MP3·압축 파일·세 화면의 판본이 일치할 때만 검사표를 쓴다. 원본에서 다시 편집할 때는 `audio/masters`가 있는 작업 공간에서 `python -B tool/slide_voice_review.py --remeasure --task 강의번호`를 먼저 실행하고 위 검사를 반복한다.

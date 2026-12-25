# 슬라이드 강의 문제와 P2 진행 기록

2026-12-24 KST · [154편 적용 결과](../2026-12-24-slide-all/README.md) · [계획](../../plans/2026-12-23-slide-exams.md) · [작업 목록](../../../WORKLIST.md)

**최신 결과** · [새 음성 153편의 발음 교정과 화면 검사](voice-results.md) · [강의별 검사표](voice-results.csv) · [검수 목록](audio/catalog.json)

## 확인한 문제

| 항목 | 확인된 현상과 영향 | 조치 및 재검사 기준 |
|---|---|---|
| Android 알림 잔류 | Fold6의 Play 코드 6에서 재생 중 바로 정지한 뒤 알림 ID 1124가 간헐적으로 남았다. 세션 종료와 포그라운드 해제는 확인했다. 알림창에 실제로 보였는지와 원인은 미확정이다. | [재현 기록](../2026-12-24-android-stop-notification.md)을 유지한다. 일시정지 후 정지하면 해당 검사에서 남지 않았다. 두 경로 모두 다음 실기기 검사에서 반복한다. |
| SAA 문서 음성 설명 | `saa-t3-7` 대본의 `seg016`은 Alias 쿼리를 일괄 무료로, CNAME은 IP 직접 관리가 필요하다고 요약한다. 현재 원문·슬라이드·문항 해설과 다르다. | ALB를 직접 가리키는 예의 비용 범위와 대상 이름 유지 조건을 대본에 반영한다. 재합성과 청취 전에는 기존 승인 음원에 교정이 반영됐다고 표시하지 않는다. |
| 음원과 구간 정보 | 로컬 재합성본과 기존 승인 파일은 다를 수 있다. 문서 오디오의 절 시작은 비율 추정치다. [11월 시험](../2026-11-23-slide-lecture-pilot/README.md)에서 기존 음성을 슬라이드에 맞춘 두 방식 모두 청취에 실패했다. | 문서 전체 재생과 슬라이드용 발화를 구분한다. 문서 절 비율이나 6초 자동 넘김을 실제 발화 시간으로 사용하지 않는다. 전용 음원·대본·구간표가 다르면 동기 재생을 허용하지 않는다. |
| 시험 판본 | MLA-C01의 가이드 작업 12개, 학습 문서 12편, 문항 321개가 등록돼 있다. 같은 번호가 다른 판본에서도 같은 학습 목표라는 보장은 없다. | 가이드 작업과 근거를 대조하고 기존 주소·문항·진도를 보존한다. C02의 독립적인 검수 전에는 C01 자료를 자동 승계하지 않는다. |
| 해결된 검사 오류 | 큰 MLA 문항의 비동기 변환과 문서에서 강의로 이동할 때의 화면 대기가 끝나기 전에 검사했다. 웹에서 문서 음원 메타데이터 요청을 재생으로 오인했다. | [재검사 내역](../2026-12-24-slide-all/README.md#검사-중-발견하고-수정한-사항)대로 에셋 로드와 본문 표시를 기다린다. 오디오 경로와 재생 시작 이벤트를 따로 검사한다. |

### 실기기 재개 시 확인할 사항

사용자 요청으로 이번 작업에서는 기기에 연결하지 않는다. 기존 코드 6의 세 강의와 이후 151편의 로컬 검증을 구분한다.

1. 설치한 버전과 빌드 설정을 확인하고 한글 검색 중 조합, 키보드 닫기, 화면 낭독 순서와 초점 복귀를 검사한다.
2. 세로·가로 회전, 접기·펼치기, 백그라운드 복귀에서 강의 단계와 원문 위치가 유지되는지 본다. 모바일 Safari에서도 직접 주소 진입과 복귀를 확인한다.
3. 잠금 화면과 알림에서 일시정지·재개·정지·다음 재생을 확인한다. 세션과 서비스 상태, 활성 알림 수, 실제 소리를 각각 기록한다.
4. 승인 파일의 판본을 먼저 확인하고 전용 음성을 한 주제씩 처음부터 끝까지 듣는다. 장면 경계와 설명이 맞고 문항 전에 발화가 끝나는지 확인한다.

## P2 작업

### 판본과 원고

- [MLA-C01과 MLA-C02](mla-editions.md)의 가이드 작업 12개를 대조했다. C01의 문서별 검증 문항 수는 합계 321개다. 기존 경로와 진도는 C01에 둔다. 응시 종료일 당일과 다음 날을 나누어 검사했다. C02 문항별 적합성 검토는 남아 있다.
- [SAA-C03 문서 강의](saa-review.md)는 승인 파일을 보존하고 검토용 사본에 쿼리 과금과 IP 설명을 반영했다. 원문과 대본을 다시 맞춘 111구간에서 차단 오류 0건, 검토 경고 30건을 확인했다.
- [DOP-C02 첫 원고](dop-t1-1.md)는 작업 1.1의 코드 변경부터 승인·배포까지를 다룬다. AWS 가이드와 서비스별 문서 9개에 근거해 EC2 사례, 배포 파일 동일성, 교차 계정 읽기 권한과 실행 순서의 전제를 대조했다. 이미지 저장소와 배포 전략까지 다룬 뒤 등록 범위를 정한다. 지금은 연습 문항이나 앱 진입점이 없다.
- [SAP 후속 판 가이드](https://docs.aws.amazon.com/aws-certification/latest/examguides/aws-certification-exam-guides.html)와 [ANS 종료 안내](https://aws.amazon.com/certification/certified-advanced-networking-specialty/)를 확인했다. SAP-C02와 ANS-C01의 신규 강의는 기존 계획대로 보류한다.

### 슬라이드 대본과 검수용 음성 154편

[강의 정의](../../../flutter_app/lib/data/slide_lesson.dart)의 장면 순서와 [강의별 대본](../../../flutter_app/lib/data/slide_scripts.dart), [단계와 판본 검사](../../../flutter_app/lib/data/slide_narration.dart)을 대조했다. 대표 절에서 확인 문제나 문서 복습 직전까지 1,851개 발화 단위를 구성했다. 아래 음성 열은 **슬라이드 전용 검수본**만 센다. 별도 플레이어로 듣는 기존 문서 음성 39편은 포함하지 않는다.

| 시험별 대본 | 강의 수 | 발화 단위 | 검수용 음성 |
|---|---:|---:|---:|
| [SAA-C03](scripts/SAA-C03.md) | 24 | 291 | 24 |
| [CLF-C02](scripts/CLF-C02.md) | 19 | 228 | 19 |
| [DVA-C03](scripts/DVA-C03.md) | 12 | 144 | 12 |
| [SOA-C03](scripts/SOA-C03.md) | 20 | 240 | 20 |
| [DEA-C01](scripts/DEA-C01.md) | 17 | 204 | 17 |
| [AIF-C01](scripts/AIF-C01.md) | 14 | 168 | 14 |
| [SCS-C03](scripts/SCS-C03.md) | 16 | 192 | 16 |
| [AIP-C01](scripts/AIP-C01.md) | 20 | 240 | 20 |
| [MLA-C01](scripts/MLA-C01.md) | 12 | 144 | 12 |
| 합계 | 154 | 1,851 | 154 |

MLA 시범본 1편과 이번에 제작한 153편에 실측 구간표를 연결했다. 총 4시간 34분 55.39초다. 시범본을 제외한 1,839개 단계의 발화문과 시작 시각은 위 시험별 대본에서 확인한다. 자동 검사와 선별 청취 후에도 일부 발음은 불명확하다. 공개 승인된 전용 음성은 **0편**이다.

### MLA-C01 시범 음성

`mla-t1-1`의 수집용 행 형식과 분석용 열 형식을 다룬다. 승인받은 한국어 강사 음색 한 개로 Sound에서 다섯 장면을 생성했다. 발음이 불명확한 부분은 같은 음색의 재녹음과 원본에서 선명한 구간을 골라 이어 붙였다. 편집본을 전체 청취하고 [구간표](audio/track.json)의 12개 시작점을 확인했다. WAV와 MP3는 각각 98.69초이며 MP3 전체 디코딩도 통과했다. 일부 연결부의 합성 음성 느낌과 아브로·파케이 발음은 최종 청취 때 다시 확인한다.

| 장면 | 단계 | 시작 시각 |
|---|---|---:|
| 시작 상황 | 1–2 | 0.00초 |
| 개념 구분 | 3–4 | 18.68초 |
| 조건별 비교 | 5–7 | 37.07초 |
| 조건 실험 | 8–10 | 58.27초 |
| 판단 순서 | 11–12 | 80.59초 |
| 확인 문제 | 13 | 98.69초에 정지 |

[PC 비교표](mla-t1-1-1366-step-5.png) · [작은 모바일 조건 실험](mla-t1-1-320-step-10.png) · [모바일 문제 대기](mla-t1-1-390-step-13.png)

- 시범 파일은 이 작업 공간의 `audio/mla-t1-1.wav`, `audio/mla-t1-1.mp3`다. Git 추적과 일반 배포에서 제외했다. 문서에 기록한 위치는 같은 작업 공간에서 사용한다.
- 검수 설정, 로컬 주소, 강의와 대본 판본, 구간 순서, 파일 해시 및 재생 길이가 맞아야 [동기 재생](../../../flutter_app/lib/data/slide_playback.dart)이 가능하다. 음성 재생은 사용자가 직접 시작한다. 기기·브라우저 전환 시 중지하며, 음성이 없으면 수동 조작과 6초 자동 넘김을 쓴다.
- 문서 강의가 재생 중이거나 준비 중이면 전용 재생을 시작하지 않는다. 전용 재생 중에 문서 음성이 시작되면 전용 재생만 멈춘다. 문서 큐와 반복 모드는 그대로 둔다.

### 실행 결과

첫 시범본의 손상·일반 빌드 검사와 이번 153편 검사를 구분한다. 아래 Flutter 건수는 확장 후 기준이다. [확장 결과와 재현 방법](voice-results.md)을 함께 참조한다.

| 검사 | 결과 |
|---|---|
| Flutter 전체 | 6,376건 통과, 실패 0건. 기본 실행에서 제외한 오디오 경로 1건은 기능을 켠 별도 실행에서 통과했다. |
| 설정별 검사 | 기본값 검사 7건, 오디오·슬라이드 활성화 검사 112건 통과. 전체와 중복되므로 합산하지 않는다. 처음에 기본값 검사까지 기능을 켜고 실행한 오류를 바로잡아 두 설정을 분리했다. |
| [대본·재생 검사](../../../flutter_app/test/slide_narration_test.dart) | 154편의 발화 순서와 대본 파일, 구간 누락·역순, 다른 판본, 손상 파일, 실제 길이 불일치, 재생 거부, 문서 재생 끼어들기, 중복 종료 이벤트를 확인했다. |
| [로컬 Chromium](web.test.cjs) | PC 1366×820, 터치 390×844와 320×568에서 시범본의 자동 시작 금지, 일시정지·재개, 3단계 탐색, 실험 열기, 처음부터 12구간 진행, 13단계 문제 대기를 검사했다. 세 크기 모두 통과했다. |
| 손상 및 일반 빌드 | 같은 세 크기에서 손상 MP3를 모의하고, 검수 설정이 없는 빌드도 따로 검사했다. 양쪽에서 음성 재생 없이 자동·수동 이동이 동작했다. 일반 빌드의 전용 음원 및 구간표 요청은 0건이다. |
| 정적 분석과 빌드 | Flutter 분석 지적 0건. 웹 검수용·일반용 빌드와 Android x64 디버그 APK 빌드 성공. 실기기 설치·검사, Play 업로드와 웹 배포는 하지 않았다. |

**검사 중 수정한 점** · 브라우저가 자연 종료 직전에 보내는 일시정지 이벤트를 슬라이드 재생기에서 구분했다. 첫 검사에서 비활성인 ‘답 확인’이 접근성 트리의 진행률 문구에 합쳐진 것을 발견했다. 독립된 비활성 버튼으로 표시하도록 수정한 뒤 세 크기에서 다시 전체 재생했다. 실제 기기의 화면 낭독 동작은 별도 검증 대상이다.

### Flutter 공통 검사와 시범본 단독 재현

`flutter_app`에서 실행한다. 대본을 의도적으로 바꿀 때만 첫 테스트에 `--dart-define=export_slide_scripts=true`를 붙인다. 대본이 바뀌면 기존 구간표와 음원을 재검토해야 한다.

```powershell
flutter test --no-pub test/slide_narration_test.dart test/cert_lifecycle_test.dart
flutter test --no-pub test/audio_runtime_test.dart
flutter test --no-pub --dart-define=slide_lecture=true --dart-define=audio_lecture=true test/slide_narration_test.dart test/cert_lifecycle_test.dart test/slide_audio_test.dart test/audio_route_identity_test.dart test/release_flag_sync_test.dart test/native_audio_backend_test.dart
flutter analyze --no-pub
flutter test --no-pub -r expanded
```

웹 검사는 Playwright와 Chromium을 사용한다. 모듈을 다른 위치에 설치했다면 아래 `playwright` 대신 모듈 경로를 전달한다. 첫 빌드는 로컬 음원 없이도 검사할 수 있다.

```powershell
$audit = '../docs/audits/2026-12-24-slide-p2'
$flags = @('--no-pub','--release','--no-web-resources-cdn','--no-wasm-dry-run','--dart-define=slide_lecture=true','--dart-define=audio_lecture=true')
flutter build web @flags --output=build/slides-p2-ordinary
node "$audit/web.test.cjs" playwright --ordinary
```

아래 검수 전용 명령에는 같은 작업 공간의 MP3가 필요하다. 검수용 출력을 배포하지 않는다.

```powershell
$audio = "$audit/audio"
$hash = (Get-FileHash "$audio/track.json").Hash.ToLowerInvariant()
$mp3 = (Get-Content "$audio/track.json" -Raw | ConvertFrom-Json).audio
if ((Get-FileHash "$audio/mla-t1-1.mp3").Hash.ToLowerInvariant() -ne $mp3) { throw 'MP3 불일치' }
flutter build web @flags --output=build/slides-p2 --dart-define=slide_voice_review=$hash
if ($LASTEXITCODE -ne 0) { throw '빌드 실패' }
$out = 'build/slides-p2/assets/slide-voice/MLA-C01/mla-t1-1/formats/1'
New-Item -ItemType Directory -Path $out -Force | Out-Null
Copy-Item -LiteralPath "$audio/track.json" -Destination $out
Copy-Item -LiteralPath "$audio/mla-t1-1.mp3" -Destination "$out/$mp3.mp3"
node "$audit/web.test.cjs" playwright
node "$audit/web.test.cjs" playwright --damaged
```

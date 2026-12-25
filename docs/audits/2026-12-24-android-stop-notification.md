# Android 강의 재생을 바로 정지하면 알림이 남는 현상

2026-12-24 · **미해결, 간헐적** · [실기기 재검사 보류와 재개 기준](2026-12-24-slide-p2/README.md) · [내부 테스트 코드 6 실측](2026-12-24-slide-flutter/README.md#galaxy-z-fold6-실기기-결과)

Galaxy Z Fold6(SM-F956N, API 37)에서 Google Play로 설치한 구름사다리 `1.0.0+6`을 무선 디버깅으로 검사했다. 재생 상태가 `NONE`으로 바뀌고 포그라운드 서비스가 해제돼도 앱의 미디어 알림 기록이 남을 수 있다. 실제 소리, 시스템 알림창 표시, 사용자가 직접 지울 수 있는지는 이번 검사에서 확인하지 않았다.

## 재현과 비교

1. SAA-C03 학습 문서 3.7의 ‘Alias vs CNAME’ 절에서 슬라이드 강의를 연다.
2. 문서 오디오에서 ‘이 절부터 듣기’를 누른다. 재생 상태에서 원래 절로 돌아온다.
3. `adb shell dumpsys media_session`에서 미디어 버튼을 받는 세션이 `kr.ai.leva.awsdocs`이고 재생 상태가 PLAYING인지 확인한다. 다른 앱이 대상이면 명령을 보내지 않는다.
4. `adb shell cmd media_session dispatch stop`으로 바로 정지한다. 비교할 때는 먼저 일시정지하고 PAUSED를 확인한 뒤 정지한다.
5. 정지 직후와 수 초 뒤에 세션, `dumpsys activity services kr.ai.leva.awsdocs`의 포그라운드 상태, `dumpsys notification`의 해당 앱 활성 알림을 각각 확인한다.

| 경로 | 관찰 |
|---|---|
| SAA 재생 → 바로 정지 | 세션 NONE, 포그라운드 해제 후에도 ID 1124 한 건 잔류. 재검사에서는 0건 |
| CLF 재생 → 바로 정지 | 알림 0건 |
| SAA·CLF 재생 → 일시정지 → 정지 | 알림 0건. 현재 임시 대응 방법 |

## 다음 검사

[오디오 세션](../../flutter_app/lib/data/audio_service_session.dart)의 정지 처리와 플랫폼 측 알림 갱신·취소 순서를 같은 시계로 기록한다. 늦게 도착한 상태 갱신과 알림 취소가 겹치는지 확인한다. 원인은 미확정이다. 두 경로를 반복해서 정지 뒤 소리와 활성 알림이 모두 사라지고 서비스가 해제되며, 다음 재생에서 알림이 한 번만 나타나는지 확인한다. 잠금화면 조작은 별도로 검증한다.

/// 전역 오디오 런타임 — Android·iOS 구현(just_audio + audio_service). 로드맵 D1.
///
/// 웹의 [audio_runtime_web] 과 **같은 모양**이다: [NativeAudioBackend] 를 [AudioController] 에
/// 물리고 [MediaSessionBinder] 로 세션을 잇는다. 위젯 트리 밖 전역 싱글톤이라 라우팅 전환·
/// 위젯 dispose 에도 재생이 유지된다.
///
/// ⚠️⚠️ **`dart.library.io` 는 VM 테스트도 고른다.** 그래서 getter 가 플랫폼을 먼저 보고
/// Android·iOS 가 아니면 **null 을 돌려준다** — 그러지 않으면 Windows·CI(Linux)의
/// `flutter test` 가 `AudioPlayer()` 를 만들어 `MissingPluginException` 으로 깨지고,
/// `audioRuntime == null` 에 기대는 기존 가드(`audio_runtime_test.dart` ·
/// `shouldShowLecturePlayer` 의 `hasRuntime`)가 전부 무너진다. [initAudioSession] 도 같은
/// 이유로 게이트를 지난다.
library;

import 'dart:io' show Platform;

import 'package:audio_service/audio_service.dart' as svc;

import '../app_errors.dart' show appLog;
import 'audio_controller.dart';
import 'audio_runtime.dart';
import 'audio_service_session.dart';
import 'media_session_binder.dart';
import 'native_audio_backend.dart';

AudioBackend? createSlideBackend() =>
    nativeAudioSupported(isAndroid: Platform.isAndroid, isIOS: Platform.isIOS)
        ? NativeAudioBackend()
        : null;

/// 지원 플랫폼에서만 지연 생성. 그 밖(데스크톱·VM 테스트)에서는 null.
AudioRuntime? get audioRuntime {
  if (!nativeAudioSupported(
    isAndroid: Platform.isAndroid,
    isIOS: Platform.isIOS,
  )) {
    return null;
  }
  return _instance ??= _NativeAudioRuntime();
}

_NativeAudioRuntime? _instance;

/// 미디어 세션 핸들러.
///
/// ⚠️ **런타임보다 먼저 만들어질 수도, 나중일 수도 있다.** [initAudioSession] 은 `main()` 이
/// 첫 프레임 앞에서 부르고 런타임은 미니 플레이어가 처음 접근할 때 생긴다 — 둘 다 이
/// 지연 초기화 final 을 집으므로 **같은 인스턴스**를 보고, 순서가 뒤집혀도 안전하다
/// (`BaseAudioHandler` 의 스트림이 `BehaviorSubject.seeded` 라 늦은 구독자도 최신 값을 받는다).
final LectureAudioHandler _handler = LectureAudioHandler();

bool _sessionInitStarted = false;

/// 미디어 세션(잠금화면·알림·헤드셋)을 연다. 한 번만 유효하다.
///
/// ⚠️ **await 하지 않고 부른다**(`main()` 참조) — 첫 프레임을 늦추지 않기 위해서다. 실패는
/// 여기서 삼키고 로그만 남긴다: 세션이 없어도 **앱 안에서의 재생은 그대로 동작**하고
/// (D1-a), 매니페스트가 틀리면 `AudioService.init` 이 `PlatformException` 을 던진다.
Future<void> initAudioSession() async {
  if (!shouldInitAudioSession(
    enabled: audioLectureEnabled,
    isAndroid: Platform.isAndroid,
    isIOS: Platform.isIOS,
  )) {
    return;
  }
  // 패키지가 `assert(_cacheManager == null)` 로 재호출을 막는다 — 핫리스타트·중복 호출에서
  // 디버그 빌드가 죽지 않게 우리 쪽에서 먼저 막는다.
  if (_sessionInitStarted) return;
  _sessionInitStarted = true;

  try {
    await svc.AudioService.init(
      builder: () => _handler,
      // ⚠️⚠️ 2026-11-21 에는 `androidStopForegroundOnPause: false` 를 골랐다 — 「양쪽을 실측해
      // 차이가 없었다」는 근거였는데, 2026-12-03 **설치 시각을 확인한 A/B** 로 다시 재니 정지 뒤
      // 포그라운드가 내려가는지가 바로 그 설정에 달려 있었다(상수의 주석 참조). 설정의 이유는
      // 상수 한 곳에 둔다.
      config: kLectureAudioServiceConfig,
    );
  } catch (e, st) {
    appLog('오디오 세션 init 실패 — 잠금화면 없이 재생만 동작: $e\n$st');
  }
}

class _NativeAudioRuntime implements AudioRuntime {
  _NativeAudioRuntime()
      : _controller = AudioController(backend: NativeAudioBackend()) {
    _binder = MediaSessionBinder(
      controller: _controller,
      session: AudioServiceSessionBackend(_handler),
    );
  }

  final AudioController _controller;
  late final MediaSessionBinder _binder;

  @override
  AudioController get controller => _controller;

  @override
  void nowPlaying(String title) => _binder.setNowPlaying(title);
}

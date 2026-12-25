import 'dart:async';

import 'package:aws_docs/data/audio_controller.dart';

/// 주입용 가짜 백엔드 — DOM <audio> 없이 상태 전이만 검증.
/// 실제 백엔드(WebAudioBackend, package:web)는 M1 T1에서 별도 구현·실기기 검증.
/// (sync_controller_test 의 _SpyCloud 패턴)
class FakeAudioBackend implements AudioBackend {
  final _events = StreamController<AudioEvent>.broadcast();
  String? src;
  int loads = 0;
  int playCalls = 0;
  int pauseCalls = 0;
  bool rejectPlay = false; // iOS user-activation 거부(NotAllowedError) 모사

  @override
  Stream<AudioEvent> get events => _events.stream;

  @override
  void setSrc(String s) {
    src = s;
    loads++;
  }

  @override
  Future<void> play() async {
    playCalls++;
    if (rejectPlay) throw Exception('NotAllowedError');
  }

  @override
  void pause() => pauseCalls++;

  @override
  void dispose() {
    _events.close();
    _pos.close();
  }

  final _pos = StreamController<Duration>.broadcast();
  double? seekedTo;
  Duration? dur;
  @override
  void seek(double seconds) => seekedTo = seconds;
  @override
  Stream<Duration> get positionStream => _pos.stream;
  @override
  Duration? get duration => dur;
  void emitPos(Duration d) => _pos.add(d);

  /// 테스트가 브라우저 미디어 이벤트를 발화.
  void emit(AudioEvent e) => _events.add(e);
}

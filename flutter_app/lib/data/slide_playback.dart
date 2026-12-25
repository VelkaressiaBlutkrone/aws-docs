import 'dart:async';

import 'package:flutter/foundation.dart';

import 'audio_controller.dart';
import 'lecture_playlist.dart';
import 'slide_narration.dart';

/// 음원 위치로만 장면을 바꾼다. 문서 재생을 중단하거나 큐를 바꾸지 않는다.
class SlidePlayback extends ChangeNotifier {
  SlidePlayback(this.track, this._backend, this._documents, this._onStep) {
    _events = _backend.events.listen(_onEvent);
    _positions = _backend.positionStream.listen(_onPosition);
    _documents?.addListener(_interrupt);
    _backend.setSrc(track.source);
  }

  final SlideNarration track;
  final AudioBackend _backend;
  final LecturePlaylist? _documents;
  final ValueChanged<int> _onStep;
  late final StreamSubscription<AudioEvent> _events;
  late final StreamSubscription<Duration> _positions;

  bool _disposed = false;
  bool _failed = false;
  bool _ready = false;
  bool _running = false;
  int _request = 0;
  int _step = -1;

  bool get running => _running;
  bool get available => _ready && !_failed && !_disposed;
  bool get blocked =>
      _documents?.state == PlaybackState.playing ||
      _documents?.state == PlaybackState.loading;

  void _interrupt() {
    if (blocked && _running) {
      pause();
    } else if (!_disposed) {
      notifyListeners();
    }
  }

  void _onPosition(Duration position) {
    if (_disposed || _failed) return;
    final duration = _backend.duration;
    if (duration == null || duration <= Duration.zero) return;
    // MP3 디코더별 패딩 오차만 허용한다.
    if ((duration.inMilliseconds - track.durationMs).abs() > 150) {
      _fail();
      return;
    }
    if (!_ready) {
      _ready = true;
      notifyListeners();
    }
    if (!_running) return;
    final i = track.stepAt(position.inMilliseconds);
    // 수동 탐색 직후 지연 도착한 이전 위치로 되돌아가지 않는다.
    if (i > _step) {
      _step = i;
      _onStep(i);
    }
  }

  void _onEvent(AudioEvent event) {
    if (_disposed) return;
    switch (event) {
      case AudioEvent.playing:
        if (!_running || blocked) _backend.pause();
      case AudioEvent.paused:
        if (_running) _stop();
      case AudioEvent.ended:
        if (!_running) return;
        _step = -1;
        _stop();
        _onStep(track.starts.length);
      case AudioEvent.error:
        _fail();
      case AudioEvent.stalled:
        break;
    }
  }

  void _stop() {
    _request++;
    _running = false;
    notifyListeners();
  }

  void pause() {
    if (!_running || _disposed) return;
    _stop();
    _backend.pause();
  }

  void _fail() {
    _failed = true;
    if (_running) {
      pause();
    } else {
      notifyListeners();
    }
  }

  Future<void> play(int step) async {
    if (!available ||
        blocked ||
        _running ||
        step < 0 ||
        step >= track.starts.length) {
      return;
    }
    final request = ++_request;
    try {
      if (_step != step) {
        _step = step;
        _backend.seek(track.starts[step] / 1000);
      }
      _running = true;
      notifyListeners();
      await _backend.play();
    } catch (_) {
      if (!_disposed && request == _request) _fail();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _documents?.removeListener(_interrupt);
    _events.cancel();
    _positions.cancel();
    _backend.pause();
    _backend.dispose();
    super.dispose();
  }
}

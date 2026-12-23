/// 자격증 오디오 강의 플레이리스트 — 전역 [AudioController]를 감싸는 단일 소스.
///
/// 오디오 페이지(CertAudioPage)와 학습문서 미니플레이어가 같은 인스턴스를 구독해
/// 화면 전환에도 재생이 끊기지 않는다(주머니 라디오). 트랙 변경은
/// select/next/prev/first/last로만 일어나고, 재생 모드([PlayMode])에 따라
/// 트랙 종료(ended) 시 자동 전환 여부가 결정된다.
///
/// 설계: docs/superpowers/specs/2026-06-27-cert-audio-page-design.md
library;

import 'package:flutter/foundation.dart';

import 'audio_controller.dart';
import 'content_index.dart';

/// 재생 모드 — single: 트랙 끝나면 정지 / autoAll: 다음 트랙 자동 / repeatOne: 현재 반복.
enum PlayMode { single, autoAll, repeatOne }

class LecturePlaylist extends ChangeNotifier {
  LecturePlaylist({required AudioController controller})
      : _controller = controller {
    _controller.addListener(_onControllerChange);
  }

  final AudioController _controller;
  List<ContentEntry> _queue = const <ContentEntry>[];
  int _index = 0;
  String _certCode = '';
  // 목록의 첫 행은 이전 목록과 인덱스가 같다. 실제로 준비한 음원과
  // 재생 요청 여부를 따로 기억해, 준비만 한 강의도 첫 탭에서 재생한다.
  String? _loadedSrc;
  bool _prepared = false;
  PlayMode _mode = PlayMode.autoAll;
  PlaybackState _lastState = PlaybackState.idle;

  PlayMode get mode => _mode;
  ValueListenable<Duration> get position => _controller.position;
  ValueListenable<Duration?> get duration => _controller.duration;

  List<ContentEntry> get queue => _queue;
  int get index => _index;
  String get certCode => _certCode;
  ContentEntry? get current =>
      (_index >= 0 && _index < _queue.length) ? _queue[_index] : null;
  String? get currentTitle => current?.title;
  PlaybackState get state => _controller.state;
  bool get hasPrev => _index > 0;
  bool get hasNext => _index < _queue.length - 1;

  /// 큐 설정(자동재생 안 함). 같은 cert·같은 트랙 목록이면 위치 보존.
  void setQueue(String certCode, List<ContentEntry> tracks,
      {int startIndex = 0}) {
    if (certCode == _certCode && listEquals(_queue, tracks)) return;
    _queue = tracks;
    _certCode = certCode;
    _index = tracks.isEmpty ? 0 : startIndex.clamp(0, tracks.length - 1);
    if (_loadedSrc != null && current?.lectureAudioSrc != _loadedSrc) {
      _controller.pause();
      if (current != null) _loadCurrent(prepareOnly: true);
    }
    notifyListeners();
  }

  void _loadCurrent({bool prepareOnly = false}) {
    _loadedSrc = current!.lectureAudioSrc;
    _prepared = prepareOnly;
    _controller.load(_loadedSrc!);
  }

  /// 읽을 문서만 바꿀 때는 듣던 강의와 잠금화면 제목을 함께 유지한다.
  void openDoc(String certCode, String taskId) {
    if (!_prepared && _controller.state != PlaybackState.idle) return;
    if (certCode != _certCode) {
      final tracks = approvedAudioEntries(certCode);
      setQueue(certCode, tracks,
          startIndex: tracks.indexWhere((e) => e.taskId == taskId));
    }
    final i = _queue.indexWhere((e) => e.taskId == taskId);
    if (i < 0 || _loadedSrc == _queue[i].lectureAudioSrc) return;
    _index = i;
    _loadCurrent(prepareOnly: true);
    notifyListeners();
  }

  /// 명시적 트랙 변경 — 그 트랙 load 후 play(사용자 제스처 동기 진입).
  /// 같은 트랙 재선택은 처음부터 재시작하지 않는다: 일시정지면 이어재생,
  /// 재생/로딩 중이면 no-op. (idle/ended/error는 재로드 = 정상 재생/재시작.)
  void select(int i) {
    if (_queue.isEmpty) return;
    final target = i.clamp(0, _queue.length - 1);
    if (target == _index && _loadedSrc == _queue[target].lectureAudioSrc &&
        _controller.state != PlaybackState.idle &&
        _controller.state != PlaybackState.ended &&
        _controller.state != PlaybackState.error) {
      if (_prepared || _controller.state == PlaybackState.paused) {
        _prepared = false;
        _controller.play();
      }
      return;
    }
    _index = target;
    _loadCurrent();
    _controller.play();
    notifyListeners();
  }

  void next() {
    if (hasNext) select(_index + 1);
  }

  void prev() {
    if (hasPrev) select(_index - 1);
  }

  void first() {
    if (hasPrev) select(0);
  }

  void last() {
    if (hasNext) select(_queue.length - 1);
  }

  void playPause() {
    if (_controller.state == PlaybackState.playing) {
      _controller.pause();
    } else if (_prepared || _controller.state == PlaybackState.idle) {
      // 아직 아무것도 불러오지 않았다(자격증 오디오 페이지 진입 직후) — 소스 없는 play 는
      // 아무 일도 하지 않으므로 현재 트랙을 불러와 재생한다(2026-12-03 에뮬레이터 실측).
      select(_index);
    } else {
      _controller.play();
    }
  }

  void seek(Duration to) => _controller.seek(to);

  /// 모드 순환: autoAll → repeatOne → single → autoAll.
  void cycleMode() {
    _mode = switch (_mode) {
      PlayMode.autoAll => PlayMode.repeatOne,
      PlayMode.repeatOne => PlayMode.single,
      PlayMode.single => PlayMode.autoAll,
    };
    notifyListeners();
  }

  void _onControllerChange() {
    if (_controller.state == PlaybackState.playing) _prepared = false;
    notifyListeners(); // 재생 상태 변화 재방출
    final s = _controller.state;
    final wasEnded = _lastState == PlaybackState.ended;
    if (s == PlaybackState.ended && !wasEnded && !_prepared) _handleEnded();
    _lastState = s; // _handleEnded() 후 갱신 — ended 재진입 가드가 동기 연속 emit에도 작동하도록
  }

  void _handleEnded() {
    switch (_mode) {
      case PlayMode.single:
        break;
      case PlayMode.autoAll:
        if (hasNext) next();
        break;
      case PlayMode.repeatOne:
        _restartCurrent();
        break;
    }
  }

  /// 반복 — select(i)는 같은 트랙 재선택 시 재시작하지 않으므로 직접 load+play.
  void _restartCurrent() {
    final c = current;
    if (c == null) return;
    _loadCurrent();
    _controller.play();
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChange);
    super.dispose();
  }
}

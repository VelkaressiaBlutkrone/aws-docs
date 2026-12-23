import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:aws_docs/data/audio_controller.dart';
import 'package:aws_docs/data/content_index.dart';
import 'package:aws_docs/data/lecture_playlist.dart';

class _Fake implements AudioBackend {
  final _ev = StreamController<AudioEvent>.broadcast();
  final _pos = StreamController<Duration>.broadcast();
  String? src;
  int playCalls = 0;
  int pauseCalls = 0;
  int loads = 0;
  double? seekedTo;
  Duration? dur;
  @override
  Stream<AudioEvent> get events => _ev.stream;
  @override
  void setSrc(String s) {
    src = s;
    loads++;
  }
  @override
  Future<void> play() async => playCalls++;
  @override
  void pause() => pauseCalls++;
  @override
  void dispose() {
    _ev.close();
    _pos.close();
  }
  @override
  void seek(double seconds) => seekedTo = seconds;
  @override
  Stream<Duration> get positionStream => _pos.stream;
  @override
  Duration? get duration => dur;
  void emit(AudioEvent e) => _ev.add(e);
}

ContentEntry _e(String taskId, {bool approved = true}) => ContentEntry(
      certCode: 'CLF-C02',
      taskId: taskId,
      title: 'T $taskId',
      domain: 1,
      mdAsset: 'a',
      questionsAsset: 'b',
      questionCount: 0,
      audioApproved: approved,
    );

void main() {
  late _Fake fake;
  late AudioController ctrl;
  late LecturePlaylist pl;
  final tracks = [_e('clf-t1-1'), _e('clf-t1-2'), _e('clf-t1-3')];

  setUp(() {
    fake = _Fake();
    ctrl = AudioController(backend: fake);
    pl = LecturePlaylist(controller: ctrl);
    addTearDown(fake.dispose);
    addTearDown(ctrl.dispose);
    addTearDown(pl.dispose);
  });

  for (final from in ['CLF-C02', 'SAA-C03']) {
    final to = from == 'CLF-C02' ? 'SAA-C03' : 'CLF-C02';
    for (final event in [AudioEvent.playing, AudioEvent.paused]) {
      for (final bar in [true, false]) {
        test('$from → $to, $event, 하단 버튼=$bar 첫 음원과 다음 곡 일치', () async {
          pl.setQueue(from, approvedAudioEntries(from));
          pl.select(1);
          fake.emit(event);
          await Future<void>.delayed(Duration.zero);
          final next = approvedAudioEntries(to);
          pl.setQueue(to, next);
          expect(fake.playCalls, 1, reason: '화면 전환만으로 재생하지 않는다');
          expect(pl.index, 0);
          expect(pl.currentTitle, next.first.title);
          if (bar) {
            pl.playPause();
          } else {
            pl.select(0);
          }
          expect(fake.src, next.first.lectureAudioSrc);
          expect(fake.playCalls, 2);
          expect(fake.loads, 2);
          fake.emit(AudioEvent.playing);
          fake.emit(AudioEvent.ended);
          await Future<void>.delayed(Duration.zero);
          expect(fake.src, next[1].lectureAudioSrc);
          expect(pl.index, 1);
        });
      }
    }
  }

  test('다른 자격증 문서를 읽어도 재생 중인 제목과 음원을 보존한다', () async {
    pl.setQueue('CLF-C02', tracks);
    pl.select(2);
    fake.emit(AudioEvent.playing);
    await Future<void>.delayed(Duration.zero);
    pl.openDoc('SAA-C03', 'saa-t1-1');
    expect(pl.current, tracks[2]);
    expect(fake.src, tracks[2].lectureAudioSrc);
    expect(fake.loads, 1);
  });

  test('setQueue: 큐·인덱스 설정, 자동재생 안 함', () {
    pl.setQueue('CLF-C02', tracks);
    expect(pl.queue.length, 3);
    expect(pl.index, 0);
    expect(fake.playCalls, 0);
    expect(fake.src, isNull); // load 안 함
  });

  test('select(i): 그 트랙 load+play, currentTitle 갱신', () {
    pl.setQueue('CLF-C02', tracks);
    pl.select(1);
    expect(pl.index, 1);
    expect(fake.src, 'assets/audio/clf/clf-t1-2/lecture.mp3');
    expect(fake.playCalls, 1);
    expect(pl.currentTitle, 'T clf-t1-2');
  });

  test('select 같은 트랙 재선택(재생 중): 재시작 안 함(reload·play 추가 없음)', () async {
    pl.setQueue('CLF-C02', tracks);
    pl.select(1);
    fake.emit(AudioEvent.playing);
    await Future<void>.delayed(Duration.zero);
    final loads = fake.loads;
    final plays = fake.playCalls;
    pl.select(1); // 현재 트랙 재선택
    expect(pl.index, 1);
    expect(fake.loads, loads); // 재로드 없음(처음부터 재시작 안 함)
    expect(fake.playCalls, plays); // 추가 play 없음
  });

  test('select 같은 트랙 재선택(일시정지): 재로드 없이 이어재생', () async {
    pl.setQueue('CLF-C02', tracks);
    pl.select(1);
    fake.emit(AudioEvent.paused);
    await Future<void>.delayed(Duration.zero);
    final loads = fake.loads;
    final plays = fake.playCalls;
    pl.select(1); // 현재 트랙 재선택
    expect(pl.index, 1);
    expect(fake.loads, loads); // 재로드 없음
    expect(fake.playCalls, plays + 1); // 이어재생(play 1회)
  });

  test('next/prev 경계 no-op(끝에서 next, 처음에서 prev는 멈춤)', () {
    pl.setQueue('CLF-C02', tracks);
    expect(pl.hasPrev, isFalse);
    pl.prev();
    expect(pl.index, 0);
    expect(fake.playCalls, 0); // 경계 no-op: 재생 안 함
    pl.last();
    expect(pl.index, 2);
    expect(pl.hasNext, isFalse);
    final calls = fake.playCalls;
    pl.next();
    expect(pl.index, 2);
    expect(fake.playCalls, calls); // 경계 no-op
  });

  test('first/last: 점프(처음/마지막 트랙)', () {
    pl.setQueue('CLF-C02', tracks, startIndex: 1);
    pl.last();
    expect(pl.index, 2);
    pl.first();
    expect(pl.index, 0);
  });

  test('기본 모드는 autoAll', () {
    expect(pl.mode, PlayMode.autoAll);
  });

  test('cycleMode: autoAll→repeatOne→single→autoAll', () {
    pl.cycleMode();
    expect(pl.mode, PlayMode.repeatOne);
    pl.cycleMode();
    expect(pl.mode, PlayMode.single);
    pl.cycleMode();
    expect(pl.mode, PlayMode.autoAll);
  });

  test('autoAll: ended 시 다음 트랙 재생', () async {
    pl.setQueue('CLF-C02', tracks);
    pl.select(0);
    final loads0 = fake.loads;
    fake.emit(AudioEvent.ended);
    await Future<void>.delayed(Duration.zero);
    expect(pl.index, 1);
    expect(fake.loads, loads0 + 1);
  });

  test('ended 재진입 가드: 연속 ended emit 시 next()는 1회만', () async {
    pl.setQueue('CLF-C02', tracks);
    pl.select(0);
    final loads0 = fake.loads;
    fake.emit(AudioEvent.ended); // 첫 번째
    fake.emit(AudioEvent.ended); // 두 번째 — state 여전히 ended
    await Future<void>.delayed(Duration.zero);
    expect(pl.index, 1);
    expect(fake.loads, loads0 + 1); // next() 1회만(이중 전진 없음)
  });

  test('autoAll: 마지막 트랙 ended 시 정지(인덱스 불변·추가 로드 없음)', () async {
    pl.setQueue('CLF-C02', tracks);
    pl.select(2);
    final loads0 = fake.loads;
    fake.emit(AudioEvent.ended);
    await Future<void>.delayed(Duration.zero);
    expect(pl.index, 2);
    expect(fake.loads, loads0);
  });

  test('single: ended 시 정지(인덱스 불변·추가 로드 없음)', () async {
    pl.setQueue('CLF-C02', tracks);
    pl.cycleMode(); // repeatOne
    pl.cycleMode(); // single
    pl.select(0);
    final loads0 = fake.loads;
    fake.emit(AudioEvent.ended);
    await Future<void>.delayed(Duration.zero);
    expect(pl.index, 0);
    expect(fake.loads, loads0);
  });

  test('repeatOne: ended 시 현재 트랙 재로드(인덱스 불변)', () async {
    pl.setQueue('CLF-C02', tracks);
    pl.cycleMode(); // repeatOne
    pl.select(1);
    final loads0 = fake.loads;
    fake.emit(AudioEvent.ended);
    await Future<void>.delayed(Duration.zero);
    expect(pl.index, 1);
    expect(fake.loads, loads0 + 1);
  });

  test('seek/position 통과', () {
    pl.setQueue('CLF-C02', tracks);
    pl.seek(const Duration(seconds: 10));
    expect(fake.seekedTo, 10.0);
    expect(pl.position.value, const Duration(seconds: 10));
  });

  test('openDoc: idle이면 해당 트랙 load(준비), 재생 안 함', () {
    pl.openDoc('CLF-C02', 'clf-t1-2');
    expect(pl.current?.taskId, 'clf-t1-2');
    // 승인 문서는 R2 불변 키 URL(kAudioBaseUrl/{family}/{taskId}/{sha8}/lecture.mp3).
    expect(fake.src, startsWith('https://aws-audio.leva.ai.kr/clf/clf-t1-2/'));
    expect(fake.src, endsWith('/lecture.mp3'));
    expect(fake.playCalls, 0);
  });

  test('openDoc 비중단: 재생 중이면 컨트롤러·트랙 미변경', () async {
    pl.setQueue('CLF-C02', tracks);
    pl.select(2); // t1-3 재생
    fake.emit(AudioEvent.playing);
    await Future<void>.delayed(Duration.zero);
    final srcBefore = fake.src;
    pl.openDoc('CLF-C02', 'clf-t1-1'); // 다른 문서로 진입
    expect(pl.index, 2); // 트랙 안 바뀜
    expect(fake.src, srcBefore); // 재로드 없음(연속성)
  });

  test('openDoc 비중단: 일시정지 중이면 컨트롤러·트랙 미변경', () async {
    pl.setQueue('CLF-C02', tracks);
    pl.select(2); // t1-3 재생
    fake.emit(AudioEvent.playing);
    await Future<void>.delayed(Duration.zero);
    fake.emit(AudioEvent.paused); // 일시정지 상태로
    await Future<void>.delayed(Duration.zero);
    final srcBefore = fake.src;
    pl.openDoc('CLF-C02', 'clf-t1-1'); // 다른 문서로 진입
    expect(pl.index, 2); // 트랙 안 바뀜(비중단)
    expect(fake.src, srcBefore); // 재로드 없음
  });

  test('playPause: playing이면 pause, 아니면 play', () async {
    pl.setQueue('CLF-C02', tracks);
    pl.playPause();
    expect(fake.playCalls, 1);
    fake.emit(AudioEvent.playing);
    await Future<void>.delayed(Duration.zero);
    pl.playPause();
    expect(fake.pauseCalls, 1);
  });

  test('playPause: 아무것도 불러오지 않은 상태면 현재 트랙을 불러와 재생한다', () {
    // ⚠️⚠️ 2026-12-03 에뮬레이터 실측: 자격증 오디오 페이지는 진입 때 setQueue 만 하고
    // (자동재생 안 함) 소스를 불러오지 않는다. 그 상태에서 하단 재생 버튼을 누르면
    // 소스 없는 play() 라 **아무 일도 일어나지 않았다** — just_audio 는 소스가 없으면
    // 재생하지 않는다(가짜 백엔드는 play 를 세기만 해 위 테스트가 그것을 못 본다).
    pl.setQueue('CLF-C02', tracks);
    expect(ctrl.state, PlaybackState.idle, reason: '대조군: 아직 불러오지 않았다');
    pl.playPause();
    expect(fake.loads, 1);
    expect(fake.src, tracks[0].lectureAudioSrc);
    expect(fake.playCalls, 1);
  });

  test('playPause: 일시정지에서는 다시 불러오지 않고 이어서 재생한다', () async {
    pl.setQueue('CLF-C02', tracks);
    pl.select(1);
    fake.emit(AudioEvent.playing);
    await Future<void>.delayed(Duration.zero);
    fake.emit(AudioEvent.paused);
    await Future<void>.delayed(Duration.zero);
    final loadsBefore = fake.loads;
    pl.playPause();
    expect(fake.loads, loadsBefore, reason: '처음부터 다시 시작하면 안 된다');
    expect(fake.playCalls, 2);
  });
}

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:aws_docs/data/audio_controller.dart';
import 'package:aws_docs/data/lecture_playlist.dart';
import 'package:aws_docs/data/slide_lesson.dart';
import 'package:aws_docs/data/slide_narration.dart';
import 'package:aws_docs/data/slide_playback.dart';
import 'package:aws_docs/data/slide_scripts.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_audio_backend.dart';

const audit = '../docs/audits/2026-12-24-slide-p2';
const export = bool.fromEnvironment('export_slide_scripts');
final pilot = slideFor('MLA-C01', 'mla-t1-1')!;
final media = Uint8List.fromList([1, 2, 3]);
Future<void> flush() => Future<void>.delayed(Duration.zero);

Map<String, dynamic> fixture() => {
  'schema': 1,
  'status': 'approved',
  'lesson': pilot.location,
  'script': slideFingerprint(pilot),
  'audio': sha256.convert(media).toString(),
  'startsMs': [for (var i = 0; i < pilot.review; i++) i * 1000],
  'durationMs': 12000,
};

Future<SlideNarration?> read(
  Map<String, dynamic> data, {
  bool preview = false,
  bool corrupt = false,
  bool wrongManifest = false,
}) {
  final json = Uint8List.fromList(utf8.encode(jsonEncode(data)));
  return SlideNarration.read(
    pilot,
    preview: preview,
    digest: wrongManifest ? 'wrong' : sha256.convert(json).toString(),
    bytes: (path) async => path.endsWith('track.json')
        ? json
        : corrupt
        ? Uint8List(1)
        : media,
  );
}

void main() {
  test('전용 검수본의 강의 주소, 대본, 구간표 및 로컬 음원 판본이 일치한다', () async {
    final file = File('$audit/audio/track.json');
    final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    if (export && data['script'] == '') {
      data['script'] = slideFingerprint(pilot);
      file.writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(data)}\n',
      );
    }
    expect(data['script'], slideFingerprint(pilot));
    expect(data['lesson'], pilot.location);
    expect(data['status'], 'needs_human_review');
    expect(approvedSlideTracks.containsKey(pilot.location), isFalse);
    expect(await SlideNarration.load(pilot), isNull);
    final local = File('$audit/audio/mla-t1-1.mp3');
    if (local.existsSync()) {
      expect(sha256.convert(local.readAsBytesSync()).toString(), data['audio']);
    }
    final track = await read({
      ...data,
      'audio': fixture()['audio'],
    }, preview: true);
    expect(track!.stepAt(0), 0);
    expect(track.stepAt(track.durationMs - 1), pilot.review - 1);
    expect(track.starts, hasLength(pilot.review));
  });

  test('모든 강의에서 문제 전에 대본이 끝나고 단계와 화면 순서가 일치한다', () {
    final scripts = <String, StringBuffer>{};
    final jobs = <String, Object>{};
    expect(lectureScripts.keys.toSet(), {
      for (final l in slideLessons)
        if (l != pilot) l.task,
    });
    for (final l in slideLessons) {
      final text = slideScript(l);
      expect(text, hasLength(l.review));
      expect(text.every((s) => s.trim().isNotEmpty), isTrue);
      expect(
        text.join(),
        isNot(matches(RegExp('[A-Za-z0-9]'))),
        reason: l.task,
      );
      jobs[l.task] = {
        'lesson': l.location,
        'script': slideFingerprint(l),
        'lines': text,
        'title': l.title,
        'quiz': l.questionId != null,
      };
      final file = File(
        l == pilot
            ? '$audit/audio/track.json'
            : '$audit/audio/${l.task}/track.json',
      );
      final timing = file.existsSync()
          ? jsonDecode(file.readAsStringSync()) as Map
          : null;
      final starts = timing?['startsMs'] as List?;
      if (timing != null) {
        expect(timing['lesson'], l.location);
        expect(timing['script'], slideFingerprint(l), reason: l.task);
        expect(starts, hasLength(l.review));
      }
      final doc = scripts.putIfAbsent(
        l.code,
        () => StringBuffer(
          '# ${l.code} 슬라이드 녹음 대본\n\n[검수 기준](../README.md) · 구간을 측정한 음원만 시작 시각을 표시한다. 청취와 공개 승인은 별도다.\n',
        ),
      );
      doc.writeln('\n## ${l.task} · ${l.title}\n');
      doc.writeln('`${l.location}`\n');
      doc.writeln('| 단계 | 장면 | 시작(ms) | 발화문 |\n|---:|---|---:|---|');
      for (final (i, line) in text.indexed) {
        final start = starts?[i] ?? '';
        doc.writeln(
          '| ${i + 1} | ${l.scenes[l.sceneAt(i)].label} | $start | ${line.replaceAll('|', r'\|')} |',
        );
      }
      doc.writeln(
        '\n발화 종료 · ${l.questionId == null ? "문서 복습" : "확인 문제"}${timing != null ? " · ${timing['durationMs']}ms" : ""}',
      );
    }
    if (export) {
      final out = File('build/p3-review/lessons.json');
      out.parent.createSync(recursive: true);
      out.writeAsStringSync(jsonEncode(jobs));
    }
    for (final entry in scripts.entries) {
      final file = File('$audit/scripts/${entry.key}.md');
      if (export) {
        file.parent.createSync(recursive: true);
        file.writeAsStringSync(entry.value.toString());
      }
      expect(
        file.readAsStringSync().replaceAll('\r', ''),
        entry.value.toString(),
        reason: entry.key,
      );
    }
  });

  test('검수 목록 해시, 강의와 구간표를 대조하고 음원이 있으면 실제 파일도 검사한다', () async {
    final dir = Directory('$audit/audio');
    final catalog = File('${dir.path}/catalog.json');
    final raw = catalog.readAsBytesSync();
    final index = await readSlideCatalog(
      sha256.convert(raw).toString(),
      (_) async => raw,
    );
    expect(index, hasLength(slideLessons.length));
    expect(index.keys, contains(pilot.location));
    expect(await readSlideCatalog('wrong', (_) async => raw), isEmpty);
    final malformed = Uint8List.fromList(utf8.encode('{"test":"wrong"}'));
    expect(
      await readSlideCatalog(
        sha256.convert(malformed).toString(),
        (_) async => malformed,
      ),
      isEmpty,
    );
    final checked = <String>{};
    for (final l in slideLessons) {
      final path = l == pilot ? dir.path : '${dir.path}/${l.task}';
      final meta = File('$path/track.json');
      expect(meta.existsSync(), isTrue, reason: l.task);
      checked.add(l.location);
      expect(approvedSlideTracks.containsKey(l.location), isFalse);
      final data = meta.readAsBytesSync();
      final json = jsonDecode(utf8.decode(data)) as Map;
      expect(
        sha256.convert(data).toString(),
        index[l.location],
        reason: l.task,
      );
      expect(json['status'], 'needs_human_review');
      final starts = List<int>.from(json['startsMs']);
      expect(starts, hasLength(l.review), reason: l.task);
      expect(starts.first, 0);
      for (var i = 1; i < starts.length; i++) {
        expect(starts[i], greaterThan(starts[i - 1]));
      }
      expect(starts.last, lessThan(json['durationMs'] as int));
      final mp3 = File('$path/${l.task}.mp3');
      if (mp3.existsSync()) {
        final track = await SlideNarration.read(
          l,
          digest: index[l.location]!,
          preview: true,
          bytes: (key) async =>
              key.endsWith('.json') ? data : mp3.readAsBytesSync(),
        );
        expect(track, isNotNull, reason: l.task);
        for (final (i, ms) in starts.indexed) {
          expect(track!.stepAt(ms), i);
          if (i > 0) expect(track.stepAt(ms - 1), i - 1);
        }
      }
    }
    expect(checked, hasLength(slideLessons.length));
    expect(checked, index.keys.toSet());
  });

  test('승인 전·다른 판본·음원 변조·누락·중복·역순·범위 초과는 재생 금지', () async {
    for (final invalid in <String, dynamic>{
      'schema': 2,
      'status': 'needs_human_review',
      'lesson': pilot.location.replaceAll('C01', 'C02'),
      'script': 'wrong',
      'durationMs': 11000,
      'audio': '../../other',
    }.entries) {
      expect(
        await read({...fixture(), invalid.key: invalid.value}),
        isNull,
        reason: invalid.key,
      );
    }
    for (final offset in [-1, 0, 2000, 12000]) {
      final starts = fixture()['startsMs'] as List<int>;
      starts[1] = offset;
      expect(await read({...fixture(), 'startsMs': starts}), isNull);
    }
    expect(
      await read({
        ...fixture(),
        'startsMs': [0],
      }),
      isNull,
    );
    expect(await read(fixture(), corrupt: true), isNull);
    expect(await read(fixture(), wrongManifest: true), isNull);
    expect(await read(fixture(), preview: true), isNull);
    expect(
      await SlideNarration.read(
        pilot,
        digest: 'missing',
        preview: false,
        bytes: (_) async => throw StateError('missing'),
      ),
      isNull,
    );
  });

  test('장면 전환, 일시정지, 재개, 탐색, 문서 음성 끼어들기와 문제 앞 정지', () async {
    final audio = FakeAudioBackend()..dur = const Duration(seconds: 12);
    final doc = FakeAudioBackend();
    final ctrl = AudioController(backend: doc);
    final playlist = LecturePlaylist(controller: ctrl);
    final steps = <int>[];
    final player = SlidePlayback(
      (await read(fixture()))!,
      audio,
      playlist,
      steps.add,
    );
    addTearDown(() {
      player.dispose();
      playlist.dispose();
      ctrl.dispose();
      doc.dispose();
    });
    expect(audio.playCalls, 0);
    audio.emitPos(Duration.zero);
    await flush();
    await player.play(0);
    audio.emitPos(const Duration(milliseconds: 999));
    audio.emitPos(const Duration(seconds: 1));
    audio.emitPos(const Duration(milliseconds: 1050));
    await flush();
    expect(steps, [1]);
    player.pause();
    audio.emitPos(const Duration(seconds: 2));
    await flush();
    expect(steps, [1]);
    await player.play(1);
    expect(audio.seekedTo, 0);
    player.pause();
    await player.play(5);
    expect(audio.seekedTo, 5);
    doc.emit(AudioEvent.playing);
    await flush();
    expect(player.running, isFalse);
    expect(player.blocked, isTrue);
    await player.play(6);
    expect(audio.playCalls, 3);
    doc.emit(AudioEvent.paused);
    await flush();
    await player.play(11);
    audio.emit(AudioEvent.ended);
    audio.emit(AudioEvent.ended);
    await flush();
    expect(steps, [1, pilot.review]);
    expect(player.running, isFalse);
    await player.play(pilot.review);
    expect(audio.playCalls, 4);
    expect(doc.pauseCalls, 0);
  });

  test('실제 길이가 다르거나 재생이 거부되면 자동 진행을 해제한다', () async {
    for (final wrong in [true, false]) {
      final audio = FakeAudioBackend()
        ..dur = Duration(seconds: wrong ? 13 : 12)
        ..rejectPlay = true;
      final player = SlidePlayback(
        (await read(fixture()))!,
        audio,
        null,
        (_) => fail('unexpected'),
      );
      audio.emitPos(Duration.zero);
      await flush();
      await player.play(0);
      expect(audio.playCalls, wrong ? 0 : 1);
      expect(player.available, isFalse);
      expect(player.running, isFalse);
      player.dispose();
    }
  });
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'slide_lesson.dart';
import 'slide_scripts.dart';

/// 검수와 실제 재생이 같은 순서로 발화 단위를 계산한다.
/// 마지막 장면(확인 문제 또는 문서 복습)은 발화에 포함하지 않는다.
List<String> slideScript(SlideLesson lesson) {
  if (lesson.code == 'MLA-C01' &&
      lesson.task == 'mla-t1-1' &&
      lesson.anchor == 'formats' &&
      lesson.revision == '1') {
    return const [
      '쇼핑몰을 예로 들어 볼까요? 손님이 상품을 누를 때마다 클릭 기록이 한 줄씩 쌓인다고 해 볼게요.',
      '다음 날에는 이 많은 기록에서, 지역별로 매출이 얼마나 나왔는지 알고 싶어요. 어떤 방법이 좋을까요?',
      '표에서 가로로 한 줄을 따라가 보세요. 이벤트 한 건을 통째로 남기는 데 집중한다면 아브로를 고릅니다.',
      '이번에는 세로로 내려가 볼까요? 파케이는 같은 종류의 정보를 모아 두니까, 필요한 부분만 꺼내 보기 편해요.',
      '첫 번째 경우를 볼게요. 새로운 주문이 들어오면 한 줄을 추가하면 되겠죠?',
      '두 번째 경우에는 주문 내역을 전부 볼 필요가 없어요. 지역과 금액만 있으면 충분해요.',
      '마지막 경우에는 주문을 받을 때와 매출을 계산할 때, 필요한 정보가 달라져요.',
      '조건을 바꿔 봅시다. 주문 한 건이 필요할까요? 이럴 때는 아브로가 편리합니다.',
      '그런데 매일 지역별 매출을 계산한다면 어떨까요? 파케이로 필요한 부분만 골라 보세요.',
      '두 가지가 모두 필요할 수도 있죠. 아브로로 먼저 수집하고, 나중에 파케이로 바꾸면 됩니다.',
      '여기서 한 가지 기억해 두세요. 정보를 처음 모을 때와 나중에 사용할 때의 목적은 다를 수 있어요.',
      '주문 한 건이 필요할까요? 아니면 여러 주문에서 금액만 필요할까요? 이제 직접 문제를 풀어 보세요.',
    ];
  }
  final lines = lectureScripts[lesson.task];
  if (lines == null || lines.length != lesson.review) {
    throw StateError('발화문과 단계가 일치하지 않습니다. ${lesson.location}');
  }
  return lines;
}

/// 화면, 문항 또는 전용 대본이 바뀌면 기존 구간표를 재사용하지 않는다.
String slideFingerprint(SlideLesson l) => sha256
    .convert(
      utf8.encode(
        jsonEncode([
          l.location,
          l.title,
          l.path,
          l.concepts,
          l.comparison,
          l.questionId,
          l.summary,
          for (final s in l.scenes) [s.label, s.title, s.notes],
          for (final c in l.cases) [c.situation, c.result, c.reason],
          slideScript(l),
        ]),
      ),
    )
    .toString();

/// 실측된 음원만 이 목록에 등록한다. 검수용 파일은 앱에 포함하지 않는다.
const Map<String, String> approvedSlideTracks = {};
const _reviewDigest = String.fromEnvironment('slide_voice_review');
const _catalogDigest = String.fromEnvironment('slide_voice_catalog');

/// 로컬 검수용 목록은 빌드 때 지정한 바이트와 일치해야 한다.
/// 승인 목록은 독립적으로 관리하며 검수본을 여기서 승격하지 않는다.
Future<Map<String, String>> readSlideCatalog(
  String digest,
  Future<Uint8List> Function(String) bytes,
) async {
  try {
    final raw = await bytes('slide-voice/catalog.json');
    if (sha256.convert(raw).toString() != digest) return const {};
    final map = Map<String, String>.from(jsonDecode(utf8.decode(raw)) as Map);
    if (map.values.any((s) => !RegExp(r'^[a-f0-9]{64}$').hasMatch(s))) {
      return const {};
    }
    return Map.unmodifiable(map);
  } catch (_) {
    return const {};
  }
}

Future<Uint8List> _readAsset(String path) async =>
    Uint8List.sublistView(await rootBundle.load(path));

final _catalog = readSlideCatalog(_catalogDigest, _readAsset);

class SlideNarration {
  const SlideNarration._(
    this.source,
    this.starts,
    this.durationMs,
    this.preview,
  );

  final String source;
  final List<int> starts;
  final int durationMs;
  final bool preview;

  int stepAt(int ms) => starts.lastIndexWhere((start) => start <= ms);

  static Future<SlideNarration?> load(SlideLesson l) async {
    final approved = approvedSlideTracks[l.location];
    var digest = approved;
    if (digest == null) {
      if (!const {'localhost', '127.0.0.1', '::1'}.contains(Uri.base.host)) {
        return null;
      }
      if (_catalogDigest.isNotEmpty) {
        digest = (await _catalog)[l.location];
      } else if (_reviewDigest.isNotEmpty &&
          l.code == 'MLA-C01' &&
          l.task == 'mla-t1-1' &&
          l.anchor == 'formats') {
        digest = _reviewDigest;
      }
      if (digest == null) return null;
    }
    return read(
      l,
      digest: digest,
      preview: approved == null,
      bytes: _readAsset,
    );
  }

  /// 먼저 고정된 매니페스트와 강의를 검사하고, 통과한 경우에만 음원을 읽는다.
  /// 실패하면 문서 플레이어와 수동 슬라이드를 그대로 사용한다.
  static Future<SlideNarration?> read(
    SlideLesson l, {
    required String digest,
    required bool preview,
    required Future<Uint8List> Function(String path) bytes,
  }) async {
    try {
      final base = 'slide-voice/${l.code}/${l.task}/${l.anchor}/${l.revision}';
      final raw = await bytes('$base/track.json');
      if (sha256.convert(raw).toString() != digest) return null;
      final data = jsonDecode(utf8.decode(raw)) as Map<String, dynamic>;
      if (data['schema'] != 1 ||
          data['lesson'] != l.location ||
          data['status'] != (preview ? 'needs_human_review' : 'approved') ||
          data['script'] != slideFingerprint(l)) {
        return null;
      }
      final starts = (data['startsMs'] as List).cast<int>().toList();
      final duration = data['durationMs'] as int;
      if (starts.length != l.review ||
          starts.first != 0 ||
          starts.last >= duration) {
        return null;
      }
      for (var i = 1; i < starts.length; i++) {
        if (starts[i] <= starts[i - 1]) return null;
      }
      final hash = data['audio'] as String;
      if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(hash)) return null;
      final source = '$base/$hash.mp3';
      final file = await bytes(source);
      if (file.isEmpty || sha256.convert(file).toString() != hash) return null;
      return SlideNarration._(
        source,
        List.unmodifiable(starts),
        duration,
        preview,
      );
    } catch (_) {
      return null;
    }
  }
}

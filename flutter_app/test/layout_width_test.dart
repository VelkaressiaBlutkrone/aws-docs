// 화면 폭 통일 가드 (2026-11-30 리뷰 AG-14·AG-24b·AG-30).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:aws_docs/data/audio_controller.dart';
import 'package:aws_docs/data/lecture_playlist.dart';
import 'package:aws_docs/pages/audio_hub_page.dart';
import 'package:aws_docs/pages/feedback_page.dart';
import 'package:aws_docs/theme/app_theme.dart';
import 'package:aws_docs/theme/theme_scope.dart';
import 'package:aws_docs/widgets/app_header.dart';
import 'package:aws_docs/widgets/lecture_transport_bar.dart';
import 'package:aws_docs/widgets/state_views.dart';
import 'package:aws_docs/widgets/study_audio_player.dart';

class _Silent implements AudioBackend {
  @override
  dynamic noSuchMethod(Invocation i) {
    if (i.memberName == #events) return const Stream<AudioEvent>.empty();
    if (i.memberName == #positionStream) return const Stream<Duration>.empty();
    if (i.memberName == #play) return Future<void>.value();
    return null;
  }
}

void main() {
  setUp(rootBundle.clear);

  Future<void> pump(WidgetTester tester, Widget w) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ThemeScope(
      isDark: false,
      toggle: () {},
      child: MaterialApp(theme: AppTheme.light, home: w),
    ));
    await tester.pump();
  }

  test('화면 폭은 Layout 토큰으로만 정한다', () {
    // 히어로 두 줄은 글줄 길이를 정하는 값이라 화면 폭이 아니다.
    const prose = {'lib/pages/home/hero_section.dart'};
    final bad = <String>[];
    var tokens = 0;
    for (final f in Directory('lib/pages').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final path = f.path.replaceAll(r'\', '/');
      final s = f.readAsStringSync();
      tokens += 'maxWidth: Layout.'.allMatches(s).length;
      if (!prose.contains(path) && RegExp(r'maxWidth: \d').hasMatch(s)) {
        bad.add(path);
      }
    }
    expect(tokens, greaterThan(8), reason: '대조군');
    expect(bad, isEmpty);
  });

  testWidgets('오디오 허브 카드는 넓은 화면에서 전폭으로 늘어나지 않는다', (tester) async {
    await pump(tester, const AudioHubPage());
    expect(find.byType(AudioCertCard), findsWidgets, reason: '대조군');
    expect(tester.getSize(find.byType(AudioCertCard).first).width,
        lessThanOrEqualTo(Layout.exam));
  });

  testWidgets('의견 보내기 본문도 같은 폭이고 화면 가운데에 있다', (tester) async {
    await pump(tester, const FeedbackPage(service: null));
    final box = tester.getRect(find.byKey(const Key('page-body')));
    expect(box.width, Layout.exam);
    expect(box.center.dx, closeTo(720, 1));
  });

  for (final f in const [
    'audio_hub_page',
    'cert_audio_page',
    'notices_page',
    'feedback_page',
  ]) {
    test('$f — 폭 토큰과 글래스 헤더를 쓴다', () {
      final s = File('lib/pages/$f.dart').readAsStringSync();
      expect(s, contains('maxWidth: Layout.'));
      expect(s, contains('extendBodyBehindAppBar: true'));
      expect(s, contains('headerScrollInset('),
          reason: '본문을 헤더 밑으로 보내면 첫 줄이 가려진다');
    });
  }

  testWidgets('첫 내용이 헤더에 가려지지 않는다', (tester) async {
    await pump(tester, const AudioHubPage());
    expect(tester.getTopLeft(find.byType(AudioCertCard).first).dy,
        greaterThanOrEqualTo(AppHeaderShell.height));
  });

  for (final (name, make) in <(String, Widget Function(LecturePlaylist))>[
    ('자격증 오디오', (p) => LectureTransportBar(playlist: p)),
    ('학습문서', (p) => StudyAudioPlayer(playlist: p)),
  ]) {
    testWidgets('$name 재생 막대의 내용은 읽기 폭 안에 있다', (tester) async {
      final p = LecturePlaylist(controller: AudioController(backend: _Silent()));
      await pump(tester, Scaffold(bottomNavigationBar: make(p)));
      final inner = tester.getRect(find.byKey(const Key('audio-bar-body')));
      expect(inner.width, lessThanOrEqualTo(Layout.measure));
      expect(inner.center.dx, closeTo(720, 1));
    });
  }

  testWidgets('빈 상태 설명은 두 어절마다 끊기지 않는다', (tester) async {
    await pump(
        tester,
        const Scaffold(
            body: Center(
                child: EmptyView(title: '제목', description: '설명 ' '가나다라마바사아자차카타파하'))));
    expect(tester.getSize(find.textContaining('가나다라')).width, greaterThan(240));
  });
}

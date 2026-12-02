// 연습을 마친 뒤의 갈 곳과 오디오 버튼 — 2026-11-30 리뷰 AG-13·AG-16.
import 'package:aws_docs/app_router.dart';
import 'package:aws_docs/content/quiz_widgets.dart';
import 'package:aws_docs/data/audio_controller.dart';
import 'package:aws_docs/data/content_index.dart';
import 'package:aws_docs/data/lecture_playlist.dart';
import 'package:aws_docs/pages/quiz_page.dart';
import 'package:aws_docs/theme/app_theme.dart';
import 'package:aws_docs/theme/theme_scope.dart';
import 'package:aws_docs/widgets/lecture_transport_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Future<void> _settle(WidgetTester tester, [int n = 20]) async {
  for (var i = 0; i < n; i++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 50));
  }
}

const _quiz = '/cert/CLF-C02/study/clf-t1-1/quiz';

Future<GoRouter> _finish(WidgetTester tester) async {
  tester.view.physicalSize = const Size(500, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = createRouter(initialLocation: _quiz);
  await tester.pumpWidget(ThemeScope(
      isDark: false,
      toggle: () {},
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router)));
  await _settle(tester);
  for (var k = 0; k < 5; k++) {
    await tester.tap(find.byType(OptionTile).first);
    await tester.pump();
    await tester.tap(find.text('확인'));
    await tester.pump();
    await tester.tap(find.text(k < 4 ? '다음' : '결과 보기'));
    await tester.pump();
  }
  expect(find.byType(ResultsView), findsOneWidget, reason: '대조군: 결과에 왔다');
  return router;
}

void main() {
  setUp(rootBundle.clear);

  testWidgets('다시 풀기 — 새 문항으로 처음부터 시작한다', (tester) async {
    await _finish(tester);
    await tester.tap(find.text('다시 풀기'));
    await _settle(tester);
    expect(find.byType(ResultsView), findsNothing);
    expect(find.text('문항 1 / 5'), findsOneWidget);
    expect(
        tester
            .widgetList<OptionTile>(find.byType(OptionTile))
            .where((o) => o.selected),
        isEmpty);
  });

  testWidgets('학습문서로 — 그 Task 의 문서로 간다', (tester) async {
    final router = await _finish(tester);
    await tester.tap(find.text('학습문서로'));
    await tester.pump();
    expect(router.routerDelegate.currentConfiguration.uri.path,
        '/cert/CLF-C02/study/clf-t1-1');
  });

  testWidgets('대조군: 콜백이 없는 러너(오답 복습)에는 버튼이 없다', (tester) async {
    await _finish(tester);
    final v = tester.widget<QuizView>(find.byType(QuizView));
    await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
            body: QuizView(
                key: UniqueKey(),
                bank: v.bank,
                certId: 'CLF-C02',
                mode: 'review'))));
    for (var k = 0; k < 5; k++) {
      await tester.tap(find.byType(OptionTile).first);
      await tester.pump();
      await tester.tap(find.text('확인'));
      await tester.pump();
      await tester.tap(find.text(k < 4 ? '다음' : '결과 보기'));
      await tester.pump();
    }
    expect(find.byType(ResultsView), findsOneWidget);
    expect(find.text('다시 풀기'), findsNothing);
    expect(find.text('학습문서로'), findsNothing);
  });

  group('오디오 바', () {
    testWidgets('이전·다음은 skip, 처음·끝은 page 아이콘이다', (tester) async {
      await _pumpBar(tester);
      for (final (label, icon) in [
        ('처음 강의', Icons.first_page),
        ('이전 강의', Icons.skip_previous),
        ('다음 강의', Icons.skip_next),
        ('마지막 강의', Icons.last_page),
      ]) {
        expect(
            find.descendant(
                of: find.byTooltip(label), matching: find.byIcon(icon)),
            findsOneWidget,
            reason: label);
      }
    });

    testWidgets('현재 강의 제목은 두 줄까지 보인다', (tester) async {
      await _pumpBar(tester);
      expect(tester.widget<Text>(find.text('강의 제목')).maxLines, 2);
    });
  });
}

Future<void> _pumpBar(WidgetTester tester) async {
  final pl = LecturePlaylist(controller: AudioController(backend: _Fake()));
  pl.setQueue('CLF-C02', const [
    ContentEntry(
        certCode: 'CLF-C02',
        taskId: 'clf-t1-1',
        title: '강의 제목',
        domain: 1,
        mdAsset: 'a',
        questionsAsset: 'b',
        questionCount: 0,
        audioApproved: true)
  ], startIndex: 0);
  await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(bottomNavigationBar: LectureTransportBar(playlist: pl))));
}

class _Fake implements AudioBackend {
  @override
  Stream<AudioEvent> get events => const Stream.empty();
  @override
  void setSrc(String s) {}
  @override
  Future<void> play() async {}
  @override
  void pause() {}
  @override
  void dispose() {}
  @override
  void seek(double seconds) {}
  @override
  Stream<Duration> get positionStream => const Stream.empty();
  @override
  Duration? get duration => null;
}

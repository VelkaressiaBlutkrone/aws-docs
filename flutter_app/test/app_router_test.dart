import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:aws_docs/app_router.dart';
import 'package:aws_docs/pages/cert_detail_page.dart';
import 'package:aws_docs/pages/home_page.dart';
import 'package:aws_docs/theme/app_theme.dart';
import 'package:aws_docs/theme/theme_scope.dart';

// 라우터 위젯 호스트. 일부 페이지가 Theme 토큰(context.c)을 요구하므로 테마 주입.
Widget _app(String location) {
  final router = createRouter(initialLocation: location);
  return ThemeScope(
    isDark: false,
    toggle: () {},
    child: MaterialApp.router(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
    ),
  );
}

// 참고(의도된 범위): CertDetailPage/StudyDocPage/QuizPage/ExamPage는 body를
// SelectionArea로 감싸고 비동기(rootBundle) 로딩 스피너를 띄운다. 위젯 테스트에서
// 이들을 렌더하면 SelectionArea가 레이아웃 완료 전에 selectable을 화면순 정렬하다
// 'RenderBox was not laid out' assert가 발생한다(테스트 환경 한정 결함, 실제 앱은 정상).
// 따라서 라우터 테스트는 안전하게 렌더되는 경로(HomePage·에러 페이지)와 redirect
// 동작만 검증한다. 유효 딥링크의 엔티티 해석은 cert_lookup_test가, 실제 페이지 렌더는
// 수동 검증(계획 Task 8)이 커버한다.
void main() {
  // 2026-11-30: 루트의 형제 라우트라 주소로 바로 열면 뒤로가기가 없는 막다른
  // 화면이었다. `/` 의 하위로 두면 주소만으로도 홈이 스택에 깔린다.
  for (final location in const ['/notices', '/feedback']) {
    testWidgets('$location 를 주소로 바로 열어도 뒤로가기로 홈에 간다', (tester) async {
      await tester.pumpWidget(_app(location));
      await tester.pumpAndSettle();
      expect(find.byTooltip('뒤로'), findsOneWidget);
      await tester.tap(find.byTooltip('뒤로'));
      await tester.pumpAndSettle();
      expect(find.byType(HomePage), findsOneWidget);
    });
  }

  test('오디오 허브도 홈의 하위 라우트다(플래그가 꺼진 환경이라 구조로 본다)', () {
    final home = createRouter().configuration.routes.whereType<GoRoute>().single;
    expect(home.path, '/');
    expect(home.routes.whereType<GoRoute>().map((r) => r.path),
        containsAll(['cert/:code', 'notices', 'feedback', 'audio']));
  });

  test('오디오 화면 사이의 이동은 돌아올 곳을 남긴다', () {
    for (final f in const ['audio_hub_page', 'cert_audio_page']) {
      final s = File('lib/pages/$f.dart').readAsStringSync();
      expect(s, contains('context.push('), reason: f);
      expect(s, isNot(contains('context.go(')), reason: f);
    }
  });

  testWidgets('"/" → HomePage 렌더', (tester) async {
    await tester.pumpWidget(_app('/'));
    await tester.pump();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('잘못된 cert 코드 → "/"로 redirect (HomePage, CertDetail 미생성)',
      (tester) async {
    await tester.pumpWidget(_app('/cert/NOPE'));
    await tester.pump();
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(CertDetailPage), findsNothing);
  });

  testWidgets('잘못된 cert review 경로 → "/"로 redirect', (tester) async {
    await tester.pumpWidget(_app('/cert/NOPE/review'));
    await tester.pump();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('잘못된 cert report 경로 → "/"로 redirect', (tester) async {
    await tester.pumpWidget(_app('/cert/NOPE/report'));
    await tester.pump();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('잘못된 cert weak 모의고사 경로 → "/"로 redirect', (tester) async {
    await tester.pumpWidget(_app('/cert/NOPE/exam/weak'));
    await tester.pump();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('잘못된 cert plan 경로 → "/"로 redirect', (tester) async {
    await tester.pumpWidget(_app('/cert/NOPE/plan'));
    await tester.pump();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('알 수 없는 경로 → 에러 페이지', (tester) async {
    await tester.pumpWidget(_app('/no/such/route'));
    await tester.pump();
    expect(find.text('페이지를 찾을 수 없습니다.'), findsOneWidget);
  });

  testWidgets('게이트 off에서 "/cert/CLF-C02/audio" → "/"로 redirect(HomePage)',
      (tester) async {
    // audioLectureEnabled는 dart-define 미지정 시 false → 안전 페이지로.
    await tester.pumpWidget(_app('/cert/CLF-C02/audio'));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('게이트 off에서 "/audio" → "/"로 redirect(HomePage)', (tester) async {
    // audioLectureEnabled=false → audioHubRedirect → "/" → HomePage.
    await tester.pumpWidget(_app('/audio'));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });
}

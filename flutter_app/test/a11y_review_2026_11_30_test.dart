// 접근성 묶음 가드 (2026-11-30 UI/UX 리뷰 AG-16·AG-17·AG-28·CL-01).
import 'dart:io';
import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aws_docs/content/prescription_hub.dart';
import 'package:aws_docs/content/quiz_widgets.dart';
import 'package:aws_docs/data/cert_lookup.dart';
import 'package:aws_docs/data/plan_progress_store.dart';
import 'package:aws_docs/models/study_plan.dart';
import 'package:aws_docs/pages/plan/plan_agenda.dart';
import 'package:aws_docs/pages/plan/plan_create_form.dart';
import 'package:aws_docs/pages/plan/plan_list_view.dart';
import 'package:aws_docs/theme/app_theme.dart';
import 'package:aws_docs/theme/theme_scope.dart';
import 'package:aws_docs/widgets/app_icon.dart';
import 'package:aws_docs/widgets/focus_ring.dart';
import 'package:aws_docs/widgets/touch_target.dart';

import 'contrast_scan.dart';

Widget _wrap(Widget child, {bool dark = false}) => ThemeScope(
      isDark: dark,
      toggle: () {},
      child: MaterialApp(
        theme: dark ? AppTheme.dark : AppTheme.light,
        home: Scaffold(body: child),
      ),
    );

const _item = PlanItem(
    id: 'i1',
    dateIso: '2026-11-30',
    type: PlanItemType.doc,
    phase: PlanPhase.learn,
    refId: 'clf-t1-1');

const _plan = StudyPlan(
  id: 'p1',
  label: 'SAA 집중',
  certCode: 'CLF-C02',
  startIso: '2026-11-30',
  endIso: '2026-12-14',
  mode: PlanMode.examDate,
  createdIso: '2026-11-30',
  items: [_item],
);

/// 파일에서 [marker] 앞쪽 [window]자 안에 [wrapper]가 감싸고 있는지 본다.
bool _wrappedBy(String src, String marker, String wrapper, int window) {
  final i = src.indexOf(marker);
  expect(i, greaterThan(0), reason: '대조군: $marker 를 찾았다');
  return src.substring(i - window < 0 ? 0 : i - window, i).contains(wrapper);
}

void main() {
  group('채점 표시 — 색에만 기대지 않는다', () {
    Future<void> pump(WidgetTester tester, OptState s) =>
        tester.pumpWidget(_wrap(OptionTile(
            text: '보기', selected: false, state: s, onTap: null)));

    testWidgets('정답·오답은 서로 다른 아이콘을 그린다', (tester) async {
      await pump(tester, OptState.correct);
      expect(tester.widget<AppIcon>(find.byType(AppIcon)).data,
          AppIcons.markCorrect);
      await pump(tester, OptState.wrong);
      expect(
          tester.widget<AppIcon>(find.byType(AppIcon)).data, AppIcons.markWrong);
    });

    testWidgets('채점 전에는 아이콘이 없다', (tester) async {
      await pump(tester, OptState.idle);
      expect(find.byType(AppIcon), findsNothing);
    });

    testWidgets('스크린리더 라벨은 그대로다', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, OptState.wrong);
      expect(tester.getSemantics(find.text('보기')).label, '보기, 오답');
      handle.dispose();
    });

    test('아이콘 경로가 넘겨받은 SVG 원본과 같다', () {
      for (final (name, data) in [
        ('mark-correct', AppIcons.markCorrect),
        ('mark-wrong', AppIcons.markWrong),
      ]) {
        final svg = File('../docs/designs/icons-2026-11-30/$name.svg')
            .readAsStringSync();
        final paths = RegExp(r' d="([^"]+)"')
            .allMatches(svg)
            .map((m) => m.group(1))
            .toList();
        expect(paths, isNotEmpty, reason: '대조군: $name 을 읽었다');
        expect(data, paths, reason: name);
      }
    });

    test('넘겨받은 SVG 8종을 모두 해석할 수 있고 24 상자 안에 그려진다', () {
      final files = Directory('../docs/designs/icons-2026-11-30')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.svg'))
          .toList();
      expect(files, hasLength(8));
      for (final f in files) {
        for (final m
            in RegExp(r' d="([^"]+)"').allMatches(f.readAsStringSync())) {
          final b = parseIconPath(m.group(1)!).getBounds();
          expect(b.isEmpty && b.width + b.height == 0, isFalse, reason: f.path);
          expect(const Rect.fromLTRB(0, 0, 24, 24).expandToInclude(b),
              const Rect.fromLTRB(0, 0, 24, 24),
              reason: f.path);
        }
      }
    });

    test('모르는 명령은 조용히 넘기지 않는다', () {
      expect(() => parseIconPath('M 1 1 c 1 1 2 2 3 3'), throwsFormatException);
    });
  });

  group('대비 — surface2 위의 글자', () {
    testWidgets('월 보기의 오늘·시험 셀은 accent 글자를 쓰지 않는다', (tester) async {
      tester.view.physicalSize = const Size(900, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_wrap(PlanAgenda(
        cert: certByCode('CLF-C02')!,
        plan: _plan,
        today: '2026-11-30',
        onEdit: () {},
        onChanged: (_) {},
        backend: MemoryBackend(),
      )));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('월 보기'));
      await tester.pumpAndSettle();
      expect(find.textContaining('·시험'), findsWidgets, reason: '대조군');
      expect(accentOnSurface2(tester), isEmpty);
    });

    testWidgets('일정 미리보기 경고는 warningText 다(다크 wrong 은 4.40)', (tester) async {
      tester.view.physicalSize = const Size(900, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_wrap(
          PlanCreateForm(
              cert: certByCode('SAA-C03')!,
              today: '2026-11-30',
              onSaved: (_) {}),
          dark: true));
      await tester.pumpAndSettle();
      final warn = tester.widget<RichText>(find.descendant(
          of: find.textContaining('⚠'), matching: find.byType(RichText)));
      expect(warn.text.style?.color, AppColors.dark.warningText);
    });

    test('오디오 목록의 현재 강의 제목', () {
      final s = File('lib/pages/cert_audio_page.dart').readAsStringSync();
      expect(s, contains('color: current ? c.accentStrong : c.text'));
    });
  });

  group('버튼으로 읽힌다', () {
    testWidgets('FocusTap 은 누를 수 있을 때만 버튼이다', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_wrap(Column(children: [
        FocusTap(onTap: () {}, child: const Text('열림')),
        const FocusTap(onTap: null, child: Text('잠김')),
      ])));
      expect(tester.getSemantics(find.text('열림')),
          isSemantics(isButton: true, hasTapAction: true));
      expect(tester.getSemantics(find.text('잠김')), isSemantics(isButton: false));
      handle.dispose();
    });

    testWidgets('일정 카드는 진행 막대가 아니라 버튼이다', (tester) async {
      final handle = tester.ensureSemantics();
      final b = MemoryBackend();
      await tester.pumpWidget(_wrap(PlanListView(
        plans: const [_plan],
        progress: PlanProgressStore(backend: b),
        history: const [],
        today: '2026-11-30',
        onOpen: (_) {},
        onCreate: () {},
      )));
      final node = tester.getSemantics(find.text('SAA 집중'));
      expect(node, isSemantics(isButton: true, hasTapAction: true));
      expect(node.getSemanticsData().role, isNot(SemanticsRole.progressBar),
          reason: '카드 노드가 진행 막대 역할을 떠안으면 웹에서 버튼으로 나오지 않는다');
      expect(node.label, contains('진행 0%'), reason: '진행은 글로 읽힌다');
      handle.dispose();
    });
  });

  group('탭 영역 48dp 와 포커스 링', () {
    testWidgets('처방 링크', (tester) async {
      await tester.pumpWidget(_wrap(PrescriptionHub(
          onReview: () {},
          onWeightedExam: () {},
          onReport: () {})));
      for (final label in const ['약점 집중 모의고사 →', '약점 리포트 →']) {
        final target = find.ancestor(
            of: find.text(label), matching: find.byType(TouchTarget));
        expect(target, findsOneWidget, reason: label);
        expect(tester.getSize(target).height, greaterThanOrEqualTo(Touch.min));
        expect(
            find.ancestor(
                of: find.text(label), matching: find.byType(InsetFocusRing)),
            findsOneWidget,
            reason: label);
      }
    });

    for (final (file, marker, wrapper, window) in const [
      ('lib/pages/study_doc_page.dart', "message: '이 위치부터 듣기'", 'TouchTarget(', 220),
      ('lib/pages/cert_audio_page.dart', 'onTap: onOpenDoc', 'TouchTarget(', 260),
      ('lib/pages/cert_exam_page.dart', 'onTap: () => _confirmStartFresh(d)', 'TouchTarget(', 260),
      ('lib/pages/cert_exam_page.dart', 'onTap: () => _confirmStartFresh(d)', 'FocusTap(', 120),
      ('lib/widgets/lecture_transport_bar.dart', 'message: label', 'TouchTarget(', 220),
      ('lib/widgets/lecture_transport_bar.dart', 'message: semantic', 'TouchTarget(', 220),
      ('lib/pages/report_page.dart', r".push('/cert/${widget.cert.code}/study/${s.taskId}')", 'FocusTap(', 160),
    ]) {
      test('$file — $marker 가 $wrapper 안에 있다', () {
        expect(
            _wrappedBy(File(file).readAsStringSync(), marker, wrapper, window),
            isTrue);
      });
    }
  });
}

// 테마의 모든 글자 스타일이 한글 글꼴을 쓴다 (2026-11-30 실제 빌드에서 발견).
//
// 정의하지 않은 칸은 글꼴 없이 남아 웹에서 한글이 네모로 보였다 — 자격증 상세
// 「학습 도구」의 설명이 `bodySmall` 이었다. Material 위젯이 스스로 쓰는 칸도 같다.
import 'package:aws_docs/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, TextStyle?> _slots(TextTheme t) => {
      'displayLarge': t.displayLarge,
      'displayMedium': t.displayMedium,
      'displaySmall': t.displaySmall,
      'headlineLarge': t.headlineLarge,
      'headlineMedium': t.headlineMedium,
      'headlineSmall': t.headlineSmall,
      'titleLarge': t.titleLarge,
      'titleMedium': t.titleMedium,
      'titleSmall': t.titleSmall,
      'bodyLarge': t.bodyLarge,
      'bodyMedium': t.bodyMedium,
      'bodySmall': t.bodySmall,
      'labelLarge': t.labelLarge,
      'labelMedium': t.labelMedium,
      'labelSmall': t.labelSmall,
    };

void main() {
  for (final (name, theme) in [
    ('라이트', AppTheme.light),
    ('다크', AppTheme.dark)
  ]) {
    testWidgets('$name — 화면이 받는 15칸 모두 Pretendard', (tester) async {
      late TextTheme got;
      await tester.pumpWidget(MaterialApp(
        theme: theme,
        home: Builder(builder: (context) {
          got = Theme.of(context).textTheme;
          return const SizedBox();
        }),
      ));
      final slots = _slots(got);
      expect(slots, hasLength(15));
      expect(
          [
            for (final e in slots.entries)
              if (e.value?.fontFamily != 'Pretendard') e.key
          ],
          isEmpty);
    });

    test('$name — bodySmall 은 읽을 수 있는 색과 가변 굵기를 갖는다', () {
      final s = theme.textTheme.bodySmall!;
      final c = theme.extension<AppColors>()!;
      expect(s.color, c.textMuted);
      expect(s.fontVariations, Wght.w400);
      expect(theme.textTheme.titleLarge!.fontSize, 20, reason: '대조군: 기존 칸은 그대로');
    });
  }
}

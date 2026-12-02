import 'package:flutter/material.dart' hide Text;

import '../theme/app_theme.dart';
import '../widgets/text.dart';

/// 문항 글의 한 조각.
typedef QuestionSpan = ({String text, bool code});

final _code = RegExp(r'`([^`]+)`');

/// 문항 글을 백틱 기준으로 가른다. 문항은 평문 규율이라 굵게·링크는 해석하지 않고,
/// 짝이 없는 백틱은 글자로 둔다.
List<QuestionSpan> questionSpans(String text) {
  final out = <QuestionSpan>[];
  var last = 0;
  for (final m in _code.allMatches(text)) {
    if (m.start > last) {
      out.add((text: text.substring(last, m.start), code: false));
    }
    out.add((text: m.group(1)!, code: true));
    last = m.end;
  }
  if (last < text.length || out.isEmpty) {
    out.add((text: text.substring(last), code: false));
  }
  return out;
}

/// 화면 낭독 라벨용 — 코드 표시를 뺀 글.
String stripInlineCode(String text) =>
    questionSpans(text).map((s) => s.text).join();

/// 백틱 조각만 코드 글꼴로 바꾼 조각들. 나머지 스타일은 물려받는다.
List<InlineSpan> inlineCodeSpans(String text) => [
      for (final s in questionSpans(text))
        TextSpan(
          text: s.text,
          style: s.code
              ? const TextStyle(
                  fontFamily: AppTheme.monoFamily,
                  // 코드 안의 한글(「aws/서비스」)은 본문 글꼴로 그린다.
                  fontFamilyFallback: [AppTheme.sansFamily],
                )
              : null,
        ),
    ];

/// 문항의 지문·보기·해설 — 백틱 조각을 코드 글꼴로 그린다.
///
/// 색·크기·굵기는 물려받는다. 보기·오답 근거는 채점 색 배경 위에 있어 학습문서처럼
/// 코드에 액센트 색을 주면 대비가 깨질 수 있다.
class QuestionText extends StatelessWidget {
  const QuestionText(this.text, {super.key, this.style});
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (!_code.hasMatch(text)) return Text(text, style: style);
    return Text.rich(
      TextSpan(children: inlineCodeSpans(text)),
      style: style,
      semanticsLabel: stripInlineCode(text),
    );
  }
}

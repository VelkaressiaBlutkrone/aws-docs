import 'package:flutter/material.dart' hide Text;

/// 앱 고유 아이콘의 경로(24×24, 선 1.75). 원본은
/// `docs/designs/icons-2026-11-30/*.svg` 이고 가드가 글자 단위로 대조한다.
abstract final class AppIcons {
  static const markCorrect = [
    'M 12 3 A 9 9 0 0 1 12 21 A 9 9 0 0 1 12 3 Z',
    'M 8.25 12.25 L 10.75 14.75 L 16 9.5',
  ];
  static const markWrong = [
    'M 12 3 A 9 9 0 0 1 12 21 A 9 9 0 0 1 12 3 Z',
    'M 8.75 8.75 L 15.25 15.25',
    'M 15.25 8.75 L 8.75 15.25',
  ];
}

/// SVG path 의 절대 명령 일부(M L H V A Z)만 읽는다 — 아이콘 규격이 그것만 허용한다.
/// 그 밖의 명령은 조용히 빠뜨리지 않고 던진다.
@visibleForTesting
Path parseIconPath(String d) {
  final tokens = d.trim().split(RegExp(r'[\s,]+'));
  final path = Path();
  var i = 0;
  var cmd = '';
  var x = 0.0, y = 0.0;
  var sx = 0.0, sy = 0.0;
  double n() => double.parse(tokens[i++]);
  while (i < tokens.length) {
    if (RegExp(r'^[A-Za-z]$').hasMatch(tokens[i])) cmd = tokens[i++];
    switch (cmd) {
      case 'M':
        path.moveTo(sx = x = n(), sy = y = n());
        cmd = 'L'; // 이어지는 좌표쌍은 직선이다
      case 'L':
        path.lineTo(x = n(), y = n());
      case 'H':
        path.lineTo(x = n(), y);
      case 'V':
        path.lineTo(x, y = n());
      case 'A':
        final rx = n(), ry = n(), rot = n(), large = n(), sweep = n();
        x = n();
        y = n();
        path.arcToPoint(Offset(x, y),
            radius: Radius.elliptical(rx, ry),
            rotation: rot,
            largeArc: large == 1,
            clockwise: sweep == 1);
      case 'Z':
        path.close();
        x = sx;
        y = sy;
        cmd = '';
      default:
        throw FormatException('지원하지 않는 경로 명령: $cmd', d);
    }
  }
  return path;
}

/// [AppIcons]의 아이콘을 그린다. 장식이라 의미는 부모의 글·라벨이 전한다.
/// ⚠️ 18px 에서는 조밀해 24 미만으로 쓰지 않는다.
class AppIcon extends StatelessWidget {
  const AppIcon(this.data, {super.key, required this.color, this.size = 24});

  final List<String> data;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
      size: Size.square(size), painter: _AppIconPainter(data, color));
}

class _AppIconPainter extends CustomPainter {
  const _AppIconPainter(this.data, this.color);

  final List<String> data;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.75
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final d in data) {
      canvas.drawPath(parseIconPath(d), paint);
    }
  }

  @override
  bool shouldRepaint(_AppIconPainter old) =>
      old.data != data || old.color != color;
}

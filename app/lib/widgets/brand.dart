import 'package:flutter/material.dart';

/// 品牌图形：方向 C Monogram —— 一笔写成的发丝 S 曲线，端点圆点收尾。
/// 矢量路径直接绘制，颜色随主题切换，避免引入 SVG 解析依赖。
class StyleTraceMark extends StatelessWidget {
  const StyleTraceMark({super.key, this.size = 48, this.dark = false});

  final double size;
  final bool dark;

  static const Color ink = Color(0xFF101418);
  static const Color fog = Color(0xFFF4F1EB);
  static const Color traceGreen = Color(0xFF1F7A5C);
  static const Color softGreen = Color(0xFFD7EAE1);

  @override
  Widget build(BuildContext context) {
    // S 曲线永远画在深色（Ink）底上；浅色模式下也是深瓦片浅曲线。
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MarkPainter(
          stroke: fog,
          dot: dark ? softGreen : traceGreen,
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({required this.stroke, required this.dot});

  final Color stroke;
  final Color dot;

  @override
  void paint(Canvas canvas, Size size) {
    // 以 96x96 设计稿为基准等比缩放。
    final double s = size.width / 96;
    final Paint tile = Paint()..color = StyleTraceMark.ink;
    final RRect tileRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(24 * s),
    );

    // 一笔 S：M66.5 30.5 → 三段三次贝塞尔 → 30 64
    final Path path = Path()
      ..moveTo(66.5 * s, 30.5 * s)
      ..cubicTo(63 * s, 24.5 * s, 55.5 * s, 21.5 * s, 47.5 * s, 22.5 * s)
      ..cubicTo(38 * s, 23.7 * s, 31.5 * s, 29.5 * s, 32 * s, 37 * s)
      ..cubicTo(32.5 * s, 44.5 * s, 39.5 * s, 47.5 * s, 48 * s, 49.5 * s)
      ..cubicTo(56.5 * s, 51.5 * s, 64 * s, 54.5 * s, 64.5 * s, 62 * s)
      ..cubicTo(65 * s, 69.5 * s, 57.5 * s, 74.5 * s, 48 * s, 74.5 * s)
      ..cubicTo(39.5 * s, 74.5 * s, 32.5 * s, 70.5 * s, 30 * s, 64 * s);

    final Paint pen = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9 * s
      ..strokeCap = StrokeCap.round;

    canvas.drawRRect(tileRect, tile);
    canvas.drawPath(path, pen);
    canvas.drawCircle(Offset(30 * s, 64 * s), 6.5 * s, Paint()..color = dot);
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) =>
      oldDelegate.stroke != stroke || oldDelegate.dot != dot;
}

/// 横版品牌标：图形 + 「型迹」 + STYLETRACE，用于启动页与设置页品牌位。
class StyleTraceLogoRow extends StatelessWidget {
  const StyleTraceLogoRow({
    super.key,
    this.markSize = 56,
    this.dark = false,
    this.showSlogan = false,
  });

  final double markSize;
  final bool dark;
  final bool showSlogan;

  @override
  Widget build(BuildContext context) {
    final Color primary = dark ? StyleTraceMark.fog : StyleTraceMark.ink;
    final Color secondary =
        dark ? const Color(0xFFA9B4B1) : const Color(0xFF58625F);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        StyleTraceMark(size: markSize, dark: dark),
        const SizedBox(height: 18),
        Text(
          '型迹',
          style: TextStyle(
            fontSize: markSize * .5,
            height: 1.1,
            fontWeight: FontWeight.w600,
            letterSpacing: markSize * .1,
            color: primary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'STYLETRACE',
          style: TextStyle(
            fontSize: markSize * .22,
            height: 1,
            fontWeight: FontWeight.w500,
            letterSpacing: markSize * .16,
            color: secondary,
          ),
        ),
        if (showSlogan) ...<Widget>[
          const SizedBox(height: 12),
          Text(
            '找到发型，留下轨迹',
            style: TextStyle(
              fontSize: markSize * .24,
              height: 1,
              letterSpacing: 2,
              color: secondary,
            ),
          ),
        ],
      ],
    );
  }
}

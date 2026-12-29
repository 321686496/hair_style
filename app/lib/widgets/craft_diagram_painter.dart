import 'dart:math' as math;
import 'dart:ui' show PathMetric, PathMetrics;

import 'package:flutter/material.dart';

import '../craft_guides.dart';
import 'craft_diagram.dart';

const Color _skin = Color(0xFFF0C3A0);
const Color _skinDark = Color(0xFFD9A47E);
const Color _hair = Color(0xFF232B3B);
const Color _hairLight = Color(0xFF3D4A63);

/// 11 类步骤图解全部由矢量绘制，编号与图例使用同一份 spec。
class CraftDiagramPainter extends CustomPainter {
  CraftDiagramPainter({
    required this.kind,
    required this.guideId,
    required this.stepTitle,
    required this.spec,
  });

  final CraftDiagram kind;
  final String guideId;
  final String stepTitle;
  final CraftDiagramSpec spec;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 360, size.height / 220);
    _paintBg(canvas);
    switch (kind) {
      case CraftDiagram.assessment:
        _paintAssessment(canvas);
        break;
      case CraftDiagram.moisture:
        _paintMoisture(canvas);
        break;
      case CraftDiagram.part:
        _paintPart(canvas);
        break;
      case CraftDiagram.airflow:
        _paintAirflow(canvas);
        break;
      case CraftDiagram.direction:
        _paintDirection(canvas);
        break;
      case CraftDiagram.product:
        _paintProduct(canvas);
        break;
      case CraftDiagram.texture:
        _paintTexture(canvas);
        break;
      case CraftDiagram.curl:
        _paintCurl(canvas);
        break;
      case CraftDiagram.spray:
        _paintSpray(canvas);
        break;
      case CraftDiagram.inspect:
        _paintInspect(canvas);
        break;
      case CraftDiagram.pin:
        _paintPin(canvas);
        break;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(CraftDiagramPainter oldDelegate) {
    return oldDelegate.kind != kind ||
        oldDelegate.guideId != guideId ||
        oldDelegate.stepTitle != stepTitle;
  }

  // ---------------------------------------------------------------- 基础绘制

  void _paintBg(Canvas canvas) {
    const Rect r = Rect.fromLTWH(0, 0, 360, 220);
    canvas.drawRect(
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF0E1626), Color(0xFF1A2740)],
        ).createShader(r),
    );
    canvas.drawCircle(
      const Offset(170, 104),
      126,
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[Color(0x332E7DFF), Color(0x002E7DFF)],
        ).createShader(
          Rect.fromCircle(center: const Offset(170, 104), radius: 126),
        ),
    );
    final Paint dot = Paint()..color = const Color(0x14FFFFFF);
    for (double x = 18; x < 360; x += 24) {
      for (double y = 14; y < 220; y += 24) {
        canvas.drawCircle(Offset(x, y), 1, dot);
      }
    }
  }

  TextPainter _tp(
    String text, {
    double size = 9.5,
    Color color = Colors.white,
    FontWeight weight = FontWeight.w600,
    double height = 1.15,
  }) {
    return TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size,
          color: color,
          fontWeight: weight,
          height: height,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  void _tag(
    Canvas canvas,
    String text,
    Offset center, {
    Color color = Colors.white,
    bool filled = false,
  }) {
    final TextPainter p = _tp(
      text,
      size: 8.5,
      color: filled ? const Color(0xFF0E1626) : color,
      weight: FontWeight.w800,
    );
    final RRect rr = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center,
        width: p.width + 12,
        height: p.height + 7,
      ),
      const Radius.circular(999),
    );
    canvas.drawRRect(
      rr,
      Paint()..color = filled ? color : const Color(0xCC0B1220),
    );
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = filled ? color : color.withOpacity(.65),
    );
    p.paint(canvas, center - Offset(p.width / 2, p.height / 2));
  }

  void _badge(Canvas canvas, int n, Offset o, Color color) {
    canvas.drawCircle(o, 12, Paint()..color = Colors.black.withOpacity(.35));
    canvas.drawCircle(o, 10, Paint()..color = color);
    canvas.drawCircle(
      o,
      10,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white.withOpacity(.92),
    );
    final TextPainter p = _tp(
      '$n',
      size: 11.5,
      color: Colors.white,
      weight: FontWeight.w900,
    );
    p.paint(canvas, o - Offset(p.width / 2, p.height / 2));
  }

  void _line(
    Canvas canvas,
    Offset a,
    Offset b,
    Color color, {
    double width = 1.6,
    bool dashed = false,
    double dash = 5,
    double gap = 4,
    double opacity = 1,
  }) {
    final Paint paint = Paint()
      ..color = color.withOpacity(opacity)
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    if (!dashed) {
      canvas.drawLine(a, b, paint);
      return;
    }
    final double total = (b - a).distance;
    if (total <= 0) return;
    final Offset dir = (b - a) / total;
    double pos = 0;
    while (pos < total) {
      final double end = math.min(pos + dash, total);
      canvas.drawLine(a + dir * pos, a + dir * end, paint);
      pos = end + gap;
    }
  }

  void _arrowHead(Canvas canvas, Offset tip, double angle, Color color,
      {double size = 7}) {
    final Path p = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(
        tip.dx - size * math.cos(angle - .45),
        tip.dy - size * math.sin(angle - .45),
      )
      ..lineTo(
        tip.dx - size * math.cos(angle + .45),
        tip.dy - size * math.sin(angle + .45),
      )
      ..close();
    canvas.drawPath(p, Paint()..color = color);
  }

  void _arrow(
    Canvas canvas,
    Offset a,
    Offset b,
    Color color, {
    double width = 2.2,
    double curve = 0,
    bool dashed = false,
    double opacity = 1,
  }) {
    final Paint paint = Paint()
      ..color = color.withOpacity(opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    if (curve == 0) {
      _line(canvas, a, b, color,
          width: width, dashed: dashed, opacity: opacity);
      _arrowHead(canvas, b, math.atan2(b.dy - a.dy, b.dx - a.dx), color,
          size: 6 + width);
      return;
    }
    final Offset mid = (a + b) / 2;
    final Offset diff = b - a;
    final Offset normal = Offset(-diff.dy, diff.dx) / (diff.distance == 0 ? 1 : diff.distance);
    final Offset ctrl = mid + normal * curve;
    final Path path = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(ctrl.dx, ctrl.dy, b.dx, b.dy);
    if (dashed) {
      final PathMetrics metrics = path.computeMetrics();
      for (final PathMetric metric in metrics) {
        double d = 0;
        while (d < metric.length) {
          final double next = math.min(d + 6, metric.length);
          canvas.drawPath(metric.extractPath(d, next), paint);
          d = next + 4;
        }
      }
    } else {
      canvas.drawPath(path, paint);
    }
    _arrowHead(
      canvas,
      b,
      math.atan2(b.dy - ctrl.dy, b.dx - ctrl.dx),
      color,
      size: 6 + width,
    );
  }

  Path _circlePath(Offset c, double r) {
    return Path()..addOval(Rect.fromCircle(center: c, radius: r));
  }

  // ---------------------------------------------------------------- 人物轮廓

  void _frontHead(Canvas canvas, Offset c, double s, {Color hair = _hair}) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(s, s);
    // 肩颈
    final Path shoulders = Path()
      ..moveTo(-66, 98)
      ..quadraticBezierTo(-60, 64, -24, 54)
      ..lineTo(24, 54)
      ..quadraticBezierTo(60, 64, 66, 98)
      ..close();
    canvas.drawPath(shoulders, Paint()..color = const Color(0xFF33425A));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-15, 36, 30, 30),
        const Radius.circular(10),
      ),
      Paint()..color = _skinDark,
    );
    // 耳朵
    canvas.drawCircle(const Offset(-38, 4), 11, Paint()..color = _skinDark);
    canvas.drawCircle(const Offset(38, 4), 11, Paint()..color = _skinDark);
    // 脸
    final RRect face = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-39, -50, 78, 96),
      const Radius.circular(37),
    );
    canvas.drawRRect(face, Paint()..color = _skin);
    // 眉毛、眼睛、鼻、唇
    final Paint line = Paint()
      ..color = const Color(0xFF5B4636)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-23, -9), const Offset(-12, -12), line);
    canvas.drawLine(const Offset(12, -12), const Offset(23, -9), line);
    canvas.drawCircle(const Offset(-17, 0), 2.2, Paint()..color = const Color(0xFF2B2E38));
    canvas.drawCircle(const Offset(17, 0), 2.2, Paint()..color = const Color(0xFF2B2E38));
    canvas.drawLine(const Offset(0, 2), const Offset(-2, 13), line);
    final Path mouth = Path()
      ..moveTo(-8, 24)
      ..quadraticBezierTo(0, 28, 8, 24);
    canvas.drawPath(
      mouth,
      Paint()
        ..color = const Color(0xFFB56A5E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round,
    );
    // 头发
    final Path cap = Path()
      ..moveTo(-44, 2)
      ..quadraticBezierTo(-50, -34, -26, -54)
      ..quadraticBezierTo(0, -72, 26, -54)
      ..quadraticBezierTo(50, -34, 44, 2)
      ..quadraticBezierTo(36, -18, 22, -28)
      ..quadraticBezierTo(0, -40, -22, -28)
      ..quadraticBezierTo(-36, -18, -44, 2)
      ..close();
    canvas.drawPath(cap, Paint()..color = hair);
    final Paint strand = Paint()
      ..color = _hairLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    for (double x = -28; x <= 28; x += 9) {
      canvas.drawPath(
        Path()
          ..moveTo(x * .55, -58)
          ..quadraticBezierTo(x, -44, x * .82, -30),
        strand,
      );
    }
    canvas.restore();
  }

  /// 侧脸：默认朝右，[faceRight] 为 false 时镜像。
  void _sideHead(
    Canvas canvas,
    Offset c,
    double s, {
    bool faceRight = true,
    Color hair = _hair,
    double hairLen = 0,
    Color hairTip = _hairLight,
  }) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    if (!faceRight) canvas.scale(-1, 1);
    canvas.scale(s, s);
    // 颈
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-18, 30, 32, 48),
        const Radius.circular(12),
      ),
      Paint()..color = _skinDark,
    );
    // 脸轮廓
    final Path face = Path()
      ..moveTo(-24, -46)
      ..quadraticBezierTo(8, -58, 30, -34)
      ..quadraticBezierTo(39, -20, 34, -6)
      ..lineTo(43, 6)
      ..quadraticBezierTo(43, 13, 33, 14)
      ..quadraticBezierTo(36, 22, 29, 25)
      ..quadraticBezierTo(32, 33, 22, 38)
      ..quadraticBezierTo(12, 46, -4, 43)
      ..lineTo(-22, 36)
      ..quadraticBezierTo(-38, 20, -34, -8)
      ..close();
    canvas.drawPath(face, Paint()..color = _skin);
    // 耳朵
    canvas.drawCircle(const Offset(-16, 6), 10, Paint()..color = _skinDark);
    canvas.drawCircle(
      const Offset(-16, 6),
      6.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0x553B2C20),
    );
    // 眉眼
    canvas.drawLine(
      const Offset(18, -12),
      const Offset(30, -9),
      Paint()
        ..color = const Color(0xFF5B4636)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(const Offset(24, -2), 2.2, Paint()..color = const Color(0xFF2B2E38));
    // 后脑与头发
    final Path back = Path()
      ..moveTo(28, -38)
      ..quadraticBezierTo(22, -68, -6, -66)
      ..quadraticBezierTo(-46, -62, -54, -22)
      ..quadraticBezierTo(-60, 12, -48, 44)
      ..lineTo(-48, 44 + hairLen)
      ..quadraticBezierTo(-28, 50 + hairLen, -12, 40 + hairLen * .8)
      ..lineTo(-12, 34)
      ..quadraticBezierTo(-30, 18, -26, -4)
      ..quadraticBezierTo(-14, -26, 12, -30)
      ..quadraticBezierTo(24, -30, 28, -38)
      ..close();
    canvas.drawPath(back, Paint()..color = hair);
    final Paint strand = Paint()
      ..color = hairTip
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (double i = 0; i < 4; i++) {
      final double x = -30 - i * 8;
      canvas.drawPath(
        Path()
          ..moveTo(x, -42 + i * 4)
          ..quadraticBezierTo(x - 12, 0, x + 4, 36 + hairLen * .7),
        strand,
      );
    }
    canvas.restore();
  }

  /// 俯视头顶：默认鼻子朝向画面下方。
  void _topHead(Canvas canvas, Offset c, double s, {Color hair = _hair}) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(s, s);
    // 鼻子朝向
    final Path nose = Path()
      ..moveTo(-12, 52)
      ..quadraticBezierTo(0, 72, 12, 52)
      ..close();
    canvas.drawPath(nose, Paint()..color = _skin);
    canvas.drawCircle(Offset.zero, 56, Paint()..color = hair);
    canvas.drawCircle(
      Offset.zero,
      56,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withOpacity(.28),
    );
    // 发旋
    final Path spiral = Path();
    for (double t = 0; t <= math.pi * 5; t += .2) {
      final double r = 1.6 + t * 1.15;
      final Offset p = Offset(math.cos(t) * r + 4, math.sin(t) * r + 2);
      if (t == 0) {
        spiral.moveTo(p.dx, p.dy);
      } else {
        spiral.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(
      spiral,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withOpacity(.62),
    );
    // 放射发丝
    final Paint strand = Paint()
      ..color = _hairLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 12; i++) {
      final double a = i * math.pi / 6;
      canvas.drawPath(
        Path()
          ..moveTo(math.cos(a) * 18, math.sin(a) * 18)
          ..quadraticBezierTo(
            math.cos(a + .25) * 36,
            math.sin(a + .25) * 36,
            math.cos(a) * 50,
            math.sin(a) * 50,
          ),
        strand,
      );
    }
    canvas.restore();
  }

  /// 迷你头像：view 0 正面 / 1 侧面(朝左) / 2 侧面(朝右) / 3 后脑。
  void _miniHead(Canvas canvas, Offset c, double s, int view,
      {Color glow = dSky}) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(s, s);
    if (view == 3) {
      // 后脑
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-13, 22, 26, 18),
          const Radius.circular(6),
        ),
        Paint()..color = _skinDark,
      );
      canvas.drawOval(
        const Rect.fromLTWH(-29, -34, 58, 66),
        Paint()..color = _hair,
      );
      canvas.drawArc(
        const Rect.fromLTWH(-24, -30, 48, 58),
        math.pi * .15,
        math.pi * .7,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..color = glow.withOpacity(.55),
      );
      final Paint strand = Paint()
        ..color = _hairLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;
      for (double x = -16; x <= 16; x += 8) {
        canvas.drawPath(
          Path()
            ..moveTo(x * .5, -28)
            ..quadraticBezierTo(x, -4, x * .7, 26),
          strand,
        );
      }
    } else if (view == 1 || view == 2) {
      _sideHeadSmall(canvas, faceRight: view == 2, glow: glow);
    } else {
      // 正面
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-15, 24, 30, 20),
          const Radius.circular(8),
        ),
        Paint()..color = const Color(0xFF33425A),
      );
      canvas.drawOval(
        const Rect.fromLTWH(-24, -30, 48, 60),
        Paint()..color = _skin,
      );
      final Path cap = Path()
        ..moveTo(-27, -2)
        ..quadraticBezierTo(-30, -32, 0, -38)
        ..quadraticBezierTo(30, -32, 27, -2)
        ..quadraticBezierTo(18, -18, 0, -20)
        ..quadraticBezierTo(-18, -18, -27, -2)
        ..close();
      canvas.drawPath(cap, Paint()..color = _hair);
      canvas.drawCircle(const Offset(-9, -1), 1.6, Paint()..color = const Color(0xFF2B2E38));
      canvas.drawCircle(const Offset(9, -1), 1.6, Paint()..color = const Color(0xFF2B2E38));
      canvas.drawArc(
        const Rect.fromLTWH(-20, -26, 40, 46),
        0,
        math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..color = glow.withOpacity(.68),
      );
    }
    canvas.restore();
  }

  void _sideHeadSmall(Canvas canvas, {required bool faceRight, Color glow = dSky}) {
    canvas.save();
    if (!faceRight) canvas.scale(-1, 1);
    // 颈
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-10, 20, 22, 24),
        const Radius.circular(7),
      ),
      Paint()..color = _skinDark,
    );
    // 脸
    final Path face = Path()
      ..moveTo(-14, -24)
      ..quadraticBezierTo(6, -32, 20, -16)
      ..quadraticBezierTo(26, -4, 22, 4)
      ..lineTo(30, 8)
      ..quadraticBezierTo(26, 16, 18, 16)
      ..quadraticBezierTo(14, 24, 2, 24)
      ..lineTo(-12, 20)
      ..quadraticBezierTo(-22, 8, -18, -10)
      ..close();
    canvas.drawPath(face, Paint()..color = _skin);
    // 头发
    final Path hair = Path()
      ..moveTo(14, -22)
      ..quadraticBezierTo(8, -38, -8, -34)
      ..quadraticBezierTo(-28, -28, -28, 0)
      ..quadraticBezierTo(-28, 16, -22, 26)
      ..lineTo(-8, 24)
      ..quadraticBezierTo(-18, 6, -12, -8)
      ..quadraticBezierTo(-2, -20, 14, -22)
      ..close();
    canvas.drawPath(hair, Paint()..color = _hair);
    // 高亮弧（重点检查后脑圆弧）
    canvas.drawArc(
      const Rect.fromLTWH(-27, -25, 30, 44),
      math.pi * .55,
      math.pi * .85,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = glow.withOpacity(.72),
    );
    canvas.restore();
  }

  void _swirl(Canvas canvas, Offset c, {double radius = 8, Color color = dAmber}) {
    final Path spiral = Path();
    for (double t = 0; t <= math.pi * 4.5; t += .18) {
      final double r = radius * t / (math.pi * 4.5);
      final Offset p = c + Offset(math.cos(t) * r, math.sin(t) * r);
      if (t == 0) {
        spiral.moveTo(p.dx, p.dy);
      } else {
        spiral.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawCircle(c, radius + 4, Paint()..color = color.withOpacity(.16));
    canvas.drawPath(
      spiral,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  void _check(Canvas canvas, Offset c, {Color color = dMint, double r = 8}) {
    canvas.drawCircle(c, r, Paint()..color = color);
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - r * .45, c.dy)
        ..lineTo(c.dx - r * .1, c.dy + r * .35)
        ..lineTo(c.dx + r * .5, c.dy - r * .35),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white,
    );
  }

  void _cross(Canvas canvas, Offset c, {Color color = dCoral, double r = 8}) {
    canvas.drawCircle(c, r, Paint()..color = color.withOpacity(.22));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = color,
    );
    canvas.drawLine(
      c + Offset(-r * .42, -r * .42),
      c + Offset(r * .42, r * .42),
      Paint()
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    canvas.drawLine(
      c + Offset(r * .42, -r * .42),
      c + Offset(-r * .42, r * .42),
      Paint()
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  void _drop(Canvas canvas, Offset c, double s, Color color) {
    final Path p = Path()
      ..moveTo(c.dx, c.dy - 7 * s)
      ..quadraticBezierTo(c.dx + 5 * s, c.dy + 1 * s, c.dx, c.dy + 5 * s)
      ..quadraticBezierTo(c.dx - 5 * s, c.dy + 1 * s, c.dx, c.dy - 7 * s)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
  }

  // ---------------------------------------------------------------- 01 评估

  void _paintAssessment(Canvas canvas) {
    switch (guideId) {
      case 'fringe':
        _frontHead(canvas, const Offset(176, 116), .82);
        _line(canvas, const Offset(92, 92), const Offset(260, 92), dCoral,
            dashed: true, width: 1.5);
        _badge(canvas, 1, const Offset(72, 92), dCoral);
        _tag(canvas, '眉上安全线', const Offset(116, 78), color: dCoral);
        // 三束分点
        for (final double x in <double>[148, 176, 204]) {
          canvas.drawCircle(Offset(x, 86), 4.5, Paint()..color = dSky);
          canvas.drawCircle(Offset(x, 86), 8, Paint()..color = dSky.withOpacity(.25));
          _line(canvas, Offset(x, 86), Offset(x + (x - 176) * .28, 116), dSky.withOpacity(.6),
              dashed: true, width: 1.2);
        }
        _badge(canvas, 2, const Offset(130, 68), dSky);
        _tag(canvas, '三束分点', const Offset(176, 64), color: dSky);
        // 眼尾落点
        _line(canvas, const Offset(130, 106), const Offset(130, 120), dMint, dashed: true, width: 1.4);
        _line(canvas, const Offset(224, 106), const Offset(224, 120), dMint, dashed: true, width: 1.4);
        _badge(canvas, 3, const Offset(246, 122), dMint);
        _tag(canvas, '眼尾落点', const Offset(280, 140), color: dMint);
        _swirl(canvas, const Offset(206, 58), radius: 7);
        _badge(canvas, 4, const Offset(232, 52), dAmber);
        break;
      case 'slick':
        _topHead(canvas, const Offset(170, 110), 1);
        _line(canvas, const Offset(170, 176), const Offset(196, 48), dSky, dashed: true, width: 2);
        _line(canvas, const Offset(170, 176), const Offset(196, 48), dCoral.withOpacity(.35), width: 4);
        _badge(canvas, 1, const Offset(160, 190), dCoral);
        _tag(canvas, '分线起点', const Offset(196, 194), color: dCoral);
        _badge(canvas, 2, const Offset(210, 74), dSky);
        _tag(canvas, '向后延伸', const Offset(254, 62), color: dSky);
        _arrow(canvas, const Offset(154, 94), const Offset(104, 140), dMint, curve: 18);
        _badge(canvas, 3, const Offset(88, 148), dMint);
        _tag(canvas, '长侧后上', const Offset(98, 174), color: dMint);
        _swirl(canvas, const Offset(178, 110), radius: 8);
        _badge(canvas, 4, const Offset(214, 128), dAmber);
        _tag(canvas, '发旋避让', const Offset(256, 150), color: dAmber);
        break;
      case 'buzz':
        _frontHead(canvas, const Offset(178, 118), .82);
        _line(canvas, const Offset(118, 86), const Offset(238, 86), dCoral, dashed: true, width: 1.6);
        _badge(canvas, 1, const Offset(98, 86), dCoral);
        _tag(canvas, '前额发际线', const Offset(178, 74), color: dCoral);
        _line(canvas, const Offset(126, 58), const Offset(232, 58), dSky, dashed: true, width: 1.5);
        _badge(canvas, 2, const Offset(112, 52), dSky);
        _tag(canvas, '顶部 1cm', const Offset(250, 54), color: dSky);
        _line(canvas, const Offset(116, 110), const Offset(116, 124), dMint, width: 2);
        _line(canvas, const Offset(240, 110), const Offset(240, 124), dMint, width: 2);
        _badge(canvas, 3, const Offset(264, 122), dMint);
        _tag(canvas, '耳上边缘', const Offset(290, 146), color: dMint);
        _swirl(canvas, const Offset(206, 66), radius: 6.5);
        _badge(canvas, 4, const Offset(230, 52), dAmber);
        break;
      case 'mullet':
        _sideHead(canvas, const Offset(168, 112), .9, faceRight: false, hairLen: 26);
        _line(canvas, const Offset(100, 62), const Offset(236, 62), dCoral, dashed: true, width: 1.5);
        _badge(canvas, 1, const Offset(82, 60), dCoral);
        _tag(canvas, '顶部 5-7cm', const Offset(108, 46), color: dCoral);
        _line(canvas, const Offset(108, 152), const Offset(236, 152), dSky, dashed: true, width: 1.5);
        _badge(canvas, 2, const Offset(88, 156), dSky);
        _tag(canvas, '后颈 3-5cm', const Offset(122, 174), color: dSky);
        _line(canvas, const Offset(214, 104), const Offset(246, 116), dMint, dashed: true, width: 1.5);
        _badge(canvas, 3, const Offset(256, 100), dMint);
        _tag(canvas, '耳上过渡', const Offset(280, 128), color: dMint);
        _line(canvas, const Offset(246, 66), const Offset(246, 84), dAmber, width: 1.5);
        _line(canvas, const Offset(238, 66), const Offset(254, 66), dAmber, width: 1.5);
        _line(canvas, const Offset(238, 84), const Offset(254, 84), dAmber, width: 1.5);
        _badge(canvas, 4, const Offset(278, 74), dAmber);
        _tag(canvas, '三段分界', const Offset(292, 96), color: dAmber);
        break;
      case 'women_waves':
        _frontHead(canvas, const Offset(112, 118), .68);
        // 两根卷棒
        _rod(canvas, const Offset(238, 74), 26, dSky);
        _rod(canvas, const Offset(300, 96), 32, dCoral);
        _badge(canvas, 1, const Offset(204, 56), dCoral);
        _tag(canvas, '26 / 32mm', const Offset(272, 128), color: dCoral);
        // 温度计
        _thermometer(canvas, const Offset(222, 160), dSky);
        _badge(canvas, 2, const Offset(248, 164), dSky);
        _tag(canvas, '≤180℃', const Offset(272, 178), color: dSky);
        // 干发检查
        _check(canvas, const Offset(92, 190), color: dMint);
        _badge(canvas, 3, const Offset(70, 190), dMint);
        _tag(canvas, '干透梳通', const Offset(140, 196), color: dMint);
        // 发尾分叉检查
        _line(canvas, const Offset(304, 150), const Offset(332, 170), dAmber, width: 2);
        _line(canvas, const Offset(324, 146), const Offset(300, 172), dAmber, width: 2);
        _badge(canvas, 4, const Offset(286, 150), dAmber);
        _tag(canvas, '发尾无结', const Offset(308, 192), color: dAmber);
        break;
      case 'bob':
        _frontHead(canvas, const Offset(160, 112), .8);
        _bobHair(canvas, const Offset(160, 112), .8);
        _line(canvas, const Offset(108, 158), const Offset(212, 158), dCoral, dashed: true, width: 1.5);
        _badge(canvas, 1, const Offset(88, 158), dCoral);
        _tag(canvas, '下巴-锁骨之间', const Offset(160, 178), color: dCoral);
        // 圆梳半圈
        canvas.drawArc(
          const Rect.fromLTWH(232, 146, 48, 48),
          math.pi * .55,
          math.pi * 1.15,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round
            ..color = dSky,
        );
        _badge(canvas, 2, const Offset(276, 152), dSky);
        _tag(canvas, '绕半圈', const Offset(260, 202), color: dSky);
        // 回弹箭头
        _arrow(canvas, const Offset(250, 104), const Offset(250, 76), dMint, curve: 10);
        _badge(canvas, 3, const Offset(278, 86), dMint);
        _tag(canvas, '发根回弹', const Offset(302, 112), color: dMint);
        _line(canvas, const Offset(112, 66), const Offset(112, 96), dAmber, dashed: true, width: 1.5);
        _line(canvas, const Offset(208, 66), const Offset(208, 96), dAmber, dashed: true, width: 1.5);
        _badge(canvas, 4, const Offset(232, 62), dAmber);
        _tag(canvas, '两侧无断层', const Offset(284, 58), color: dAmber);
        break;
      case 'long':
        _frontHead(canvas, const Offset(164, 106), .78);
        _longHair(canvas, const Offset(164, 106), .78);
        _line(canvas, const Offset(108, 196), const Offset(220, 196), dCoral, dashed: true, width: 1.5);
        _badge(canvas, 1, const Offset(88, 196), dCoral);
        _tag(canvas, '发尾无大结', const Offset(156, 206), color: dCoral);
        _line(canvas, const Offset(130, 54), const Offset(198, 54), dSky, dashed: true, width: 1.5);
        _badge(canvas, 2, const Offset(112, 48), dSky);
        _tag(canvas, '头顶蓬松', const Offset(228, 46), color: dSky);
        _line(canvas, const Offset(236, 92), const Offset(236, 190), dMint, width: 2);
        _arrow(canvas, const Offset(232, 190), const Offset(240, 190), dMint, width: 1.2);
        _badge(canvas, 3, const Offset(258, 158), dMint);
        _tag(canvas, '过锁骨', const Offset(286, 182), color: dMint);
        _arrow(canvas, const Offset(268, 112), const Offset(268, 156), dAmber);
        _badge(canvas, 4, const Offset(290, 106), dAmber);
        _tag(canvas, '发流向下', const Offset(306, 132), color: dAmber);
        break;
      case 'updo':
        _updoBase(canvas, const Offset(160, 112), .86);
        _line(canvas, const Offset(206, 126), const Offset(206, 172), dCoral, width: 2);
        _line(canvas, const Offset(200, 126), const Offset(212, 126), dCoral, width: 2);
        _line(canvas, const Offset(200, 172), const Offset(212, 172), dCoral, width: 2);
        _badge(canvas, 1, const Offset(228, 150), dCoral);
        _tag(canvas, '发际线上 3-4cm', const Offset(286, 174), color: dCoral);
        canvas.drawArc(
          const Rect.fromLTWH(118, 132, 84, 50),
          math.pi * .1,
          math.pi * .8,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round
            ..color = dSky,
        );
        _badge(canvas, 2, const Offset(112, 166), dSky);
        _tag(canvas, '绕底座一圈', const Offset(148, 196), color: dSky);
        _swirl(canvas, const Offset(160, 112), radius: 7.5);
        _badge(canvas, 3, const Offset(184, 92), dAmber);
        _tag(canvas, '避开发旋', const Offset(222, 84), color: dAmber);
        _line(canvas, const Offset(100, 104), const Offset(84, 140), dMint, width: 2);
        _line(canvas, const Offset(220, 104), const Offset(236, 140), dMint, width: 2);
        _badge(canvas, 4, const Offset(68, 100), dMint);
        _tag(canvas, '留 2-3 缕', const Offset(70, 160), color: dMint);
        break;
      default:
        _frontHead(canvas, const Offset(180, 118), .82);
        _line(canvas, const Offset(96, 60), const Offset(264, 60), dCoral, dashed: true, width: 1.5);
        _line(canvas, const Offset(96, 92), const Offset(264, 92), dSky, dashed: true, width: 1.5);
        _line(canvas, const Offset(96, 114), const Offset(264, 114), dMint, dashed: true, width: 1.5);
        _badge(canvas, 1, const Offset(76, 60), dCoral);
        _tag(canvas, '顶部 ≥4cm', const Offset(276, 48), color: dCoral);
        _badge(canvas, 2, const Offset(276, 92), dSky);
        _tag(canvas, '刘海 ≈7cm', const Offset(298, 72), color: dSky);
        _badge(canvas, 3, const Offset(276, 114), dMint);
        _tag(canvas, '耳上安全线', const Offset(298, 136), color: dMint);
        _swirl(canvas, const Offset(206, 62), radius: 7);
        _badge(canvas, 4, const Offset(232, 54), dAmber);
        _tag(canvas, '发旋', const Offset(252, 78), color: dAmber);
        break;
    }
  }

  void _rod(Canvas canvas, Offset c, double diameter, Color color) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: diameter * 1.5, height: diameter * .52),
        Radius.circular(diameter * .26),
      ),
      Paint()..color = color.withOpacity(.3),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: diameter * 1.5, height: diameter * .52),
        Radius.circular(diameter * .26),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = color.withOpacity(.9),
    );
    canvas.drawLine(
      c + Offset(diameter * .75, 0),
      c + Offset(diameter * .75 + 16, 8),
      Paint()
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = color.withOpacity(.85),
    );
  }

  void _thermometer(Canvas canvas, Offset c, Color color) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c + const Offset(0, -6), width: 8, height: 28),
        const Radius.circular(4),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = color,
    );
    canvas.drawCircle(c + const Offset(0, 14), 7, Paint()..color = color);
    canvas.drawLine(
      c + const Offset(0, -4),
      c + const Offset(0, 12),
      Paint()
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  void _bobHair(Canvas canvas, Offset c, double s) {
    final Paint p = Paint()..color = _hair;
    final Path left = Path()
      ..moveTo(c.dx - 37 * s, c.dy - 2 * s)
      ..quadraticBezierTo(c.dx - 48 * s, c.dy + 30 * s, c.dx - 42 * s, c.dy + 54 * s)
      ..quadraticBezierTo(c.dx - 38 * s, c.dy + 64 * s, c.dx - 26 * s, c.dy + 60 * s)
      ..quadraticBezierTo(c.dx - 34 * s, c.dy + 32 * s, c.dx - 30 * s, c.dy + 2 * s)
      ..close();
    canvas.drawPath(left, p);
    final Path right = Path()
      ..moveTo(c.dx + 37 * s, c.dy - 2 * s)
      ..quadraticBezierTo(c.dx + 48 * s, c.dy + 30 * s, c.dx + 42 * s, c.dy + 54 * s)
      ..quadraticBezierTo(c.dx + 38 * s, c.dy + 64 * s, c.dx + 26 * s, c.dy + 60 * s)
      ..quadraticBezierTo(c.dx + 34 * s, c.dy + 32 * s, c.dx + 30 * s, c.dy + 2 * s)
      ..close();
    canvas.drawPath(right, p);
    final Paint shine = Paint()
      ..color = _hairLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - 41 * s, c.dy + 18 * s)
        ..quadraticBezierTo(c.dx - 44 * s, c.dy + 42 * s, c.dx - 34 * s, c.dy + 56 * s),
      shine,
    );
    canvas.drawPath(
      Path()
        ..moveTo(c.dx + 41 * s, c.dy + 18 * s)
        ..quadraticBezierTo(c.dx + 44 * s, c.dy + 42 * s, c.dx + 34 * s, c.dy + 56 * s),
      shine,
    );
  }

  void _longHair(Canvas canvas, Offset c, double s) {
    final Paint p = Paint()..color = _hair;
    final Path left = Path()
      ..moveTo(c.dx - 36 * s, c.dy)
      ..quadraticBezierTo(c.dx - 50 * s, c.dy + 52 * s, c.dx - 62 * s, c.dy + 96 * s)
      ..quadraticBezierTo(c.dx - 52 * s, c.dy + 104 * s, c.dx - 42 * s, c.dy + 94 * s)
      ..quadraticBezierTo(c.dx - 34 * s, c.dy + 46 * s, c.dx - 28 * s, c.dy + 8 * s)
      ..close();
    canvas.drawPath(left, p);
    final Path right = Path()
      ..moveTo(c.dx + 36 * s, c.dy)
      ..quadraticBezierTo(c.dx + 50 * s, c.dy + 52 * s, c.dx + 62 * s, c.dy + 96 * s)
      ..quadraticBezierTo(c.dx + 52 * s, c.dy + 104 * s, c.dx + 42 * s, c.dy + 94 * s)
      ..quadraticBezierTo(c.dx + 34 * s, c.dy + 46 * s, c.dx + 28 * s, c.dy + 8 * s)
      ..close();
    canvas.drawPath(right, p);
    final Paint shine = Paint()
      ..color = _hairLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - 42 * s, c.dy + 20 * s)
        ..quadraticBezierTo(c.dx - 48 * s, c.dy + 58 * s, c.dx - 55 * s, c.dy + 90 * s),
      shine,
    );
    canvas.drawPath(
      Path()
        ..moveTo(c.dx + 42 * s, c.dy + 20 * s)
        ..quadraticBezierTo(c.dx + 48 * s, c.dy + 58 * s, c.dx + 55 * s, c.dy + 90 * s),
      shine,
    );
  }

  void _updoBase(Canvas canvas, Offset c, double s) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(s, s);
    // 后颈与肩
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-14, 40, 28, 34),
        const Radius.circular(10),
      ),
      Paint()..color = _skinDark,
    );
    final Path shoulders = Path()
      ..moveTo(-64, 96)
      ..quadraticBezierTo(-56, 66, -22, 56)
      ..lineTo(22, 56)
      ..quadraticBezierTo(56, 66, 64, 96)
      ..close();
    canvas.drawPath(shoulders, Paint()..color = const Color(0xFF33425A));
    // 后脑头发
    canvas.drawOval(
      const Rect.fromLTWH(-46, -54, 92, 100),
      Paint()..color = _hair,
    );
    final Paint strand = Paint()
      ..color = _hairLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (double x = -28; x <= 28; x += 14) {
      canvas.drawPath(
        Path()
          ..moveTo(x * .6, -46)
          ..quadraticBezierTo(x, 0, x * .7, 42),
        strand,
      );
    }
    // 低盘发
    canvas.drawCircle(const Offset(0, 24), 26, Paint()..color = const Color(0xFF2D374C));
    canvas.drawCircle(
      const Offset(0, 24),
      26,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withOpacity(.25),
    );
    final Path coil = Path();
    for (double t = 0; t <= math.pi * 3.6; t += .16) {
      final double r = 5 + t * 1.7;
      final Offset p = Offset(math.cos(t) * r, 24 + math.sin(t) * r * .72);
      if (t == 0) {
        coil.moveTo(p.dx, p.dy);
      } else {
        coil.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(
      coil,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = _hairLight
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  void _gauge(Canvas canvas, Offset top, double height, double level, Color color,
      {String? label}) {
    final RRect track = RRect.fromRectAndRadius(
      Rect.fromLTWH(top.dx, top.dy, 22, height),
      const Radius.circular(11),
    );
    canvas.drawRRect(track, Paint()..color = Colors.white.withOpacity(.1));
    canvas.drawRRect(
      track,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = Colors.white.withOpacity(.35),
    );
    final double fillH = (height - 8) * level.clamp(0, 1);
    final RRect fill = RRect.fromRectAndRadius(
      Rect.fromLTWH(top.dx + 4, top.dy + height - 4 - fillH, 14, fillH),
      const Radius.circular(7),
    );
    canvas.save();
    canvas.clipRRect(track);
    canvas.drawRRect(fill, Paint()..color = color.withOpacity(.85));
    canvas.restore();
    for (int i = 1; i <= 3; i++) {
      final double y = top.dy + height * i / 4;
      canvas.drawLine(
        Offset(top.dx + 26, y),
        Offset(top.dx + 34, y),
        Paint()
          ..strokeWidth = 1.2
          ..color = Colors.white.withOpacity(.35),
      );
    }
    if (label != null) {
      _tag(canvas, label, Offset(top.dx + 11, top.dy - 12), color: color);
    }
  }

  void _towel(Canvas canvas, Offset c, {double s = 1}) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(s, s);
    final RRect r = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-26, -16, 52, 32),
      const Radius.circular(9),
    );
    canvas.drawRRect(r, Paint()..color = const Color(0xFFDDE7F4));
    canvas.drawRRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0xFF9DB4CE),
    );
    for (double x = -14; x <= 14; x += 9) {
      canvas.drawLine(
        Offset(x, -11),
        Offset(x, 11),
        Paint()
          ..strokeWidth = 1.2
          ..color = const Color(0xFFB6C7DB),
      );
    }
    canvas.restore();
  }

  void _sprayBottle(Canvas canvas, Offset c, {double s = 1, Color color = dSky}) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(s, s);
    final RRect body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-11, -14, 22, 46),
      const Radius.circular(7),
    );
    canvas.drawRRect(body, Paint()..color = color.withOpacity(.28));
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = color.withOpacity(.9),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-6, -25, 12, 12),
        const Radius.circular(3),
      ),
      Paint()..color = color.withOpacity(.75),
    );
    canvas.drawLine(
      const Offset(-6, -22),
      const Offset(-17, -24),
      Paint()
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    canvas.drawLine(
      const Offset(-7, 2),
      const Offset(7, 2),
      Paint()
        ..strokeWidth = 1.2
        ..color = Colors.white.withOpacity(.45),
    );
    canvas.restore();
  }

  void _mist(Canvas canvas, Offset from, Offset to, Color color, {int count = 18}) {
    final math.Random rnd = math.Random(7);
    for (int i = 0; i < count; i++) {
      final double t = .22 + rnd.nextDouble() * .74;
      final Offset base = Offset.lerp(from, to, t)!;
      final double spread = 6 + t * 22;
      final Offset p = base +
          Offset(
            (rnd.nextDouble() - .5) * spread * .9,
            (rnd.nextDouble() - .5) * spread * 1.5,
          );
      canvas.drawCircle(
        p,
        1.1 + rnd.nextDouble() * 1.5,
        Paint()..color = color.withOpacity(.22 + rnd.nextDouble() * .4),
      );
    }
  }

  void _clock(Canvas canvas, Offset c, {String label = '', Color color = dAmber, double r = 14}) {
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF101B2C));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color,
    );
    canvas.drawLine(
      c,
      c + const Offset(0, -7),
      Paint()
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    canvas.drawLine(
      c,
      c + const Offset(5, 3),
      Paint()
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    if (label.isNotEmpty) {
      _tag(canvas, label, c + Offset(0, r + 11), color: color);
    }
  }

  void _bottle(Canvas canvas, Offset c, Color color, {double s = 1}) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(s, s);
    final RRect body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-10, -8, 20, 34),
      const Radius.circular(6),
    );
    canvas.drawRRect(body, Paint()..color = color.withOpacity(.25));
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = color.withOpacity(.9),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-5, -19, 10, 12),
        const Radius.circular(2),
      ),
      Paint()..color = color.withOpacity(.8),
    );
    canvas.restore();
  }

  void _snow(Canvas canvas, Offset c, Color color, {double r = 11}) {
    final Paint p = Paint()
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..color = color;
    for (int i = 0; i < 3; i++) {
      final double a = i * math.pi / 3;
      canvas.drawLine(
        c + Offset(math.cos(a), math.sin(a)) * r,
        c - Offset(math.cos(a), math.sin(a)) * r,
        p,
      );
      for (final double sign in <double>[-1, 1]) {
        final Offset tip = c + Offset(math.cos(a), math.sin(a)) * r * sign;
        canvas.drawLine(
          tip,
          tip - Offset(math.cos(a - .7), math.sin(a - .7)) * (r * .32),
          p,
        );
        canvas.drawLine(
          tip,
          tip - Offset(math.cos(a + .7), math.sin(a + .7)) * (r * .32),
          p,
        );
      }
    }
  }

  // ---------------------------------------------------------------- 02 湿度

  void _paintMoisture(Canvas canvas) {
    switch (guideId) {
      case 'women_waves':
        _frontHead(canvas, const Offset(108, 112), .68);
        _sprayBottle(canvas, const Offset(296, 112), s: 1.1, color: dSky);
        _mist(canvas, const Offset(278, 86), const Offset(126, 86), dSky, count: 26);
        _line(canvas, const Offset(126, 60), const Offset(278, 66), dCoral, dashed: true, width: 1.5);
        _badge(canvas, 1, const Offset(198, 54), dCoral);
        _tag(canvas, '距 20cm', const Offset(198, 74), color: dCoral);
        _badge(canvas, 2, const Offset(214, 124), dSky);
        _tag(canvas, '全头 6-8 下', const Offset(254, 140), color: dSky);
        _drop(canvas, const Offset(98, 174), 1, dMint);
        _drop(canvas, const Offset(122, 182), .8, dMint);
        _badge(canvas, 3, const Offset(82, 178), dMint);
        _tag(canvas, '覆盖发尾', const Offset(122, 202), color: dMint);
        _clock(canvas, const Offset(302, 178), label: '等 20 秒');
        _badge(canvas, 4, const Offset(276, 166), dAmber);
        break;
      case 'fringe':
        _frontHead(canvas, const Offset(160, 118), .82);
        final Path tri = Path()
          ..moveTo(148, 88)
          ..lineTo(180, 62)
          ..lineTo(212, 88)
          ..close();
        canvas.drawPath(tri, Paint()..color = dSky.withOpacity(.22));
        _line(canvas, const Offset(148, 88), const Offset(180, 62), dSky, dashed: true, width: 1.5);
        _line(canvas, const Offset(212, 88), const Offset(180, 62), dSky, dashed: true, width: 1.5);
        _line(canvas, const Offset(148, 88), const Offset(212, 88), dSky, width: 1.8);
        _badge(canvas, 1, const Offset(132, 94), dCoral);
        _tag(canvas, '底座三角区', const Offset(180, 50), color: dCoral);
        _sprayBottle(canvas, const Offset(272, 152), s: .86, color: dSky);
        _mist(canvas, const Offset(252, 132), const Offset(204, 92), dSky, count: 14);
        _badge(canvas, 2, const Offset(254, 110), dSky);
        _tag(canvas, '15cm · 2-3 下', const Offset(300, 108), color: dSky);
        _drop(canvas, const Offset(180, 98), .75, dMint);
        _check(canvas, const Offset(198, 112), color: dMint, r: 7);
        _badge(canvas, 3, const Offset(216, 120), dMint);
        _tag(canvas, '七成湿', const Offset(252, 140), color: dMint);
        _cross(canvas, const Offset(118, 132), r: 8);
        _badge(canvas, 4, const Offset(92, 142), dAmber);
        _tag(canvas, '两侧保持干', const Offset(102, 172), color: dAmber);
        break;
      case 'slick':
        _frontHead(canvas, const Offset(152, 116), .8);
        for (final double x in <double>[132, 150, 168]) {
          _line(canvas, Offset(x, 72), Offset(x - 8, 92), Colors.white.withOpacity(.4), width: 1.6);
        }
        _check(canvas, const Offset(220, 62), color: dCoral, r: 8);
        _badge(canvas, 1, const Offset(244, 52), dCoral);
        _tag(canvas, '全干无潮感', const Offset(274, 72), color: dCoral);
        for (int i = 0; i < 3; i++) {
          _arrow(canvas, Offset(276, 96 + i * 14), Offset(196, 96 + i * 14), dSky,
              width: 1.8, curve: -5);
        }
        _badge(canvas, 2, const Offset(236, 138), dSky);
        _tag(canvas, '风口顺发流', const Offset(284, 148), color: dSky);
        _drop(canvas, const Offset(108, 104), .8, const Color(0xFF9CC8FF));
        _cross(canvas, const Offset(108, 104), r: 7, color: dMint);
        _badge(canvas, 3, const Offset(86, 100), dMint);
        _tag(canvas, '发根无水滴', const Offset(112, 130), color: dMint);
        _snow(canvas, const Offset(302, 174), dAmber, r: 10);
        _badge(canvas, 4, const Offset(278, 168), dAmber);
        _tag(canvas, '冷风 10 秒', const Offset(302, 202), color: dAmber);
        break;
      case 'buzz':
        _frontHead(canvas, const Offset(140, 118), .8);
        _gauge(canvas, const Offset(262, 56), 112, .5, dCoral, label: '约五成干');
        _badge(canvas, 1, const Offset(248, 40), dCoral);
        _towel(canvas, const Offset(208, 96), s: .82);
        _arrow(canvas, const Offset(208, 60), const Offset(208, 80), dSky, curve: 0);
        _badge(canvas, 2, const Offset(226, 62), dSky);
        _tag(canvas, '毛巾按压', const Offset(204, 42), color: dSky);
        _drop(canvas, const Offset(140, 82), .7, dMint);
        _badge(canvas, 3, const Offset(118, 78), dMint);
        _tag(canvas, '发根留湿', const Offset(96, 60), color: dMint);
        _clock(canvas, const Offset(312, 126), label: '等 10 秒', r: 13);
        _badge(canvas, 4, const Offset(288, 126), dAmber);
        break;
      case 'men_perm':
        _frontHead(canvas, const Offset(136, 118), .8);
        for (int i = 0; i < 5; i++) {
          final double a = -math.pi * .85 + i * .32;
          final Offset p = Offset(136 + math.cos(a) * 38, 118 + math.sin(a) * 44);
          canvas.drawCircle(p, 8, Paint()..color = _hairLight);
          canvas.drawCircle(p, 5.5, Paint()..color = _hair);
        }
        _gauge(canvas, const Offset(272, 54), 108, .38, dCoral, label: '30%-40% 水分');
        _badge(canvas, 1, const Offset(258, 36), dCoral);
        _towel(canvas, const Offset(214, 112), s: .9);
        _arrow(canvas, const Offset(214, 82), const Offset(214, 94), dSky);
        _arrow(canvas, const Offset(188, 112), const Offset(174, 112), dSky);
        _badge(canvas, 2, const Offset(230, 74), dSky);
        _tag(canvas, '从下往上托压', const Offset(188, 54), color: dSky);
        _cross(canvas, const Offset(104, 150), r: 8);
        _arrow(canvas, const Offset(112, 172), const Offset(140, 168), dCoral, curve: 5);
        _arrow(canvas, const Offset(140, 168), const Offset(112, 172), dCoral, curve: -5);
        _badge(canvas, 3, const Offset(90, 172), dMint);
        _tag(canvas, '不揉搓卷束', const Offset(126, 198), color: dMint);
        _bottle(canvas, const Offset(312, 164), dAmber, s: 1.05);
        _badge(canvas, 4, const Offset(294, 146), dAmber);
        _tag(canvas, '立刻上弹力素', const Offset(292, 200), color: dAmber);
        break;
      case 'bob':
        _frontHead(canvas, const Offset(144, 116), .78);
        _bobHair(canvas, const Offset(144, 116), .78);
        _gauge(canvas, const Offset(272, 52), 110, .8, dCoral, label: '发根八成干');
        _badge(canvas, 1, const Offset(258, 34), dCoral);
        _towel(canvas, const Offset(214, 92), s: .78);
        _arrow(canvas, const Offset(214, 64), const Offset(214, 80), dSky);
        _badge(canvas, 2, const Offset(234, 66), dSky);
        _drop(canvas, const Offset(132, 162), .9, dMint);
        _drop(canvas, const Offset(158, 166), .75, dMint);
        _badge(canvas, 3, const Offset(170, 148), dMint);
        _tag(canvas, '发尾微湿', const Offset(158, 186), color: dMint);
        _sprayBottle(canvas, const Offset(312, 176), s: -.75, color: dAmber);
        _badge(canvas, 4, const Offset(290, 174), dAmber);
        _tag(canvas, '中温先吹根', const Offset(304, 148), color: dAmber);
        break;
      case 'long':
        _frontHead(canvas, const Offset(142, 104), .74);
        _longHair(canvas, const Offset(142, 104), .74);
        // 发中到发尾高亮段
        canvas.drawPath(
          Path()
            ..moveTo(108, 130)
            ..quadraticBezierTo(104, 160, 112, 182),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 14
            ..strokeCap = StrokeCap.round
            ..color = dSky.withOpacity(.4),
        );
        _badge(canvas, 2, const Offset(86, 146), dSky);
        _tag(canvas, '只涂发中到发尾', const Offset(110, 200), color: dSky);
        // 硬币大小
        canvas.drawCircle(const Offset(188, 70), 12, Paint()..color = dAmber.withOpacity(.3));
        canvas.drawCircle(
          const Offset(188, 70),
          12,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8
            ..color = dAmber,
        );
        _badge(canvas, 1, const Offset(212, 64), dCoral);
        _tag(canvas, '约 2 元硬币', const Offset(222, 90), color: dCoral);
        _cross(canvas, const Offset(146, 80), r: 8, color: dMint);
        _badge(canvas, 3, const Offset(124, 68), dMint);
        _tag(canvas, '避开头皮', const Offset(170, 48), color: dMint);
        _gauge(canvas, const Offset(286, 110), 78, .3, dAmber, label: '保留 3 成水');
        _badge(canvas, 4, const Offset(272, 94), dAmber);
        _bottle(canvas, const Offset(320, 76), dCoral, s: .9);
        break;
      default:
        _frontHead(canvas, const Offset(138, 116), .78);
        _gauge(canvas, const Offset(266, 48), 118, .7, dCoral, label: '七成湿 70%');
        _badge(canvas, 1, const Offset(252, 32), dCoral);
        _towel(canvas, const Offset(214, 112), s: .78);
        _arrow(canvas, const Offset(214, 84), const Offset(214, 98), dSky);
        _badge(canvas, 2, const Offset(232, 84), dSky);
        _tag(canvas, '按压 30 秒', const Offset(196, 54), color: dSky);
        _drop(canvas, const Offset(110, 174), 1, dMint);
        _drop(canvas, const Offset(132, 184), .8, dMint);
        _cross(canvas, const Offset(154, 172), r: 8, color: dMint);
        _badge(canvas, 3, const Offset(88, 178), dMint);
        _tag(canvas, '不滴水即可', const Offset(126, 202), color: dMint);
        _sprayBottle(canvas, const Offset(320, 176), s: .76, color: dAmber);
        _badge(canvas, 4, const Offset(298, 168), dAmber);
        _tag(canvas, '太干局部补湿', const Offset(310, 146), color: dAmber);
        break;
    }
  }

  // ---------------------------------------------------------------- 03 分区

  void _sector(Canvas canvas, Offset c, double r, double start, double sweep, Color color) {
    final Path p = Path()
      ..moveTo(c.dx, c.dy)
      ..arcTo(
        Rect.fromCircle(center: c, radius: r),
        start,
        sweep,
        false,
      )
      ..close();
    canvas.drawPath(p, Paint()..color = color.withOpacity(.34));
    canvas.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = color.withOpacity(.75),
    );
  }

  void _clip(Canvas canvas, Offset c, double r, VoidCallback draw) {
    canvas.save();
    canvas.clipPath(_circlePath(c, r));
    draw();
    canvas.restore();
  }

  void _paintPart(Canvas canvas) {
    switch (guideId) {
      case 'fringe':
        _topHead(canvas, const Offset(176, 110), 1);
        _clip(canvas, const Offset(176, 110), 56, () {
          _sector(canvas, const Offset(176, 110), 60, math.pi * .5 - .3, .6, dCoral);
          _sector(canvas, const Offset(176, 110), 60, math.pi * .5 + .34, .62, dSky);
          _sector(canvas, const Offset(176, 110), 60, math.pi * .5 - .96, .62, dMint);
        });
        _badge(canvas, 1, const Offset(176, 170), dCoral);
        _tag(canvas, '中间束 2-3cm', const Offset(176, 196), color: dCoral);
        _badge(canvas, 2, const Offset(112, 162), dSky);
        _tag(canvas, '左束 3-4cm', const Offset(86, 186), color: dSky);
        _badge(canvas, 3, const Offset(240, 162), dMint);
        _tag(canvas, '右束 3-4cm', const Offset(272, 186), color: dMint);
        // 鸭嘴夹固定点
        canvas.save();
        canvas.translate(274, 74);
        canvas.rotate(-.35);
        for (final double dx in <double>[-4, 4]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(dx - 2.5, -12, 5, 24),
              const Radius.circular(2),
            ),
            Paint()..color = dAmber.withOpacity(.85),
          );
        }
        canvas.restore();
        _badge(canvas, 4, const Offset(300, 66), dAmber);
        _tag(canvas, '夹子只夹根', const Offset(302, 104), color: dAmber);
        break;
      case 'women_waves':
        _topHead(canvas, const Offset(176, 110), 1);
        _clip(canvas, const Offset(176, 110), 56, () {
          _sector(canvas, const Offset(176, 110), 60, math.pi, math.pi * .5, dCoral);
          _sector(canvas, const Offset(176, 110), 60, math.pi * 1.5, math.pi * .5, dSky);
          _sector(canvas, const Offset(176, 110), 60, math.pi * .5, math.pi * .5, dMint);
          _sector(canvas, const Offset(176, 110), 60, 0, math.pi * .5, dAmber);
        });
        _line(canvas, const Offset(120, 110), const Offset(232, 110), Colors.white, dashed: true, width: 1.6, opacity: .75);
        _line(canvas, const Offset(176, 54), const Offset(176, 166), Colors.white, dashed: true, width: 1.6, opacity: .75);
        _badge(canvas, 1, const Offset(132, 74), dCoral);
        _tag(canvas, '上层左区', const Offset(98, 52), color: dCoral);
        _badge(canvas, 2, const Offset(222, 74), dSky);
        _tag(canvas, '上层右区', const Offset(260, 52), color: dSky);
        _badge(canvas, 3, const Offset(124, 152), dMint);
        _tag(canvas, '下层左区', const Offset(90, 178), color: dMint);
        _badge(canvas, 4, const Offset(228, 152), dAmber);
        _tag(canvas, '下层右区', const Offset(264, 178), color: dAmber);
        break;
      case 'mullet':
        _topHead(canvas, const Offset(176, 110), 1);
        _clip(canvas, const Offset(176, 110), 56, () {
          canvas.drawRect(const Rect.fromLTWH(110, 48, 140, 30), Paint()..color = dCoral.withOpacity(.32));
          canvas.drawRect(const Rect.fromLTWH(110, 78, 140, 68), Paint()..color = dSky.withOpacity(.26));
          canvas.drawRect(const Rect.fromLTWH(110, 146, 140, 30), Paint()..color = dMint.withOpacity(.34));
        });
        _line(canvas, const Offset(120, 78), const Offset(232, 78), dAmber, dashed: true, width: 1.8);
        _line(canvas, const Offset(120, 146), const Offset(232, 146), dAmber, dashed: true, width: 1.8);
        _badge(canvas, 1, const Offset(176, 56), dCoral);
        _tag(canvas, '顶部区', const Offset(176, 38), color: dCoral);
        _badge(canvas, 2, const Offset(106, 122), dSky);
        _tag(canvas, '侧区', const Offset(78, 104), color: dSky);
        _badge(canvas, 3, const Offset(176, 168), dMint);
        _tag(canvas, '后颈区', const Offset(176, 196), color: dMint);
        _badge(canvas, 4, const Offset(248, 146), dAmber);
        _tag(canvas, '分界线', const Offset(276, 170), color: dAmber);
        break;
      case 'updo':
        _updoBase(canvas, const Offset(176, 108), 1.02);
        _line(canvas, const Offset(100, 126), const Offset(86, 158), dCoral, width: 2.2, opacity: .9);
        _line(canvas, const Offset(252, 126), const Offset(266, 158), dCoral, width: 2.2, opacity: .9);
        _badge(canvas, 1, const Offset(80, 114), dCoral);
        _tag(canvas, '脸周各 2-3 缕', const Offset(84, 182), color: dCoral);
        canvas.drawCircle(const Offset(176, 58), 16, Paint()..color = dSky.withOpacity(.25));
        _badge(canvas, 2, const Offset(206, 52), dSky);
        _tag(canvas, '向后集中', const Offset(236, 76), color: dSky);
        canvas.drawCircle(
          const Offset(176, 134),
          28,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = dMint,
        );
        _badge(canvas, 3, const Offset(176, 164), dMint);
        _tag(canvas, '后脑底座', const Offset(142, 196), color: dMint);
        _arrow(canvas, const Offset(132, 104), const Offset(158, 122), dAmber, curve: 14);
        _arrow(canvas, const Offset(220, 104), const Offset(194, 122), dAmber, curve: -14);
        _badge(canvas, 4, const Offset(254, 112), dAmber);
        _tag(canvas, '其余全收拢', const Offset(280, 136), color: dAmber);
        break;
      default:
        _topHead(canvas, const Offset(176, 110), 1);
        _clip(canvas, const Offset(176, 110), 56, () {
          _sector(canvas, const Offset(176, 110), 60, math.pi, math.pi, dCoral);
          _sector(canvas, const Offset(176, 110), 60, math.pi * .5, math.pi * .5, dSky);
          _sector(canvas, const Offset(176, 110), 60, 0, math.pi * .5, dMint);
          _sector(canvas, const Offset(176, 110), 60, math.pi * .25, math.pi * .5, dAmber);
        });
        _line(canvas, const Offset(120, 110), const Offset(232, 110), Colors.white, dashed: true, width: 1.4, opacity: .6);
        _badge(canvas, 1, const Offset(176, 58), dCoral);
        _tag(canvas, '头顶区 Ø8cm', const Offset(176, 38), color: dCoral);
        _badge(canvas, 2, const Offset(104, 130), dSky);
        _tag(canvas, '左侧区', const Offset(78, 112), color: dSky);
        _badge(canvas, 3, const Offset(248, 130), dMint);
        _tag(canvas, '右侧区', const Offset(282, 112), color: dMint);
        _badge(canvas, 4, const Offset(176, 174), dAmber);
        _tag(canvas, '后区自然放下', const Offset(176, 198), color: dAmber);
        break;
    }
  }

  void _dryer(Canvas canvas, Offset c, {double s = 1}) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(s, s);
    final RRect body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-28, -19, 64, 36),
      const Radius.circular(15),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFF2F4C72));
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFF6FA8E8),
    );
    final Path nozzle = Path()
      ..moveTo(-28, -13)
      ..lineTo(-52, -17)
      ..lineTo(-52, 17)
      ..lineTo(-28, 13)
      ..close();
    canvas.drawPath(nozzle, Paint()..color = const Color(0xFF43658F));
    canvas.drawLine(
      const Offset(-52, -17),
      const Offset(-52, 17),
      Paint()
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF9DC8FF),
    );
    canvas.drawCircle(const Offset(14, 0), 7, Paint()..color = dSky.withOpacity(.7));
    final Path handle = Path()
      ..moveTo(8, 16)
      ..lineTo(28, 16)
      ..lineTo(34, 50)
      ..lineTo(16, 50)
      ..close();
    canvas.drawPath(handle, Paint()..color = const Color(0xFF243A58));
    canvas.drawCircle(const Offset(24, 28), 3.4, Paint()..color = dCoral);
    canvas.restore();
  }

  void _roundBrush(Canvas canvas, Offset c, {double s = 1, Color color = dMint}) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(s, s);
    canvas.drawCircle(
      Offset.zero,
      15,
      Paint()..color = color.withOpacity(.25),
    );
    canvas.drawCircle(
      Offset.zero,
      15,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = color,
    );
    final Paint bristle = Paint()
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..color = color;
    for (int i = 0; i < 12; i++) {
      final double a = i * math.pi / 6;
      canvas.drawLine(
        Offset(math.cos(a), math.sin(a)) * 11,
        Offset(math.cos(a), math.sin(a)) * 18,
        bristle,
      );
    }
    canvas.drawLine(
      const Offset(15, 0),
      const Offset(34, -4),
      Paint()
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round
        ..color = color.withOpacity(.8),
    );
    canvas.restore();
  }

  // ---------------------------------------------------------------- 04 吹风

  void _paintAirflow(Canvas canvas) {
    if (guideId == 'men_perm') {
      _frontHead(canvas, const Offset(124, 116), .78);
      for (int i = 0; i < 6; i++) {
        final double a = -math.pi * .9 + i * .35;
        final Offset p = Offset(124 + math.cos(a) * 34, 116 + math.sin(a) * 44);
        canvas.drawCircle(p, 9, Paint()..color = _hairLight);
        canvas.drawCircle(p, 6, Paint()..color = _hair);
      }
      // 烘罩
      const Offset hood = Offset(228, 112);
      final Path bowl = Path()
        ..arcTo(Rect.fromCircle(center: hood, radius: 42), math.pi * .5, math.pi, true)
        ..close();
      canvas.drawPath(bowl, Paint()..color = const Color(0xFF1D3350).withOpacity(.86));
      canvas.drawPath(
        bowl,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = dSky,
      );
      for (int i = 0; i < 9; i++) {
        final double a = math.pi * (.62 + i * .085);
        canvas.drawCircle(
          Offset(228 + math.cos(a) * 26, 112 + math.sin(a) * 26),
          2.2,
          Paint()..color = dSky.withOpacity(.75),
        );
      }
      // 低热波纹
      for (int i = 0; i < 3; i++) {
        canvas.drawPath(
          Path()
            ..moveTo(188, 74 + i * 10)
            ..quadraticBezierTo(174, 68 + i * 10, 160, 74 + i * 10),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8
            ..strokeCap = StrokeCap.round
            ..color = dCoral.withOpacity(.75),
        );
      }
      _badge(canvas, 1, const Offset(202, 52), dCoral);
      _tag(canvas, '低温低风', const Offset(170, 36), color: dCoral);
      _line(canvas, const Offset(164, 128), const Offset(190, 128), dSky, dashed: true, width: 1.6);
      _badge(canvas, 2, const Offset(238, 166), dSky);
      _tag(canvas, '罩距约 5cm', const Offset(238, 190), color: dSky);
      _cross(canvas, const Offset(272, 70), r: 9, color: dMint);
      _badge(canvas, 3, const Offset(296, 62), dMint);
      _tag(canvas, '不拨动卷束', const Offset(292, 94), color: dMint);
      _snow(canvas, const Offset(306, 152), dAmber, r: 10);
      _badge(canvas, 4, const Offset(296, 176), dAmber);
      _tag(canvas, '完全冷却', const Offset(316, 198), color: dAmber);
      return;
    }

    if (guideId == 'bob') {
      _frontHead(canvas, const Offset(132, 116), .8);
      _bobHair(canvas, const Offset(132, 116), .8);
      _dryer(canvas, const Offset(296, 84), s: .8);
      _arrow(canvas, const Offset(232, 76), const Offset(176, 54), dCoral, curve: 12);
      _arrow(canvas, const Offset(150, 46), const Offset(104, 62), dCoral, curve: -10);
      _arrow(canvas, const Offset(236, 118), const Offset(178, 164), dSky, curve: -20);
      _roundBrush(canvas, const Offset(232, 164), s: .8, color: dMint);
      _arrow(canvas, const Offset(216, 148), const Offset(196, 118), dMint, curve: 8);
      _snow(canvas, const Offset(314, 168), dAmber, r: 11);
      _badge(canvas, 1, const Offset(216, 42), dCoral);
      _tag(canvas, '三向逆根 10 秒', const Offset(128, 30), color: dCoral);
      _badge(canvas, 2, const Offset(256, 140), dSky);
      _tag(canvas, '后脑从下往上', const Offset(288, 194), color: dSky);
      _badge(canvas, 3, const Offset(210, 130), dMint);
      _tag(canvas, '圆梳提拉 5 秒', const Offset(172, 190), color: dMint);
      _badge(canvas, 4, const Offset(292, 154), dAmber);
      _tag(canvas, '冷风 5 秒锁弧度', const Offset(280, 204), color: dAmber);
      return;
    }

    if (guideId == 'long') {
      _frontHead(canvas, const Offset(128, 110), .78);
      _longHair(canvas, const Offset(128, 110), .78);
      _dryer(canvas, const Offset(298, 78), s: .74);
      _arrow(canvas, const Offset(244, 70), const Offset(170, 52), dCoral, curve: 12);
      _arrow(canvas, const Offset(242, 84), const Offset(98, 60), dSky, curve: 18);
      _arrow(canvas, const Offset(130, 44), const Offset(96, 84), dMint, curve: -14);
      _roundBrush(canvas, const Offset(220, 140), s: .78, color: dAmber);
      _arrow(canvas, const Offset(244, 142), const Offset(238, 110), dAmber);
      _badge(canvas, 1, const Offset(212, 36), dCoral);
      _tag(canvas, '向左逆根', const Offset(164, 24), color: dCoral);
      _badge(canvas, 2, const Offset(72, 48), dSky);
      _tag(canvas, '向右逆根', const Offset(66, 88), color: dSky);
      _badge(canvas, 3, const Offset(230, 100), dMint);
      _tag(canvas, '向后逆根', const Offset(276, 110), color: dMint);
      _badge(canvas, 4, const Offset(206, 178), dAmber);
      _tag(canvas, '圆梳只托发根', const Offset(192, 202), color: dAmber);
      return;
    }

    if (guideId == 'buzz') {
      _frontHead(canvas, const Offset(136, 116), .84);
      _dryer(canvas, const Offset(300, 78), s: .76);
      _arrow(canvas, const Offset(240, 74), const Offset(188, 56), dCoral, curve: 8);
      _arrow(canvas, const Offset(234, 104), const Offset(176, 146), dSky, curve: -12);
      _arrow(canvas, const Offset(216, 128), const Offset(188, 172), dMint, curve: -10);
      _line(canvas, const Offset(190, 42), const Offset(190, 68), dAmber, width: 1.8);
      _line(canvas, const Offset(184, 42), const Offset(196, 42), dAmber, width: 1.8);
      _line(canvas, const Offset(184, 68), const Offset(196, 68), dAmber, width: 1.8);
      _badge(canvas, 1, const Offset(214, 34), dCoral);
      _tag(canvas, '前额发根向上', const Offset(150, 24), color: dCoral);
      _badge(canvas, 2, const Offset(246, 142), dSky);
      _tag(canvas, '两侧向下顺', const Offset(292, 154), color: dSky);
      _badge(canvas, 3, const Offset(164, 170), dMint);
      _tag(canvas, '掌心压发尾', const Offset(150, 196), color: dMint);
      _badge(canvas, 4, const Offset(214, 66), dAmber);
      _tag(canvas, '高度 ≤1cm', const Offset(250, 48), color: dAmber);
      return;
    }

    if (guideId == 'mullet') {
      _sideHead(canvas, const Offset(148, 112), .92, faceRight: false, hairLen: 22);
      _dryer(canvas, const Offset(302, 82), s: .76);
      _arrow(canvas, const Offset(242, 72), const Offset(176, 44), dCoral, curve: 12);
      _arrow(canvas, const Offset(230, 112), const Offset(146, 164), dSky, curve: -16);
      _arrow(canvas, const Offset(246, 142), const Offset(208, 170), dMint, curve: -10);
      _line(canvas, const Offset(152, 42), const Offset(220, 42), dAmber, dashed: true, width: 1.6);
      _badge(canvas, 1, const Offset(212, 32), dCoral);
      _tag(canvas, '向后上方', const Offset(258, 38), color: dCoral);
      _badge(canvas, 2, const Offset(124, 168), dSky);
      _tag(canvas, '后颈向下顺', const Offset(118, 194), color: dSky);
      _badge(canvas, 3, const Offset(216, 108), dMint);
      _tag(canvas, '两侧服帖', const Offset(220, 68), color: dMint);
      _badge(canvas, 4, const Offset(238, 44), dAmber);
      _tag(canvas, '不触碰顶部', const Offset(190, 20), color: dAmber);
      return;
    }

    // texture_short / fringe / slick / default
    _frontHead(canvas, const Offset(132, 116), .82);
    _dryer(canvas, const Offset(296, 86), s: .84);
    _arrow(canvas, const Offset(238, 76), const Offset(160, 52), dSky, curve: 14);
    _arrow(canvas, const Offset(240, 96), const Offset(160, 78), dCoral, curve: 8);
    _arrow(canvas, const Offset(238, 118), const Offset(178, 150), dMint, curve: -14);
    _arrow(canvas, const Offset(228, 134), const Offset(186, 172), dMint, curve: -10);
    if (guideId == 'fringe') {
      _roundBrush(canvas, const Offset(186, 132), s: .72, color: dCoral);
      _tag(canvas, '圆梳抬根', const Offset(190, 162), color: dCoral);
    }
    _snow(canvas, const Offset(318, 166), dAmber, r: 11);
    _badge(canvas, 1, const Offset(256, 54), dCoral);
    _tag(canvas,
        guideId == 'fringe' ? '风口从下往上' : guideId == 'slick' ? '风口顺分线' : '风口距发根 15cm',
        const Offset(292, 38), color: dCoral);
    _badge(canvas, 2, const Offset(192, 44), dSky);
    _tag(canvas,
        guideId == 'fringe' ? '圆梳放发根下方' : guideId == 'slick' ? '从上往下压' : '逆发根方向',
        const Offset(152, 28), color: dSky);
    _badge(canvas, 3, const Offset(214, 156), dMint);
    _tag(canvas,
        guideId == 'slick' ? '两侧贴压' : '顺发流方向',
        const Offset(254, 190), color: dMint);
    _badge(canvas, 4, const Offset(292, 152), dAmber);
    _tag(canvas, '冷风 5 秒锁形', const Offset(270, 208), color: dAmber);
  }

  // ---------------------------------------------------------------- 05 发流方向

  void _comb(Canvas canvas, Offset c, {double s = 1, Color color = dMint}) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(s, s);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-26, -8, 52, 14),
        const Radius.circular(6),
      ),
      Paint()..color = color.withOpacity(.35),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-26, -8, 52, 14),
        const Radius.circular(6),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = color,
    );
    for (double x = -22; x <= 22; x += 6) {
      canvas.drawLine(
        Offset(x, 6),
        Offset(x, 22),
        Paint()
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
    }
    canvas.restore();
  }

  void _paintDirection(Canvas canvas) {
    switch (guideId) {
      case 'slick':
        _topHead(canvas, const Offset(146, 108), .94);
        _line(canvas, const Offset(146, 164), const Offset(160, 48), dCoral, dashed: true, width: 2);
        _badge(canvas, 1, const Offset(128, 176), dCoral);
        _tag(canvas, '沿分线梳开', const Offset(102, 194), color: dCoral);
        _arrow(canvas, const Offset(170, 94), const Offset(242, 48), dSky, curve: -18);
        _badge(canvas, 2, const Offset(250, 74), dSky);
        _tag(canvas, '长侧后上', const Offset(284, 54), color: dSky);
        _arrow(canvas, const Offset(168, 128), const Offset(238, 168), dMint, curve: 14);
        _badge(canvas, 3, const Offset(254, 144), dMint);
        _tag(canvas, '短侧后下', const Offset(290, 180), color: dMint);
        _line(canvas, const Offset(184, 118), const Offset(204, 146), dAmber, width: 1.6);
        _line(canvas, const Offset(204, 118), const Offset(184, 146), dAmber, width: 1.6);
        _badge(canvas, 4, const Offset(178, 66), dAmber);
        _tag(canvas, '边界不交叉', const Offset(226, 190), color: dAmber);
        break;
      case 'mullet':
        _sideHead(canvas, const Offset(156, 112), .9, faceRight: false, hairLen: 24);
        _arrow(canvas, const Offset(142, 74), const Offset(204, 42), dCoral, curve: 14);
        _badge(canvas, 1, const Offset(126, 56), dCoral);
        _tag(canvas, '顶部向后上方', const Offset(128, 36), color: dCoral);
        _arrow(canvas, const Offset(132, 134), const Offset(100, 176), dSky, curve: 10);
        _badge(canvas, 2, const Offset(86, 160), dSky);
        _tag(canvas, '后颈向下', const Offset(96, 194), color: dSky);
        _line(canvas, const Offset(206, 92), const Offset(236, 126), dMint, dashed: true, width: 2);
        _badge(canvas, 3, const Offset(252, 102), dMint);
        _tag(canvas, '交界不粘连', const Offset(280, 140), color: dMint);
        _line(canvas, const Offset(164, 52), const Offset(168, 86), dAmber, dashed: true, width: 1.4);
        _line(canvas, const Offset(160, 86), const Offset(176, 86), dAmber, width: 1.6);
        _badge(canvas, 4, const Offset(240, 60), dAmber);
        _tag(canvas, '侧区不再动', const Offset(290, 76), color: dAmber);
        break;
      case 'fringe':
        _frontHead(canvas, const Offset(160, 114), .82);
        _arrow(canvas, const Offset(160, 82), const Offset(160, 40), dCoral);
        _badge(canvas, 1, const Offset(142, 46), dCoral);
        _tag(canvas, '中间束向上', const Offset(188, 22), color: dCoral);
        _arrow(canvas, const Offset(124, 92), const Offset(156, 76), dSky, curve: 8);
        _badge(canvas, 2, const Offset(112, 72), dSky);
        _tag(canvas, '左束向内', const Offset(90, 96), color: dSky);
        _arrow(canvas, const Offset(198, 92), const Offset(230, 112), dMint, curve: -8);
        _badge(canvas, 3, const Offset(244, 108), dMint);
        _tag(canvas, '右束向外', const Offset(280, 128), color: dMint);
        canvas.drawArc(
          const Rect.fromLTWH(114, 58, 92, 62),
          math.pi * 1.1,
          math.pi * .8,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round
            ..color = dAmber,
        );
        _badge(canvas, 4, const Offset(246, 166), dAmber);
        _tag(canvas, '连接补吹 3 秒', const Offset(208, 196), color: dAmber);
        break;
      case 'long':
        _frontHead(canvas, const Offset(126, 108), .76);
        _longHair(canvas, const Offset(126, 108), .76);
        _comb(canvas, const Offset(244, 88), s: 1.05, color: dAmber);
        _arrow(canvas, const Offset(126, 52), const Offset(126, 92), dCoral, width: 2.4);
        _badge(canvas, 1, const Offset(104, 68), dCoral);
        _tag(canvas, '从发根开始', const Offset(186, 28), color: dCoral);
        _arrow(canvas, const Offset(148, 100), const Offset(142, 172), dSky, curve: 8);
        _badge(canvas, 2, const Offset(170, 152), dSky);
        _tag(canvas, '风口跟随向下', const Offset(204, 178), color: dSky);
        _arrow(canvas, const Offset(104, 100), const Offset(100, 172), dMint, curve: -6);
        _badge(canvas, 3, const Offset(80, 148), dMint);
        _tag(canvas, '每束 8-10 秒', const Offset(82, 196), color: dMint);
        _arrow(canvas, const Offset(242, 130), const Offset(242, 180), dAmber);
        _badge(canvas, 4, const Offset(266, 140), dAmber);
        _tag(canvas, '方向一致不逆吹', const Offset(270, 200), color: dAmber);
        break;
      case 'updo':
        _updoBase(canvas, const Offset(162, 108), 1.0);
        _line(canvas, const Offset(92, 122), const Offset(76, 160), dCoral, width: 2.4);
        _line(canvas, const Offset(232, 122), const Offset(248, 160), dCoral, width: 2.4);
        _badge(canvas, 1, const Offset(76, 108), dCoral);
        _tag(canvas, '脸周碎发', const Offset(66, 180), color: dCoral);
        _line(canvas, const Offset(104, 98), const Offset(94, 142), dSky, width: 2, opacity: .8);
        _badge(canvas, 2, const Offset(118, 176), dSky);
        _tag(canvas, '保留 1-2 缕', const Offset(140, 200), color: dSky);
        _arrow(canvas, const Offset(162, 150), const Offset(162, 182), dMint);
        _badge(canvas, 3, const Offset(190, 176), dMint);
        _tag(canvas, '后颈向下压', const Offset(238, 196), color: dMint);
        canvas.drawCircle(
          const Offset(162, 132),
          36,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8
            ..color = dAmber.withOpacity(.85),
        );
        _cross(canvas, const Offset(204, 64), r: 8, color: dAmber);
        _badge(canvas, 4, const Offset(226, 58), dAmber);
        _tag(canvas, '不压盘发主体', const Offset(268, 82), color: dAmber);
        break;
      default:
        _topHead(canvas, const Offset(146, 108), .94);
        _arrow(canvas, const Offset(136, 76), const Offset(90, 134), dCoral, curve: -14);
        _badge(canvas, 1, const Offset(150, 58), dCoral);
        _tag(canvas, '后区向下', const Offset(114, 40), color: dCoral);
        _arrow(canvas, const Offset(184, 72), const Offset(242, 118), dSky, curve: 16);
        _badge(canvas, 2, const Offset(214, 58), dSky);
        _tag(canvas, '两侧后压', const Offset(258, 72), color: dSky);
        _arrow(canvas, const Offset(148, 152), const Offset(92, 180), dMint, curve: 12);
        _badge(canvas, 3, const Offset(152, 172), dMint);
        _tag(canvas, '前区最后', const Offset(104, 200), color: dMint);
        _arrow(canvas, const Offset(196, 150), const Offset(244, 176), dAmber, curve: -12);
        _badge(canvas, 4, const Offset(224, 186), dAmber);
        _tag(canvas, '鬓角收外层', const Offset(278, 166), color: dAmber);
        break;
    }
  }

  // ---------------------------------------------------------------- 06 上产品

  void _palm(Canvas canvas, Offset c, {double s = 1, Color color = _skin}) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(s, s);
    final RRect palm = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-32, -24, 64, 62),
      const Radius.circular(22),
    );
    canvas.drawRRect(palm, Paint()..color = color);
    canvas.drawRRect(
      palm,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = _skinDark,
    );
    for (int i = 0; i < 4; i++) {
      final double x = -24.5 + i * 13.5;
      final double h = (i == 1 || i == 2) ? 34 : 27;
      final RRect f = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, -24 - h, 10.5, h + 14),
        const Radius.circular(5.5),
      );
      canvas.drawRRect(f, Paint()..color = color);
      canvas.drawRRect(
        f,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = _skinDark,
      );
    }
    canvas.save();
    canvas.translate(-30, 6);
    canvas.rotate(-.62);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-22, -5.5, 27, 11),
        const Radius.circular(6),
      ),
      Paint()..color = color,
    );
    canvas.restore();
    canvas.drawPath(
      Path()
        ..moveTo(-15, 6)
        ..quadraticBezierTo(0, 19, 15, 6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = _skinDark.withOpacity(.7),
    );
    canvas.restore();
  }

  void _blob(Canvas canvas, Offset c, double r, Color color) {
    final Path p = Path()
      ..moveTo(c.dx - r, c.dy)
      ..cubicTo(c.dx - r * 1.1, c.dy - r, c.dx - r * .2, c.dy - r * 1.1, c.dx, c.dy - r * .9)
      ..cubicTo(c.dx + r * .4, c.dy - r * .7, c.dx + r * 1.1, c.dy - r * .8, c.dx + r, c.dy)
      ..cubicTo(c.dx + r * .9, c.dy + r, c.dx, c.dy + r * .9, c.dx - r * .2, c.dy + r * .8)
      ..close();
    canvas.drawPath(p, Paint()..color = color.withOpacity(.5));
    canvas.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = color,
    );
    canvas.drawCircle(
      Offset(c.dx - r * .3, c.dy - r * .3),
      r * .22,
      Paint()..color = Colors.white.withOpacity(.6),
    );
  }

  void _tuft(
    Canvas canvas,
    Offset base,
    double h,
    double w,
    double angle, {
    Color color = _hairLight,
    Color? outline,
  }) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(angle);
    final Path p = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-w, -h * .55, 0, -h)
      ..quadraticBezierTo(w, -h * .55, 0, 0)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
    canvas.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = outline ?? color.withOpacity(.9),
    );
    canvas.restore();
  }

  void _pinchFingers(Canvas canvas, Offset tip, {Color color = _skin}) {
    // 上下两指捏住发束：指尖朝左，tip 为捏合点
    for (int i = 0; i < 2; i++) {
      canvas.save();
      canvas.translate(tip.dx + 14, tip.dy + (i == 0 ? -9 : 9));
      canvas.rotate(i == 0 ? .55 : -.55);
      final RRect f = RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, -5, 34, 10),
        const Radius.circular(5),
      );
      canvas.drawRRect(f, Paint()..color = color);
      canvas.drawRRect(
        f,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = _skinDark,
      );
      canvas.restore();
    }
    canvas.drawCircle(tip, 3, Paint()..color = color);
  }

  void _paintProduct(Canvas canvas) {
    String qty;
    String s2;
    String s3;
    String s4;
    switch (guideId) {
      case 'fringe':
        qty = '米粒大小发蜡';
        s2 = '两掌搓 5 秒';
        s3 = '指尖只捏发尾';
        s4 = '余量带过不补量';
        break;
      case 'slick':
        qty = '葡萄大小发油';
        s2 = '搓热 10 秒';
        s3 = '梳子蘸指缝';
        s4 = '梳进发丝不滴油';
        break;
      case 'buzz':
        qty = '半粒黄豆发泥';
        s2 = '掌心搓匀';
        s3 = '只带发际边缘';
        s4 = '不碰顶部发根';
        break;
      case 'men_perm':
        qty = '1 泵弹力素';
        s2 = '搓成水感';
        s3 = '从发尾托抓';
        s4 = '不堆发根';
        break;
      case 'women_waves':
        qty = '1-2 滴发油';
        s2 = '指腹搓开';
        s3 = '只捏发尾外层';
        s4 = '不碰发根';
        break;
      case 'bob':
        qty = '1 滴发油';
        s2 = '搓到无油珠';
        s3 = '顺内扣带发尾';
        s4 = '不反拉发尾';
        break;
      case 'long':
        qty = '1-2 滴发油';
        s2 = '搓成薄膜';
        s3 = '只带最后 10cm';
        s4 = '不抹到发根';
        break;
      default:
        qty = '黄豆大小发泥';
        s2 = '搓到全透明';
        s3 = '指缝带发尾';
        s4 = '薄膜无白屑';
        break;
    }
    // 1 取量
    _blob(canvas, const Offset(78, 58), 9, dCoral);
    _badge(canvas, 1, const Offset(56, 44), dCoral);
    _tag(canvas, qty, const Offset(146, 34), color: dCoral);
    // 2 掌心乳化：环形搓开箭头
    _palm(canvas, const Offset(104, 140), s: .9);
    _blob(canvas, const Offset(104, 132), 8, dSky);
    final Paint ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..color = dSky;
    canvas.drawArc(
      const Rect.fromLTWH(48, 78, 112, 112),
      math.pi * 1.08,
      math.pi * .62,
      false,
      ring,
    );
    canvas.drawArc(
      const Rect.fromLTWH(48, 78, 112, 112),
      math.pi * .08,
      math.pi * .62,
      false,
      ring,
    );
    final Offset arcTip1 = const Offset(104, 134) + Offset(math.cos(-.02) * 56, math.sin(-.02) * 56);
    _arrowHead(canvas, arcTip1, -.9, dSky, size: 8);
    final Offset arcTip2 = const Offset(104, 134) + Offset(math.cos(math.pi * .86) * 56, math.sin(math.pi * .86) * 56);
    _arrowHead(canvas, arcTip2, math.pi * .3, dSky, size: 8);
    _badge(canvas, 2, const Offset(172, 132), dSky);
    _tag(canvas, s2, const Offset(104, 204), color: dSky);
    // 3 指缝/发尾带到发丝
    _tuft(canvas, const Offset(282, 108), 46, 11, .12, color: _hairLight);
    _pinchFingers(canvas, const Offset(266, 76));
    canvas.drawCircle(const Offset(282, 86), 5, Paint()..color = dMint.withOpacity(.35));
    _badge(canvas, 3, const Offset(224, 66), dMint);
    _tag(canvas, s3, const Offset(276, 34), color: dMint);
    // 4 薄膜/无白屑/不滴油检查
    final RRect card = RRect.fromRectAndRadius(
      const Rect.fromLTWH(212, 128, 128, 66),
      const Radius.circular(12),
    );
    canvas.drawRRect(card, Paint()..color = Colors.white.withOpacity(.06));
    canvas.drawRRect(
      card,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = dAmber.withOpacity(.55),
    );
    for (int i = 0; i < 3; i++) {
      final double y = 146 + i * 13;
      canvas.drawPath(
        Path()
          ..moveTo(224, y)
          ..quadraticBezierTo(252, y - 5, 280, y),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..color = _hairLight,
      );
    }
    _check(canvas, const Offset(304, 160), color: dAmber, r: 9);
    _cross(canvas, const Offset(304, 182), color: dCoral, r: 7);
    _drop(canvas, const Offset(252, 186), .55, dCoral);
    _badge(canvas, 4, const Offset(212, 142), dAmber);
    _tag(canvas, s4, const Offset(270, 208), color: dAmber);
  }

  // ---------------------------------------------------------------- 07 抓纹理

  void _paintTexture(Canvas canvas) {
    if (guideId == 'women_waves') {
      _frontHead(canvas, const Offset(122, 108), .78);
      _longHair(canvas, const Offset(122, 108), .78);
      for (int i = 0; i < 3; i++) {
        final double x = 92 + i * 30;
        canvas.drawPath(
          Path()
            ..moveTo(x, 132)
            ..cubicTo(x - 9, 150, x + 9, 164, x - 3, 186),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round
            ..color = dSky.withOpacity(.65),
        );
      }
      _arrow(canvas, const Offset(78, 192), const Offset(78, 122), dCoral, width: 2.4, curve: 8);
      _badge(canvas, 1, const Offset(58, 196), dCoral);
      _tag(canvas, '从发尾开始', const Offset(78, 210), color: dCoral);
      // 宽齿梳
      canvas.save();
      canvas.translate(282, 96);
      canvas.rotate(.2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-30, -9, 60, 16), const Radius.circular(7)),
        Paint()..color = dSky.withOpacity(.28),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-30, -9, 60, 16), const Radius.circular(7)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = dSky,
      );
      for (double x = -25; x <= 25; x += 10) {
        canvas.drawLine(
          Offset(x, 7),
          Offset(x, 30),
          Paint()
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round
            ..color = dSky,
        );
      }
      canvas.restore();
      _arrow(canvas, const Offset(268, 150), const Offset(230, 176), dMint, curve: 12);
      _badge(canvas, 2, const Offset(258, 54), dSky);
      _tag(canvas, '向上梳 2-3 次', const Offset(284, 36), color: dSky);
      _cross(canvas, const Offset(162, 62), color: dMint, r: 8);
      _badge(canvas, 3, const Offset(184, 48), dMint);
      _tag(canvas, '不从发根硬拉', const Offset(272, 196), color: dMint);
      _palm(canvas, const Offset(300, 166), s: .42);
      _badge(canvas, 4, const Offset(330, 132), dAmber);
      _tag(canvas, '托住发尾', const Offset(252, 210), color: dAmber);
      return;
    }
    if (guideId == 'buzz') {
      _frontHead(canvas, const Offset(128, 116), .84);
      // 前额 3 小束
      for (int i = 0; i < 3; i++) {
        final double x = 110 + i * 18;
        final double h = i == 1 ? 17 : 12 + i * 2;
        _tuft(canvas, Offset(x, 64), h, 5.5 + i * .8, (i - 1) * .18,
            color: _hairLight, outline: dCoral.withOpacity(.8));
      }
      _badge(canvas, 1, const Offset(88, 46), dCoral);
      _tag(canvas, '前额 3 束', const Offset(78, 24), color: dCoral);
      // 高度标尺 ≤1cm
      _line(canvas, const Offset(172, 64), const Offset(172, 48), dSky, width: 1.8);
      _line(canvas, const Offset(166, 64), const Offset(178, 64), dSky, width: 1.8);
      _line(canvas, const Offset(166, 48), const Offset(178, 48), dSky, width: 1.8);
      _badge(canvas, 2, const Offset(192, 44), dSky);
      _tag(canvas, '高度 ≤1cm', const Offset(244, 30), color: dSky);
      // 只捏发尾
      _pinchFingers(canvas, const Offset(212, 92));
      _tuft(canvas, const Offset(206, 96), 16, 4.5, -.3, color: _hairLight, outline: dMint);
      _badge(canvas, 3, const Offset(264, 94), dMint);
      _tag(canvas, '只捏发尾', const Offset(276, 126), color: dMint);
      // 大小差异对照
      _tuft(canvas, const Offset(96, 146), 15, 4, -.15, color: _hairLight, outline: dAmber);
      _tuft(canvas, const Offset(120, 146), 22, 7, .05, color: _hairLight, outline: dAmber);
      _tuft(canvas, const Offset(150, 146), 12, 5, .25, color: _hairLight, outline: dAmber);
      _badge(canvas, 4, const Offset(176, 152), dAmber);
      _tag(canvas, '大小略有差异', const Offset(266, 166), color: dAmber);
      return;
    }
    if (guideId == 'slick') {
      _frontHead(canvas, const Offset(132, 116), .84);
      for (int i = 0; i < 4; i++) {
        canvas.drawPath(
          Path()
            ..moveTo(104 + i * 14, 66 + i * 2)
            ..quadraticBezierTo(150 + i * 2, 58 + i * 4, 158 + i * 2, 114),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round
            ..color = dSky.withOpacity(.45),
        );
      }
      // 1 发尾轻收
      _tuft(canvas, const Offset(204, 134), 34, 9, .5, color: _hairLight, outline: dCoral);
      _pinchFingers(canvas, const Offset(224, 158));
      _badge(canvas, 1, const Offset(190, 148), dCoral);
      _tag(canvas, '发尾轻收', const Offset(188, 194), color: dCoral);
      // 2 不翘成钩
      _arrow(canvas, const Offset(256, 138), const Offset(252, 104), dMint, curve: 14);
      _cross(canvas, const Offset(256, 96), color: dMint, r: 8);
      _badge(canvas, 2, const Offset(282, 116), dMint);
      _tag(canvas, '不翘成钩', const Offset(302, 150), color: dMint);
      // 3 保留光泽
      canvas.drawCircle(const Offset(252, 56), 9, Paint()..color = dAmber.withOpacity(.25));
      for (int i = 0; i < 4; i++) {
        final double a = i * math.pi / 4;
        canvas.drawLine(
          const Offset(252, 56) + Offset(math.cos(a) * 12, math.sin(a) * 12),
          const Offset(252, 56) + Offset(math.cos(a) * 17, math.sin(a) * 17),
          Paint()
            ..strokeWidth = 1.8
            ..strokeCap = StrokeCap.round
            ..color = dAmber,
        );
      }
      _badge(canvas, 3, const Offset(228, 44), dAmber);
      _tag(canvas, '保留光泽', const Offset(286, 26), color: dAmber);
      // 4 无白屑不滴油
      _check(canvas, const Offset(296, 192), color: dSky, r: 8);
      _cross(canvas, const Offset(318, 192), color: dCoral, r: 7);
      _badge(canvas, 4, const Offset(272, 174), dSky);
      _tag(canvas, '无白屑不滴油', const Offset(300, 212), color: dSky);
      return;
    }
    if (guideId == 'mullet') {
      _sideHead(canvas, const Offset(142, 112), .92, faceRight: false, hairLen: 26);
      for (int i = 0; i < 5; i++) {
        _tuft(canvas, Offset(128 + i * 12, 66 - i * 3), 20 + (i % 2) * 6, 6.5, -.08 + i * .06,
            color: _hairLight, outline: dCoral.withOpacity(.75));
      }
      _badge(canvas, 1, const Offset(112, 44), dCoral);
      _tag(canvas, '顶部 5-6 束', const Offset(160, 24), color: dCoral);
      // 后颈 1 滴发油
      _bottle(canvas, const Offset(232, 150), dSky, s: 1);
      _drop(canvas, const Offset(232, 184), .7, dSky);
      _badge(canvas, 2, const Offset(256, 130), dSky);
      _tag(canvas, '后颈 1 滴发油', const Offset(292, 110), color: dSky);
      _cross(canvas, const Offset(238, 76), color: dMint, r: 8);
      _badge(canvas, 3, const Offset(260, 62), dMint);
      _tag(canvas, '后颈不碰顶部', const Offset(298, 42), color: dMint);
      _arrow(canvas, const Offset(94, 116), const Offset(94, 76), dAmber, width: 2.4, curve: 10);
      _check(canvas, const Offset(74, 124), color: dAmber, r: 7);
      _badge(canvas, 4, const Offset(60, 92), dAmber);
      _tag(canvas, '保留顶部体积', const Offset(84, 150), color: dAmber);
      return;
    }
    if (guideId == 'men_perm') {
      _frontHead(canvas, const Offset(130, 116), .84);
      for (int i = 0; i < 6; i++) {
        final double a = -math.pi * .92 + i * .3;
        final Offset p = Offset(130 + math.cos(a) * 38, 116 + math.sin(a) * 44);
        canvas.drawCircle(p, 8.5, Paint()..color = _hairLight);
        canvas.drawCircle(p, 5.5, Paint()..color = _hair);
      }
      // 1 轻抖发根
      _arrow(canvas, const Offset(162, 96), const Offset(190, 78), dCoral, curve: -10);
      _arrow(canvas, const Offset(164, 106), const Offset(194, 96), dCoral, curve: -6);
      _badge(canvas, 1, const Offset(190, 62), dCoral);
      _tag(canvas, '轻抖发根', const Offset(236, 50), color: dCoral);
      // 2 保留卷束
      _badge(canvas, 2, const Offset(68, 78), dSky);
      _tag(canvas, '保留卷束', const Offset(74, 108), color: dSky);
      // 3 不补产品
      _bottle(canvas, const Offset(300, 108), dMint, s: .9);
      _cross(canvas, const Offset(292, 100), color: dMint, r: 8);
      _badge(canvas, 3, const Offset(322, 82), dMint);
      _tag(canvas, '不补产品', const Offset(300, 148), color: dMint);
      // 4 无白屑
      _check(canvas, const Offset(266, 180), color: dAmber, r: 9);
      _badge(canvas, 4, const Offset(240, 168), dAmber);
      _tag(canvas, '无白屑', const Offset(296, 200), color: dAmber);
      return;
    }

    // texture_short / fringe / long / bob / default
    _frontHead(canvas, const Offset(134, 118), .82);
    final List<List<double>> tufts = <List<double>>[
      <double>[96, 86, 30, 11, -.42],
      <double>[112, 72, 22, 8, -.22],
      <double>[134, 66, 34, 13, .04],
      <double>[154, 74, 24, 8, .26],
      <double>[168, 90, 30, 10, .46],
      <double>[176, 106, 22, 8, .62],
    ];
    for (final List<double> t in tufts) {
      _tuft(
        canvas,
        Offset(t[0], t[1]),
        t[2],
        t[3],
        t[4],
        color: _hairLight,
        outline: dSky.withOpacity(.75),
      );
    }
    // 1 发束宽度 1-2cm
    _line(canvas, const Offset(120, 52), const Offset(146, 46), dCoral, width: 1.8);
    _line(canvas, const Offset(120, 48), const Offset(120, 56), dCoral, width: 1.8);
    _line(canvas, const Offset(146, 42), const Offset(146, 50), dCoral, width: 1.8);
    _badge(canvas, 1, const Offset(92, 118), dCoral);
    _tag(canvas, '每束 1-2cm', const Offset(56, 90), color: dCoral);
    // 2 大小不一
    _badge(canvas, 2, const Offset(64, 70), dSky);
    _tag(canvas, '大小不一', const Offset(58, 42), color: dSky);
    // 3 只捏发尾中段
    _tuft(canvas, const Offset(204, 132), 34, 9, .55, color: _hairLight, outline: dMint);
    _pinchFingers(canvas, const Offset(222, 156));
    _badge(canvas, 3, const Offset(190, 148), dMint);
    _tag(canvas, '只捏发尾中段', const Offset(138, 204), color: dMint);
    // 4 方向交错 5-7 束
    _arrow(canvas, const Offset(248, 128), const Offset(262, 160), dAmber, curve: 10);
    _arrow(canvas, const Offset(286, 128), const Offset(272, 160), dAmber, curve: -10);
    _badge(canvas, 4, const Offset(226, 172), dAmber);
    _tag(canvas, '方向交错 5-7 束', const Offset(298, 188), color: dAmber);
  }

  // ---------------------------------------------------------------- 08 卷度 / 内扣

  void _curlingRod(Canvas canvas, Offset c, {double s = 1, Color color = dCoral}) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(s, s);
    final RRect barrel = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-11, -52, 22, 78),
      const Radius.circular(11),
    );
    canvas.drawRRect(barrel, Paint()..color = color.withOpacity(.26));
    canvas.drawRRect(
      barrel,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = color,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(9, -34, 8, 44),
        const Radius.circular(4),
      ),
      Paint()..color = color.withOpacity(.6),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-8, 26, 16, 42),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFF2B3A52),
    );
    canvas.drawCircle(const Offset(0, 68), 7, Paint()..color = color.withOpacity(.35));
    canvas.restore();
  }

  void _paintCurl(Canvas canvas) {
    if (guideId == 'bob') {
      _frontHead(canvas, const Offset(120, 108), .78);
      _bobHair(canvas, const Offset(120, 108), .78);
      _roundBrush(canvas, const Offset(174, 158), s: .76, color: dCoral);
      // 脸周向内半圈弧线
      canvas.drawArc(
        const Rect.fromLTWH(118, 134, 36, 36),
        math.pi * .15,
        math.pi * .72,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..color = dSky,
      );
      _arrowHead(canvas, const Offset(132, 142), -math.pi * .5, dSky, size: 7);
      // 热风波纹
      for (int i = 0; i < 3; i++) {
        canvas.drawPath(
          Path()
            ..moveTo(196 + i * 9, 86)
            ..quadraticBezierTo(190 + i * 9, 100, 198 + i * 9, 112)
            ..quadraticBezierTo(206 + i * 9, 124, 198 + i * 9, 138),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8
            ..strokeCap = StrokeCap.round
            ..color = dCoral.withOpacity(.8),
        );
      }
      _badge(canvas, 1, const Offset(226, 72), dCoral);
      _tag(canvas, '圆梳+热风 6 秒', const Offset(278, 46), color: dCoral);
      _badge(canvas, 2, const Offset(126, 184), dSky);
      _tag(canvas, '脸周向内半圈', const Offset(128, 206), color: dSky);
      _arrow(canvas, const Offset(80, 142), const Offset(54, 166), dMint, curve: 8);
      _badge(canvas, 3, const Offset(66, 132), dMint);
      _tag(canvas, '后区向外半圈', const Offset(70, 196), color: dMint);
      _snow(canvas, const Offset(312, 158), dAmber, r: 12);
      _badge(canvas, 4, const Offset(290, 140), dAmber);
      _tag(canvas, '冷却 3 秒', const Offset(318, 204), color: dAmber);
      return;
    }
    if (guideId == 'long') {
      _frontHead(canvas, const Offset(118, 102), .76);
      _longHair(canvas, const Offset(118, 102), .76);
      _roundBrush(canvas, const Offset(168, 166), s: .7, color: dCoral);
      // 脸周 3cm 发束高亮
      _line(canvas, const Offset(146, 136), const Offset(154, 166), dSky, width: 5, opacity: .45);
      _line(canvas, const Offset(146, 134), const Offset(146, 140), dSky, width: 1.8);
      _line(canvas, const Offset(154, 164), const Offset(154, 170), dSky, width: 1.8);
      // 热风
      for (int i = 0; i < 3; i++) {
        canvas.drawPath(
          Path()
            ..moveTo(190 + i * 8, 118)
            ..quadraticBezierTo(184 + i * 8, 130, 192 + i * 8, 142)
            ..quadraticBezierTo(200 + i * 8, 152, 192 + i * 8, 162),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8
            ..strokeCap = StrokeCap.round
            ..color = dMint.withOpacity(.85),
        );
      }
      _badge(canvas, 1, const Offset(190, 150), dCoral);
      _tag(canvas, '只取 3cm 发束', const Offset(252, 132), color: dCoral);
      _badge(canvas, 2, const Offset(190, 190), dSky);
      _tag(canvas, '圆梳托发尾带半圈', const Offset(270, 204), color: dSky);
      _badge(canvas, 3, const Offset(214, 104), dMint);
      _tag(canvas, '热风 5 秒', const Offset(260, 84), color: dMint);
      _snow(canvas, const Offset(314, 152), dAmber, r: 12);
      _badge(canvas, 4, const Offset(290, 142), dAmber);
      _tag(canvas, '冷却 3 秒', const Offset(318, 196), color: dAmber);
      return;
    }
    // women_waves / men_perm / default：卷棒
    _sideHead(canvas, const Offset(112, 108), .9, hairLen: 38);
    // 发束从发中延伸向卷棒
    canvas.drawPath(
      Path()
        ..moveTo(158, 92)
        ..quadraticBezierTo(188, 104, 206, 128)
        ..quadraticBezierTo(212, 140, 206, 152),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = _hairLight,
    );
    _curlingRod(canvas, const Offset(224, 126), s: .84, color: dCoral);
    // 缠绕发束
    final Path wrap = Path();
    for (int i = 0; i <= 34; i++) {
      final double y = 92 + i * 1.7;
      final double x = 224 + math.sin(i * .52) * 15;
      if (i == 0) {
        wrap.moveTo(x, y);
      } else {
        wrap.lineTo(x, y);
      }
    }
    canvas.drawPath(
      wrap,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..color = dSky,
    );
    _arrowHead(canvas, const Offset(210, 148), math.pi * .7, dSky, size: 7);
    _thermometer(canvas, const Offset(322, 74), dCoral);
    _badge(canvas, 1, const Offset(190, 62), dCoral);
    _tag(canvas, '26-32mm · ≤180℃', const Offset(292, 36), color: dCoral);
    // 3cm 发束标尺
    _line(canvas, const Offset(150, 150), const Offset(166, 150), dSky, width: 1.8);
    _line(canvas, const Offset(150, 146), const Offset(150, 154), dSky, width: 1.8);
    _line(canvas, const Offset(166, 146), const Offset(166, 154), dSky, width: 1.8);
    _badge(canvas, 2, const Offset(150, 182), dSky);
    _tag(canvas, '3cm 从发中开始', const Offset(136, 204), color: dSky);
    _clock(canvas, const Offset(314, 140), label: '停留 6-8 秒', color: dMint, r: 14);
    _badge(canvas, 3, const Offset(286, 124), dMint);
    _snow(canvas, const Offset(222, 186), dAmber, r: 11);
    _badge(canvas, 4, const Offset(196, 186), dAmber);
    _tag(canvas, '冷却再放开', const Offset(270, 204), color: dAmber);
  }

  // ---------------------------------------------------------------- 09 定型喷雾

  void _paintSpray(Canvas canvas) {
    String dist;
    String note2;
    String note4;
    switch (guideId) {
      case 'buzz':
        dist = '30cm · 只喷前额 1 下';
        note2 = '不喷两侧后颈';
        note4 = '冷却后查前额';
        break;
      case 'fringe':
        dist = '20-25cm · 刘海 1-2 下';
        note2 = '每束 1 下不喷根';
        note4 = '冷却后托发尾';
        break;
      case 'slick':
        dist = '25-30cm · 全头 2-3 下';
        note2 = '均匀覆盖分线';
        note4 = '冷却后查分线';
        break;
      case 'mullet':
        dist = '25cm · 顶部 2 下、侧区 1 下';
        note2 = '不喷后颈';
        note4 = '冷却后查过渡';
        break;
      case 'men_perm':
        dist = '30cm · 全头 2-3 下';
        note2 = '不喷发根';
        note4 = '冷却后托卷束';
        break;
      case 'women_waves':
        dist = '30cm · 全头 3-4 下';
        note2 = '每区 1 下不喷根';
        note4 = '冷却后托波浪';
        break;
      case 'bob':
        dist = '30cm · 脸周与后区各 1 下';
        note2 = '不喷发根防塌';
        note4 = '冷却后托内扣';
        break;
      case 'updo':
        dist = '30cm · 盘发与后颈 2-3 下';
        note2 = '不喷满脸周';
        note4 = '冷却后查发夹';
        break;
      default:
        dist = '25cm · 每区 1 下';
        note2 = '均匀覆盖不喷根';
        note4 = '冷却后查白屑';
        break;
    }
    _frontHead(canvas, const Offset(106, 116), .8);
    _sprayBottle(canvas, const Offset(312, 154), s: 1.28, color: dSky);
    _mist(canvas, const Offset(284, 118), const Offset(146, 76), dSky, count: 28);
    // 距离标注线
    _line(canvas, const Offset(160, 132), const Offset(284, 132), dCoral, dashed: true, width: 1.8);
    _line(canvas, const Offset(160, 124), const Offset(160, 140), dCoral, width: 1.8);
    _line(canvas, const Offset(284, 124), const Offset(284, 140), dCoral, width: 1.8);
    _badge(canvas, 1, const Offset(216, 108), dCoral);
    _tag(canvas, dist, const Offset(220, 152), color: dCoral);
    // 每区 1 下：目标区标记
    final Paint zone = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = dSky.withOpacity(.85);
    canvas.drawCircle(const Offset(106, 62), 11, zone);
    canvas.drawCircle(const Offset(74, 100), 8, zone);
    canvas.drawCircle(const Offset(140, 100), 8, zone);
    _check(canvas, const Offset(106, 62), color: dSky, r: 6);
    _badge(canvas, 2, const Offset(196, 52), dSky);
    _tag(canvas, note2, const Offset(256, 30), color: dSky);
    // 避开眼睛与发根
    _cross(canvas, const Offset(126, 116), color: dMint, r: 9);
    _cross(canvas, const Offset(106, 86), color: dMint, r: 7);
    _badge(canvas, 3, const Offset(68, 164), dMint);
    _tag(canvas, '避开眼睛与发根', const Offset(90, 200), color: dMint);
    // 冷却 10 秒再检查
    _clock(canvas, const Offset(298, 68), label: '冷却 10 秒', color: dAmber, r: 14);
    _badge(canvas, 4, const Offset(272, 58), dAmber);
    _tag(canvas, note4, const Offset(298, 208), color: dAmber);
  }

  // ---------------------------------------------------------------- 10 四向检查

  void _paintInspect(Canvas canvas) {
    const List<Rect> cards = <Rect>[
      Rect.fromLTWH(16, 12, 158, 94),
      Rect.fromLTWH(186, 12, 158, 94),
      Rect.fromLTWH(16, 114, 158, 94),
      Rect.fromLTWH(186, 114, 158, 94),
    ];
    const List<Offset> heads = <Offset>[
      Offset(95, 56),
      Offset(265, 56),
      Offset(95, 158),
      Offset(265, 158),
    ];
    const List<String> labels = <String>['正面', '左侧', '右侧', '后脑'];
    const List<Color> colors = <Color>[dCoral, dSky, dMint, dAmber];
    for (int i = 0; i < 4; i++) {
      final Rect r = cards[i];
      final RRect rr = RRect.fromRectAndRadius(r, const Radius.circular(14));
      canvas.drawRRect(rr, Paint()..color = Colors.white.withOpacity(.05));
      canvas.drawRRect(
        rr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = colors[i].withOpacity(.55),
      );
      _miniHead(canvas, heads[i], .72, i, glow: colors[i]);
      _badge(canvas, i + 1, Offset(r.left + 18, r.top + 18), colors[i]);
      _check(canvas, Offset(r.right - 18, r.top + 18), color: colors[i], r: 8);
      _tag(
        canvas,
        labels[i],
        Offset(r.center.dx, r.bottom - 12),
        color: colors[i],
      );
    }
  }

  // ---------------------------------------------------------------- 11 盘发固定

  void _bobbyPin(Canvas canvas, Offset c, {double angle = -.5, double s = 1, Color color = dAmber}) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    canvas.scale(s, s);
    final Paint p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawLine(const Offset(-16, -4), const Offset(16, -4), p);
    canvas.drawLine(const Offset(-16, 4), const Offset(12, 4), p);
    canvas.drawArc(
      const Rect.fromLTWH(-20, -8, 8, 16),
      math.pi * .5,
      math.pi,
      false,
      p,
    );
    canvas.restore();
  }

  void _paintPin(Canvas canvas) {
    if (stepTitle.contains('倒梳')) {
      _updoBase(canvas, const Offset(176, 108), 1.0);
      // 1 取 2cm 内层发束
      canvas.drawPath(
        Path()
          ..moveTo(160, 148)
          ..quadraticBezierTo(146, 110, 160, 74),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round
          ..color = dCoral.withOpacity(.32),
      );
      _line(canvas, const Offset(146, 112), const Offset(158, 112), dCoral, width: 1.8);
      _line(canvas, const Offset(146, 106), const Offset(146, 118), dCoral, width: 1.8);
      _line(canvas, const Offset(158, 106), const Offset(158, 118), dCoral, width: 1.8);
      _badge(canvas, 1, const Offset(132, 92), dCoral);
      _tag(canvas, '取 2cm 内层发束', const Offset(72, 108), color: dCoral);
      // 2 倒梳 3 次
      _arrow(canvas, const Offset(178, 132), const Offset(174, 102), dSky, curve: 6);
      _arrow(canvas, const Offset(194, 128), const Offset(190, 98), dSky, curve: 6);
      _arrow(canvas, const Offset(210, 124), const Offset(206, 94), dSky, curve: 6);
      _comb(canvas, const Offset(242, 96), s: .74, color: dSky);
      _badge(canvas, 2, const Offset(244, 60), dSky);
      _tag(canvas, '倒梳 3 次', const Offset(294, 38), color: dSky);
      // 3 表面梳平
      canvas.drawArc(
        const Rect.fromLTWH(134, 56, 84, 70),
        math.pi * 1.12,
        math.pi * .76,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = dMint,
      );
      _arrowHead(canvas, const Offset(212, 88), math.pi * .28, dMint, size: 8);
      _comb(canvas, const Offset(250, 154), s: .78, color: dMint);
      _badge(canvas, 3, const Offset(258, 118), dMint);
      _tag(canvas, '表面梳平', const Offset(300, 186), color: dMint);
      // 4 发夹固定
      _bobbyPin(canvas, const Offset(190, 140), angle: -.6, color: dAmber);
      _bobbyPin(canvas, const Offset(166, 150), angle: .55, color: dAmber);
      _badge(canvas, 4, const Offset(132, 158), dAmber);
      _tag(canvas, '发夹夹根部', const Offset(66, 186), color: dAmber);
      return;
    }
    if (stepTitle.contains('盘')) {
      _updoBase(canvas, const Offset(176, 108), 1.0);
      // 1 左股向左绕
      canvas.drawArc(
        const Rect.fromLTWH(136, 106, 80, 76),
        math.pi * .62,
        math.pi * .92,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = dCoral,
      );
      _arrowHead(canvas, const Offset(140, 132), -math.pi * .72, dCoral, size: 8);
      _badge(canvas, 1, const Offset(112, 128), dCoral);
      _tag(canvas, '左股向左绕', const Offset(64, 164), color: dCoral);
      // 2 右股向右绕
      canvas.drawArc(
        const Rect.fromLTWH(136, 106, 80, 76),
        math.pi * 1.46,
        math.pi * .92,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = dSky,
      );
      _arrowHead(canvas, const Offset(212, 132), -math.pi * .28, dSky, size: 8);
      _badge(canvas, 2, const Offset(240, 128), dSky);
      _tag(canvas, '右股向右绕', const Offset(300, 164), color: dSky);
      // 3 发夹夹住根部
      _bobbyPin(canvas, const Offset(154, 148), angle: .4, color: dMint);
      _bobbyPin(canvas, const Offset(198, 148), angle: -.4, color: dMint);
      _badge(canvas, 3, const Offset(176, 186), dMint);
      _tag(canvas, '发夹夹发束根部', const Offset(106, 208), color: dMint);
      // 4 发尾藏到下方
      _arrow(canvas, const Offset(206, 160), const Offset(180, 168), dAmber, curve: -12);
      _badge(canvas, 4, const Offset(232, 176), dAmber);
      _tag(canvas, '发尾藏到下方', const Offset(262, 206), color: dAmber);
      return;
    }
    // 后脑中部低马尾底座
    _updoBase(canvas, const Offset(176, 108), 1.0);
    // 1 底座中心
    _line(canvas, const Offset(120, 112), const Offset(164, 130), dCoral, width: 1.6);
    canvas.drawCircle(const Offset(176, 132), 5, Paint()..color = dCoral);
    canvas.drawCircle(
      const Offset(176, 132),
      11,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = dCoral,
    );
    _badge(canvas, 1, const Offset(104, 100), dCoral);
    _tag(canvas, '底座中心', const Offset(66, 72), color: dCoral);
    // 2 细发圈绕两圈
    for (int i = 0; i < 2; i++) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(176, 146 + i * 8), width: 66, height: 18),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..color = dSky.withOpacity(i == 0 ? .9 : .65),
      );
    }
    _badge(canvas, 2, const Offset(226, 140), dSky);
    _tag(canvas, '细发圈绕两圈', const Offset(296, 164), color: dSky);
    // 3 第二圈拉出半环
    canvas.drawArc(
      const Rect.fromLTWH(160, 158, 32, 26),
      math.pi * .1,
      math.pi * .8,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..color = dMint,
    );
    _badge(canvas, 3, const Offset(144, 174), dMint);
    _tag(canvas, '第二圈拉出半环', const Offset(106, 208), color: dMint);
    // 4 头皮不拉紧
    _check(canvas, const Offset(212, 62), color: dAmber, r: 9);
    _badge(canvas, 4, const Offset(236, 48), dAmber);
    _tag(canvas, '头皮不拉紧', const Offset(302, 34), color: dAmber);
  }
}

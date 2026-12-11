import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../fit_guides.dart';
import '../theme.dart';
import 'common.dart';

/// 脸型示意图：用简化的头骨与发块表现“宽度落点”。
class FaceShapeThumb extends StatelessWidget {
  const FaceShapeThumb({
    super.key,
    required this.silhouette,
    this.size = 74,
    this.active = false,
  });

  final FaceSilhouette silhouette;
  final double size;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return SizedBox(
      width: size,
      height: size * 1.06,
      child: CustomPaint(
        painter: _FacePainter(
          silhouette: silhouette,
          ink: active ? tokens.primary : tokens.textPrimary,
          hair: active ? tokens.primary : tokens.textSecondary,
          skin: active ? tokens.primary.withOpacity(.14) : tokens.softFill,
          line: tokens.accent,
          isDark: tokens.isDark,
        ),
      ),
    );
  }
}

class _FacePainter extends CustomPainter {
  _FacePainter({
    required this.silhouette,
    required this.ink,
    required this.hair,
    required this.skin,
    required this.line,
    required this.isDark,
  });

  final FaceSilhouette silhouette;
  final Color ink;
  final Color hair;
  final Color skin;
  final Color line;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint fill = Paint()..color = skin;
    final Paint stroke = Paint()
      ..color = ink.withOpacity(.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final Paint hairPaint = Paint()..color = hair.withOpacity(.92);

    double topWidth;
    double cheekWidth;
    double jawWidth;
    double chinDrop;
    switch (silhouette) {
      case FaceSilhouette.round:
        topWidth = .58;
        cheekWidth = .78;
        jawWidth = .66;
        chinDrop = .0;
        break;
      case FaceSilhouette.square:
        topWidth = .62;
        cheekWidth = .74;
        jawWidth = .72;
        chinDrop = -.02;
        break;
      case FaceSilhouette.long:
        topWidth = .54;
        cheekWidth = .64;
        jawWidth = .52;
        chinDrop = .06;
        break;
      case FaceSilhouette.oval:
        topWidth = .54;
        cheekWidth = .68;
        jawWidth = .46;
        chinDrop = .01;
        break;
      case FaceSilhouette.heart:
        topWidth = .74;
        cheekWidth = .76;
        jawWidth = .40;
        chinDrop = -.03;
        break;
      case FaceSilhouette.diamond:
        topWidth = .46;
        cheekWidth = .78;
        jawWidth = .44;
        chinDrop = .0;
        break;
    }

    final double cx = w / 2;
    final double faceTop = h * .2;
    final double faceBottom = h * (.9 + chinDrop);
    final double faceH = faceBottom - faceTop;
    final Path face = Path();
    face.moveTo(cx, faceTop);
    face.cubicTo(
      cx + w * topWidth * .55,
      faceTop + faceH * .04,
      cx + w * cheekWidth * .52,
      faceTop + faceH * .42,
      cx + w * jawWidth * .45,
      faceBottom - faceH * .16,
    );
    face.quadraticBezierTo(
      cx + w * jawWidth * .30,
      faceBottom,
      cx,
      faceBottom,
    );
    face.quadraticBezierTo(
      cx - w * jawWidth * .30,
      faceBottom,
      cx - w * jawWidth * .45,
      faceBottom - faceH * .16,
    );
    face.cubicTo(
      cx - w * cheekWidth * .52,
      faceTop + faceH * .42,
      cx - w * topWidth * .55,
      faceTop + faceH * .04,
      cx,
      faceTop,
    );
    face.close();
    canvas.drawPath(face, fill);
    canvas.drawPath(face, stroke);

    // 头发：顶部发块 + 两侧鬓角
    final Path hairTop = Path();
    hairTop.moveTo(cx - w * (topWidth * .58), faceTop + h * .02);
    hairTop.cubicTo(
      cx - w * .50,
      h * .03,
      cx + w * .50,
      h * .03,
      cx + w * (topWidth * .58),
      faceTop + h * .02,
    );
    hairTop.cubicTo(
      cx + w * (topWidth * .62),
      faceTop - h * .10,
      cx - w * (topWidth * .62),
      faceTop - h * .10,
      cx - w * (topWidth * .58),
      faceTop + h * .02,
    );
    hairTop.close();
    canvas.drawPath(hairTop, hairPaint);

    canvas.drawLine(
      Offset(cx - w * cheekWidth * .43, faceTop + faceH * .38),
      Offset(cx + w * cheekWidth * .43, faceTop + faceH * .38),
      Paint()
        ..color = line.withOpacity(.5)
        ..strokeWidth = 1,
    );
    canvas.drawLine(
      Offset(cx, faceTop + h * .02),
      Offset(cx, faceBottom - h * .01),
      Paint()
        ..color = line.withOpacity(.24)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _FacePainter oldDelegate) =>
      oldDelegate.silhouette != silhouette || oldDelegate.ink != ink;
}

/// 头型示意图：侧面轮廓，重点看后脑弧度与颅顶高度。
class HeadShapeThumb extends StatelessWidget {
  const HeadShapeThumb({
    super.key,
    required this.silhouette,
    this.size = 78,
    this.active = false,
  });

  final HeadSilhouette silhouette;
  final double size;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return SizedBox(
      width: size * 1.28,
      height: size,
      child: CustomPaint(
        painter: _HeadPainter(
          silhouette: silhouette,
          ink: active ? tokens.primary : tokens.textPrimary,
          hair: active ? tokens.primary : tokens.textSecondary,
          skin: active ? tokens.primary.withOpacity(.12) : tokens.softFill,
          ghost: tokens.outline,
          isDark: tokens.isDark,
        ),
      ),
    );
  }
}

class _HeadPainter extends CustomPainter {
  _HeadPainter({
    required this.silhouette,
    required this.ink,
    required this.hair,
    required this.skin,
    required this.ghost,
    required this.isDark,
  });

  final HeadSilhouette silhouette;
  final Color ink;
  final Color hair;
  final Color skin;
  final Color ghost;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double cx = w * .56;
    final double cy = h * .54;
    final double baseW = w * .40;
    final double baseH = h * .34;

    double backBulge = 0;
    double topLift = 0;
    double widthScale = 1;
    double lengthScale = 1;
    double skew = 0;
    switch (silhouette) {
      case HeadSilhouette.round:
        backBulge = .10;
        break;
      case HeadSilhouette.flat:
        backBulge = -.12;
        break;
      case HeadSilhouette.pointed:
        topLift = .09;
        widthScale = .92;
        break;
      case HeadSilhouette.wide:
        widthScale = 1.12;
        topLift = -.03;
        break;
      case HeadSilhouette.long:
        lengthScale = 1.16;
        topLift = -.02;
        break;
      case HeadSilhouette.uneven:
        skew = .05;
        backBulge = .03;
        break;
    }

    final double rw = baseW * widthScale;
    final double rh = baseH * lengthScale;

    // 理想圆弧参考线
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, cy),
        width: rw * 2.15,
        height: rh * 2.1,
      ),
      math.pi * .62,
      math.pi * .74,
      false,
      Paint()
        ..color = ghost
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final Path skull = Path();
    skull.moveTo(cx + rw * .70, cy + rh * .10);
    skull.cubicTo(
      cx + rw * 1.02,
      cy - rh * .18,
      cx + rw * .78,
      cy - rh * .82 - h * topLift,
      cx + rw * .10,
      cy - rh * .92 - h * topLift,
    );
    skull.cubicTo(
      cx - rw * .74,
      cy - rh * (1.02 - backBulge),
      cx - rw * (1.16 + backBulge),
      cy - rh * .18,
      cx - rw * (1.02 + backBulge) + w * skew,
      cy + rh * .34,
    );
    skull.cubicTo(
      cx - rw * .82,
      cy + rh * .78,
      cx - rw * .30,
      cy + rh * .98,
      cx + rw * .18,
      cy + rh * .92,
    );
    skull.cubicTo(
      cx + rw * .58,
      cy + rh * .86,
      cx + rw * .78,
      cy + rh * .46,
      cx + rw * .70,
      cy + rh * .10,
    );
    skull.close();
    canvas.drawPath(skull, Paint()..color = skin);
    canvas.drawPath(
      skull,
      Paint()
        ..color = ink.withOpacity(.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // 发块：沿颅顶覆盖
    final Path hairPath = Path();
    hairPath.moveTo(cx + rw * .64, cy - rh * .06);
    hairPath.cubicTo(
      cx + rw * .90,
      cy - rh * .52,
      cx + rw * .62,
      cy - rh * 1.02 - h * topLift,
      cx + rw * .02,
      cy - rh * 1.06 - h * topLift,
    );
    hairPath.cubicTo(
      cx - rw * .74,
      cy - rh * (1.10 - backBulge),
      cx - rw * (1.16 + backBulge),
      cy - rh * .24,
      cx - rw * (1.02 + backBulge) + w * skew,
      cy + rh * .26,
    );
    hairPath.cubicTo(
      cx - rw * .78,
      cy - rh * .02,
      cx - rw * .36,
      cy - rh * .62,
      cx + rw * .10,
      cy - rh * .70,
    );
    hairPath.cubicTo(
      cx + rw * .48,
      cy - rh * .76,
      cx + rw * .58,
      cy - rh * .34,
      cx + rw * .64,
      cy - rh * .06,
    );
    hairPath.close();
    canvas.drawPath(hairPath, Paint()..color = hair.withOpacity(.9));

    // 后脑关键点
    final double backX = cx - rw * (1.02 + backBulge) + w * skew;
    final double backY = cy + rh * .10;
    canvas.drawCircle(
      Offset(backX, backY),
      3,
      Paint()..color = hair,
    );
    canvas.drawLine(
      Offset(backX, backY),
      Offset(cx - rw * .1, backY),
      Paint()
        ..color = hair.withOpacity(.4)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _HeadPainter oldDelegate) =>
      oldDelegate.silhouette != silhouette || oldDelegate.ink != ink;
}

IconData textureIcon(String id) {
  switch (id) {
    case 'fine':
      return Icons.air;
    case 'coarse':
      return Icons.bolt;
    case 'curly':
      return Icons.gesture;
    case 'thin':
      return Icons.opacity;
    case 'damaged':
      return Icons.healing;
    default:
      return Icons.auto_awesome;
  }
}

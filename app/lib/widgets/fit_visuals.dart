import 'package:flutter/material.dart';

import '../fit_guides.dart';
import '../theme.dart';
import 'common.dart';

/// 脸型示意图：AI 生成插画，突出脸部宽窄与下颌轮廓。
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
    final double dpr = MediaQuery.of(context).devicePixelRatio;
    return Container(
      width: size,
      height: size * 1.06,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFF4F1EB),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: active ? tokens.primary : tokens.outline,
          width: active ? 1.8 : 1,
        ),
      ),
      child: Image.asset(
        'assets/fit/face_${silhouette.name}.jpg',
        fit: BoxFit.cover,
        cacheWidth: (size * dpr).round().clamp(96, 720),
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        excludeFromSemantics: true,
      ),
    );
  }
}

/// 头型示意图：AI 生成侧面插画，重点看后脑弧度与颅顶高度。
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
    final double dpr = MediaQuery.of(context).devicePixelRatio;
    return Container(
      width: size * 1.28,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFF4F1EB),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: active ? tokens.primary : tokens.outline,
          width: active ? 1.8 : 1,
        ),
      ),
      child: Image.asset(
        'assets/fit/head_${silhouette.name}.jpg',
        fit: BoxFit.cover,
        cacheWidth: (size * 1.28 * dpr).round().clamp(96, 720),
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        excludeFromSemantics: true,
      ),
    );
  }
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

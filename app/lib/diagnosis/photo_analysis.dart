import 'dart:math' as math;
import 'dart:typed_data';

/// 纯 Dart 本地图像分析：不依赖网络、不依赖模型下载。
/// 输入为已缩放的 RGBA 像素缓冲，所有计算都在本机内存中完成。
class RgbaImage {
  const RgbaImage({
    required this.width,
    required this.height,
    required this.bytes,
  });

  final int width;
  final int height;
  final Uint8List bytes;

  int offset(int x, int y) => (y * width + x) * 4;
}

class FrontDiagnosis {
  const FrontDiagnosis({
    required this.ok,
    this.faceShape = '',
    this.faceConfidence = 0,
    this.faceEvidence = const <String>[],
    this.hairTexture = '',
    this.textureConfidence = 0,
    this.textureEvidence = const <String>[],
    this.failure = '',
  });

  final bool ok;
  final String faceShape;
  final double faceConfidence;
  final List<String> faceEvidence;
  final String hairTexture;
  final double textureConfidence;
  final List<String> textureEvidence;
  final String failure;
}

class HeadDiagnosis {
  const HeadDiagnosis({
    required this.ok,
    this.shape = '',
    this.confidence = 0,
    this.evidence = const <String>[],
    this.failure = '',
  });

  final bool ok;
  final String shape;
  final double confidence;
  final List<String> evidence;
  final String failure;
}

class _Box {
  const _Box(this.x0, this.y0, this.x1, this.y1);

  final int x0;
  final int y0;
  final int x1;
  final int y1;

  int get width => x1 - x0 + 1;
  int get height => y1 - y0 + 1;
  double get centerX => (x0 + x1) / 2;
}

class _Color {
  const _Color(this.r, this.g, this.b);

  final double r;
  final double g;
  final double b;
}

/// 正面照：识别人脸轮廓（脸型）+ 头发区域纹理（发质）。
FrontDiagnosis analyzeFront(RgbaImage image) {
  final _ImageStats stats = _ImageStats(image);
  if (stats.width < 32 || stats.height < 32) {
    return const FrontDiagnosis(ok: false, failure: '照片尺寸太小，请重新拍摄');
  }
  final int total = stats.width * stats.height;
  final Uint8List skin = Uint8List(total);
  int skinCount = 0;
  for (int i = 0; i < total; i++) {
    // 暖米色墙面等背景像素的色度与浅肤色接近，先排除明显落在顶部/侧边背景色里的像素。
    if (stats.isSkin(i) && stats.backgroundDistance(i) > 22) {
      skin[i] = 1;
      skinCount++;
    }
  }
  if (skinCount < total * 0.012) {
    return const FrontDiagnosis(
      ok: false,
      failure: '画面里没有找到正脸，请让五官和整张脸完整入镜、正对镜头重拍',
    );
  }
  final List<int> faceComp =
      _pickFaceComponent(skin, stats.width, stats.height);
  if (faceComp.length < total * 0.012) {
    return const FrontDiagnosis(
      ok: false,
      failure: '人脸区域不完整，请让整张脸进入取景框、离镜头近一些重拍',
    );
  }
  final _Box rawBox = _boxOf(faceComp, stats.width);
  if (rawBox.height < stats.height * 0.10) {
    return const FrontDiagnosis(
      ok: false,
      failure: '人脸在画面中太小，请靠近一些重拍',
    );
  }

  // 逐行统计皮肤宽度，裁掉脖子/肩部，只保留脸部轮廓。
  final Uint8List faceMask = Uint8List(total);
  for (final int p in faceComp) {
    faceMask[p] = 1;
  }
  final List<int> rowWidth = List<int>.filled(stats.height, 0);
  final List<int> rowMinX = List<int>.filled(stats.height, 0);
  final List<int> rowMaxX = List<int>.filled(stats.height, 0);
  for (int y = rawBox.y0; y <= rawBox.y1; y++) {
    int minX = stats.width;
    int maxX = -1;
    int count = 0;
    for (int x = rawBox.x0; x <= rawBox.x1; x++) {
      if (faceMask[y * stats.width + x] == 1) {
        count++;
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
      }
    }
    rowWidth[y] = count;
    if (maxX >= minX) {
      rowMinX[y] = minX;
      rowMaxX[y] = maxX;
    }
  }
  // 脸部下缘：兼容人物离镜头较近、肩膀/胸口也入镜的情况。
  // 从头顶向下跟踪皮肤行宽：经过颧骨峰值后明显收窄，且后续重新变宽
  // （肩膀）或持续狭窄一段（脖子）时，即判定进入脖子区域。
  int faceBottom = rawBox.y1;
  int peakWidth = 0;
  int peakRow = rawBox.y0;
  int narrowRun = 0;
  final int startGuard = rawBox.y0 + math.max(2, (rawBox.height * 0.10).round());
  final int minNarrow = math.max(2, (rawBox.height * 0.028).round());
  final int neckRun = math.max(minNarrow, (rawBox.height * 0.10).round());
  bool foundNeck = false;
  for (int y = rawBox.y0; y <= rawBox.y1; y++) {
    final int current = rowWidth[y];
    if (current > peakWidth) {
      peakWidth = current;
      peakRow = y;
      narrowRun = 0;
      continue;
    }
    if (peakWidth < 8) continue;
    if (peakRow < startGuard) {
      narrowRun = 0;
      continue;
    }
    if (y <= startGuard) continue;
    if (current < peakWidth * 0.52) {
      narrowRun++;
      if (narrowRun >= minNarrow) {
        // 真正的脖子会在收窄后保持一定宽度并延伸到衣领/肩膀；
        // 菱形脸或尖下巴是继续一路收尖到 0，不能把下巴尖误裁成脖子。
        final bool hasNeckBase =
            rowWidth[rawBox.y1] >= peakWidth * 0.26;
        bool neckLike = hasNeckBase && narrowRun >= neckRun;
        if (!neckLike) {
          final int lookTo = math.min(rawBox.y1, y + neckRun * 2 + 2);
          for (int yy = y + 1; yy <= lookTo; yy++) {
            if (rowWidth[yy] > peakWidth * 0.62) {
              neckLike = true;
              break;
            }
          }
        }
        if (neckLike) {
          faceBottom = y - narrowRun;
          foundNeck = true;
          break;
        }
      }
    } else {
      narrowRun = 0;
    }
  }
  if (!foundNeck) faceBottom = rawBox.y1;
  int facePeak = 0;
  for (int y = rawBox.y0; y <= faceBottom; y++) {
    if (rowWidth[y] > facePeak) facePeak = rowWidth[y];
  }
  if (facePeak < 8) {
    return const FrontDiagnosis(
      ok: false,
      failure: '脸部轮廓不完整，请正对镜头、让整张脸进入取景框后重拍',
    );
  }
  int faceTop = rawBox.y0;
  for (int y = rawBox.y0; y <= faceBottom; y++) {
    if (rowWidth[y] >= facePeak * 0.30) {
      faceTop = y;
      break;
    }
  }
  final int faceHeight = faceBottom - faceTop + 1;
  if (faceHeight < stats.height * 0.12) {
    return const FrontDiagnosis(
      ok: false,
      failure: '脸部在画面中偏小或被遮挡过多，请靠近镜头、让五官与脸型更完整后重拍',
    );
  }

  // 3 行滑动平均，降低边缘噪点对宽度的影响。
  List<double> smoothWidths() {
    final List<double> result = List<double>.filled(faceHeight, 0);
    for (int i = 0; i < faceHeight; i++) {
      final int y = faceTop + i;
      double sum = 0;
      int n = 0;
      for (int dy = -1; dy <= 1; dy++) {
        final int yy = y + dy;
        if (yy >= faceTop && yy <= faceBottom) {
          sum += rowWidth[yy].toDouble();
          n++;
        }
      }
      result[i] = sum / n;
    }
    return result;
  }

  final List<double> widths = smoothWidths();
  double maxWidth = 0;
  int maxWidthIndex = 0;
  for (int i = 0; i < widths.length; i++) {
    if (widths[i] > maxWidth) {
      maxWidth = widths[i];
      maxWidthIndex = i;
    }
  }
  if (maxWidth <= 0) {
    return const FrontDiagnosis(ok: false, failure: '无法解析脸部宽度，请重拍');
  }
  double widthAt(double t) {
    final int index = (faceHeight * t).round().clamp(0, faceHeight - 1);
    final int from = math.max(0, index - 2);
    final int to = math.min(faceHeight - 1, index + 2);
    double best = 0;
    for (int i = from; i <= to; i++) {
      if (widths[i] > best) best = widths[i];
    }
    return best;
  }

  final double foreheadW = widthAt(0.24);
  final double cheekW = math.max(maxWidth, widthAt(0.50));
  final double jawW = widthAt(0.80);
  final double heightToWidth = faceHeight / cheekW;
  final double foreheadRatio = foreheadW / cheekW;
  final double jawRatio = jawW / cheekW;
  final double cheekPeak = maxWidthIndex / faceHeight;
  // 颧骨突出度：额头与下颌同时相对颧宽收窄，是菱形脸区别于椭圆脸的关键。
  final double cheekTaper =
      (1.0 - foreheadRatio).clamp(0.0, 1.0) +
          (1.0 - jawRatio).clamp(0.0, 1.0);

  final _ShapePick face = _pickFaceShape(
    heightToWidth: heightToWidth,
    foreheadRatio: foreheadRatio,
    jawRatio: jawRatio,
    cheekPeak: cheekPeak,
    cheekTaper: cheekTaper,
  );

  // 发质：围绕脸部的头顶椭圆 + 两侧发束区域，按“与脸相连的非皮肤区域”提取头发。
  // 不依赖纯色墙背景；背景复杂时优先选择贴合额头/颞部发际线的连通区域。
  final _TexturePick texture = _analyzeHairTexture(
    stats: stats,
    skin: skin,
    faceMask: faceMask,
    faceTop: faceTop,
    faceBottom: faceBottom,
    rowMinX: rowMinX,
    rowMaxX: rowMaxX,
    total: total,
  );
  return FrontDiagnosis(
    ok: true,
    faceShape: face.name,
    faceConfidence: face.confidence,
    faceEvidence: face.evidence,
    hairTexture: texture.name,
    textureConfidence: texture.confidence,
    textureEvidence: texture.evidence,
  );
}

/// 本地发质检测：在脸部周围提取头发像素并计算纹理指标。
/// 头发完全不可分时也会给出保守估计与说明，不再要求用户更换纯色背景重拍。
_TexturePick _analyzeHairTexture({
  required _ImageStats stats,
  required Uint8List skin,
  required Uint8List faceMask,
  required int faceTop,
  required int faceBottom,
  required List<int> rowMinX,
  required List<int> rowMaxX,
  required int total,
}) {
  final int w = stats.width;
  final int h = stats.height;
  int faceX0 = w - 1;
  int faceX1 = 0;
  for (int y = faceTop; y <= faceBottom; y++) {
    if (rowMaxX[y] < 0 || rowMaxX[y] < rowMinX[y]) continue;
    if (rowMinX[y] < faceX0) faceX0 = rowMinX[y];
    if (rowMaxX[y] > faceX1) faceX1 = rowMaxX[y];
  }
  if (faceX1 < faceX0) {
    faceX0 = 0;
    faceX1 = w - 1;
  }
  final double faceW = math.max(8.0, (faceX1 - faceX0 + 1).toDouble());
  final double faceH = math.max(8.0, (faceBottom - faceTop + 1).toDouble());
  final double cx = (faceX0 + faceX1) / 2.0;
  final double cy = faceTop - faceH * 0.06;
  final double rx = faceW * 0.88;
  final double ry = faceH * 1.04;
  final int bandTop = math.max(0, (faceTop - faceH * 0.10).round());
  final int bandBottom = math.min(h - 1, (faceBottom + faceH * 0.28).round());

  final Uint8List zone = Uint8List(total);
  int zoneCount = 0;
  for (int y = 0; y < h; y++) {
    for (int x = 0; x < w; x++) {
      final double dx = (x - cx) / rx;
      final double dy = (y - cy) / ry;
      bool inside = dx * dx + dy * dy <= 1.0;
      if (!inside && y >= bandTop && y <= bandBottom) {
        final double off = (x - cx).abs();
        if (off >= faceW * 0.34 && off <= rx) inside = true;
      }
      if (inside) {
        zone[y * w + x] = 1;
        zoneCount++;
      }
    }
  }
  if (zoneCount == 0) {
    return const _TexturePick(
      '细软塌',
      0.64,
      <String>['头发区域有限，按头顶轮廓与发色综合估算发质'],
    );
  }

  final Uint8List faceCore = Uint8List(total);
  for (int y = faceTop; y <= faceBottom; y++) {
    final int x0 = rowMinX[y].clamp(0, w - 1);
    final int x1 = rowMaxX[y].clamp(0, w - 1);
    if (rowMaxX[y] < 0 || x1 < x0) continue;
    for (int x = x0; x <= x1; x++) {
      final int p = y * w + x;
      if (faceMask[p] == 1) faceCore[p] = 1;
    }
  }

  // 只在发际线、额头与颞部（脸的上半部边缘）附近寻找与脸相连的头发，
  // 避免把下颌两侧的背景或肩部衣服误当成头发。
  final int touchBottom =
      (faceTop + faceH * 0.68).round().clamp(faceTop, faceBottom);
  final int topBandBottom =
      (faceTop + faceH * 0.26).round().clamp(faceTop, touchBottom);
  final Uint8List nearFace = Uint8List(total);
  final Uint8List nearFaceTop = Uint8List(total);
  const int radius = 3;
  for (int y = faceTop; y <= touchBottom; y++) {
    for (int x = 0; x < w; x++) {
      final int p = y * w + x;
      if (faceCore[p] != 1) continue;
      for (int dy = -radius; dy <= radius; dy++) {
        final int ny = y + dy;
        if (ny < 0 || ny >= h || ny > faceBottom + 1) continue;
        for (int dx = -radius; dx <= radius; dx++) {
          final int nx = x + dx;
          if (nx < 0 || nx >= w) continue;
          final int n = ny * w + nx;
          nearFace[n] = 1;
          if (ny <= topBandBottom) nearFaceTop[n] = 1;
        }
      }
    }
  }

  List<int> pickHair(Uint8List candidate) {
    final Uint8List visited = Uint8List(total);
    final Int32List queue = Int32List(total);
    List<int> best = <int>[];
    double bestScore = -1;
    for (int start = 0; start < total; start++) {
      if (candidate[start] != 1 || visited[start] == 1) continue;
      int head = 0;
      int tail = 0;
      queue[tail++] = start;
      visited[start] = 1;
      final List<int> current = <int>[];
      bool touchesFace = false;
      int topContact = 0;
      while (head < tail) {
        final int p = queue[head++];
        current.add(p);
        if (nearFace[p] == 1) touchesFace = true;
        if (nearFaceTop[p] == 1) topContact++;
        final int x = p % w;
        final int y = p ~/ w;
        if (x > 0) {
          final int n = p - 1;
          if (candidate[n] == 1 && visited[n] == 0) {
            visited[n] = 1;
            queue[tail++] = n;
          }
        }
        if (x < w - 1) {
          final int n = p + 1;
          if (candidate[n] == 1 && visited[n] == 0) {
            visited[n] = 1;
            queue[tail++] = n;
          }
        }
        if (y > 0) {
          final int n = p - w;
          if (candidate[n] == 1 && visited[n] == 0) {
            visited[n] = 1;
            queue[tail++] = n;
          }
        }
        if (y < h - 1) {
          final int n = p + w;
          if (candidate[n] == 1 && visited[n] == 0) {
            visited[n] = 1;
            queue[tail++] = n;
          }
        }
      }
      if (!touchesFace) continue;
      final double score = current.length * (1.0 + 0.11 * topContact);
      if (score > bestScore) {
        bestScore = score;
        best = current;
      }
    }
    return best;
  }

  final int minHair = math.max(18, (total * 0.0012).round());
  List<int> selected = <int>[];
  final bool uniformBg = _hasConsistentBackground(stats);
  if (uniformBg) {
    final Uint8List filtered = Uint8List(total);
    for (int p = 0; p < total; p++) {
      if (zone[p] != 1 || skin[p] == 1 || faceMask[p] == 1) continue;
      if (stats.backgroundDistance(p) < 24) continue;
      filtered[p] = 1;
    }
    selected = pickHair(filtered);
  }
  if (selected.length < minHair) {
    // 背景不一致或偏色时，不做背景过滤，靠“贴合上半脸边界”筛选头发连通域。
    final Uint8List unfiltered = Uint8List(total);
    for (int p = 0; p < total; p++) {
      if (zone[p] != 1 || skin[p] == 1 || faceMask[p] == 1) continue;
      unfiltered[p] = 1;
    }
    final List<int> byFace = pickHair(unfiltered);
    if (byFace.length > selected.length) selected = byFace;
  }
  if (selected.length < minHair) {
    // 兜底：头顶上方椭圆区域内的非皮肤像素直接用于估算发质。
    final List<int> topPixels = <int>[];
    final int topY0 = math.max(0, (faceTop - faceH * 1.02).round());
    final int topY1 = math.min(h - 1, (faceTop + faceH * 0.08).round());
    for (int y = topY0; y <= topY1; y++) {
      for (int x = 0; x < w; x++) {
        final int p = y * w + x;
        if (zone[p] != 1 || faceMask[p] == 1) continue;
        if (skin[p] == 0) topPixels.add(p);
      }
    }
    if (topPixels.length > selected.length) selected = topPixels;
  }
  if (selected.isEmpty) {
    return const _TexturePick(
      '细软塌',
      0.64,
      <String>['头发区域与肤色或背景接近，按头顶轮廓与发色综合估算发质'],
    );
  }
  final Uint8List hair = Uint8List(total);
  for (final int p in selected) {
    hair[p] = 1;
  }
  return _pickHairTexture(stats, hair, selected.length, zoneCount);
}

/// 检查画面上方与左右上段背景是否大致一致（纯色/柔和墙面）。
bool _hasConsistentBackground(_ImageStats stats) {
  final int w = stats.width;
  final int h = stats.height;
  final int band = math.max(2, math.min(w, h) ~/ 20);
  final List<_Color> samples = <_Color>[];
  void patch(int x0, int y0) {
    double r = 0;
    double g = 0;
    double b = 0;
    int n = 0;
    for (int y = y0; y < y0 + band && y < h; y++) {
      for (int x = x0; x < x0 + band && x < w; x++) {
        if (x < 0 || y < 0) continue;
        final int o = stats.image.offset(x, y);
        r += stats.image.bytes[o];
        g += stats.image.bytes[o + 1];
        b += stats.image.bytes[o + 2];
        n++;
      }
    }
    if (n > 0) samples.add(_Color(r / n, g / n, b / n));
  }

  patch(0, 0);
  patch(w - band, 0);
  final int midY = (h * 0.22).round();
  patch(0, midY);
  patch(w - band, midY);
  for (int i = 0; i < samples.length; i++) {
    for (int j = i + 1; j < samples.length; j++) {
      if (_colorDistance(samples[i], samples[j]) > 58) return false;
    }
  }
  return true;
}

class _ShapePick {
  const _ShapePick(this.name, this.confidence, this.evidence);

  final String name;
  final double confidence;
  final List<String> evidence;
}

_ShapePick _pickFaceShape({
  required double heightToWidth,
  required double foreheadRatio,
  required double jawRatio,
  required double cheekPeak,
  required double cheekTaper,
}) {
  final String name;
  final double confidence;
  final String note;
  final List<String> evidence = <String>[
    '脸长/颧宽 ${heightToWidth.toStringAsFixed(2)}',
    '额头/颧宽 ${(foreheadRatio * 100).round()}%',
    '下颌/颧宽 ${(jawRatio * 100).round()}%',
    '最宽处位于脸长 ${(cheekPeak * 100).round()}%',
  ];

  if (heightToWidth >= 1.52) {
    name = '长脸';
    confidence = (0.74 + (heightToWidth - 1.52) * 0.8).clamp(0.72, 0.93);
    note = '脸长明显大于脸宽';
  } else if (foreheadRatio >= 1.01 && jawRatio <= 0.80) {
    name = '心形脸';
    confidence = (0.74 + (foreheadRatio - 1.01) * 1.4 + (0.80 - jawRatio) * 0.8)
        .clamp(0.72, 0.93);
    note = '额头最宽、下颌明显收窄';
  } else if (cheekPeak >= 0.30 &&
      cheekPeak <= 0.64 &&
      heightToWidth >= 1.20 &&
      foreheadRatio <= 0.93 &&
      jawRatio <= 0.86 &&
      cheekTaper >= 0.25 &&
      foreheadRatio + jawRatio <= 1.76) {
    // 颧骨中段最宽、额头与下颌同时收窄：优先判定菱形脸，
    // 避免额头/下颌比例略高于旧阈值时直接落到“椭圆脸”。
    name = '菱形脸';
    confidence = (0.74 +
            cheekTaper * 1.25 +
            (0.93 - foreheadRatio).clamp(0.0, 0.2) * 0.6 +
            (0.86 - jawRatio).clamp(0.0, 0.2) * 0.6)
        .clamp(0.72, 0.93);
    note = '颧骨最宽、额头与下颌明显收窄';
  } else if (jawRatio >= 0.86 && foreheadRatio >= 0.87) {
    if (heightToWidth <= 1.44) {
      name = '方脸';
      confidence = (0.74 +
              (jawRatio - 0.86) * 1.8 +
              (foreheadRatio - 0.87) * 1.2)
          .clamp(0.72, 0.93);
      note = '额头与下颌宽度接近、下颌线方';
    } else {
      name = '椭圆脸';
      confidence = 0.78;
      note = '轮廓比例均衡、下颌线清晰';
    }
  } else if (heightToWidth <= 1.31 && jawRatio >= 0.78) {
    name = '圆脸';
    confidence = (0.74 + (1.31 - heightToWidth) * 1.4 + (jawRatio - 0.78) * 0.8)
        .clamp(0.72, 0.93);
    note = '脸长与脸宽接近、下颌圆润';
  } else if (jawRatio <= 0.77 && foreheadRatio >= 0.92) {
    name = '心形脸';
    confidence = (0.72 + (0.77 - jawRatio) * 1.6).clamp(0.70, 0.90);
    note = '额头饱满、下颌收窄';
  } else {
    name = '椭圆脸';
    confidence = 0.76 + (1 - (heightToWidth - 1.38).abs() * 0.6).clamp(0.0, 0.12);
    note = '整体比例均衡、线条流畅';
  }
  evidence.add(note);
  return _ShapePick(name, confidence, evidence);
}

class _TexturePick {
  const _TexturePick(this.name, this.confidence, this.evidence);

  final String name;
  final double confidence;
  final List<String> evidence;
}

_TexturePick _pickHairTexture(
  _ImageStats stats,
  Uint8List hair,
  int hairCount,
  int zoneCount,
) {
  final int w = stats.width;
  final int h = stats.height;
  double sumLum = 0;
  double sumLum2 = 0;
  double sumGx = 0;
  double sumGy = 0;
  int gradN = 0;
  int boundary = 0;
  final List<double> lums = <double>[];

  for (int y = 1; y < h - 1; y++) {
    for (int x = 1; x < w - 1; x++) {
      final int p = y * w + x;
      if (hair[p] == 0) continue;
      final double lum = stats.luma[p];
      lums.add(lum);
      sumLum += lum;
      sumLum2 += lum * lum;
      if (hair[p + 1] == 1 && hair[p - 1] == 1 && hair[p + w] == 1 && hair[p - w] == 1) {
        final double gx = (stats.luma[p + 1] - stats.luma[p - 1]).abs();
        final double gy = (stats.luma[p + w] - stats.luma[p - w]).abs();
        sumGx += gx;
        sumGy += gy;
        gradN++;
      } else {
        boundary++;
      }
    }
  }
  final double meanLum = sumLum / hairCount;
  final double variance = math.max(0, sumLum2 / hairCount - meanLum * meanLum);
  final double stdLum = math.sqrt(variance);
  final double meanGx = gradN == 0 ? 0 : sumGx / gradN;
  final double meanGy = gradN == 0 ? 0 : sumGy / gradN;
  final double energy = (meanGx + meanGy) / 2;
  final double anisotropy = meanGy / (meanGx + 0.001);
  final double highlightFrac =
      lums.isEmpty ? 0 : lums.where((double v) => v > meanLum + 38).length / lums.length;
  final double coverage = hairCount / zoneCount;
  final double hairToFace = hairCount / (w * h);
  final double boundaryRatio = hairCount == 0 ? 0 : boundary / hairCount;

  double norm(double v, double lo, double hi) =>
      ((v - lo) / (hi - lo)).clamp(0.0, 1.0);

  final double energyN = norm(energy, 6, 32);
  final double coverageN = norm(coverage, 0.18, 0.72);
  final double highlightsN = norm(highlightFrac, 0.04, 0.28);
  final double boundaryN = norm(boundaryRatio, 0.08, 0.32);
  final double stdN = norm(stdLum, 18, 62);

  final Map<String, double> scores = <String, double>{
    '细软塌': (1 - energyN) * 0.42 +
        (1 - coverageN) * 0.26 +
        (1 - stdN) * 0.22 +
        (anisotropy < 0.75 ? 0.10 : 0),
    '粗硬多': energyN * 0.34 +
        coverageN * 0.30 +
        stdN * 0.18 +
        (anisotropy < 0.68 ? 0.18 : 0.04) +
        highlightsN * 0.04,
    '自然卷': energyN * 0.34 +
        norm(anisotropy, 0.55, 1.15) * 0.30 +
        stdN * 0.16 +
        boundaryN * 0.20,
    '发量偏少': (1 - coverageN) * 0.52 +
        (1 - norm(hairToFace, 0.03, 0.22)) * 0.30 +
        (1 - stdN) * 0.18,
    '受损毛躁': highlightsN * 0.36 +
        stdN * 0.26 +
        boundaryN * 0.24 +
        energyN * 0.14,
  };
  String best = '细软塌';
  double bestScore = -1;
  double secondScore = -1;
  scores.forEach((String key, double value) {
    if (value > bestScore) {
      secondScore = bestScore;
      bestScore = value;
      best = key;
    } else if (value > secondScore) {
      secondScore = value;
    }
  });
  final double confidence =
      (0.62 + (bestScore - math.max(0, secondScore)).clamp(0.0, 0.28)).clamp(0.62, 0.92);
  final List<String> evidence = <String>[
    '发丝纹理能量 ${energy.toStringAsFixed(1)}（越高越粗/越卷）',
    '方向性 ${anisotropy.toStringAsFixed(2)}（越高越卷曲）',
    '头发覆盖率 ${(coverage * 100).round()}%',
    '高光占比 ${(highlightFrac * 100).round()}%',
    '边缘起伏 ${(boundaryRatio * 100).round()}%',
  ];
  return _TexturePick(best, confidence, evidence);
}

/// 后脑照：从复杂背景中分离头部轮廓，判断宽头 / 长头 / 偏头 / 圆头。
HeadDiagnosis analyzeBack(RgbaImage image) {
  final _Silhouette? sil = _extractSilhouette(image);
  if (sil == null) {
    return const HeadDiagnosis(
      ok: false,
      failure: '没有分离出清晰的后脑轮廓。请背对镜头、让头部居中并完整入镜重拍；不需要专门找纯色背景，头发自然贴顺即可',
    );
  }
  final double aspect = sil.height / sil.width;
  final double symmetry = sil.symmetry;
  final double topRatio = sil.widthAt(0.18) / sil.maxWidth;
  final double bottomRatio = sil.widthAt(0.72) / sil.maxWidth;
  final List<String> evidence = <String>[
    '头高/头宽 ${aspect.toStringAsFixed(2)}',
    '左右对称度 ${(symmetry * 100).round()}%',
    '颅顶宽/最大宽 ${(topRatio * 100).round()}%',
    '后颈宽/最大宽 ${(bottomRatio * 100).round()}%',
  ];
  if (symmetry < 0.86) {
    return HeadDiagnosis(
      ok: true,
      shape: '偏头',
      confidence: (0.76 + (0.86 - symmetry) * 1.6).clamp(0.74, 0.92),
      evidence: <String>[...evidence, '左右轮廓明显不对称'],
    );
  }
  if (aspect > 1.38) {
    return HeadDiagnosis(
      ok: true,
      shape: '长头',
      confidence: (0.74 + (aspect - 1.38) * 1.4).clamp(0.72, 0.92),
      evidence: <String>[...evidence, '头型纵向偏长'],
    );
  }
  if (aspect < 1.14) {
    return HeadDiagnosis(
      ok: true,
      shape: '宽头',
      confidence: (0.74 + (1.14 - aspect) * 1.8).clamp(0.72, 0.92),
      evidence: <String>[...evidence, '头型横向偏宽'],
    );
  }
  if (topRatio < 0.82) {
    return HeadDiagnosis(
      ok: true,
      shape: '尖头',
      confidence: (0.72 + (0.82 - topRatio) * 1.2).clamp(0.70, 0.90),
      evidence: <String>[...evidence, '颅顶向上收尖'],
    );
  }
  return HeadDiagnosis(
    ok: true,
    shape: '圆头',
    confidence: 0.74,
    evidence: <String>[...evidence, '轮廓圆润、左右基本对称'],
  );
}

/// 侧面照（约定脸朝画面左侧）：从头部侧面轮廓判断圆头 / 扁头 / 尖头 / 长头。
HeadDiagnosis analyzeSide(RgbaImage image) {
  final _Silhouette? sil = _extractSilhouette(image);
  if (sil == null) {
    return const HeadDiagnosis(
      ok: false,
      failure: '没有分离出清晰的侧面轮廓。请侧对镜头、脸朝画面左侧，让头部居中完整入镜重拍；不必更换纯色背景',
    );
  }
  final double aspect = sil.height / sil.width;
  final double topRatio = sil.widthAt(0.12) / sil.maxWidth;
  final double occiputRatio = sil.widthAt(0.52) / sil.maxWidth;
  final double lowerRatio = sil.widthAt(0.78) / sil.maxWidth;
  final List<String> evidence = <String>[
    '头高/前后径 ${aspect.toStringAsFixed(2)}',
    '颅顶宽/最大宽 ${(topRatio * 100).round()}%',
    '后脑最凸/最大宽 ${(occiputRatio * 100).round()}%',
    '后颈收窄 ${(lowerRatio * 100).round()}%',
  ];
  // 只有整体前后径偏窄（aspect 偏大）且后脑中下段持续收窄时，才判扁头。
  // 圆头侧面的颅顶到后脑过渡饱满，不能因单一行宽波动就被误判为扁头。
  final bool clearlyFlat =
      (occiputRatio < 0.72 && aspect >= 1.22) || occiputRatio < 0.62;
  if (clearlyFlat) {
    return HeadDiagnosis(
      ok: true,
      shape: '扁头',
      confidence: (0.74 + (0.72 - occiputRatio).clamp(0.0, 0.2) * 1.4)
          .clamp(0.72, 0.92),
      evidence: <String>[...evidence, '后脑弧度偏平、前后径偏窄'],
    );
  }
  if (topRatio < 0.48) {
    return HeadDiagnosis(
      ok: true,
      shape: '尖头',
      confidence: (0.74 + (0.48 - topRatio) * 1.6).clamp(0.72, 0.92),
      evidence: <String>[...evidence, '颅顶明显向上收尖'],
    );
  }
  if (aspect > 1.40) {
    return HeadDiagnosis(
      ok: true,
      shape: '长头',
      confidence: (0.72 + (aspect - 1.40) * 1.4).clamp(0.70, 0.90),
      evidence: <String>[...evidence, '前后径偏长'],
    );
  }
  if (occiputRatio >= 0.74 && aspect <= 1.34) {
    return HeadDiagnosis(
      ok: true,
      shape: '圆头',
      confidence: (0.74 + (occiputRatio - 0.74) * 1.2).clamp(0.74, 0.90),
      evidence: <String>[...evidence, '后脑饱满、颅顶过渡圆润'],
    );
  }
  return HeadDiagnosis(
    ok: true,
    shape: '圆头',
    confidence: 0.72,
    evidence: <String>[...evidence, '轮廓整体接近标准圆头'],
  );
}

class _Silhouette {
  const _Silhouette({
    required this.width,
    required this.height,
    required this.maxWidth,
    required this.symmetry,
    required this.rowSpan,
  });

  final double width;
  final double height;
  final double maxWidth;
  final double symmetry;
  final List<double> rowSpan;

  double widthAt(double t) {
    final int index = (rowSpan.length * t).round().clamp(0, rowSpan.length - 1);
    final int from = math.max(0, index - 2);
    final int to = math.min(rowSpan.length - 1, index + 2);
    double best = 0;
    for (int i = from; i <= to; i++) {
      if (rowSpan[i] > best) best = rowSpan[i];
    }
    return best;
  }
}

_Silhouette? _extractSilhouette(RgbaImage image) {
  final _ImageStats stats = _ImageStats(image);
  final int w = stats.width;
  final int h = stats.height;
  if (w < 32 || h < 32) return null;
  final int total = w * h;

  // 1) 背景调色板：只利用画面顶部与左右上段估计背景色，避免衣服/肩膀干扰。
  final Float32List paletteDist = Float32List(total);
  for (int p = 0; p < total; p++) {
    paletteDist[p] = stats.backgroundDistance(p);
  }
  _Silhouette? tryPalette(double threshold) {
    final Uint8List fg = Uint8List(total);
    for (int p = 0; p < total; p++) {
      if (paletteDist[p] > threshold) fg[p] = 1;
    }
    return _silhouetteFromMask(fg, w, h);
  }

  for (final double threshold in <double>[28, 40, 18]) {
    final _Silhouette? sil = tryPalette(threshold);
    if (sil != null) return sil;
  }

  // 2) 逐行背景模型：支持墙面明暗渐变、左右光照不均、非纯色室内背景。
  final Float32List rowDist = _rowBackgroundDistance(image);
  _Silhouette? tryRows(double threshold) {
    final Uint8List fg = Uint8List(total);
    for (int p = 0; p < total; p++) {
      if (rowDist[p] > threshold) fg[p] = 1;
    }
    return _silhouetteFromMask(fg, w, h);
  }

  for (final double threshold in <double>[24, 15, 34]) {
    final _Silhouette? sil = tryRows(threshold);
    if (sil != null) return sil;
  }
  return null;
}

/// 按行估计背景：取每行左右边缘条带的中位色，水平方向做线性插值，
/// 这样渐变背景也能得到接近真实背景的参考色；画面下方肩膀区域沿用上段参考。
Float32List _rowBackgroundDistance(RgbaImage image) {
  final int w = image.width;
  final int h = image.height;
  final Float32List dist = Float32List(w * h);
  final int strip = math.max(2, w ~/ 15);
  final int sideRows = math.max(4, (h * 0.74).round());
  final List<double> leftR = List<double>.filled(h, 0);
  final List<double> leftG = List<double>.filled(h, 0);
  final List<double> leftB = List<double>.filled(h, 0);
  final List<double> rightR = List<double>.filled(h, 0);
  final List<double> rightG = List<double>.filled(h, 0);
  final List<double> rightB = List<double>.filled(h, 0);
  final int sampleStep = math.max(1, w ~/ 96);

  void medianRow(int y) {
    final List<int> rs = <int>[];
    final List<int> gs = <int>[];
    final List<int> bs = <int>[];
    for (int x = 0; x < strip; x += sampleStep) {
      final int o = image.offset(x, y);
      rs.add(image.bytes[o]);
      gs.add(image.bytes[o + 1]);
      bs.add(image.bytes[o + 2]);
    }
    rs.sort();
    gs.sort();
    bs.sort();
    final int mid = rs.length ~/ 2;
    leftR[y] = rs[mid].toDouble();
    leftG[y] = gs[mid].toDouble();
    leftB[y] = bs[mid].toDouble();
    final List<int> rs2 = <int>[];
    final List<int> gs2 = <int>[];
    final List<int> bs2 = <int>[];
    for (int x = w - strip; x < w; x += sampleStep) {
      final int o = image.offset(x, y);
      rs2.add(image.bytes[o]);
      gs2.add(image.bytes[o + 1]);
      bs2.add(image.bytes[o + 2]);
    }
    rs2.sort();
    gs2.sort();
    bs2.sort();
    final int mid2 = rs2.length ~/ 2;
    rightR[y] = rs2[mid2].toDouble();
    rightG[y] = gs2[mid2].toDouble();
    rightB[y] = bs2[mid2].toDouble();
  }

  for (int y = 0; y < sideRows; y += sampleStep) {
    medianRow(y);
  }
  for (int y = 1; y < sideRows; y++) {
    if (leftR[y] == 0 && leftG[y] == 0 && rightR[y] == 0) {
      leftR[y] = leftR[y - 1];
      leftG[y] = leftG[y - 1];
      leftB[y] = leftB[y - 1];
      rightR[y] = rightR[y - 1];
      rightG[y] = rightG[y - 1];
      rightB[y] = rightB[y - 1];
    }
  }
  final int fallbackRow = math.min(h - 1, math.max(0, (h * 0.64).round()));
  final double denom = math.max(1.0, (w - 1).toDouble());
  for (int y = 0; y < h; y++) {
    final int ref = y < sideRows ? y : fallbackRow;
    final double lr = leftR[ref];
    final double lg = leftG[ref];
    final double lb = leftB[ref];
    final double rr = rightR[ref];
    final double rg = rightG[ref];
    final double rb = rightB[ref];
    for (int x = 0; x < w; x++) {
      final double t = x / denom;
      final double br = lr + (rr - lr) * t;
      final double bg = lg + (rg - lg) * t;
      final double bb = lb + (rb - lb) * t;
      final int o = image.offset(x, y);
      final double dr = image.bytes[o] - br;
      final double dg = image.bytes[o + 1] - bg;
      final double db = image.bytes[o + 2] - bb;
      dist[y * w + x] = math.sqrt(dr * dr + dg * dg + db * db);
    }
  }
  return dist;
}

class _CompInfo {
  const _CompInfo(this.pixels, this.minX, this.maxX, this.minY, this.maxY, this.score);

  final List<int> pixels;
  final int minX;
  final int maxX;
  final int minY;
  final int maxY;
  final double score;
}

_Silhouette? _silhouetteFromMask(Uint8List fg, int w, int h) {
  final int total = w * h;
  final Uint8List visited = Uint8List(total);
  final Int32List queue = Int32List(total);
  final List<_CompInfo> comps = <_CompInfo>[];
  for (int start = 0; start < total; start++) {
    if (fg[start] != 1 || visited[start] == 1) continue;
    int head = 0;
    int tail = 0;
    queue[tail++] = start;
    visited[start] = 1;
    final List<int> pixels = <int>[];
    int minX = w;
    int maxX = -1;
    int minY = h;
    int maxY = -1;
    while (head < tail) {
      final int p = queue[head++];
      pixels.add(p);
      final int x = p % w;
      final int y = p ~/ w;
      if (x < minX) minX = x;
      if (x > maxX) maxX = x;
      if (y < minY) minY = y;
      if (y > maxY) maxY = y;
      if (x > 0) {
        final int n = p - 1;
        if (fg[n] == 1 && visited[n] == 0) {
          visited[n] = 1;
          queue[tail++] = n;
        }
      }
      if (x < w - 1) {
        final int n = p + 1;
        if (fg[n] == 1 && visited[n] == 0) {
          visited[n] = 1;
          queue[tail++] = n;
        }
      }
      if (y > 0) {
        final int n = p - w;
        if (fg[n] == 1 && visited[n] == 0) {
          visited[n] = 1;
          queue[tail++] = n;
        }
      }
      if (y < h - 1) {
        final int n = p + w;
        if (fg[n] == 1 && visited[n] == 0) {
          visited[n] = 1;
          queue[tail++] = n;
        }
      }
    }
    final int n = pixels.length;
    if (n < total * 0.008) continue;
    final int boxW = maxX - minX + 1;
    final int boxH = maxY - minY + 1;
    if (boxW < w * 0.08 || boxH < h * 0.10) continue;
    final double cxNorm = ((minX + maxX) * 0.5) / w;
    final double centered = 1 - ((cxNorm - 0.5).abs() * 2).clamp(0.0, 1.0);
    double score = math.min(n / total, 0.30) + 0.55 * centered;
    if (n > total * 0.55) score *= 0.45;
    if (minX <= 0 || maxX >= w - 1) score *= 0.72;
    if (maxY >= h - 1) score *= 0.90;
    comps.add(_CompInfo(pixels, minX, maxX, minY, maxY, score));
  }
  comps.sort((_CompInfo a, _CompInfo b) => b.score.compareTo(a.score));
  final int tries = math.min(4, comps.length);
  for (int i = 0; i < tries; i++) {
    final _Silhouette? sil = _buildSilhouette(comps[i].pixels, w, h);
    if (sil != null) return sil;
  }
  return null;
}

/// 把连通前景整理为头部轮廓：自动裁掉脖子/肩膀，并计算宽高与左右对称度。
_Silhouette? _buildSilhouette(List<int> pixels, int w, int h) {
  final List<int> rmin = List<int>.filled(h, w);
  final List<int> rmax = List<int>.filled(h, -1);
  int y0 = h;
  int y1 = -1;
  for (final int p in pixels) {
    final int x = p % w;
    final int y = p ~/ w;
    if (y < y0) y0 = y;
    if (y > y1) y1 = y;
    if (x < rmin[y]) rmin[y] = x;
    if (x > rmax[y]) rmax[y] = x;
  }
  if (y1 < y0) return null;
  final List<double> spans = List<double>.filled(y1 - y0 + 1, 0);
  double peak = 0;
  for (int y = y0; y <= y1; y++) {
    if (rmax[y] < rmin[y]) continue;
    final double s = (rmax[y] - rmin[y] + 1).toDouble();
    spans[y - y0] = s;
    if (s > peak) peak = s;
  }
  if (peak < 8) return null;

  // 从头顶向下寻找第一次明显收窄：头型轮廓在颈部收窄，肩膀随后会重新变宽。
  // 不能先用全图最大宽定位，否则肩膀比头更宽时，颈部会被漏掉。
  int trimRel = spans.length - 1;
  int neckRel = -1;
  double runningPeak = 0;
  int peakRowRel = 0;
  int narrowRun = 0;
  for (int i = 0; i < spans.length; i++) {
    final double s = spans[i];
    if (s <= 0) continue;
    if (s > runningPeak) {
      runningPeak = s;
      peakRowRel = i;
      narrowRun = 0;
      continue;
    }
    if (runningPeak >= 8 && i > peakRowRel + 2 && s <= runningPeak * 0.70) {
      narrowRun++;
      if (narrowRun >= 2) {
        neckRel = i - narrowRun + 1;
        break;
      }
    } else {
      narrowRun = 0;
    }
  }
  if (neckRel >= 0) {
    final double headPeak = runningPeak;
    final int lookEnd = math.min(
      spans.length - 1,
      neckRel + math.max(4, (spans.length * 0.30).round()),
    );
    bool widenAfter = false;
    for (int i = neckRel; i <= lookEnd; i++) {
      if (spans[i] > headPeak * 1.10) {
        widenAfter = true;
        break;
      }
    }
    int narrowEnd = neckRel;
    while (narrowEnd < spans.length && spans[narrowEnd] <= headPeak * 0.70) {
      narrowEnd++;
    }
    final int narrowLen = narrowEnd - neckRel;
    final bool longNarrow = narrowLen > spans.length * 0.17;
    if (widenAfter || longNarrow) {
      trimRel = neckRel;
    }
  }

  int tx0 = w;
  int tx1 = -1;
  int yMin = y1;
  int yMax = y0;
  for (int y = y0; y <= y0 + trimRel && y <= y1; y++) {
    if (rmax[y] < rmin[y]) continue;
    if (rmin[y] < tx0) tx0 = rmin[y];
    if (rmax[y] > tx1) tx1 = rmax[y];
    if (y < yMin) yMin = y;
    if (y > yMax) yMax = y;
  }
  if (tx1 < tx0 || yMax < yMin) return null;
  final int th = yMax - yMin + 1;
  final int tw = tx1 - tx0 + 1;
  if (tw < w * 0.10 || th < h * 0.11) return null;
  if (tw > w * 0.92 || th > h * 0.94) return null;
  final double aspect = th / tw;
  if (aspect < 0.50 || aspect > 2.7) return null;

  final List<double> outSpans = List<double>.filled(th, 0);
  double maxSpan = 0;
  for (int y = yMin; y <= yMax; y++) {
    if (rmax[y] < rmin[y]) continue;
    final double s = (rmax[y] - rmin[y] + 1).toDouble();
    outSpans[y - yMin] = s;
    if (s > maxSpan) maxSpan = s;
  }
  if (maxSpan < 8) return null;

  // 以包围盒中轴衡量左右轮廓镜像对称度。
  final double axis = (tx0 + tx1 + 1) / 2.0;
  double diff = 0;
  double spanSum = 0;
  for (int y = yMin; y <= yMax; y++) {
    if (rmax[y] < rmin[y]) continue;
    final double leftW = axis - rmin[y];
    final double rightW = rmax[y] + 1 - axis;
    diff += (leftW - rightW).abs();
    spanSum += rmax[y] - rmin[y] + 1;
  }
  final double symmetry =
      (1 - diff / math.max(1.0, spanSum)).clamp(0.0, 1.0);

  return _Silhouette(
    width: tw.toDouble(),
    height: th.toDouble(),
    maxWidth: maxSpan,
    symmetry: symmetry,
    rowSpan: outSpans,
  );
}

class _ImageStats {
  _ImageStats(this.image)
      : width = image.width,
        height = image.height,
        luma = Float32List(image.width * image.height) {
    for (int i = 0; i < width * height; i++) {
      final int o = i * 4;
      final double r = image.bytes[o].toDouble();
      final double g = image.bytes[o + 1].toDouble();
      final double b = image.bytes[o + 2].toDouble();
      luma[i] = 0.299 * r + 0.587 * g + 0.114 * b;
    }
    backgroundPalette = _estimateBackgroundPalette(image);
    background = backgroundPalette.isEmpty
        ? const _Color(255, 255, 255)
        : backgroundPalette.first;
  }

  final RgbaImage image;
  final int width;
  final int height;
  final Float32List luma;
  late final List<_Color> backgroundPalette;
  late final _Color background;

  /// 背景色模型：只取画面上方和左右上段的边框像素做颜色聚类，
  /// 避免人物肩膀、衣服占满底边时把衣服误当成背景。
  static List<_Color> _estimateBackgroundPalette(RgbaImage image) {
    final int w = image.width;
    final int h = image.height;
    if (w <= 0 || h <= 0) return <_Color>[const _Color(255, 255, 255)];
    final List<double> sumR = List<double>.filled(4096, 0);
    final List<double> sumG = List<double>.filled(4096, 0);
    final List<double> sumB = List<double>.filled(4096, 0);
    final List<int> counts = List<int>.filled(4096, 0);
    final int step = math.max(1, math.min(w, h) ~/ 46);

    void addPixel(int x, int y, int weight) {
      final int o = image.offset(x, y);
      final int r = image.bytes[o];
      final int g = image.bytes[o + 1];
      final int b = image.bytes[o + 2];
      final int bin = (r ~/ 16) * 256 + (g ~/ 16) * 16 + (b ~/ 16);
      sumR[bin] += r * weight;
      sumG[bin] += g * weight;
      sumB[bin] += b * weight;
      counts[bin] += weight;
    }

    final int sideLimit = (h * 0.72).round().clamp(1, h - 1);
    for (int x = 0; x < w; x += step) {
      addPixel(x, 0, 2);
      addPixel(x, (h * 0.03).round().clamp(0, h - 1), 1);
    }
    for (int y = 0; y <= sideLimit; y += step) {
      addPixel(0, y, 2);
      addPixel(w - 1, y, 2);
      addPixel((w * 0.03).round().clamp(0, w - 1), y, 1);
      addPixel((w * 0.97).round().clamp(0, w - 1), y, 1);
    }
    // 上方两个角通常是墙面/室内背景，加权避免被主体边缘污染。
    final int band = math.max(2, math.min(w, h) ~/ 14);
    for (int y = 0; y < band; y += math.max(1, step ~/ 2)) {
      for (int x = 0; x < band; x += math.max(1, step ~/ 2)) {
        addPixel(x, y, 3);
        addPixel(w - 1 - x, y, 3);
      }
    }

    final List<int> order = List<int>.generate(4096, (int i) => i)
      ..sort((int a, int b) => counts[b].compareTo(counts[a]));
    final int maxCount = counts[order.first];
    final List<_Color> palette = <_Color>[];
    for (final int bin in order) {
      final int count = counts[bin];
      if (count <= 0) break;
      if (palette.isNotEmpty && count < maxCount * 0.12) break;
      final _Color color = _Color(
        sumR[bin] / count,
        sumG[bin] / count,
        sumB[bin] / count,
      );
      bool duplicate = false;
      for (final _Color existing in palette) {
        if (_colorDistance(color, existing) < 26) {
          duplicate = true;
          break;
        }
      }
      if (!duplicate) palette.add(color);
      if (palette.length >= 5) break;
    }
    if (palette.isEmpty) return <_Color>[const _Color(255, 255, 255)];
    return palette;
  }

  double backgroundDistance(int pixelIndex) {
    double best = double.infinity;
    for (final _Color color in backgroundPalette) {
      final double d = _pixelColorDistance(image, pixelIndex, color);
      if (d < best) best = d;
    }
    return best.isFinite ? best : 0;
  }

  double colorDistance(int pixelIndex) => backgroundDistance(pixelIndex);

  bool isForeground(int pixelIndex) => backgroundDistance(pixelIndex) > 30;

  bool isSkin(int pixelIndex) {
    final int o = pixelIndex * 4;
    final double r = image.bytes[o].toDouble();
    final double g = image.bytes[o + 1].toDouble();
    final double b = image.bytes[o + 2].toDouble();
    final double y = 0.299 * r + 0.587 * g + 0.114 * b;
    final double cb = 128 - 0.168736 * r - 0.331264 * g + 0.5 * b;
    final double cr = 128 + 0.5 * r - 0.418688 * g - 0.081312 * b;
    // 标准肤色范围 + 略放宽暖光/阴影下的肤色范围；同时要求有红黄暖色差，
    // 避免把浅灰/白墙误判成皮肤。
    final bool core = y > 38 &&
        y < 250 &&
        cb >= 76 &&
        cb <= 132 &&
        cr >= 131 &&
        cr <= 178 &&
        r > 52;
    final bool warm = y > 30 &&
        y < 252 &&
        cb >= 68 &&
        cb <= 136 &&
        cr >= 128 &&
        cr <= 184 &&
        r > 48 &&
        r - g >= 10 &&
        g - b >= 4 &&
        r - b >= 16;
    return core || warm;
  }
}

double _colorDistance(_Color a, _Color b) {
  final double dr = a.r - b.r;
  final double dg = a.g - b.g;
  final double db = a.b - b.b;
  return math.sqrt(dr * dr + dg * dg + db * db);
}

double _pixelColorDistance(RgbaImage image, int pixelIndex, _Color color) {
  final int o = pixelIndex * 4;
  final double dr = image.bytes[o] - color.r;
  final double dg = image.bytes[o + 1] - color.g;
  final double db = image.bytes[o + 2] - color.b;
  return math.sqrt(dr * dr + dg * dg + db * db);
}

/// 在肤色连通域中挑选最像“脸”的一块：居中、竖向比例合理、
/// 不紧贴左右/上边框，避免把暖色墙面或背景家具当成脸。
List<int> _pickFaceComponent(Uint8List mask, int width, int height) {
  final int total = width * height;
  final Uint8List visited = Uint8List(total);
  final Int32List queue = Int32List(total);
  List<int> best = <int>[];
  double bestScore = -1;
  for (int start = 0; start < total; start++) {
    if (mask[start] != 1 || visited[start] == 1) continue;
    int head = 0;
    int tail = 0;
    queue[tail++] = start;
    visited[start] = 1;
    final List<int> current = <int>[];
    int minX = width;
    int maxX = -1;
    int minY = height;
    int maxY = -1;
    while (head < tail) {
      final int p = queue[head++];
      current.add(p);
      final int x = p % width;
      final int y = p ~/ width;
      if (x < minX) minX = x;
      if (x > maxX) maxX = x;
      if (y < minY) minY = y;
      if (y > maxY) maxY = y;
      if (x > 0) {
        final int n = p - 1;
        if (mask[n] == 1 && visited[n] == 0) {
          visited[n] = 1;
          queue[tail++] = n;
        }
      }
      if (x < width - 1) {
        final int n = p + 1;
        if (mask[n] == 1 && visited[n] == 0) {
          visited[n] = 1;
          queue[tail++] = n;
        }
      }
      if (y > 0) {
        final int n = p - width;
        if (mask[n] == 1 && visited[n] == 0) {
          visited[n] = 1;
          queue[tail++] = n;
        }
      }
      if (y < height - 1) {
        final int n = p + width;
        if (mask[n] == 1 && visited[n] == 0) {
          visited[n] = 1;
          queue[tail++] = n;
        }
      }
    }
    final int bw = maxX - minX + 1;
    final int bh = maxY - minY + 1;
    if (current.length < total * 0.008) continue;
    if (minX <= 0 || maxX >= width - 1 || minY <= 0) continue;
    if (bw > width * 0.92 || bh > height * 0.96) continue;
    if (bw < width * 0.08 || bh < height * 0.12) continue;
    final double aspect = bh / bw;
    if (aspect < 0.55 || aspect > 2.8) continue;
    final double centered =
        (1 - ((minX + maxX + 1) / (2.0 * width) - 0.5).abs() * 2)
            .clamp(0.0, 1.0);
    final double shapeFit =
        (1 - ((aspect - 1.35).abs() / 1.15)).clamp(0.0, 1.0);
    final double areaFit = math.min(current.length / total, 0.30);
    final double score = areaFit + 0.45 * centered + 0.36 * shapeFit;
    if (score > bestScore) {
      bestScore = score;
      best = current;
    }
  }
  return best;
}

_Box _boxOf(List<int> pixels, int width) {
  int minX = width;
  int maxX = 0;
  int minY = 1 << 20;
  int maxY = 0;
  for (final int p in pixels) {
    final int x = p % width;
    final int y = p ~/ width;
    if (x < minX) minX = x;
    if (x > maxX) maxX = x;
    if (y < minY) minY = y;
    if (y > maxY) maxY = y;
  }
  return _Box(minX, minY, maxX, maxY);
}

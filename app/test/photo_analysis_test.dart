import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:styletrace/diagnosis/photo_analysis.dart';

RgbaImage _canvas(int w, int h, List<int> bg) {
  final Uint8List bytes = Uint8List(w * h * 4);
  for (int i = 0; i < w * h; i++) {
    final int o = i * 4;
    bytes[o] = bg[0];
    bytes[o + 1] = bg[1];
    bytes[o + 2] = bg[2];
    bytes[o + 3] = 255;
  }
  return RgbaImage(width: w, height: h, bytes: bytes);
}

void _ellipse(
  RgbaImage img,
  double cx,
  double cy,
  double rx,
  double ry,
  List<int> color,
) {
  for (int y = 0; y < img.height; y++) {
    for (int x = 0; x < img.width; x++) {
      final double dx = (x - cx) / rx;
      final double dy = (y - cy) / ry;
      if (dx * dx + dy * dy <= 1) {
        final int o = img.offset(x, y);
        img.bytes[o] = color[0];
        img.bytes[o + 1] = color[1];
        img.bytes[o + 2] = color[2];
        img.bytes[o + 3] = 255;
      }
    }
  }
}

void _rect(
  RgbaImage img,
  int x0,
  int y0,
  int x1,
  int y1,
  List<int> color,
) {
  for (int y = y0; y <= y1 && y < img.height; y++) {
    for (int x = x0; x <= x1 && x < img.width; x++) {
      final int o = img.offset(x, y);
      img.bytes[o] = color[0];
      img.bytes[o + 1] = color[1];
      img.bytes[o + 2] = color[2];
      img.bytes[o + 3] = 255;
    }
  }
}

void main() {
  test('尺寸过小的照片会被拒绝并给出提示', () {
    final RgbaImage tiny = _canvas(16, 16, <int>[230, 230, 230]);
    final FrontDiagnosis front = analyzeFront(tiny);
    expect(front.ok, isFalse);
    expect(front.failure, contains('尺寸'));
    expect(analyzeBack(tiny).ok, isFalse);
    expect(analyzeSide(tiny).ok, isFalse);
  });

  test('空白照片不会给出臆测结果', () {
    final RgbaImage blank = _canvas(120, 160, <int>[240, 240, 240]);
    final FrontDiagnosis front = analyzeFront(blank);
    expect(front.ok, isFalse);
    expect(front.failure, isNotEmpty);
    expect(front.faceShape, isEmpty);
    expect(front.hairTexture, isEmpty);

    final HeadDiagnosis back = analyzeBack(blank);
    expect(back.ok, isFalse);
    expect(back.failure, isNotEmpty);
    expect(back.shape, isEmpty);

    final HeadDiagnosis side = analyzeSide(blank);
    expect(side.ok, isFalse);
    expect(side.failure, isNotEmpty);
    expect(side.shape, isEmpty);
  });

  test('正面照可离线识别人脸轮廓与发质', () {
    final RgbaImage image = _canvas(120, 160, <int>[236, 234, 232]);
    // 深色头发覆盖头顶与两侧
    _ellipse(image, 60, 50, 36, 32, <int>[32, 30, 28]);
    // 肤色脸部
    _ellipse(image, 60, 86, 28, 38, <int>[224, 172, 140]);
    // 较窄的脖子
    _rect(image, 50, 120, 69, 159, <int>[224, 172, 140]);

    final FrontDiagnosis front = analyzeFront(image);
    expect(front.ok, isTrue, reason: front.failure);
    expect(
      <String>['圆脸', '方脸', '长脸', '心形脸', '菱形脸', '椭圆脸'],
      contains(front.faceShape),
    );
    expect(front.faceConfidence, inInclusiveRange(0.6, 1.0));
    expect(front.faceEvidence, isNotEmpty);
    expect(front.hairTexture, isNotEmpty);
    expect(
      <String>['细软塌', '粗硬多', '自然卷', '发量偏少', '受损毛躁'],
      contains(front.hairTexture),
    );
    expect(front.textureConfidence, inInclusiveRange(0.6, 1.0));
    expect(front.textureEvidence, isNotEmpty);
  });

  test('后脑与侧面轮廓可离线判断头型', () {
    final RgbaImage image = _canvas(120, 160, <int>[240, 240, 240]);
    _ellipse(image, 60, 80, 26, 38, <int>[40, 44, 52]);

    final HeadDiagnosis back = analyzeBack(image);
    expect(back.ok, isTrue, reason: back.failure);
    expect(
      <String>['圆头', '扁头', '尖头', '长头', '宽头', '偏头'],
      contains(back.shape),
    );
    expect(back.confidence, inInclusiveRange(0.6, 1.0));
    expect(back.evidence, isNotEmpty);

    final HeadDiagnosis side = analyzeSide(image);
    expect(side.ok, isTrue, reason: side.failure);
    expect(
      <String>['圆头', '扁头', '尖头', '长头', '宽头', '偏头'],
      contains(side.shape),
    );
    expect(side.confidence, inInclusiveRange(0.6, 1.0));
    expect(side.evidence, isNotEmpty);
  });

  test('渐变图案背景、肩膀衣服入镜、人物略偏移也能识别正脸与发质', () {
    final RgbaImage image = _canvas(240, 320, <int>[120, 130, 140]);
    // 左冷右暖的墙面渐变 + 窗帘条纹，模拟真实室内背景。
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final double t = x / (image.width - 1);
        final int stripe = (x ~/ 24).isEven ? 12 : 0;
        final int r = (72 + t * 128 + y * 0.08 + stripe).round().clamp(0, 255);
        final int g = (96 + t * 94 + y * 0.06 + stripe ~/ 2).round().clamp(0, 255);
        final int b = (140 - t * 12 + y * 0.02).round().clamp(0, 255);
        final int o = image.offset(x, y);
        image.bytes[o] = r;
        image.bytes[o + 1] = g;
        image.bytes[o + 2] = b;
        image.bytes[o + 3] = 255;
      }
    }
    // 颈部、深色上衣与宽肩膀入镜。
    _rect(image, 108, 165, 152, 270, <int>[206, 156, 124]);
    _ellipse(image, 132, 318, 156, 74, <int>[46, 62, 88]);
    // 头发与完整露出的脸，整体略偏右。
    _ellipse(image, 128, 106, 58, 60, <int>[42, 30, 24]);
    _ellipse(image, 78, 138, 11, 19, <int>[206, 156, 124]);
    _ellipse(image, 178, 138, 11, 19, <int>[206, 156, 124]);
    _ellipse(image, 128, 132, 43, 55, <int>[210, 160, 128]);

    final FrontDiagnosis front = analyzeFront(image);
    expect(front.ok, isTrue, reason: front.failure);
    expect(front.faceShape, isNotEmpty);
    expect(front.faceConfidence, inInclusiveRange(0.6, 1.0));
    expect(front.hairTexture, isNotEmpty);
    expect(
      <String>['细软塌', '粗硬多', '自然卷', '发量偏少', '受损毛躁'],
      contains(front.hairTexture),
    );
    expect(front.textureConfidence, inInclusiveRange(0.6, 1.0));
    expect(front.textureEvidence, isNotEmpty);
  });

  test('暖米色墙面与浅肤色接近时仍能分离脸部与头发', () {
    final RgbaImage image = _canvas(240, 320, <int>[214, 198, 180]);
    _rect(image, 105, 160, 135, 262, <int>[232, 190, 164]);
    _ellipse(image, 120, 320, 145, 72, <int>[58, 74, 66]);
    _ellipse(image, 120, 106, 55, 58, <int>[118, 82, 56]);
    _ellipse(image, 71, 132, 10, 18, <int>[232, 190, 164]);
    _ellipse(image, 169, 132, 10, 18, <int>[232, 190, 164]);
    _ellipse(image, 120, 130, 42, 53, <int>[234, 192, 166]);

    final FrontDiagnosis front = analyzeFront(image);
    expect(front.ok, isTrue, reason: front.failure);
    expect(front.faceShape, isNotEmpty);
    expect(front.hairTexture, isNotEmpty);
    expect(front.textureEvidence, isNotEmpty);
  });

  test('带渐变墙面与肩膀的后脑、侧面照仍可识别头型', () {
    RgbaImage scene() {
      final RgbaImage image = _canvas(240, 320, <int>[120, 135, 150]);
      for (int y = 0; y < image.height; y++) {
        final int base = 108 + (y * 0.16).round();
        final int stripe = (y ~/ 34).isEven ? 8 : 0;
        for (int x = 0; x < image.width; x++) {
          final int o = image.offset(x, y);
          image.bytes[o] = (base - 22 + stripe).clamp(0, 255);
          image.bytes[o + 1] = (base - 4 + stripe).clamp(0, 255);
          image.bytes[o + 2] = (base + 24).clamp(0, 255);
          image.bytes[o + 3] = 255;
        }
      }
      _rect(image, 104, 170, 135, 258, <int>[200, 154, 124]);
      _ellipse(image, 120, 320, 150, 76, <int>[58, 74, 84]);
      _ellipse(image, 120, 112, 50, 62, <int>[38, 32, 28]);
      return image;
    }

    final HeadDiagnosis back = analyzeBack(scene());
    expect(back.ok, isTrue, reason: back.failure);
    expect(
      <String>['圆头', '扁头', '尖头', '长头', '宽头', '偏头'],
      contains(back.shape),
    );
    expect(back.confidence, inInclusiveRange(0.6, 1.0));

    final HeadDiagnosis side = analyzeSide(scene());
    expect(side.ok, isTrue, reason: side.failure);
    expect(
      <String>['圆头', '扁头', '尖头', '长头', '宽头', '偏头'],
      contains(side.shape),
    );
  });

  test('颧骨中段最宽且额头下颌同时收窄时识别为菱形脸', () {
    final RgbaImage image = _canvas(240, 320, <int>[236, 234, 232]);
    _ellipse(image, 120, 112, 60, 48, <int>[38, 32, 28]);
    // 菱形脸：额部与下颌相对颧骨明显收窄，最宽处位于颧骨中段。
    for (int y = 78; y <= 216; y++) {
      double half;
      if (y <= 82) {
        half = 34.0;
      } else if (y <= 138) {
        half = 34.0 + 18.0 * (y - 82) / 56.0;
      } else {
        half = 52.0 * (216 - y) / 78.0;
      }
      final int x0 = (120 - half).round();
      final int x1 = (120 + half).round();
      _rect(image, x0, y, x1, y, <int>[224, 172, 140]);
    }

    final FrontDiagnosis front = analyzeFront(image);
    expect(front.ok, isTrue, reason: front.failure);
    expect(front.faceShape, '菱形脸');
    expect(front.hairTexture, isNotEmpty);
  });

  test('带颈部和肩膀的圆头侧面照不会被误判成扁头', () {
    final RgbaImage image = _canvas(240, 320, <int>[236, 234, 232]);
    _rect(image, 108, 150, 133, 252, <int>[206, 156, 124]);
    _ellipse(image, 120, 320, 150, 75, <int>[58, 74, 96]);
    _ellipse(image, 120, 110, 48, 52, <int>[38, 32, 28]);

    final HeadDiagnosis side = analyzeSide(image);
    expect(side.ok, isTrue, reason: side.failure);
    expect(side.shape, '圆头');
  });

  test('纯米色空墙不会被误判为有人脸', () {
    final RgbaImage image = _canvas(240, 320, <int>[214, 198, 180]);
    _ellipse(image, 120, 320, 145, 72, <int>[58, 74, 66]);
    final FrontDiagnosis front = analyzeFront(image);
    expect(front.ok, isFalse);
    expect(front.faceShape, isEmpty);
    expect(front.hairTexture, isEmpty);
  });
}

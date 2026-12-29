import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:styletrace/diagnosis/photo_analysis.dart';
import 'package:styletrace/diagnosis/photo_probe.dart';

/// 造一张含肤色椭圆的图，让分析器能给出 ok 结果，便于对比两条路径。
RgbaImage _faceScene() {
  const int w = 120;
  const int h = 160;
  final Uint8List bytes = Uint8List(w * h * 4);
  for (int y = 0; y < h; y++) {
    for (int x = 0; x < w; x++) {
      final int o = (y * w + x) * 4;
      // 背景：冷灰墙
      bytes[o] = 232;
      bytes[o + 1] = 232;
      bytes[o + 2] = 228;
      bytes[o + 3] = 255;
      // 脸：暖肤色椭圆
      final double dx = (x - 60) / 34;
      final double dy = (y - 72) / 48;
      if (dx * dx + dy * dy <= 1) {
        bytes[o] = 214;
        bytes[o + 1] = 166;
        bytes[o + 2] = 132;
      }
      // 头发：头顶深色带
      if (y >= 14 && y < 40 && (x - 60).abs() < 40) {
        bytes[o] = 40;
        bytes[o + 1] = 44;
        bytes[o + 2] = 58;
      }
    }
  }
  return RgbaImage(width: w, height: h, bytes: bytes);
}

void main() {
  test('后台正面分析与同步分析结果一致', () async {
    final RgbaImage image = _faceScene();
    final FrontDiagnosis sync = analyzeFront(image);
    final FrontDiagnosis async = await analyzeFrontInBackground(image);
    expect(async.ok, sync.ok);
    expect(async.faceShape, sync.faceShape);
    expect(async.faceConfidence, closeTo(sync.faceConfidence, 1e-9));
    expect(async.faceEvidence, sync.faceEvidence);
    expect(async.hairTexture, sync.hairTexture);
    expect(async.textureConfidence, closeTo(sync.textureConfidence, 1e-9));
    expect(async.textureEvidence, sync.textureEvidence);
    expect(async.failure, sync.failure);
  });

  test('后台头型分析与同步分析结果一致', () async {
    final RgbaImage image = _faceScene();
    final HeadDiagnosis backSync = analyzeBack(image);
    final HeadDiagnosis backAsync = await analyzeBackInBackground(image);
    expect(backAsync.ok, backSync.ok);
    expect(backAsync.shape, backSync.shape);
    expect(backAsync.confidence, closeTo(backSync.confidence, 1e-9));
    expect(backAsync.evidence, backSync.evidence);

    final HeadDiagnosis sideSync = analyzeSide(image);
    final HeadDiagnosis sideAsync = await analyzeSideInBackground(image);
    expect(sideAsync.ok, sideSync.ok);
    expect(sideAsync.shape, sideSync.shape);
    expect(sideAsync.confidence, closeTo(sideSync.confidence, 1e-9));
    expect(sideAsync.evidence, sideSync.evidence);
  });

  test('后台分析能处理尺寸过小的照片', () async {
    final Uint8List bytes = Uint8List(16 * 16 * 4);
    final RgbaImage tiny = RgbaImage(width: 16, height: 16, bytes: bytes);
    final FrontDiagnosis result = await analyzeFrontInBackground(tiny);
    expect(result.ok, isFalse);
    expect(result.failure, contains('尺寸'));
  });

  test('诊断入口按真实阶段上报进度', () async {
    final RgbaImage scene = _faceScene();
    final List<String> stages = <String>[];
    final List<double> values = <double>[];
    final FrontDiagnosis result = await diagnoseFrontPhoto(
      '注入的假路径',
      decoder: (String _) async => scene,
      onProgress: (String label, double value) {
        stages.add(label);
        values.add(value);
      },
    );
    expect(result.ok, isTrue);
    expect(stages, <String>['正在读取照片…', '正在分析脸型与发质…', '分析完成']);
    expect(values.first, lessThan(values.last));
    expect(values.last, 1);
  });

  test('解码失败时只上报读取阶段并返回失败', () async {
    final List<String> stages = <String>[];
    final FrontDiagnosis result = await diagnoseFrontPhoto(
      '不存在的文件',
      decoder: (String _) async => null,
      onProgress: (String label, double _) => stages.add(label),
    );
    expect(result.ok, isFalse);
    expect(result.failure, contains('照片读取失败'));
    expect(stages, <String>['正在读取照片…']);
  });
}

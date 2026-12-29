import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show compute;

import 'photo_analysis.dart';

/// 诊断阶段进度回调。
///
/// 始终由主线程在 await 节点调用，不会跨 isolate 传递（Dart 2.19 的
/// isolate 消息不支持函数对象）。[value] 取值 0~1，反映真实流程阶段，
/// 而非匀速动画。
typedef DiagnosisProgress = void Function(String label, double value);

/// 照片解码器。生产环境默认走 [decodePhotoForAnalysis]；
/// 测试可注入一个假解码器，避免依赖引擎的图片解码。
typedef PhotoDecoder = Future<RgbaImage?> Function(String path);

/// 在本机把照片解码为小尺寸 RGBA 像素，供离线分析器使用。
/// 全程只读本地文件，不发起任何网络请求。
///
/// 图像编解码由引擎在后台线程完成（await 期间不占用 UI isolate）；
/// 真正 CPU 密集的逐像素分析由 [analyzeFrontInBackground] 等入口
/// 通过 [compute] 放到后台 isolate，避免诊断时掉帧。
Future<RgbaImage?> decodePhotoForAnalysis(String path, {int targetWidth = 240}) async {
  try {
    final File file = File(path);
    if (!await file.exists()) return null;
    final Uint8List bytes = await file.readAsBytes();
    if (bytes.isEmpty) return null;
    final ui.Codec codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: targetWidth,
    );
    final ui.FrameInfo frame = await codec.getNextFrame();
    final ui.Image image = frame.image;
    try {
      final ByteData? data = await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (data == null) return null;
      return RgbaImage(
        width: image.width,
        height: image.height,
        bytes: data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    } finally {
      image.dispose();
      codec.dispose();
    }
  } catch (_) {
    return null;
  }
}

// ---------------------------------------------------------------------------
// 后台 isolate 桥接
//
// Dart 2.19 的 isolate 消息只支持基础类型、String、List/Map 与 typed data，
// 自定义类实例不可直接传递。这里把输入/输出都显式序列化为 List<Object>，
// 在 isolate 内还原为强类型对象，回到主线程再组装成结果对象。
// ---------------------------------------------------------------------------

List<Object> _packImage(RgbaImage image) => <Object>[
      image.width,
      image.height,
      image.bytes,
    ];

List<Object> _frontTask(List<Object> packed) {
  final RgbaImage image = RgbaImage(
    width: packed[0] as int,
    height: packed[1] as int,
    bytes: packed[2] as Uint8List,
  );
  final FrontDiagnosis r = analyzeFront(image);
  return <Object>[
    r.ok,
    r.faceShape,
    r.faceConfidence,
    List<String>.from(r.faceEvidence),
    r.hairTexture,
    r.textureConfidence,
    List<String>.from(r.textureEvidence),
    r.failure,
  ];
}

/// 正面照分析：在后台 isolate 运行，不阻塞 UI。
Future<FrontDiagnosis> analyzeFrontInBackground(RgbaImage image) async {
  final List<Object> r =
      await compute<List<Object>, List<Object>>(_frontTask, _packImage(image));
  return FrontDiagnosis(
    ok: r[0] as bool,
    faceShape: r[1] as String,
    faceConfidence: r[2] as double,
    faceEvidence: List<String>.from(r[3] as List),
    hairTexture: r[4] as String,
    textureConfidence: r[5] as double,
    textureEvidence: List<String>.from(r[6] as List),
    failure: r[7] as String,
  );
}

List<Object> _packHead(RgbaImage image, bool side) => <Object>[
      image.width,
      image.height,
      image.bytes,
      side,
    ];

List<Object> _headTask(List<Object> packed) {
  final RgbaImage image = RgbaImage(
    width: packed[0] as int,
    height: packed[1] as int,
    bytes: packed[2] as Uint8List,
  );
  final HeadDiagnosis r =
      (packed[3] as bool) ? analyzeSide(image) : analyzeBack(image);
  return <Object>[
    r.ok,
    r.shape,
    r.confidence,
    List<String>.from(r.evidence),
    r.failure,
  ];
}

Future<HeadDiagnosis> _analyzeHeadInBackground(RgbaImage image, bool side) async {
  final List<Object> r = await compute<List<Object>, List<Object>>(
    _headTask,
    _packHead(image, side),
  );
  return HeadDiagnosis(
    ok: r[0] as bool,
    shape: r[1] as String,
    confidence: r[2] as double,
    evidence: List<String>.from(r[3] as List),
    failure: r[4] as String,
  );
}

/// 侧面照分析：在后台 isolate 运行，不阻塞 UI。
Future<HeadDiagnosis> analyzeSideInBackground(RgbaImage image) =>
    _analyzeHeadInBackground(image, true);

/// 后脑照分析：在后台 isolate 运行，不阻塞 UI。
Future<HeadDiagnosis> analyzeBackInBackground(RgbaImage image) =>
    _analyzeHeadInBackground(image, false);

// ---------------------------------------------------------------------------
// 上层便捷入口：解码 → 后台分析
// ---------------------------------------------------------------------------

Future<FrontDiagnosis> diagnoseFrontPhoto(
  String path, {
  DiagnosisProgress? onProgress,
  PhotoDecoder? decoder,
}) async {
  onProgress?.call('正在读取照片…', 0.15);
  final RgbaImage? image = await (decoder ?? decodePhotoForAnalysis)(path);
  if (image == null) {
    return const FrontDiagnosis(
      ok: false,
      failure: '照片读取失败，请重新拍摄或选择一张清晰照片',
    );
  }
  onProgress?.call('正在分析脸型与发质…', 0.52);
  final FrontDiagnosis result = await analyzeFrontInBackground(image);
  onProgress?.call('分析完成', 1);
  return result;
}

Future<HeadDiagnosis> diagnoseSidePhoto(
  String path, {
  DiagnosisProgress? onProgress,
}) async {
  onProgress?.call('正在读取照片…', 0.15);
  final RgbaImage? image = await decodePhotoForAnalysis(path);
  if (image == null) {
    return const HeadDiagnosis(
      ok: false,
      failure: '照片读取失败，请重新拍摄或选择一张清晰照片',
    );
  }
  onProgress?.call('正在分析侧面轮廓…', 0.52);
  final HeadDiagnosis result = await analyzeSideInBackground(image);
  onProgress?.call('分析完成', 1);
  return result;
}

Future<HeadDiagnosis> diagnoseBackPhoto(
  String path, {
  DiagnosisProgress? onProgress,
}) async {
  onProgress?.call('正在读取照片…', 0.15);
  final RgbaImage? image = await decodePhotoForAnalysis(path);
  if (image == null) {
    return const HeadDiagnosis(
      ok: false,
      failure: '照片读取失败，请重新拍摄或选择一张清晰照片',
    );
  }
  onProgress?.call('正在分析后脑轮廓…', 0.52);
  final HeadDiagnosis result = await analyzeBackInBackground(image);
  onProgress?.call('分析完成', 1);
  return result;
}

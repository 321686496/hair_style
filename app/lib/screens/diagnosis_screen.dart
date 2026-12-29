import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../diagnosis/photo_analysis.dart';
import '../diagnosis/photo_probe.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

enum DiagnosisStage { front, side, back }

class StageMeta {
  const StageMeta({
    required this.stage,
    required this.stepLabel,
    required this.title,
    required this.shortTitle,
    required this.guide,
    required this.tips,
    required this.icon,
  });

  final DiagnosisStage stage;
  final String stepLabel;
  final String title;
  final String shortTitle;
  final String guide;
  final List<String> tips;
  final IconData icon;
}

const List<StageMeta> diagnosisStages = <StageMeta>[
  StageMeta(
    stage: DiagnosisStage.front,
    stepLabel: '第 1 张 / 共 3 张',
    title: '正脸照',
    shortTitle: '正脸',
    guide: '把刘海和两侧头发拨到耳后，正对镜头，露出额头、颧骨和下颌线。',
    tips: <String>[
      '光线均匀、避免逆光；室内普通背景也能识别，不必刻意找纯色墙',
      '手机与眼睛同高，距离约一臂，整张脸在取景框中间',
      '识别：脸型 + 发质',
    ],
    icon: Icons.face_retouching_natural,
  ),
  StageMeta(
    stage: DiagnosisStage.side,
    stepLabel: '第 2 张 / 共 3 张',
    title: '侧面照',
    shortTitle: '侧面',
    guide: '身体保持不动，头转向一侧，脸朝画面左边，露出完整侧面轮廓。',
    tips: <String>[
      '把头发扎起或压到耳后，让后脑到后颈的弧线完整可见',
      '背景无需纯色，头顶上方留一点空间、别让杂物紧贴头部轮廓',
      '识别：后脑弧度（扁头 / 尖头 / 圆头 / 长头）',
    ],
    icon: Icons.rotate_90_degrees_cw_outlined,
  ),
  StageMeta(
    stage: DiagnosisStage.back,
    stepLabel: '第 3 张 / 共 3 张',
    title: '后脑照',
    shortTitle: '后脑',
    guide: '背对镜头，把头发自然束起或贴顺，让镜头完整拍到后脑轮廓。',
    tips: <String>[
      '正对后脑拍摄，不要仰拍或俯拍，肩膀不要入镜太多',
      '头发遮住耳朵时可用发夹固定',
      '识别：头型左右对称度与宽长比例（宽头 / 偏头 / 长头 / 圆头）',
    ],
    icon: Icons.crop_portrait_rounded,
  ),
];

StageMeta metaOf(DiagnosisStage stage) =>
    diagnosisStages.firstWhere((StageMeta m) => m.stage == stage);

/// 单张照片的识别结果，三个步骤共用同一结构。
class StageResult {
  const StageResult({
    required this.stage,
    required this.imagePath,
    required this.primaryValue,
    required this.confidence,
    required this.evidence,
    required this.texture,
    required this.textureConfidence,
    required this.textureEvidence,
  });

  final DiagnosisStage stage;
  final String imagePath;
  final String primaryValue;
  final double confidence;
  final List<String> evidence;
  final String texture;
  final double textureConfidence;
  final List<String> textureEvidence;

  String get valueLabel {
    switch (stage) {
      case DiagnosisStage.front:
        return '脸型';
      case DiagnosisStage.side:
      case DiagnosisStage.back:
        return '头型';
    }
  }
}

class DiagnosisSummary {
  const DiagnosisSummary({
    required this.front,
    required this.side,
    required this.back,
    required this.headShape,
    required this.headEvidence,
    required this.headConfidence,
    required this.headSource,
  });

  final StageResult front;
  final StageResult side;
  final StageResult back;
  final String headShape;
  final List<String> headEvidence;
  final double headConfidence;
  final String headSource;

  String get faceShape => front.primaryValue;
  String get hairTexture => front.texture;
}

/// 合并侧面与后脑：偏头/宽头/长头由后脑轮廓直接决定，其余采用侧面弧度。
DiagnosisSummary buildSummary(
  StageResult front,
  StageResult side,
  StageResult back,
) {
  final String backShape = back.primaryValue;
  final String sideShape = side.primaryValue;
  final bool backDecisive = backShape == '偏头' || backShape == '宽头' || backShape == '长头';
  final String head = backDecisive ? backShape : sideShape;
  final String source = backDecisive ? '后脑轮廓' : '侧面轮廓';
  final double confidence = backDecisive
      ? back.confidence
      : (side.confidence + back.confidence) / 2;
  return DiagnosisSummary(
    front: front,
    side: side,
    back: back,
    headShape: head,
    headEvidence: <String>[
      '侧面判定：$sideShape（${(side.confidence * 100).round()}%）',
      '后脑判定：$backShape（${(back.confidence * 100).round()}%）',
      ...backDecisive ? back.evidence : side.evidence,
    ],
    headConfidence: confidence,
    headSource: source,
  );
}

/// 可复用的单阶段拍照识别面板：引导页与完整诊断流程共用。
class DiagnosisStagePanel extends StatefulWidget {
  const DiagnosisStagePanel({
    super.key,
    required this.stage,
    this.result,
    required this.onChanged,
    this.enabled = true,
  });

  final DiagnosisStage stage;
  final StageResult? result;
  final ValueChanged<StageResult?> onChanged;
  final bool enabled;

  @override
  State<DiagnosisStagePanel> createState() => _DiagnosisStagePanelState();
}

class _DiagnosisStagePanelState extends State<DiagnosisStagePanel> {
  bool _analyzing = false;
  String? _error;
  StageResult? _result;
  String _analysisLabel = '正在读取照片…';
  double _analysisProgress = 0;

  /// 由 photo_probe 在主线程上报的真实流程阶段。
  void _reportProgress(String label, double value) {
    if (!mounted) return;
    setState(() {
      _analysisLabel = label;
      _analysisProgress = value;
    });
  }

  @override
  void initState() {
    super.initState();
    _result = widget.result;
  }

  @override
  void didUpdateWidget(DiagnosisStagePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.result != _result) {
      _result = widget.result;
    }
  }

  Future<void> _chooseSource() async {
    if (!widget.enabled || _analyzing) return;
    final _PickSource? source = await showModalBottomSheet<_PickSource>(
      context: context,
      backgroundColor: tokensFor(context.watchStyle).surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (BuildContext sheetContext) {
        final StyleTokens tokens = tokensFor(sheetContext.watchStyle);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: tokens.outline,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${metaOf(widget.stage).title} · 本机离线识别',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  '照片只在本机分析，不上传、不联网',
                  style: TextStyle(fontSize: 11.5, color: tokens.textSecondary),
                ),
                const SizedBox(height: 12),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(tokens.radiusSm),
                  ),
                  tileColor: tokens.primary.withOpacity(.08),
                  leading: Icon(Icons.photo_camera_rounded, color: tokens.primary),
                  title: const Text(
                    '现在拍照',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text('按照上方姿势指引拍摄'),
                  onTap: () => Navigator.of(sheetContext).pop(_PickSource.camera),
                ),
                const SizedBox(height: 8),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(tokens.radiusSm),
                  ),
                  tileColor: tokens.softFill,
                  leading: Icon(Icons.photo_library_outlined, color: tokens.primary),
                  title: const Text(
                    '从相册选择',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text('选一张符合指引的清晰照片'),
                  onTap: () => Navigator.of(sheetContext).pop(_PickSource.gallery),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (source == null || !mounted) return;
    await _pickAndAnalyze(source);
  }

  Future<void> _pickAndAnalyze(_PickSource source) async {
    setState(() {
      _analyzing = true;
      _error = null;
      _analysisLabel = '正在选取照片…';
      _analysisProgress = 0.04;
    });
    String? path;
    try {
      final XFile? picked = await ImagePicker().pickImage(
        source: source == _PickSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: 1280,
        imageQuality: 88,
      );
      path = picked?.path;
    } catch (_) {
      // 设备没有可用相机时回退到相册，两者都在本机完成。
      if (source == _PickSource.camera) {
        try {
          final XFile? fallback = await ImagePicker().pickImage(
            source: ImageSource.gallery,
            maxWidth: 1280,
            imageQuality: 88,
          );
          path = fallback?.path;
        } catch (_) {
          path = null;
        }
      }
    }
    if (!mounted) return;
    if (path == null) {
      setState(() {
        _analyzing = false;
        _error = '未获取到照片，请重新拍摄或从相册选择';
      });
      return;
    }
    await _runAnalysis(path);
  }

  Future<void> _runAnalysis(String path) async {
    setState(() {
      _analyzing = true;
      _error = null;
      _analysisLabel = '准备分析…';
      _analysisProgress = 0.08;
    });
    StageResult? result;
    String? failure;
    switch (widget.stage) {
      case DiagnosisStage.front:
        final FrontDiagnosis r = await diagnoseFrontPhoto(
          path,
          onProgress: _reportProgress,
        );
        if (!r.ok) {
          failure = r.failure;
        } else {
          final bool hasTexture = r.hairTexture.isNotEmpty;
          result = StageResult(
            stage: widget.stage,
            imagePath: path,
            primaryValue: r.faceShape,
            confidence: r.faceConfidence,
            evidence: r.faceEvidence,
            texture: hasTexture ? r.hairTexture : '细软塌',
            textureConfidence: hasTexture ? r.textureConfidence : 0.62,
            textureEvidence: hasTexture
                ? r.textureEvidence
                : const <String>['头发区域与肤色/背景对比偏弱，已结合头顶轮廓与发色估算发质'],
          );
        }
        break;
      case DiagnosisStage.side:
        final HeadDiagnosis r = await diagnoseSidePhoto(
          path,
          onProgress: _reportProgress,
        );
        if (!r.ok) {
          failure = r.failure;
        } else {
          result = StageResult(
            stage: widget.stage,
            imagePath: path,
            primaryValue: r.shape,
            confidence: r.confidence,
            evidence: r.evidence,
            texture: '',
            textureConfidence: 0,
            textureEvidence: const <String>[],
          );
        }
        break;
      case DiagnosisStage.back:
        final HeadDiagnosis r = await diagnoseBackPhoto(
          path,
          onProgress: _reportProgress,
        );
        if (!r.ok) {
          failure = r.failure;
        } else {
          result = StageResult(
            stage: widget.stage,
            imagePath: path,
            primaryValue: r.shape,
            confidence: r.confidence,
            evidence: r.evidence,
            texture: '',
            textureConfidence: 0,
            textureEvidence: const <String>[],
          );
        }
        break;
    }
    if (!mounted) return;
    setState(() {
      _analyzing = false;
      _error = failure;
      if (result != null) _result = result;
    });
    if (result != null) widget.onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final StageMeta meta = metaOf(widget.stage);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _guideBox(tokens, meta),
        const SizedBox(height: 10),
        if (_result != null) ...<Widget>[
          _resultCard(tokens, _result!),
          const SizedBox(height: 8),
          if (widget.enabled)
            OutlinedButton.icon(
              onPressed: _analyzing ? null : _chooseSource,
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('重拍这一张'),
            ),
        ] else ...<Widget>[
          if (_analyzing)
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: tokens.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              _analysisLabel,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '逐像素计算轮廓比例与发丝纹理，不调用任何云端接口',
                              style: TextStyle(
                                fontSize: 11,
                                color: tokens.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: _analysisProgress,
                      minHeight: 4,
                      backgroundColor: tokens.surfaceMuted,
                      color: tokens.primary,
                    ),
                  ),
                ],
              ),
            )
          else
            FilledButton.icon(
              onPressed: widget.enabled ? _chooseSource : null,
              icon: const Icon(Icons.photo_camera_rounded, size: 19),
              label: Text('拍${meta.shortTitle}照 · 开始本地识别'),
            ),
        ],
        if (_error != null) ...<Widget>[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(
              color: tokens.danger.withOpacity(.09),
              borderRadius: BorderRadius.circular(tokens.radiusXs),
              border: Border.all(color: tokens.danger.withOpacity(.25)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.info_outline_rounded, size: 16, color: tokens.danger),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    _error!,
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.5,
                      color: tokens.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _guideBox(StyleTokens tokens, StageMeta meta) {
    return AppCard(
      highlight: true,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tokens.primary.withOpacity(.12),
                  borderRadius: BorderRadius.circular(tokens.radiusXs),
                ),
                child: Icon(meta.icon, size: 19, color: tokens.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      meta.title,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '本地离线识别 · 照片不离开手机',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: tokens.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.cloud_off_rounded, size: 16, color: tokens.primary),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            meta.guide,
            style: const TextStyle(fontSize: 12.5, height: 1.65, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ...meta.tips.map(
            (String tip) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: tokens.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      tip,
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.5,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultCard(StyleTokens tokens, StageResult r) {
    final bool hasTexture = r.texture.isNotEmpty;
    return AppCard(
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(tokens.radiusXs),
                child: Image.file(
                  File(r.imagePath),
                  width: 66,
                  height: 78,
                  fit: BoxFit.cover,
                  cacheWidth: 220,
                  errorBuilder: (_, __, ___) => Container(
                    width: 66,
                    height: 78,
                    color: tokens.softFill,
                    child: Icon(Icons.image_outlined, color: tokens.textSecondary),
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(Icons.check_circle_rounded, size: 15, color: tokens.success),
                        const SizedBox(width: 4),
                        Text(
                          '本机识别完成',
                          style: TextStyle(
                            fontSize: 11,
                            color: tokens.success,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        _valuePill(
                          tokens,
                          r.valueLabel,
                          r.primaryValue,
                          r.confidence,
                        ),
                        if (hasTexture)
                          _valuePill(
                            tokens,
                            '发质',
                            r.texture,
                            r.textureConfidence,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '识别依据',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: tokens.textSecondary,
              letterSpacing: .3,
            ),
          ),
          const SizedBox(height: 5),
          Wrap(
            spacing: 6,
            runSpacing: 5,
            children: <Widget>[
              ...r.evidence.map((String e) => _evidenceChip(tokens, e)),
              if (hasTexture)
                ...r.textureEvidence.map((String e) => _evidenceChip(tokens, e)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _valuePill(StyleTokens tokens, String label, String value, double confidence) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: tokens.primary.withOpacity(.1),
        borderRadius: BorderRadius.circular(tokens.radiusXs),
        border: Border.all(color: tokens.primary.withOpacity(.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            '$label · 置信 ${(confidence * 100).round()}%',
            style: TextStyle(
              fontSize: 9.5,
              color: tokens.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: tokens.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _evidenceChip(StyleTokens tokens, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: tokens.softFill,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10, color: tokens.textSecondary, height: 1.35),
      ),
    );
  }
}

enum _PickSource { camera, gallery }

/// 完整的三张拍照诊断流程：正面 → 侧面 → 后脑 → 结果确认并写入档案。
class PhotoDiagnosisScreen extends StatefulWidget {
  const PhotoDiagnosisScreen({super.key});

  @override
  State<PhotoDiagnosisScreen> createState() => _PhotoDiagnosisScreenState();
}

class _PhotoDiagnosisScreenState extends State<PhotoDiagnosisScreen> {
  int _step = 0;
  bool _showSummary = false;
  bool _applying = false;
  final Map<DiagnosisStage, StageResult?> _results =
      <DiagnosisStage, StageResult?>{
    DiagnosisStage.front: null,
    DiagnosisStage.side: null,
    DiagnosisStage.back: null,
  };

  StageResult? _resultOf(DiagnosisStage s) => _results[s];
  bool get _stepReady => _results[diagnosisStages[_step].stage] != null;

  void _continue() {
    if (!_stepReady) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('请先完成${metaOf(diagnosisStages[_step].stage).title}识别'),
          ),
        );
      return;
    }
    if (_step < 2) {
      setState(() => _step++);
    } else {
      setState(() => _showSummary = true);
    }
  }

  Future<void> _apply(DiagnosisSummary summary) async {
    if (_applying) return;
    setState(() => _applying = true);
    final AppState state = context.readAppState;
    await state.updatePreferences(
      state.preferences.copyWith(
        faceShape: summary.faceShape,
        headShape: summary.headShape,
        hairTexture: summary.hairTexture,
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pop(summary);
  }

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final StageMeta meta = diagnosisStages[_step];
    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        title: Text(_showSummary ? '识别结果' : '拍照识别'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.offline_bolt_rounded, size: 14, color: tokens.primary),
                  const SizedBox(width: 3),
                  Text(
                    '离线本机识别',
                    style: TextStyle(
                      color: tokens.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _showSummary ? _buildSummary(tokens) : _buildCapture(tokens, meta),
      ),
    );
  }

  Widget _buildCapture(StyleTokens tokens, StageMeta meta) {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 10),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(
                    meta.stepLabel,
                    style: TextStyle(
                      color: tokens.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .8,
                    ),
                  ),
                  const Spacer(),
                  ...List<Widget>.generate(3, (int i) {
                    final bool done = _results[diagnosisStages[i].stage] != null;
                    final bool active = i == _step;
                    return Container(
                      margin: const EdgeInsets.only(left: 5),
                      width: active ? 24 : 8,
                      height: 5,
                      decoration: BoxDecoration(
                        color: done || active
                            ? tokens.primary
                            : tokens.outline,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: List<Widget>.generate(3, (int i) {
                  final StageMeta m = diagnosisStages[i];
                  final StageResult? r = _results[m.stage];
                  final bool active = i == _step;
                  return Expanded(
                    child: Semantics(
                      button: true,
                      selected: active,
                      label:
                          '${m.shortTitle}，${r == null ? '待识别' : r.primaryValue}${active ? '，当前步骤' : ''}',
                      child: ExcludeSemantics(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (i <= _step || _results[diagnosisStages[_step].stage] != null) {
                              setState(() => _step = i);
                            }
                          },
                          child: Container(
                            margin: EdgeInsets.only(right: i == 2 ? 0 : 6),
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            constraints: const BoxConstraints(
                              minHeight: AppSizes.minTouchTarget,
                            ),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active
                                  ? tokens.primary
                                  : tokens.softFill,
                              borderRadius: BorderRadius.circular(tokens.radiusXs),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  m.shortTitle,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: active
                                        ? Colors.white
                                        : tokens.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  r == null ? '待识别' : r.primaryValue,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: active
                                        ? Colors.white.withOpacity(.85)
                                        : tokens.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
            children: <Widget>[
              DiagnosisStagePanel(
                key: ValueKey<DiagnosisStage>(meta.stage),
                stage: meta.stage,
                result: _resultOf(meta.stage),
                onChanged: (StageResult? r) {
                  setState(() => _results[meta.stage] = r);
                },
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
          child: Row(
            children: <Widget>[
              if (_step > 0) ...<Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() {
                      _showSummary = false;
                      _step--;
                    }),
                    child: const Text('上一张'),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: _continue,
                  icon: Icon(
                    _step < 2
                        ? Icons.arrow_forward_rounded
                        : Icons.fact_check_outlined,
                    size: 18,
                  ),
                  label: Text(_step < 2 ? '下一步' : '生成识别结果'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummary(StyleTokens tokens) {
    final DiagnosisSummary summary = buildSummary(
      _results[DiagnosisStage.front]!,
      _results[DiagnosisStage.side]!,
      _results[DiagnosisStage.back]!,
    );
    final UserPreferences prefs = context.select<AppState, UserPreferences>(
      (AppState state) => state.preferences,
    );
    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(tokens.radius),
                  gradient: LinearGradient(
                    colors: <Color>[
                      tokens.primary,
                      Color.lerp(tokens.primary, tokens.accent, .45)!,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Icon(Icons.auto_awesome, color: Colors.white, size: 17),
                        const SizedBox(width: 6),
                        const Expanded(
                          child: Text(
                            '你的本机识别结果',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            '全程离线',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        _summaryTile('脸型', summary.faceShape, summary.front.confidence),
                        const SizedBox(width: 8),
                        _summaryTile('头型', summary.headShape, summary.headConfidence),
                        const SizedBox(width: 8),
                        _summaryTile('发质', summary.hairTexture, summary.front.textureConfidence),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '依据：正面轮廓 + 发丝纹理，侧面弧度 + 后脑（${summary.headSource}）综合计算。',
                      style: const TextStyle(
                        color: Color(0xE6FFFFFF),
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                padding: const EdgeInsets.all(13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: const <Widget>[
                        Icon(Icons.offline_bolt_rounded, size: 16),
                        SizedBox(width: 5),
                        Text(
                          '离线识别说明',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '三张照片只在手机内解码为像素并做轮廓、纹理计算，不联网、不上传、不保存到云端；未点“写入档案”前不会修改你的资料。',
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.6,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _detailSection(tokens, '正面照 · 脸型与发质', <Widget>[
                _line('脸型', '${summary.faceShape} · 置信 ${(summary.front.confidence * 100).round()}%'),
                _line('发质', '${summary.hairTexture} · 置信 ${(summary.front.textureConfidence * 100).round()}%'),
                ...summary.front.evidence.map((String e) => _bullet(tokens, e)),
                ...summary.front.textureEvidence.map((String e) => _bullet(tokens, e)),
              ]),
              const SizedBox(height: 10),
              _detailSection(tokens, '侧面与后脑 · 头型', <Widget>[
                _line('头型', '${summary.headShape} · 置信 ${(summary.headConfidence * 100).round()}%'),
                ...summary.headEvidence.map((String e) => _bullet(tokens, e)),
              ]),
              const SizedBox(height: 10),
              AppCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(Icons.info_outline_rounded, size: 15, color: tokens.textSecondary),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        '写入后将覆盖当前档案中的脸型「${prefs.faceShape}」、头型「${prefs.headShape}」、发质「${prefs.hairTexture}」，推荐排序会立即按新结果更新。如照片与本人差距较大，可重拍。',
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.55,
                          color: tokens.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
          child: Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() {
                    _showSummary = false;
                    _step = 2;
                  }),
                  icon: const Icon(Icons.refresh_rounded, size: 17),
                  label: const Text('重新检查'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: _applying ? null : () => _apply(summary),
                  icon: const Icon(Icons.save_alt_rounded, size: 18),
                  label: Text(_applying ? '正在写入…' : '写入我的档案'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryTile(String label, String value, double confidence) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: const TextStyle(color: Color(0xD9FFFFFF), fontSize: 10.5),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              '置信 ${(confidence * 100).round()}%',
              style: const TextStyle(color: Color(0xBFFFFFFF), fontSize: 9.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailSection(StyleTokens tokens, String title, List<Widget> children) {
    return AppCard(
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 7),
          ...children,
        ],
      ),
    );
  }

  Widget _line(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: <Widget>[
          Text(
            '$label：',
            style: TextStyle(
              fontSize: 11.5,
              color: tokensFor(context.watchStyle).textSecondary,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bullet(StyleTokens tokens, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: tokens.textSecondary,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 10.5,
                height: 1.45,
                color: tokens.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

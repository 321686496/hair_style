import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../fit_guides.dart';
import '../models.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/fit_visuals.dart';
import 'core_screens.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;
  String _gender = '男';
  String _faceShape = '椭圆脸';
  String _headShape = '不确定';
  String _hairTexture = '不确定';
  String _hairLength = '短发';
  String _occasion = '通勤';

  static const List<String> _genders = <String>['男', '女', '不限'];
  static const List<String> _lengths = <String>['短发', '中发', '长发', '不确定'];
  static const List<String> _occasions = <String>[
    '通勤',
    '校园',
    '约会',
    '运动',
    '拍照',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page >= 3) {
      context.readAppState.completeOnboarding(
        UserPreferences(
          gender: _gender,
          faceShape: _faceShape,
          headShape: _headShape,
          hairTexture: _hairTexture,
          hairLength: _hairLength,
          occasion: _occasion,
        ),
      );
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  void _back() {
    if (_page == 0) return;
    _controller.previousPage(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 14, 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '型迹',
                          style: TextStyle(
                            color: tokens.primary,
                            fontSize: 30,
                            height: 1,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -.5,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          '找到发型，留下轨迹',
                          style: TextStyle(
                            color: tokens.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.readAppState.completeOnboarding(
                      UserPreferences(gender: _gender),
                    ),
                    child: const Text('稍后再说'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Row(
                children: List<Widget>.generate(
                  4,
                  (int index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.only(right: 5),
                    width: index == _page ? 22 : 7,
                    height: 5,
                    decoration: BoxDecoration(
                      color: index <= _page ? tokens.primary : tokens.outline,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: PageView(
                controller: _controller,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (int index) => setState(() => _page = index),
                children: <Widget>[
                  _pageShell(
                    tokens,
                    step: '01 / 04',
                    title: '先认识你',
                    subtitle: '性别与当前长度，决定推荐范围与可选款式。',
                    child: Column(
                      children: <Widget>[
                        _group(
                          tokens,
                          '性别表达',
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _genders
                                .map(
                                  (String item) => SoftChip(
                                    label: item,
                                    selected: _gender == item,
                                    onTap: () =>
                                        setState(() => _gender = item),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                        _group(
                          tokens,
                          '当前发长（按干发判断）',
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _lengths
                                .map(
                                  (String item) => SoftChip(
                                    label: item,
                                    selected: _hairLength == item,
                                    onTap: () =>
                                        setState(() => _hairLength = item),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                        _group(
                          tokens,
                          '最常见场合',
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _occasions
                                .map(
                                  (String item) => SoftChip(
                                    label: item,
                                    selected: _occasion == item,
                                    onTap: () =>
                                        setState(() => _occasion = item),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _pageShell(
                    tokens,
                    step: '02 / 04',
                    title: '你的脸型是哪一种？',
                    subtitle: '看正面：额头、颧骨、下颌哪里最宽。不确定可以先跳过。',
                    child: Column(
                      children: <Widget>[
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 9,
                            crossAxisSpacing: 9,
                            childAspectRatio: 1.28,
                          ),
                          itemCount: faceShapeProfiles.length + 1,
                          itemBuilder: (BuildContext context, int index) {
                            if (index == faceShapeProfiles.length) {
                              return _unknownCard(
                                tokens,
                                '不确定',
                                _faceShape == '不确定',
                                () => setState(() => _faceShape = '不确定'),
                              );
                            }
                            final FaceShapeProfile item =
                                faceShapeProfiles[index];
                            final bool active = _faceShape == item.name;
                            return _selectCard(
                              tokens,
                              title: item.name,
                              subtitle: item.tagline,
                              active: active,
                              visual: FaceShapeThumb(
                                silhouette: item.silhouette,
                                size: 54,
                                active: active,
                              ),
                              onTap: () =>
                                  setState(() => _faceShape = item.name),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  _pageShell(
                    tokens,
                    step: '03 / 04',
                    title: '再看侧面头型',
                    subtitle: '后脑是凸、是平还是偏？头型决定后区怎么留、顶部要不要压。',
                    child: Column(
                      children: <Widget>[
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 9,
                            crossAxisSpacing: 9,
                            childAspectRatio: 1.18,
                          ),
                          itemCount: headShapeProfiles.length + 1,
                          itemBuilder: (BuildContext context, int index) {
                            if (index == headShapeProfiles.length) {
                              return _unknownCard(
                                tokens,
                                '不确定',
                                _headShape == '不确定',
                                () => setState(() => _headShape = '不确定'),
                              );
                            }
                            final HeadShapeProfile item =
                                headShapeProfiles[index];
                            final bool active = _headShape == item.name;
                            return _selectCard(
                              tokens,
                              title: item.name,
                              subtitle: item.tagline,
                              active: active,
                              visual: HeadShapeThumb(
                                silhouette: item.silhouette,
                                size: 56,
                                active: active,
                              ),
                              onTap: () =>
                                  setState(() => _headShape = item.name),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  _pageShell(
                    tokens,
                    step: '04 / 04',
                    title: '最后是发质',
                    subtitle: '同一款发型，细软塌和粗硬多的做法相反。选错会让产品用量完全失准。',
                    child: Column(
                      children: <Widget>[
                        ...textureProfiles.map(
                          (TextureProfile item) {
                            final bool active = _hairTexture == item.name;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 9),
                              child: AppCard(
                                highlight: active,
                                padding: const EdgeInsets.all(12),
                                onTap: () => setState(
                                  () => _hairTexture = item.name,
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Container(
                                      width: 34,
                                      height: 34,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: tokens.primary.withOpacity(
                                          tokens.isDark ? .2 : .1,
                                        ),
                                        borderRadius:
                                            BorderRadius.circular(tokens.radiusXs),
                                      ),
                                      child: Icon(
                                        textureIcon(item.id),
                                        size: 17,
                                        color: tokens.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            item.name,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item.traits.join(' · '),
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: tokens.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      active
                                          ? Icons.check_circle
                                          : Icons.radio_button_unchecked,
                                      size: 18,
                                      color: active
                                          ? tokens.primary
                                          : tokens.textSecondary
                                              .withOpacity(.5),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        TextButton(
                          onPressed: () =>
                              setState(() => _hairTexture = '不确定'),
                          child: Text(
                            _hairTexture == '不确定' ? '已选择：不确定' : '不确定，先跳过',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 16),
              child: Row(
                children: <Widget>[
                  if (_page > 0) ...<Widget>[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _back,
                        child: const Text('上一步'),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _next,
                      child: Text(_page >= 3 ? '进入型迹' : '继续'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pageShell(
    StyleTokens tokens, {
    required String step,
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 10),
      children: <Widget>[
        Text(
          step,
          style: TextStyle(
            color: tokens.primary,
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: const TextStyle(
            fontSize: 23,
            height: 1.25,
            fontWeight: FontWeight.w900,
            letterSpacing: -.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            height: 1.6,
            color: tokens.textSecondary,
          ),
        ),
        const SizedBox(height: 18),
        child,
      ],
    );
  }

  Widget _group(StyleTokens tokens, String label, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: tokens.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _selectCard(
    StyleTokens tokens, {
    required String title,
    required String subtitle,
    required bool active,
    required Widget visual,
    required VoidCallback onTap,
  }) {
    return AppCard(
      onTap: onTap,
      highlight: active,
      padding: const EdgeInsets.all(9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(child: Center(child: visual)),
          Row(
            children: <Widget>[
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (active) ...<Widget>[
                const SizedBox(width: 3),
                Icon(Icons.check_circle, size: 12, color: tokens.primary),
              ],
            ],
          ),
          const SizedBox(height: 1),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 9, color: tokens.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _unknownCard(
    StyleTokens tokens,
    String label,
    bool active,
    VoidCallback onTap,
  ) {
    return AppCard(
      onTap: onTap,
      highlight: active,
      padding: const EdgeInsets.all(10),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              Icons.help_outline,
              size: 26,
              color: active ? tokens.primary : tokens.textSecondary,
            ),
            const SizedBox(height: 7),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '之后再校准',
              style: TextStyle(fontSize: 9, color: tokens.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class CheckInCaptureScreen extends StatefulWidget {
  const CheckInCaptureScreen({super.key, this.presetHairstyleId});

  final String? presetHairstyleId;

  @override
  State<CheckInCaptureScreen> createState() => _CheckInCaptureScreenState();
}

class _CheckInCaptureScreenState extends State<CheckInCaptureScreen> {
  late String? _hairstyleId = widget.presetHairstyleId;
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _shopController = TextEditingController();
  final TextEditingController _barberController = TextEditingController();
  int _rating = 5;
  bool _isSignature = false;
  String? _imagePath;
  bool _saving = false;
  bool _extraOpen = false;

  @override
  void dispose() {
    _noteController.dispose();
    _shopController.dispose();
    _barberController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await ImagePicker().pickImage(source: source);
      if (image != null) {
        setState(() => _imagePath = image.path);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('无法读取照片：$error')),
      );
    }
  }

  Future<void> _save() async {
    if (_hairstyleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先选择本次完成的发型')),
      );
      return;
    }
    if (_imagePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先拍摄或从相册选择打卡照片')),
      );
      return;
    }
    setState(() => _saving = true);
    await context.readAppState.addCheckIn(
      CheckIn(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        hairstyleId: _hairstyleId!,
        note: _noteController.text.trim(),
        rating: _rating,
        createdAt: DateTime.now(),
        barberShop: _shopController.text.trim(),
        barberName: _barberController.text.trim(),
        isSignature: _isSignature,
      ),
      _imagePath,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('打卡已保存到本机')),
    );
    Navigator.of(context).pop();
  }

  Future<void> _pickHairstyle(AppState state) async {
    final StyleTokens tokens = tokensFor(state.style);
    final String? result = await showAppSheet<String>(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            '选择参照发型',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 3),
          Text(
            '打卡会关联到这款发型的记录',
            style: TextStyle(fontSize: 11.5, color: tokens.textSecondary),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: state.hairstyles.length,
              separatorBuilder: (_, __) => const SizedBox(height: 6),
              itemBuilder: (BuildContext context, int index) {
                final Hairstyle item = state.hairstyles[index];
                final bool selected = item.id == _hairstyleId;
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(item.id),
                    borderRadius: BorderRadius.circular(tokens.radiusSm),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: selected ? tokens.softFill : Colors.transparent,
                        borderRadius: BorderRadius.circular(tokens.radiusSm),
                        border: Border.all(
                          color:
                              selected ? tokens.primary : tokens.outline,
                          width: selected ? 1.4 : 1,
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          HairThumb(
                            hairstyle: item,
                            width: 40,
                            height: 44,
                            radius: 8,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: tokens.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (selected)
                            Icon(
                              Icons.check_circle_rounded,
                              size: 18,
                              color: tokens.primary,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      isScrollControlled: true,
      maxHeight: MediaQuery.of(context).size.height * .62,
    );
    if (result != null && mounted) {
      setState(() => _hairstyleId = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watchAppState;
    final StyleTokens tokens = tokensFor(state.style);
    final Hairstyle? selected =
        _hairstyleId == null ? null : state.hairstyleById(_hairstyleId!);
    return AppScaffold(
      title: '拍照打卡',
      bottom: StickyActionBar(
        hint: _imagePath == null
            ? '先拍一张或从相册选择照片'
            : _hairstyleId == null
                ? '再选一下这次剪的参照发型'
                : '照片与记录只保存在本机',
        child: FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: const Icon(Icons.check_rounded, size: 18),
          label: Text(_saving ? '保存中...' : '保存打卡'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: <Widget>[
          GestureDetector(
            onTap: _imagePath == null
                ? () => _pickImage(ImageSource.camera)
                : null,
            child: Container(
              height: 236,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[tokens.surfaceMuted, tokens.surface],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(tokens.radiusLg),
                border: Border.all(color: tokens.outline),
              ),
              child: _imagePath == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Container(
                          width: 56,
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: tokens.tintFill,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.photo_camera_outlined,
                            size: 23,
                            color: tokens.primary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          '记录今天的发型成果',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '正面、侧面各拍一张，回看时更好对比',
                          style: TextStyle(
                            fontSize: 11,
                            color: tokens.textSecondary,
                          ),
                        ),
                      ],
                    )
                  : Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        Image.file(File(_imagePath!), fit: BoxFit.cover),
                        Positioned(
                          right: 10,
                          bottom: 10,
                          child: GestureDetector(
                            onTap: () => _pickImage(ImageSource.camera),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(.42),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: Colors.white24),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const <Widget>[
                                  Icon(
                                    Icons.refresh_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    '重拍',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined, size: 18),
                  label: const Text('拍摄'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined, size: 17),
                  label: const Text('从相册选择'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const SectionHeader(
            title: '参照发型',
            eyebrow: 'STYLE',
            subtitle: '关联后可在发型详情里回看',
          ),
          const SizedBox(height: 10),
          AppCard(
            onTap: () => _pickHairstyle(state),
            padding: const EdgeInsets.all(10),
            child: Row(
              children: <Widget>[
                if (selected != null) ...<Widget>[
                  HairThumb(
                    hairstyle: selected,
                    width: 44,
                    height: 48,
                    radius: 10,
                  ),
                  const SizedBox(width: 10),
                ] else ...<Widget>[
                  Container(
                    width: 44,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tokens.tintFill,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.content_cut_rounded,
                      size: 19,
                      color: tokens.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        selected?.name ?? '选择一款发型',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        selected?.subtitle ?? '这一步可以稍后补上',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: tokens.textSecondary,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  selected == null ? '去选择' : '更换',
                  style: TextStyle(
                    color: tokens.primary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 17,
                  color: tokens.textSecondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(
            title: '满意程度',
            eyebrow: 'RATING',
            subtitle: '剪完当下的真实感受',
          ),
          const SizedBox(height: 10),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: <Widget>[
                for (int index = 1; index <= 5; index++)
                  Expanded(
                    child: InkResponse(
                      onTap: () => setState(() => _rating = index),
                      radius: 26,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Icon(
                          index <= _rating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 27,
                          color: index <= _rating
                              ? tokens.accent
                              : tokens.outline,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(
            title: '打卡笔记',
            eyebrow: 'NOTE',
            subtitle: '下次理发前翻出来看',
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _noteController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: '例如：两侧有点短，下次保留多一点',
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            onTap: () => setState(() => _extraOpen = !_extraOpen),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.tune_rounded,
                  size: 17,
                  color: tokens.textSecondary,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    '补充信息 · 店铺 / 理发师 / 常剪',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  _extraOpen
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  size: 18,
                  color: tokens.textSecondary,
                ),
              ],
            ),
          ),
          if (_extraOpen) ...<Widget>[
            const SizedBox(height: 10),
            TextField(
              controller: _shopController,
              decoration: const InputDecoration(
                labelText: '理发店（可选）',
                hintText: '例如：楼下那家理发店',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _barberController,
              decoration: const InputDecoration(
                labelText: '理发师（可选）',
                hintText: '例如：阿杰',
              ),
            ),
            const SizedBox(height: 6),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('设为常剪发型'),
              subtitle: const Text('下次去理发时更容易找到'),
              value: _isSignature,
              onChanged: (bool value) => setState(() => _isSignature = value),
            ),
          ],
        ],
      ),
    );
  }
}

class CheckInCard extends StatelessWidget {
  const CheckInCard({
    super.key,
    required this.checkIn,
    this.onTap,
    this.showActions = false,
    this.onEdit,
    this.onDelete,
    this.onToggleSignature,
  });

  final CheckIn checkIn;
  final VoidCallback? onTap;
  final bool showActions;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleSignature;

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watchAppState;
    final StyleTokens tokens = tokensFor(state.style);
    final Hairstyle? hairstyle = state.hairstyleById(checkIn.hairstyleId);
    final bool hasBarberInfo =
        checkIn.barberShop.isNotEmpty || checkIn.barberName.isNotEmpty;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (checkIn.imagePath != null &&
              File(checkIn.imagePath!).existsSync())
            ClipRRect(
              borderRadius: BorderRadius.circular(tokens.radius),
              child: Image.file(
                File(checkIn.imagePath!),
                width: double.infinity,
                height: 160,
                fit: BoxFit.cover,
              ),
            ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  hairstyle?.name ?? '已删除的发型',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                formatDate(checkIn.createdAt),
                style: TextStyle(color: tokens.textSecondary, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              for (int index = 1; index <= 5; index++)
                Icon(
                  index <= checkIn.rating ? Icons.star : Icons.star_border,
                  size: 16,
                  color: tokens.accent,
                ),
              const Spacer(),
              if (checkIn.isSignature)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '常剪',
                    style: TextStyle(
                      color: tokens.onPrimary,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (showActions)
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.more_horiz, size: 20),
                  onSelected: (String value) {
                    if (value == 'edit') onEdit?.call();
                    if (value == 'signature') onToggleSignature?.call();
                    if (value == 'delete') onDelete?.call();
                  },
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<String>>[
                    const PopupMenuItem<String>(
                      value: 'edit',
                      child: Text('编辑打卡'),
                    ),
                    PopupMenuItem<String>(
                      value: 'signature',
                      child: Text(
                        checkIn.isSignature ? '取消常剪标记' : '设为常剪发型',
                      ),
                    ),
                    const PopupMenuItem<String>(
                      value: 'delete',
                      child: Text('删除打卡'),
                    ),
                  ],
                ),
            ],
          ),
          if (hasBarberInfo)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                <String>[
                  if (checkIn.barberShop.isNotEmpty) checkIn.barberShop,
                  if (checkIn.barberName.isNotEmpty)
                    '理发师：${checkIn.barberName}',
                ].join(' · '),
                style: TextStyle(color: tokens.textSecondary, fontSize: 12),
              ),
            ),
          if (checkIn.note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(checkIn.note, style: const TextStyle(height: 1.4)),
            ),
        ],
      ),
    );
  }
}

class CheckInHistoryScreen extends StatefulWidget {
  const CheckInHistoryScreen({super.key});

  @override
  State<CheckInHistoryScreen> createState() => _CheckInHistoryScreenState();
}

class _CheckInHistoryScreenState extends State<CheckInHistoryScreen> {
  bool _onlySignature = false;

  Future<void> _edit(CheckIn checkIn) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CheckInEditScreen(checkIn: checkIn),
      ),
    );
  }

  Future<void> _delete(CheckIn checkIn) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('删除打卡'),
        content: const Text('删除后无法恢复，确定要删除这条打卡记录吗？'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.readAppState.deleteCheckIn(checkIn.id);
    }
  }

  void _openHairstyle(CheckIn checkIn) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HairstyleDetailScreen(hairstyleId: checkIn.hairstyleId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watchAppState;
    final StyleTokens tokens = tokensFor(state.style);
    final List<CheckIn> all = state.checkInsNewestFirst;
    final List<CheckIn> checkIns = _onlySignature
        ? all.where((CheckIn checkIn) => checkIn.isSignature).toList()
        : all;
    return AppScaffold(
      title: '打卡历史',
      bottom: StickyActionBar(
        child: FilledButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const CheckInCaptureScreen(),
            ),
          ),
          icon: const Icon(Icons.add_a_photo_outlined, size: 18),
          label: const Text('记录一次打卡'),
        ),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Row(
              children: <Widget>[
                SoftChip(
                  label: '全部',
                  selected: !_onlySignature,
                  dense: true,
                  onTap: () => setState(() => _onlySignature = false),
                ),
                const SizedBox(width: 8),
                SoftChip(
                  label: '常剪',
                  selected: _onlySignature,
                  dense: true,
                  onTap: () => setState(() => _onlySignature = true),
                ),
                const Spacer(),
                Text(
                  '${checkIns.length} 条记录',
                  style: TextStyle(color: tokens.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
          Expanded(
            child: checkIns.isEmpty
                ? EmptyState(
                    icon: Icons.photo_camera_outlined,
                    title: _onlySignature ? '还没有常剪打卡' : '还没有打卡记录',
                    description: '剪完拍一张，记录理发师与满意度，下次直接复用。',
                    actionLabel: '记录一次',
                    onAction: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const CheckInCaptureScreen(),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                    itemCount: checkIns.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (BuildContext context, int index) =>
                        CheckInCard(
                      checkIn: checkIns[index],
                      showActions: true,
                      onTap: () => _openHairstyle(checkIns[index]),
                      onEdit: () => _edit(checkIns[index]),
                      onDelete: () => _delete(checkIns[index]),
                      onToggleSignature: () => state.toggleSignature(
                        checkIns[index].id,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class CheckInEditScreen extends StatefulWidget {
  const CheckInEditScreen({super.key, required this.checkIn});

  final CheckIn checkIn;

  @override
  State<CheckInEditScreen> createState() => _CheckInEditScreenState();
}

class _CheckInEditScreenState extends State<CheckInEditScreen> {
  late final TextEditingController _noteController =
      TextEditingController(text: widget.checkIn.note);
  late final TextEditingController _shopController =
      TextEditingController(text: widget.checkIn.barberShop);
  late final TextEditingController _barberController =
      TextEditingController(text: widget.checkIn.barberName);
  late int _rating = widget.checkIn.rating;
  late bool _isSignature = widget.checkIn.isSignature;
  String? _newImagePath;
  bool _saving = false;

  @override
  void dispose() {
    _noteController.dispose();
    _shopController.dispose();
    _barberController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await ImagePicker().pickImage(source: source);
      if (image != null) {
        setState(() => _newImagePath = image.path);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('无法读取照片：$error')),
      );
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await context.readAppState.updateCheckIn(
      widget.checkIn.copyWith(
        note: _noteController.text.trim(),
        rating: _rating,
        barberShop: _shopController.text.trim(),
        barberName: _barberController.text.trim(),
        isSignature: _isSignature,
      ),
      newImagePath: _newImagePath,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watchAppState;
    final StyleTokens tokens = tokensFor(state.style);
    final Hairstyle? hairstyle =
        state.hairstyleById(widget.checkIn.hairstyleId);
    final String? imagePath = _newImagePath ?? widget.checkIn.imagePath;
    return AppScaffold(
      title: '编辑打卡',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: tokens.surface,
              borderRadius: BorderRadius.circular(tokens.radius),
              border: Border.all(color: tokens.outline),
            ),
            child: imagePath != null && File(imagePath).existsSync()
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(tokens.radius),
                    child: Image.file(
                      File(imagePath),
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  )
                : Center(
                    child: Text(
                      '还没有打卡照片',
                      style: TextStyle(color: tokens.textSecondary),
                    ),
                  ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('重新拍摄'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('从相册更换'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            hairstyle?.name ?? '已删除的发型',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _noteController,
            maxLines: 3,
            decoration: const InputDecoration(labelText: '打卡笔记'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _shopController,
            decoration: const InputDecoration(labelText: '理发店（可选）'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _barberController,
            decoration: const InputDecoration(labelText: '理发师（可选）'),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('设为常剪发型'),
            value: _isSignature,
            onChanged: (bool value) => setState(() => _isSignature = value),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              const Text('满意程度'),
              const Spacer(),
              for (int index = 1; index <= 5; index++)
                IconButton(
                  onPressed: () => setState(() => _rating = index),
                  icon: Icon(
                    index <= _rating ? Icons.star : Icons.star_border,
                    color: tokens.accent,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? '保存中...' : '保存修改'),
            ),
          ),
        ],
      ),
    );
  }
}

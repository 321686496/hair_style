import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../compliance/legal_content.dart';
import '../fit_guides.dart';
import '../models.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';
import 'checkin_screens.dart';
import 'core_screens.dart';
import 'diagnosis_screen.dart';
import 'discovery_screens.dart';
import 'fit_screens.dart';
import 'legal_screens.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Future<void> _clearData(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('清空本地数据'),
        content: const Text('收藏、浏览记录与打卡都会被删除，且无法恢复。确定继续吗？'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('清空'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.readAppState.clearUserData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('本地数据已清空')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // 精确订阅：只有资料、偏好或各计数变化时才重建我的页。
    context.select<AppState, String>((AppState s) => s.profilePageSignature);
    final AppState state = context.readAppState;
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final UserProfile profile = state.profile;
    final UserPreferences prefs = state.preferences;
    final int completion = ((prefs.completeCount / 6) * 100).round();
    final int favoriteCount = state.favoriteHairstyles.length;
    final int recentCount = state.recentHairstyles.length;
    final int checkInCount = state.checkIns.length;
    final int signatureCount =
        state.checkIns.where((CheckIn item) => item.isSignature).length;
    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
          children: <Widget>[
            RepaintBoundary(child: _ProfileTitle(tokens: tokens)),
            const SizedBox(height: 16),
            RepaintBoundary(
              child: _ProfileIdentityCard(
                tokens: tokens,
                profile: profile,
                prefs: prefs,
                completion: completion,
                onEdit: () => _open(context, const PreferencesEditScreen()),
                onFitGuide: () => _open(context, const PhotoDiagnosisScreen()),
              ),
            ),
            const SizedBox(height: 12),
            RepaintBoundary(
              child: _ProfileStatsCard(
                tokens: tokens,
                favoriteCount: favoriteCount,
                checkInCount: checkInCount,
                signatureCount: signatureCount,
                onFavorites: () => _open(context, const FavoritesScreen()),
                onCheckIns: () =>
                    _open(context, const CheckInHistoryScreen()),
              ),
            ),
            const SizedBox(height: 24),
            const SectionHeader(title: '工具与内容'),
            const SizedBox(height: 10),
            AppListGroup(
              children: <Widget>[
                AppListTile(
                  icon: Icons.photo_camera_front_rounded,
                  title: '拍照诊断：脸型 · 头型 · 发质',
                  subtitle: '拍 3 张照片，本机离线自动识别，不用手动选',
                  onTap: () => _open(context, const PhotoDiagnosisScreen()),
                ),
                AppListTile(
                  icon: Icons.checklist_rtl,
                  title: '造型细节清单',
                  subtitle: '35 个容易被忽略的细节点，按阶段逐项确认',
                  onTap: () => _open(context, const DetailChecklistScreen()),
                ),
                AppListTile(
                  icon: Icons.favorite_border,
                  title: '我的收藏',
                  subtitle: '$favoriteCount 款已收藏',
                  onTap: () => _open(context, const FavoritesScreen()),
                ),
                AppListTile(
                  icon: Icons.history,
                  title: '最近浏览',
                  subtitle: '$recentCount 条浏览轨迹',
                  onTap: () => _open(context, const RecentViewsScreen()),
                ),
                AppListTile(
                  icon: Icons.photo_library_outlined,
                  title: '打卡历史',
                  subtitle: '回看每次剪完的实际效果',
                  onTap: () => _open(context, const CheckInHistoryScreen()),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const SectionHeader(
              title: '界面风格',
              subtitle: '实时切换，不影响数据',
            ),
            const SizedBox(height: 10),
            const StyleChips(),
            const SizedBox(height: 22),
            const SectionHeader(title: '数据与关于'),
            const SizedBox(height: 10),
            AppListGroup(
              children: <Widget>[
                AppListTile(
                  icon: Icons.info_outline,
                  title: '关于型迹',
                  subtitle: '版本 $kAppVersionName · 应用信息与协议',
                  onTap: () => _open(context, const AboutScreen()),
                ),
                AppListTile(
                  icon: Icons.mail_outline_rounded,
                  title: '联系我们与问题反馈',
                  subtitle: kContactEmail,
                  onTap: () => _open(context, const ContactScreen()),
                ),
                AppListTile(
                  icon: Icons.description_outlined,
                  title: '用户协议',
                  subtitle: '使用型迹前请了解的服务约定',
                  onTap: () => openLegalDoc(context, userAgreement),
                ),
                AppListTile(
                  icon: Icons.privacy_tip_outlined,
                  title: '隐私政策',
                  subtitle: '本地存储、照片与权限说明',
                  onTap: () => openLegalDoc(context, privacyPolicy),
                ),
                AppListTile(
                  icon: Icons.delete_outline,
                  title: '清空本地数据',
                  subtitle: '收藏、浏览与打卡仅保存在本机',
                  onTap: () => _clearData(context),
                  danger: true,
                ),
              ],
            ),
            const SizedBox(height: 22),
            Center(
              child: Text(
                '找到发型，留下轨迹',
                style: TextStyle(
                  color: tokens.textSecondary,
                  fontSize: 11,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}

class _ProfileTitle extends StatelessWidget {
  const _ProfileTitle({required this.tokens});

  final StyleTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text(
          '我的型迹',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: -.7,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '头像、适配档案与每一次改变，都收在这里。',
          style: TextStyle(
            fontSize: 12,
            height: 1.4,
            color: tokens.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ProfileIdentityCard extends StatelessWidget {
  const _ProfileIdentityCard({
    required this.tokens,
    required this.profile,
    required this.prefs,
    required this.completion,
    required this.onEdit,
    required this.onFitGuide,
  });

  final StyleTokens tokens;
  final UserProfile profile;
  final UserPreferences prefs;
  final int completion;
  final VoidCallback onEdit;
  final VoidCallback onFitGuide;

  @override
  Widget build(BuildContext context) {
    final bool hasName = profile.nickname.trim().isNotEmpty;
    final bool hasBio = profile.bio.trim().isNotEmpty;
    return AppCard(
      padding: const EdgeInsets.all(16),
      radius: tokens.radius,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              UserAvatar(profile: profile, size: 64, onTap: onEdit),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      hasName ? profile.nickname : '还没有用户名',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -.3,
                        color: hasName
                            ? tokens.textPrimary
                            : tokens.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hasBio ? profile.bio : '添一张头像、写一句签名，让档案更像你。',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                onPressed: onEdit,
                tooltip: '编辑资料',
                icon: Icon(
                  Icons.edit_outlined,
                  size: 19,
                  color: tokens.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(
            height: 1,
            thickness: 1,
            color: tokens.outline.withOpacity(.7),
          ),
          const SizedBox(height: 13),
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  '我的适配档案',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900),
                ),
              ),
              Text(
                '已完成 $completion%',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: tokens.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(tokens.radiusPill),
            child: LinearProgressIndicator(
              value: completion / 100,
              minHeight: 4,
              color: tokens.primary,
              backgroundColor: tokens.outline.withOpacity(.55),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 5,
            children: <Widget>[
              _ProfileMeta(tokens: tokens, label: '脸型', value: prefs.faceShape),
              _ProfileMeta(tokens: tokens, label: '头型', value: prefs.headShape),
              _ProfileMeta(
                tokens: tokens,
                label: '发质',
                value: prefs.hairTexture,
              ),
              _ProfileMeta(
                tokens: tokens,
                label: '长度',
                value: prefs.hairLength,
              ),
              _ProfileMeta(
                tokens: tokens,
                label: '场景',
                value: prefs.occasion,
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: const Text('编辑档案'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onFitGuide,
                  icon: const Icon(Icons.photo_camera_outlined, size: 16),
                  label: const Text('拍照诊断'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileMeta extends StatelessWidget {
  const _ProfileMeta({
    required this.tokens,
    required this.label,
    required this.value,
  });

  final StyleTokens tokens;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final bool known = value.isNotEmpty && value != '不限' && value != '不确定';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          '$label ',
          style: TextStyle(fontSize: 11, color: tokens.textSecondary),
        ),
        Text(
          known ? value : '未填',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: known ? tokens.textPrimary : tokens.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ProfileStatsCard extends StatelessWidget {
  const _ProfileStatsCard({
    required this.tokens,
    required this.favoriteCount,
    required this.checkInCount,
    required this.signatureCount,
    required this.onFavorites,
    required this.onCheckIns,
  });

  final StyleTokens tokens;
  final int favoriteCount;
  final int checkInCount;
  final int signatureCount;
  final VoidCallback onFavorites;
  final VoidCallback onCheckIns;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      radius: tokens.radius,
      child: Row(
        children: <Widget>[
          Expanded(
            child: _ProfileStat(
              tokens: tokens,
              value: '$favoriteCount',
              label: '收藏发型',
              onTap: onFavorites,
            ),
          ),
          SizedBox(
            height: 30,
            child: VerticalDivider(
              width: 1,
              thickness: 1,
              color: tokens.outline.withOpacity(.7),
            ),
          ),
          Expanded(
            child: _ProfileStat(
              tokens: tokens,
              value: '$checkInCount',
              label: '打卡记录',
              onTap: onCheckIns,
            ),
          ),
          SizedBox(
            height: 30,
            child: VerticalDivider(
              width: 1,
              thickness: 1,
              color: tokens.outline.withOpacity(.7),
            ),
          ),
          Expanded(
            child: _ProfileStat(
              tokens: tokens,
              value: '$signatureCount',
              label: '常剪发型',
              onTap: onCheckIns,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.tokens,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final StyleTokens tokens;
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label $value',
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: <Widget>[
              Text(
                value,
                style: const TextStyle(
                  fontSize: 21,
                  height: 1.05,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -.5,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                label,
                style: TextStyle(fontSize: 11, color: tokens.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PreferencesEditScreen extends StatefulWidget {
  const PreferencesEditScreen({super.key});

  @override
  State<PreferencesEditScreen> createState() => _PreferencesEditScreenState();
}

class _PreferencesEditScreenState extends State<PreferencesEditScreen> {
  static const List<String> _genders = <String>['男', '女', '不限'];
  static const List<String> _lengths = <String>['超短发', '短发', '中发', '中长发', '长发', '不限'];
  static const List<String> _occasions = <String>[
    '通勤',
    '校园',
    '约会',
    '拍照',
    '运动',
    '旅行',
    '正式场合',
    '不限',
  ];

  late final AppState _state;
  late final TextEditingController _nicknameController;
  late final TextEditingController _bioController;

  // 每个选项组独立监听自己的 notifier：点选时只重建这一组胶囊。
  late final ValueNotifier<String> _gender;
  late final ValueNotifier<String> _faceShape;
  late final ValueNotifier<String> _headShape;
  late final ValueNotifier<String> _hairTexture;
  late final ValueNotifier<String> _hairLength;
  late final ValueNotifier<String> _occasion;

  String? _avatarPath;
  String? _pickedAvatarPath;
  bool _removeAvatar = false;
  bool _saving = false;
  bool _pickingAvatar = false;

  @override
  void initState() {
    super.initState();
    _state = context.readAppState;
    final UserPreferences prefs = _state.preferences;
    final UserProfile profile = _state.profile;
    _nicknameController = TextEditingController(text: profile.nickname);
    _bioController = TextEditingController(text: profile.bio);
    _avatarPath = profile.avatarPath;
    _gender = ValueNotifier<String>(prefs.gender);
    _faceShape = ValueNotifier<String>(prefs.faceShape);
    _headShape = ValueNotifier<String>(prefs.headShape);
    _hairTexture = ValueNotifier<String>(prefs.hairTexture);
    _hairLength = ValueNotifier<String>(prefs.hairLength);
    _occasion = ValueNotifier<String>(prefs.occasion);
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _bioController.dispose();
    _gender.dispose();
    _faceShape.dispose();
    _headShape.dispose();
    _hairTexture.dispose();
    _hairLength.dispose();
    _occasion.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final UserProfile nextProfile = UserProfile(
      nickname: _nicknameController.text,
      bio: _bioController.text,
      avatarPath: _removeAvatar ? null : _avatarPath,
    );
    final UserPreferences nextPrefs = UserPreferences(
      gender: _gender.value,
      faceShape: _faceShape.value,
      headShape: _headShape.value,
      hairTexture: _hairTexture.value,
      hairLength: _hairLength.value,
      occasion: _occasion.value,
    );
    try {
      await _state.updateProfile(
        nextProfile,
        newAvatarPath: _pickedAvatarPath,
        removeAvatar: _removeAvatar,
      );
      await _state.updatePreferences(nextPrefs);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _openAvatarSheet() async {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    await showAppSheet<void>(
      context,
      Material(
        color: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 2, 4, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    '更换头像',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '只保存在本机，不会上传',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: tokens.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            _avatarOption(
              Icons.photo_library_outlined,
              '从相册选择',
              () => _pickAvatar(ImageSource.gallery),
            ),
            _avatarOption(
              Icons.photo_camera_outlined,
              '拍一张',
              () => _pickAvatar(ImageSource.camera),
            ),
            if (_avatarPath != null && !_removeAvatar)
              _avatarOption(
                Icons.delete_outline,
                '移除头像',
                () {
                  setState(() {
                    _avatarPath = null;
                    _pickedAvatarPath = null;
                    _removeAvatar = true;
                  });
                },
                danger: true,
              ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  Widget _avatarOption(
    IconData icon,
    String label,
    VoidCallback action, {
    bool danger = false,
  }) {
    return AppListTile(
      icon: icon,
      title: label,
      danger: danger,
      onTap: () {
        Navigator.of(context).pop();
        action();
      },
    );
  }

  Future<void> _pickAvatar(ImageSource source) async {
    if (_pickingAvatar) return;
    _pickingAvatar = true;
    try {
      final XFile? image = await ImagePicker().pickImage(source: source);
      if (image == null || !mounted) return;
      setState(() {
        _avatarPath = image.path;
        _pickedAvatarPath = image.path;
        _removeAvatar = false;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            source == ImageSource.camera
                ? '没能打开相机，请检查权限后再试'
                : '没能打开相册，请检查权限后再试',
          ),
        ),
      );
    } finally {
      _pickingAvatar = false;
    }
  }

  Future<void> _openPhotoDiagnosis() async {
    final DiagnosisSummary? summary =
        await Navigator.of(context).push<DiagnosisSummary>(
      MaterialPageRoute<DiagnosisSummary>(
        builder: (_) => const PhotoDiagnosisScreen(),
      ),
    );
    if (!mounted || summary == null) return;
    setState(() {
      _faceShape.value = summary.faceShape;
      _headShape.value = summary.headShape;
      _hairTexture.value = summary.hairTexture;
    });
  }

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final UserProfile avatarPreview = UserProfile(
      nickname: _state.profile.nickname,
      avatarPath: _removeAvatar ? null : _avatarPath,
      bio: _state.profile.bio,
    );
    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(title: const Text('编辑适配档案')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(left: 2, bottom: 10),
                child: Text(
                  '先让档案更像你：填写昵称与头像，再按自己的情况选择偏好；没把握的项目可以拍照辅助识别。',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: tokens.textSecondary,
                  ),
                ),
              ),
              RepaintBoundary(
                child: _ProfileEditorCard(
                  tokens: tokens,
                  profile: avatarPreview,
                  nicknameController: _nicknameController,
                  bioController: _bioController,
                  onAvatarTap: _openAvatarSheet,
                ),
              ),
              const SizedBox(height: 12),
              _ChoiceCard(
                tokens: tokens,
                title: '性别表达',
                hint: '用于控制推荐范围',
                options: _genders,
                selection: _gender,
              ),
              AppCard(
                highlight: true,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: tokens.primary.withOpacity(.11),
                            borderRadius: BorderRadius.circular(tokens.radiusXs),
                          ),
                          child: Icon(
                            Icons.photo_camera_front_rounded,
                            size: 17,
                            color: tokens.primary,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Text(
                                '拍照辅助识别（可选）',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '没把握时拍一张，自动填入下方脸型、头型与发质，也可以直接手动选择',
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
                    const SizedBox(height: 11),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _openPhotoDiagnosis,
                        icon: const Icon(Icons.camera_alt_outlined, size: 17),
                        label: const Text('拍照辅助识别 / 重新识别'),
                      ),
                    ),
                  ],
                ),
              ),
              _ChoiceCard(
                tokens: tokens,
                title: '脸型',
                hint: '不确定可以选“不确定”，之后再来校准',
                options: faceShapeNames,
                selection: _faceShape,
              ),
              _ChoiceCard(
                tokens: tokens,
                title: '头型',
                hint: '看侧面：后脑弧度、颅顶高度、左右对称',
                options: headShapeNames,
                selection: _headShape,
              ),
              _ChoiceCard(
                tokens: tokens,
                title: '发质',
                hint: '决定产品用量与吹风方式',
                options: textureNames,
                selection: _hairTexture,
              ),
              _ChoiceCard(
                tokens: tokens,
                title: '当前长度',
                hint: '按干发状态判断',
                options: _lengths,
                selection: _hairLength,
              ),
              _ChoiceCard(
                tokens: tokens,
                title: '最常见场合',
                hint: '影响首页推荐排序',
                options: _occasions,
                selection: _occasion,
              ),
              AppCard(
                highlight: true,
                elevated: false,
                padding: const EdgeInsets.all(13),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(Icons.lock_outline, size: 16, color: tokens.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '资料、头像与偏好只保存在本机，不会上传。拍照识别同样在本机离线完成（不上传照片、不联网），结果仅用于推荐排序和工艺提示。',
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.6,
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
      ),
      bottomNavigationBar: StickyActionBar(
        hint: '资料与偏好只保存在本机',
        child: FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: const Icon(Icons.check_rounded, size: 18),
          label: Text(_saving ? '保存中…' : '保存档案'),
        ),
      ),
    );
  }
}

class _ProfileEditorCard extends StatelessWidget {
  const _ProfileEditorCard({
    required this.tokens,
    required this.profile,
    required this.nicknameController,
    required this.bioController,
    required this.onAvatarTap,
  });

  final StyleTokens tokens;
  final UserProfile profile;
  final TextEditingController nicknameController;
  final TextEditingController bioController;
  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      radius: tokens.radius,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              UserAvatar(
                profile: profile,
                size: 68,
                showEditBadge: true,
                onTap: onAvatarTap,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      '个人资料',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '换一张头像，或告诉我们怎么称呼你',
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.5,
                        color: tokens.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextButton.icon(
                      onPressed: onAvatarTap,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.photo_library_outlined, size: 16),
                      label: Text(profile.hasAvatar ? '更换头像' : '选择头像'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: nicknameController,
            maxLength: 20,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: '用户名',
              hintText: '怎么称呼你',
              prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
              counterText: '',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: bioController,
            maxLength: 48,
            maxLines: 2,
            minLines: 1,
            decoration: const InputDecoration(
              labelText: '个性签名',
              hintText: '例如：正在找适合自己的轮廓',
              prefixIcon: Icon(Icons.edit_note_rounded, size: 20),
              counterText: '',
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.tokens,
    required this.title,
    required this.hint,
    required this.options,
    required this.selection,
  });

  final StyleTokens tokens;
  final String title;
  final String hint;
  final List<String> options;
  final ValueNotifier<String> selection;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
          decoration: BoxDecoration(
            color: tokens.card,
            borderRadius: BorderRadius.circular(tokens.radius),
            border: Border.all(color: tokens.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ValueListenableBuilder<String>(
                valueListenable: selection,
                builder: (BuildContext context, String selected, Widget? _) {
                  return Wrap(
                    spacing: 8,
                    runSpacing: 2,
                    children: options
                        .map(
                          (String item) => SoftChip(
                            label: item,
                            selected: selected == item,
                            onTap: () => selection.value = item,
                          ),
                        )
                        .toList(growable: false),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.select<AppState, String>((AppState s) => s.favoriteSignature);
    final AppState state = context.readAppState;
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final List<Hairstyle> favorites = state.favoriteHairstyles;
    return AppScaffold(
      title: '我的收藏',
      body: favorites.isEmpty
          ? EmptyState(
              icon: Icons.favorite_border,
              title: '收藏夹还是空的',
              description: '在发型详情页点右上角的心形，喜欢的样子就会留在这里。',
              actionLabel: '去逛逛发型库',
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const LibraryScreen()),
              ),
            )
          : Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: <Widget>[
                      Text(
                        '${favorites.length} 款已收藏',
                        style: TextStyle(
                          color: tokens.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '点卡片进入详情',
                        style: TextStyle(
                          color: tokens.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: .68,
                    ),
                    itemCount: favorites.length,
                    itemBuilder: (BuildContext context, int index) =>
                        HairstyleCard(
                      hairstyle: favorites[index],
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => HairstyleDetailScreen(
                            hairstyleId: favorites[index].id,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final AppState state = context.readAppState;
    final Color onHero = tokens.isDark ? tokens.onPrimary : Colors.white;
    return AppScaffold(
      title: '关于型迹',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            decoration: BoxDecoration(
              gradient: tokens.brandGradient,
              borderRadius: BorderRadius.circular(tokens.radius),
              boxShadow: tokens.shadow,
            ),
            child: Row(
              children: <Widget>[
                StyleTraceMark(size: 56, dark: tokens.isDark),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '型迹 - 发型适配与打卡',
                        style: TextStyle(
                          color: onHero,
                          fontSize: 21,
                          height: 1.2,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -.3,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'STYLETRACE · 找到发型，留下轨迹',
                        style: TextStyle(
                          color: onHero.withOpacity(.82),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: .8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '先看脸型头型，再选发型，照着做出来，并记录每一次真实效果。',
                        style: TextStyle(
                          color: onHero.withOpacity(.9),
                          fontSize: 12,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: '应用信息', eyebrow: 'APP INFO'),
          const SizedBox(height: 10),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
            radius: tokens.radius,
            child: Column(
              children: <Widget>[
                _AboutRow(tokens: tokens, label: '应用名称', value: kAppDisplayName),
                _divider(tokens),
                _AboutRow(
                  tokens: tokens,
                  label: '版本号',
                  value: '$kAppVersionName（Build $kAppVersionCode）',
                ),
                _divider(tokens),
                _AboutRow(
                  tokens: tokens,
                  label: '应用包名',
                  value: kAppBundleName,
                ),
                _divider(tokens),
                _AboutRow(tokens: tokens, label: '开发者', value: kAppOperator),
                _divider(tokens),
                _AboutRow(
                  tokens: tokens,
                  label: '发型库',
                  value: '${state.hairstyles.length} 款 · 10 套工艺',
                ),
                _divider(tokens),
                _AboutRow(
                  tokens: tokens,
                  label: '适配维度',
                  value: '脸型 / 头型 / 发质 / 长度 / 场景',
                ),
                _divider(tokens),
                _AboutRow(
                  tokens: tokens,
                  label: '数据存储',
                  value: '仅本机 · 无需登录',
                ),
                _divider(tokens),
                _AboutRow(
                  tokens: tokens,
                  label: '联系邮箱',
                  value: kContactEmail,
                  trailing: IconButton(
                    onPressed: () => copyContactEmail(context),
                    tooltip: '复制邮箱',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.copy_rounded,
                      size: 16,
                      color: tokens.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: '协议与反馈', eyebrow: 'LEGAL'),
          const SizedBox(height: 10),
          AppListGroup(
            children: <Widget>[
              AppListTile(
                icon: Icons.description_outlined,
                title: '用户协议',
                subtitle: '版本 $kLegalVersionLabel · 更新于 $kLegalUpdatedDate',
                onTap: () => openLegalDoc(context, userAgreement),
              ),
              AppListTile(
                icon: Icons.privacy_tip_outlined,
                title: '隐私政策',
                subtitle: '版本 $kLegalVersionLabel · 更新于 $kLegalUpdatedDate',
                onTap: () => openLegalDoc(context, privacyPolicy),
              ),
              AppListTile(
                icon: Icons.mail_outline_rounded,
                title: '联系我们与问题反馈',
                subtitle: kContactEmail,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const ContactScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: '隐私承诺', eyebrow: 'PRIVACY'),
          const SizedBox(height: 10),
          AppCard(
            highlight: true,
            elevated: false,
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.lock_outline_rounded,
                    size: 17, color: tokens.primary),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    '不收集账号、不要求登录、不上传照片。偏好、收藏、浏览与打卡记录只写入本机应用目录，卸载后随应用一起删除；拍照诊断在本机离线完成。',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.7,
                      color: tokens.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Center(
            child: Column(
              children: <Widget>[
                Text(
                  '找到发型，留下轨迹',
                  style: TextStyle(
                    color: tokens.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '© 2026 $kAppDisplayName · $kLegalVersionLabel',
                  style: TextStyle(
                    color: tokens.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(StyleTokens tokens) =>
      Divider(height: 1, color: tokens.outline.withOpacity(.8));
}

class _AboutRow extends StatelessWidget {
  const _AboutRow({
    required this.tokens,
    required this.label,
    required this.value,
    this.trailing,
  });

  final StyleTokens tokens;
  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: trailing == null ? 12 : 6),
      child: Row(
        children: <Widget>[
          Text(
            label,
            style: TextStyle(color: tokens.textSecondary, fontSize: 12.5),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.45,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: 4),
            trailing!,
          ],
        ],
      ),
    );
  }
}

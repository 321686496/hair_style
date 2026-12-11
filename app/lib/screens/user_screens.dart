import 'package:flutter/material.dart';

import '../fit_guides.dart';
import '../models.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'checkin_screens.dart';
import 'core_screens.dart';
import 'discovery_screens.dart';
import 'fit_screens.dart';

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
    final AppState state = context.watchAppState;
    final StyleTokens tokens = tokensFor(state.style);
    final UserPreferences prefs = state.preferences;
    final int completion = ((prefs.completeCount / 6) * 100).round();
    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const <Widget>[
                      Eyebrow('PROFILE / 我的'),
                      SizedBox(height: 5),
                      Text(
                        '我的型迹',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tokens.primary,
                    borderRadius: BorderRadius.circular(tokens.radiusSm),
                  ),
                  child: Text(
                    '型',
                    style: TextStyle(
                      color: tokens.onPrimary,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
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
                      const Expanded(
                        child: Text(
                          '我的适配档案',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      Text(
                        '完成度 $completion%',
                        style: const TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    '脸型、头型、发质越完整，推荐和制作流程越准确。',
                    style: TextStyle(color: Colors.white70, fontSize: 11.5, height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: <Widget>[
                      _profilePill('脸型', prefs.faceShape),
                      _profilePill('头型', prefs.headShape),
                      _profilePill('发质', prefs.hairTexture),
                      _profilePill('长度', prefs.hairLength),
                      _profilePill('场景', prefs.occasion),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: tokens.primary,
                          ),
                          onPressed: () =>
                              _open(context, const PreferencesEditScreen()),
                          child: const Text('编辑档案'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white38),
                          ),
                          onPressed: () => _open(context, const FitGuideScreen()),
                          child: const Text('适配诊断'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                Expanded(
                  child: _statCard(
                    tokens,
                    '${state.favoriteHairstyles.length}',
                    '收藏发型',
                    Icons.favorite_border,
                    () => _open(context, const FavoritesScreen()),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _statCard(
                    tokens,
                    '${state.checkIns.length}',
                    '打卡记录',
                    Icons.camera_alt_outlined,
                    () => _open(context, const CheckInHistoryScreen()),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _statCard(
                    tokens,
                    '${state.signatureCheckIns.length}',
                    '常剪发型',
                    Icons.push_pin_outlined,
                    () => _open(context, const CheckInHistoryScreen()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const SectionHeader(
              title: '工具与内容',
              eyebrow: 'TOOLS',
            ),
            const SizedBox(height: 10),
            AppListGroup(
              children: <Widget>[
                AppListTile(
                  icon: Icons.face_retouching_natural,
                  title: '脸型 · 头型 · 发质诊断',
                  subtitle: '看适合什么、避开什么，以及和理发师怎么说',
                  onTap: () => _open(context, const FitGuideScreen()),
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
                  subtitle: '${state.favoriteHairstyles.length} 款已收藏',
                  onTap: () => _open(context, const FavoritesScreen()),
                ),
                AppListTile(
                  icon: Icons.history,
                  title: '最近浏览',
                  subtitle: '${state.recentHairstyles.length} 条浏览轨迹',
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
              eyebrow: 'APPEARANCE',
              subtitle: '实时切换，不影响数据',
            ),
            const SizedBox(height: 10),
            const StyleChips(),
            const SizedBox(height: 22),
            const SectionHeader(title: '数据与关于', eyebrow: 'LOCAL FIRST'),
            const SizedBox(height: 10),
            AppListGroup(
              children: <Widget>[
                AppListTile(
                  icon: Icons.delete_outline,
                  title: '清空本地数据',
                  subtitle: '收藏、浏览与打卡仅保存在本机',
                  onTap: () => _clearData(context),
                  danger: true,
                ),
                AppListTile(
                  icon: Icons.info_outline,
                  title: '关于型迹',
                  subtitle: '版本 1.0 · 离线可用的发型手册',
                  onTap: () => _open(context, const AboutScreen()),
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

  Widget _profilePill(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(
        '$label · $value',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _statCard(
    StyleTokens tokens,
    String value,
    String label,
    IconData icon,
    VoidCallback onTap,
  ) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 10),
      child: Column(
        children: <Widget>[
          Icon(icon, size: 17, color: tokens.textSecondary),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(color: tokens.textSecondary, fontSize: 10.5),
          ),
        ],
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
  late UserPreferences _prefs = context.readAppState.preferences;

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

  Future<void> _save() async {
    await context.readAppState.updatePreferences(_prefs);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Widget _block(String title, String hint, Widget content) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 2),
          Text(hint, style: TextStyle(color: tokens.textSecondary, fontSize: 11)),
          const SizedBox(height: 9),
          content,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(title: const Text('编辑适配档案')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 120),
        children: <Widget>[
          _block(
            '性别表达',
            '用于控制推荐范围',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _genders
                  .map(
                    (String item) => SoftChip(
                      label: item,
                      selected: _prefs.gender == item,
                      onTap: () =>
                          setState(() => _prefs = _prefs.copyWith(gender: item)),
                    ),
                  )
                  .toList(),
            ),
          ),
          _block(
            '脸型',
            '不确定可以选“不确定”，之后再来校准',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: faceShapeNames
                  .map(
                    (String item) => SoftChip(
                      label: item,
                      selected: _prefs.faceShape == item,
                      onTap: () => setState(
                        () => _prefs = _prefs.copyWith(faceShape: item),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          _block(
            '头型',
            '看侧面：后脑弧度、颅顶高度、左右对称',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: headShapeNames
                  .map(
                    (String item) => SoftChip(
                      label: item,
                      selected: _prefs.headShape == item,
                      onTap: () => setState(
                        () => _prefs = _prefs.copyWith(headShape: item),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          _block(
            '发质',
            '决定产品用量与吹风方式',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: textureNames
                  .map(
                    (String item) => SoftChip(
                      label: item,
                      selected: _prefs.hairTexture == item,
                      onTap: () => setState(
                        () => _prefs = _prefs.copyWith(hairTexture: item),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          _block(
            '当前长度',
            '按干发状态判断',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _lengths
                  .map(
                    (String item) => SoftChip(
                      label: item,
                      selected: _prefs.hairLength == item,
                      onTap: () => setState(
                        () => _prefs = _prefs.copyWith(hairLength: item),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          _block(
            '最常见场合',
            '影响首页推荐排序',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _occasions
                  .map(
                    (String item) => SoftChip(
                      label: item,
                      selected: _prefs.occasion == item,
                      onTap: () => setState(
                        () => _prefs = _prefs.copyWith(occasion: item),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          AppCard(
            highlight: true,
            padding: const EdgeInsets.all(13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.lock_outline, size: 16, color: tokens.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '这些信息只保存在本机，不会上传。头型与发质仅用于排序和工艺提示，不做人脸识别。',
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
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: FilledButton(
            onPressed: _save,
            child: const Text('保存档案'),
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
    final AppState state = context.watchAppState;
    final StyleTokens tokens = tokensFor(state.style);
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
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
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
    return AppScaffold(
      title: '关于型迹',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: tokens.primary,
              borderRadius: BorderRadius.circular(tokens.radius),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '型迹 StyleTrace',
                  style: TextStyle(
                    color: tokens.onPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '找到发型，留下轨迹',
                  style: TextStyle(
                    color: tokens.onPrimary.withOpacity(.75),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  '把“想换发型”拆成可执行的步骤：先看脸型与头型，再选款式，最后按步骤做出来，并记录每一次真实效果。',
                  style: TextStyle(
                    color: tokens.onPrimary.withOpacity(.85),
                    height: 1.7,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              children: <Widget>[
                _row(tokens, '版本', '1.0.0'),
                Divider(color: tokens.outline, height: 24),
                _row(tokens, '发型库', '116 款 · 10 套工艺'),
                Divider(color: tokens.outline, height: 24),
                _row(tokens, '数据存储', '仅本机 · 不联网'),
                Divider(color: tokens.outline, height: 24),
                _row(tokens, '适配维度', '脸型 / 头型 / 发质 / 长度 / 场景'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: '隐私说明', eyebrow: 'PRIVACY'),
          const SizedBox(height: 8),
          AppCard(
            child: Text(
              'App 不收集账号、不要求登录、不上传照片。打卡照片与档案只写入本机应用目录，卸载后随应用一起删除。',
              style: TextStyle(
                color: tokens.textSecondary,
                fontSize: 12.5,
                height: 1.7,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(StyleTokens tokens, String label, String value) {
    return Row(
      children: <Widget>[
        Text(label, style: TextStyle(color: tokens.textSecondary, fontSize: 12.5)),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

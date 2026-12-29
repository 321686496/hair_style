import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../craft_guides.dart';
import '../fit_guides.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'checkin_screens.dart';
import 'craft_flow_screen.dart';
import 'craft_screen.dart';
import 'diagnosis_screen.dart';
import 'discovery_screens.dart';
import 'fit_screens.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<_QuickFilter> _quickFilters = <_QuickFilter>[
    _QuickFilter('男生', Icons.male, StyleFilter(gender: '男')),
    _QuickFilter('女生', Icons.female, StyleFilter(gender: '女')),
    _QuickFilter('短发', Icons.content_cut, StyleFilter(lengths: <String>['短发'])),
    _QuickFilter('中发', Icons.waves, StyleFilter(lengths: <String>['中发'])),
    _QuickFilter('长发', Icons.air, StyleFilter(lengths: <String>['长发'])),
    _QuickFilter('通勤', Icons.work_outline, StyleFilter(occasions: <String>['通勤'])),
    _QuickFilter('约会', Icons.favorite_border, StyleFilter(occasions: <String>['约会'])),
    _QuickFilter('不烫染', Icons.spa_outlined, StyleFilter(permDye: '不烫染')),
  ];

  static const List<_FeaturedTheme> _themes = <_FeaturedTheme>[
    _FeaturedTheme('开学季清爽', '校园与通勤都轻便', Icons.school_outlined,
        StyleFilter(occasions: <String>['校园'])),
    _FeaturedTheme('约会氛围感', '卷度与轮廓更柔和', Icons.nightlight_outlined,
        StyleFilter(occasions: <String>['约会'])),
    _FeaturedTheme('5 分钟出门', '低难度、少工具', Icons.timer_outlined,
        StyleFilter(difficultyBand: '低')),
    _FeaturedTheme('拍照上镜', '轮廓和纹理更立体', Icons.photo_camera_outlined,
        StyleFilter(occasions: <String>['拍照'])),
  ];

  Future<void> _refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (mounted) setState(() {});
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  void _openLibrary([StyleFilter filter = const StyleFilter()]) {
    _open(LibraryScreen(initialFilter: filter));
  }

  Future<void> _openFilterSheet() async {
    final StyleFilter? result = await showFilterSheet(context);
    if (result != null && mounted) {
      _openLibrary(result);
    }
  }

  void _openDetail(String hairstyleId) {
    _open(HairstyleDetailScreen(hairstyleId: hairstyleId));
  }

  String _greeting() {
    final int hour = DateTime.now().hour;
    if (hour < 6) return '夜深了';
    if (hour < 12) return '早上好';
    if (hour < 18) return '下午好';
    return '晚上好';
  }

  @override
  Widget build(BuildContext context) {
    // 只订阅首页真正依赖的数据：偏好 + 最近浏览；收藏变化不会重建整页。
    context.select<AppState, String>((AppState s) => s.homeSignature);
    final AppState state = context.readAppState;
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final UserPreferences prefs = state.preferences;
    final List<Hairstyle> recommended = state.fitRecommended(
      limit: 8,
      gender: prefs.gender,
    );
    final List<Hairstyle> easy = state.easyHairstyles;
    final bool hasProfile = prefs.hasShapeProfile;
    return AppScaffold(
      title: '型迹',
      actions: <Widget>[
        IconButton(
          tooltip: '拍照诊断',
          onPressed: () => _open(const PhotoDiagnosisScreen()),
          icon: const Icon(Icons.face_retouching_natural),
        ),
      ],
      body: RefreshIndicator(
        onRefresh: _refresh,
        color: tokens.primary,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 26),
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Eyebrow(_greeting(), icon: Icons.wb_sunny_outlined),
                      const SizedBox(height: 6),
                      const Text(
                        '今天想换哪一种轮廓？',
                        style: TextStyle(
                          fontSize: 24,
                          height: 1.22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -.8,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.tintFill,
                    borderRadius: BorderRadius.circular(tokens.radiusPill),
                    border: Border.all(color: tokens.primary.withOpacity(.14)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.offline_bolt_rounded,
                          size: 12, color: tokens.primary),
                      const SizedBox(width: 3),
                      Text(
                        '${state.hairstyles.length} 款 · 离线',
                        style: TextStyle(
                          color: tokens.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _ProfileHero(
              tokens: tokens,
              preferences: prefs,
              recommendedCount: recommended.length,
              onTap: () {
                final bool recognized = prefs.faceShape != '不限' &&
                    prefs.faceShape != '不确定' &&
                    prefs.headShape != '不限' &&
                    prefs.headShape != '不确定' &&
                    prefs.hairTexture != '不限' &&
                    prefs.hairTexture != '不确定';
                _open(
                  recognized ? const FitGuideScreen() : const PhotoDiagnosisScreen(),
                );
              },
            ),
            const SizedBox(height: 12),
            _ShortcutRow(
              tokens: tokens,
              onChecklist: () => _open(const DetailChecklistScreen()),
              onHistory: () => _open(const CheckInHistoryScreen()),
              onRecent: () => _open(const RecentViewsScreen()),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppCard(
                    onTap: () => _open(const SearchScreen()),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 12,
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.search_rounded,
                            color: tokens.textSecondary, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '搜发型、脸型、头型或场景',
                            style: TextStyle(
                              color: tokens.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        Text(
                          '搜索',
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
                const SizedBox(width: 8),
                AppCard(
                  onTap: _openFilterSheet,
                  padding: EdgeInsets.zero,
                  child: SizedBox(
                    width: 46,
                    height: 46,
                    child: Icon(Icons.tune_rounded,
                        size: 18, color: tokens.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 1),
                itemCount: _quickFilters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (BuildContext context, int index) => SoftChip(
                  label: _quickFilters[index].label,
                  icon: _quickFilters[index].icon,
                  dense: true,
                  onTap: () => _openLibrary(_quickFilters[index].filter),
                ),
              ),
            ),
            const SizedBox(height: 22),
            SectionHeader(
              title: '为你适配',
              subtitle: hasProfile
                  ? '脸型、头型、发质综合排序'
                  : '完成诊断后，这里会按你的轮廓排序',
              actionLabel: '全部',
              onAction: () => _openLibrary(),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 238,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 1),
                itemCount: recommended.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (BuildContext context, int index) =>
                    _RecommendCard(
                  hairstyle: recommended[index],
                  score: state.fitScore(recommended[index]),
                  onTap: () => _openDetail(recommended[index].id),
                ),
              ),
            ),
            const SizedBox(height: 22),
            const SectionHeader(
              title: '精选主题',
              subtitle: '按场景快速收窄范围',
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(child: _themeTile(tokens, _themes[0])),
                const SizedBox(width: 10),
                Expanded(child: _themeTile(tokens, _themes[1])),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(child: _themeTile(tokens, _themes[2])),
                const SizedBox(width: 10),
                Expanded(child: _themeTile(tokens, _themes[3])),
              ],
            ),
            const SizedBox(height: 24),
            SectionHeader(
              title: '新手友好',
              subtitle: '难度低、工具少，第一次也能做出来',
              actionLabel: '全部低难度',
              onAction: () => _openLibrary(
                const StyleFilter(difficultyBand: '低'),
              ),
            ),
            const SizedBox(height: 10),
            ...easy.take(3).map(
                  (Hairstyle item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      onTap: () => _openDetail(item.id),
                      padding: const EdgeInsets.all(11),
                      child: Row(
                        children: <Widget>[
                          _smallThumb(item, tokens),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${guideForHairstyle(item).steps.length} 步 · ${item.minutes} 分钟 · ${item.permDye}',
                                  style: TextStyle(
                                    color: tokens.textSecondary,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          FitScoreBadge(
                            score: state.fitScore(item),
                            compact: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            const SizedBox(height: 20),
            SectionHeader(
              title: '最近浏览',
              eyebrow: 'HISTORY',
              actionLabel: state.recentHairstyles.isEmpty ? null : '查看全部',
              onAction: () => _open(const RecentViewsScreen()),
            ),
            const SizedBox(height: 10),
            if (state.recentHairstyles.isEmpty)
              AppCard(
                child: Row(
                  children: <Widget>[
                    Icon(Icons.history, size: 18, color: tokens.textSecondary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '浏览发型后，这里会记录你的灵感轨迹。',
                        style: TextStyle(
                          color: tokens.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...state.recentHairstyles.take(3).map(
                    (Hairstyle hairstyle) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppCard(
                        onTap: () => _openDetail(hairstyle.id),
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: <Widget>[
                            _smallThumb(hairstyle, tokens),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    hairstyle.name,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    hairstyle.subtitle,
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
                            Icon(Icons.chevron_right,
                                size: 18, color: tokens.textSecondary),
                          ],
                        ),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _themeTile(StyleTokens tokens, _FeaturedTheme theme) {
    return AppCard(
      onTap: () => _openLibrary(theme.filter),
      padding: const EdgeInsets.fromLTRB(13, 12, 12, 12),
      tint: tokens.tintFill,
      border: false,
      elevated: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: tokens.primary,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(theme.icon, size: 15, color: tokens.onPrimary),
              ),
              const Spacer(),
              Icon(
                Icons.north_east_rounded,
                size: 14,
                color: tokens.primary.withOpacity(.7),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            theme.title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: -.2,
              color: tokens.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            theme.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10.5, color: tokens.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _smallThumb(Hairstyle item, StyleTokens tokens) {
    return HairThumb(
      hairstyle: item,
      width: 54,
      height: 60,
      radius: 10,
    );
  }
}

/// 首页主视觉：把"适配诊断"做成一张有品牌感的档案卡。
class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.tokens,
    required this.preferences,
    required this.recommendedCount,
    required this.onTap,
  });

  final StyleTokens tokens;
  final UserPreferences preferences;
  final int recommendedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool complete = preferences.hasShapeProfile;
    final int filled = preferences.completeCount;
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: complete
          ? '适配档案：${preferences.faceShape}，${preferences.headShape}，点击查看适配结果'
          : '先认识你的脸型、头型与发质，点击开始适配诊断',
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(tokens.radiusLg),
          boxShadow: tokens.shadowLifted,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(tokens.radiusLg),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(gradient: tokens.brandGradient),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(tokens.radiusLg),
              child: Stack(
                children: <Widget>[
                  Positioned(right: -36, top: -48, child: _decoRing(140, .085)),
                  Positioned(right: 26, top: 24, child: _decoRing(60, .11)),
                  Positioned(right: -26, bottom: -70, child: _decoRing(160, .06)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 17, 18, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(.14),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: Colors.white24),
                              ),
                              child: const Text(
                                'FIT CHECK · 适配诊断',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: .9,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              complete ? '档案 $filled/6' : '约 3 分钟',
                              style: const TextStyle(
                                color: Color(0xE0FFFFFF),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          complete
                              ? '${preferences.faceShape} · ${preferences.headShape}'
                              : '先认识你的脸型、头型与发质',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            height: 1.2,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -.6,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          complete
                              ? '按你的轮廓，$recommendedCount 款已经排在前面。'
                              : '答完 6 个小问题，每款发型都会标出适配分和注意点。',
                          style: const TextStyle(
                            color: Color(0xE0FFFFFF),
                            fontSize: 12,
                            height: 1.55,
                          ),
                        ),
                        if (complete) ...<Widget>[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: <Widget>[
                              _pill(preferences.faceShape),
                              if (preferences.headShape != '不限')
                                _pill(preferences.headShape),
                              if (preferences.hairTexture != '不限')
                                _pill(preferences.hairTexture),
                              if (preferences.hairLength != '不限')
                                _pill(preferences.hairLength),
                            ],
                          ),
                        ],
                        const SizedBox(height: 15),
                        Row(
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.fromLTRB(13, 8, 10, 8),
                              decoration: BoxDecoration(
                                color: tokens.surface,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: Colors.white.withOpacity(.35),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    complete ? '查看适配结果' : '开始适配诊断',
                                    style: TextStyle(
                                      color: tokens.isDark
                                          ? tokens.textPrimary
                                          : tokens.primary,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 14,
                                    color: tokens.isDark
                                        ? tokens.textPrimary
                                        : tokens.primary,
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              Icons.auto_awesome,
                              size: 16,
                              color: Colors.white.withOpacity(.6),
                            ),
                          ],
                        ),
                        const SizedBox(height: 13),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: filled / 6,
                            minHeight: 3,
                            backgroundColor: Colors.white.withOpacity(.18),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.white,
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
        ),
      ),
    );
  }

  Widget _pill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.13),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _decoRing(double size, double alpha) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(alpha)),
      ),
    );
  }
}

/// 次级入口：把藏在"我的"里的高频功能提到首页，减少跳转层级。
class _ShortcutRow extends StatelessWidget {
  const _ShortcutRow({
    required this.tokens,
    required this.onChecklist,
    required this.onHistory,
    required this.onRecent,
  });

  final StyleTokens tokens;
  final VoidCallback onChecklist;
  final VoidCallback onHistory;
  final VoidCallback onRecent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _ShortcutTile(
            tokens: tokens,
            icon: Icons.checklist_rtl,
            label: '细节清单',
            onTap: onChecklist,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _ShortcutTile(
            tokens: tokens,
            icon: Icons.photo_camera_back_outlined,
            label: '打卡历史',
            onTap: onHistory,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _ShortcutTile(
            tokens: tokens,
            icon: Icons.history_rounded,
            label: '最近浏览',
            onTap: onRecent,
          ),
        ),
      ],
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({
    required this.tokens,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final StyleTokens tokens;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 10),
      border: false,
      elevated: false,
      tint: tokens.surface,
      child: Column(
        children: <Widget>[
          Icon(icon, size: 18, color: tokens.primary),
          const SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: tokens.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickFilter {
  const _QuickFilter(this.label, this.icon, this.filter);

  final String label;
  final IconData icon;
  final StyleFilter filter;
}

class _FeaturedTheme {
  const _FeaturedTheme(this.title, this.subtitle, this.icon, this.filter);

  final String title;
  final String subtitle;
  final IconData icon;
  final StyleFilter filter;
}

class _RecommendCard extends StatelessWidget {
  const _RecommendCard({
    required this.hairstyle,
    required this.score,
    required this.onTap,
  });

  final Hairstyle hairstyle;
  final int score;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: '${hairstyle.name}，适配 $score 分，${hairstyle.minutes} 分钟',
      child: RepaintBoundary(
        child: SizedBox(
          width: 168,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: tokens.card,
              borderRadius: BorderRadius.circular(tokens.radius),
              boxShadow: tokens.shadow,
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(tokens.radius),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: <Widget>[
                          HairThumb(hairstyle: hairstyle, radius: 0),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: <Color>[
                                  Color(0x00000000),
                                  Color(0xAD000000),
                                ],
                                begin: Alignment.center,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 8,
                            left: 8,
                            child: FitScoreBadge(
                              score: score,
                              compact: true,
                              onDark: true,
                            ),
                          ),
                          Positioned(
                            left: 10,
                            right: 10,
                            bottom: 9,
                            child: Text(
                              hairstyle.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -.2,
                                shadows: <Shadow>[
                                  Shadow(color: Colors.black54, blurRadius: 6),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            hairstyle.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: tokens.textSecondary,
                              fontSize: 11.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: <Widget>[
                              Icon(Icons.route_rounded,
                                  size: 12, color: tokens.textSecondary),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  '${hairstyle.minutes} 分钟 · ${hairstyle.difficulty}/5',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: tokens.textSecondary,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 13,
                                color: tokens.primary,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, this.initialFilter = const StyleFilter()});

  final StyleFilter initialFilter;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late StyleFilter _filter = widget.initialFilter;

  Future<void> _openFilter() async {
    final StyleFilter? result = await showFilterSheet(
      context,
      initialFilter: _filter,
    );
    if (result != null && mounted) {
      setState(() => _filter = result);
    }
  }

  Future<void> _openSearch() async {
    final StyleFilter? result = await Navigator.of(context).push<StyleFilter>(
      MaterialPageRoute<StyleFilter>(
        builder: (_) => SearchScreen(initialFilter: _filter),
      ),
    );
    if (result != null) {
      setState(() => _filter = result);
    }
  }

  List<String> get _activeLabels {
    final List<String> labels = <String>[];
    if (_filter.gender != '全部') labels.add(_filter.gender);
    labels.addAll(_filter.faceShapes);
    labels.addAll(_filter.headShapes);
    labels.addAll(_filter.textures);
    labels.addAll(_filter.lengths);
    labels.addAll(_filter.occasions);
    labels.addAll(_filter.tags);
    if (_filter.permDye != '全部') labels.add(_filter.permDye);
    if (_filter.difficultyBand != '全部') {
      labels.add('难度${_filter.difficultyBand}');
    }
    return labels;
  }

  void _clear() {
    setState(() => _filter = const StyleFilter(sort: '推荐'));
  }

  Future<void> _pickSort() async {
    final String? result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        final StyleTokens tokens = tokensFor(context.watchStyle);
        final List<String> options = <String>['推荐', '难度低到高', '耗时短到长'];
        return Container(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
          decoration: BoxDecoration(
            color: tokens.background,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: tokens.outline,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const Text(
                  '排序方式',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                ...options.map(
                  (String option) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(option),
                    trailing: _filter.sort == option
                        ? Icon(Icons.check, size: 18, color: tokens.primary)
                        : null,
                    onTap: () => Navigator.of(sheetContext).pop(option),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (result != null) {
      setState(() => _filter = _filter.copyWith(sort: result));
    }
  }

  Widget _toolbarButton(
    StyleTokens tokens, {
    required IconData icon,
    required VoidCallback onTap,
    int? badge,
  }) {
    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      radius: tokens.radiusSm,
      child: SizedBox(
        width: 46,
        height: 46,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: <Widget>[
            Icon(icon, size: 18, color: tokens.primary),
            if (badge != null)
              Positioned(
                top: 8,
                right: 9,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: tokens.primary,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '$badge',
                    style: TextStyle(
                      color: tokens.onPrimary,
                      fontSize: 11,
                      height: 1.2,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 适配分只随偏好变化，收藏/打卡等状态变化不重建整个发型库。
    context.select<AppState, String>((AppState s) => s.preferenceSignature);
    final AppState state = context.readAppState;
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final List<Hairstyle> results = state.searchFiltered(filter: _filter);
    return AppScaffold(
      title: '发型库',
      actions: <Widget>[
        IconButton(
          tooltip: '拍照诊断',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const PhotoDiagnosisScreen()),
          ),
          icon: const Icon(Icons.face_retouching_natural),
        ),
      ],
      body: CustomScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: AppCard(
                      onTap: _openSearch,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 12,
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.search_rounded,
                            color: tokens.textSecondary,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '搜索发型、风格或标签',
                              style: TextStyle(
                                color: tokens.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _toolbarButton(
                    tokens,
                    icon: Icons.tune_rounded,
                    badge: _filter.isActive ? _filter.activeCount : null,
                    onTap: _openFilter,
                  ),
                ],
              ),
            ),
          ),
          if (_activeLabels.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _activeLabels.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 6),
                          itemBuilder: (BuildContext context, int index) =>
                              Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: tokens.softFill,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: tokens.primary.withOpacity(.25),
                                ),
                              ),
                              child: Text(
                                _activeLabels[index],
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: tokens.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _clear,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(44, 44),
                      ),
                      child: const Text('清除'),
                    ),
                  ],
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: <Widget>[
                  Text(
                    '${results.length}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -.3,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '款发型',
                    style: TextStyle(
                      color: tokens.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                  const Spacer(),
                  Semantics(
                    button: true,
                    label: '排序：${_filter.sort}',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _pickSort,
                        borderRadius: BorderRadius.circular(999),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: 44,
                            minWidth: 44,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(Icons.swap_vert_rounded,
                                    size: 14, color: tokens.textSecondary),
                                const SizedBox(width: 3),
                                Text(
                                  _filter.sort,
                                  style: TextStyle(
                                    color: tokens.textPrimary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Icon(Icons.expand_more_rounded,
                                    size: 15, color: tokens.textSecondary),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (results.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.filter_alt_off,
                title: '没有匹配的发型',
                description: '试着减少一个条件，或从脸型与头型重新开始。',
                actionLabel: '清除筛选',
                onAction: _clear,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverGrid(
                // 用最大列宽代替固定 2 列：手机保持 2 列，平板/横屏自动增列。
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: .68,
                ),
                delegate: SliverChildBuilderDelegate(
                  (BuildContext context, int index) => HairstyleCard(
                    hairstyle: results[index],
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => HairstyleDetailScreen(
                          hairstyleId: results[index].id,
                        ),
                      ),
                    ),
                  ),
                  childCount: results.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class HairstyleDetailScreen extends StatefulWidget {
  const HairstyleDetailScreen({super.key, required this.hairstyleId});

  final String hairstyleId;

  @override
  State<HairstyleDetailScreen> createState() => _HairstyleDetailScreenState();
}

class _HairstyleDetailScreenState extends State<HairstyleDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.readAppState.addRecent(widget.hairstyleId);
    });
  }

  void _openViewer(Hairstyle hairstyle, {int index = 0}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ImageViewerScreen(
          hairstyleId: hairstyle.id,
          initialIndex: index,
        ),
      ),
    );
  }

  Future<void> _copyScript(Hairstyle hairstyle) async {
    await Clipboard.setData(ClipboardData(text: hairstyle.barberScript));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('理发话术已复制')),
    );
  }

  Future<void> _editCheckIn(CheckIn checkIn) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CheckInEditScreen(checkIn: checkIn),
      ),
    );
  }

  Future<void> _deleteCheckIn(CheckIn checkIn) async {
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

  void _openCheckInImage(CheckIn checkIn) {
    if (checkIn.imagePath == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ImageViewerScreen(imagePath: checkIn.imagePath),
      ),
    );
  }

  Future<void> _openFlow(Hairstyle hairstyle, {int initialStep = 0}) async {
    final int? step = await Navigator.of(context).push<int>(
      MaterialPageRoute<int>(
        builder: (_) => CraftFlowScreen(
          hairstyleId: hairstyle.id,
          initialStep: initialStep,
        ),
      ),
    );
    if (!mounted || step == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HairstyleCraftScreen(
          hairstyleId: hairstyle.id,
          initialStep: step,
        ),
      ),
    );
  }

  void _openBarber(Hairstyle hairstyle) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BarberScreen(hairstyleId: hairstyle.id),
      ),
    );
  }

  void _openCheckIn(Hairstyle hairstyle) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CheckInCaptureScreen(presetHairstyleId: hairstyle.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    // 精确订阅：只有偏好变化或「本发型」的打卡变化才重建详情页；
    // 收藏态交给独立的收藏按钮订阅，其余状态变化不触发整页重建。
    context.select<AppState, String>((AppState s) => s.preferenceSignature);
    context.select<AppState, String>(
      (AppState s) => s.checkInsSignatureFor(widget.hairstyleId),
    );
    final AppState state = context.readAppState;
    final Hairstyle? hairstyle = state.hairstyleById(widget.hairstyleId);
    if (hairstyle == null) {
      return const AppScaffold(
        title: '发型详情',
        body: Center(child: Text('未找到发型')),
      );
    }
    final UserPreferences prefs = state.preferences;
    final HeadShapeProfile? headProfile = headShapeByName(prefs.headShape);
    final List<CheckIn> checkIns = state.checkInsFor(hairstyle.id);
    final CraftGuide guide = guideForHairstyle(hairstyle);
    return AppScaffold(
      title: hairstyle.name,
      actions: <Widget>[
        IconButton(
          tooltip: '打卡',
          onPressed: () => _openCheckIn(hairstyle),
          icon: const Icon(Icons.add_a_photo_outlined),
        ),
        _DetailFavoriteButton(hairstyle: hairstyle),
      ],
      bottom: _DetailActionBar(
        tokens: tokens,
        onStart: () => _openFlow(hairstyle),
        onBarber: () => _openBarber(hairstyle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 26),
        children: <Widget>[
          _DetailHero(
            hairstyle: hairstyle,
            tokens: tokens,
            onTap: () => _openViewer(hairstyle),
          ),
          const SizedBox(height: 12),
          _FitBanner(
            hairstyle: hairstyle,
            score: state.fitScore(hairstyle),
            reasons: state.fitReasons(hairstyle),
            warnings: state.fitWarnings(hairstyle),
            tokens: tokens,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const FitGuideScreen()),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            hairstyle.subtitle,
            style: TextStyle(
              color: tokens.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          MetricStrip(
            items: <MetricStripItem>[
              MetricStripItem('难度', difficultyLabel(hairstyle.difficulty)),
              MetricStripItem('耗时', '${hairstyle.minutes} 分钟'),
              MetricStripItem('烫染', hairstyle.permDye),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              ...hairstyle.tags.map((String tag) => _pill(tokens, tag)),
              ...hairstyle.faceShapes.map(
                (String face) => _pill(tokens, '$face 适配'),
              ),
              ...hairstyle.headShapes.take(3).map(
                (String head) => _pill(tokens, head),
              ),
              ...hairstyle.textures.take(2).map(
                (String texture) => _pill(tokens, texture),
              ),
            ],
          ),
          if (headProfile != null && prefs.headShape != '不限') ...<Widget>[
            const SizedBox(height: 12),
            _HeadFitNote(profile: headProfile, tokens: tokens),
          ],
          const SizedBox(height: 16),
          Text(
            hairstyle.summary,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.75,
              color: tokens.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: '制作流程',
            eyebrow: 'STEP BY STEP',
            subtitle:
                '${guide.steps.length} 步 · ${guide.durationLabel} · 每步有通过标准',
            actionLabel: '沉浸式流程',
            onAction: () => _openFlow(hairstyle),
          ),
          const SizedBox(height: 10),
          _ImmersiveFlowCard(
            guide: guide,
            tokens: tokens,
            onTap: () => _openFlow(hairstyle),
          ),
          const SizedBox(height: 10),
          ...guide.steps.take(3).toList().asMap().entries.map(
                (MapEntry<int, CraftStep> entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    padding: const EdgeInsets.all(12),
                    elevated: false,
                    onTap: () => _openFlow(hairstyle, initialStep: entry.key),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: tokens.tintFill,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${entry.key + 1}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: tokens.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      entry.value.title,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${craftPhaseLabel(entry.value.phase)} · ${(entry.value.seconds / 60).ceil()} min',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: tokens.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                entry.value.goal,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  height: 1.45,
                                  color: tokens.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          if (guide.steps.length > 3)
            Padding(
              padding: const EdgeInsets.only(left: 2, top: 2),
              child: Text(
                '还有 ${guide.steps.length - 3} 个步骤 · 含图解、用量与补救方案',
                style: TextStyle(color: tokens.textSecondary, fontSize: 10.5),
              ),
            ),
          const SizedBox(height: 24),
          SectionHeader(
            title: '开工前检查',
            eyebrow: 'BEFORE START',
            subtitle: '发况与工具，先确认再动手',
            actionLabel: '工具清单',
            onAction: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ToolsScreen(hairstyleId: hairstyle.id),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _BulletCard(
            tokens: tokens,
            icon: Icons.check_circle_outline_rounded,
            items: guide.prerequisites,
          ),
          const SizedBox(height: 24),
          const SectionHeader(
            title: '打理建议',
            eyebrow: 'AFTERCARE',
            subtitle: '决定这款发型能维持几天',
          ),
          const SizedBox(height: 10),
          _BulletCard(
            tokens: tokens,
            icon: Icons.spa_outlined,
            items: hairstyle.tips.isEmpty
                ? <String>['保持头发清洁与基础吹整，效果会更稳定。']
                : hairstyle.tips,
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: '我的打卡',
            eyebrow: 'CHECK-IN',
            subtitle: checkIns.isEmpty
                ? '剪完拍一张，下次理发有依据'
                : '已经记录 ${checkIns.length} 次',
            actionLabel: '记录这次',
            onAction: () => _openCheckIn(hairstyle),
          ),
          const SizedBox(height: 10),
          if (checkIns.isEmpty)
            AppCard(
              onTap: () => _openCheckIn(hairstyle),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tokens.tintFill,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.photo_camera_outlined,
                      size: 19,
                      color: tokens.primary,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          '还没有参照这个发型打卡过',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '记录实际效果与理发师信息',
                          style: TextStyle(
                            color: tokens.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: tokens.primary,
                  ),
                ],
              ),
            )
          else
            ...checkIns.map(
              (CheckIn checkIn) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CheckInCard(
                  checkIn: checkIn,
                  showActions: true,
                  onTap: () => _openCheckInImage(checkIn),
                  onEdit: () => _editCheckIn(checkIn),
                  onDelete: () => _deleteCheckIn(checkIn),
                  onToggleSignature: () => state.toggleSignature(checkIn.id),
                ),
              ),
            ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              const Expanded(
                child: SectionHeader(
                  title: '和理发师沟通',
                  eyebrow: 'BARBER SCRIPT',
                  subtitle: '复制这段话，直接发给店家',
                ),
              ),
              const SizedBox(width: 8),
              _RoundIconButton(
                tokens: tokens,
                icon: Icons.copy_rounded,
                tooltip: '复制话术',
                onTap: () => _copyScript(hairstyle),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppCard(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  hairstyle.barberScript,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.75,
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _openBarber(hairstyle),
                    icon: const Icon(Icons.record_voice_over_outlined, size: 18),
                    label: const Text('全屏展示给理发师'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(StyleTokens tokens, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tokens.outline),
      ),
      child: Text(
        text,
        style: TextStyle(color: tokens.textSecondary, fontSize: 11),
      ),
    );
  }
}

/// 详情页收藏按钮：独立订阅收藏态，点按只重建这个按钮而不是整页。
class _DetailFavoriteButton extends StatelessWidget {
  const _DetailFavoriteButton({required this.hairstyle});

  final Hairstyle hairstyle;

  @override
  Widget build(BuildContext context) {
    final bool favorite = context.select<AppState, bool>(
      (AppState state) => state.isFavorite(hairstyle.id),
    );
    final AppState state = context.readAppState;
    return IconButton(
      tooltip: favorite ? '取消收藏' : '收藏',
      onPressed: () => toggleFavoriteWithConfirm(context, state, hairstyle),
      icon: Icon(favorite ? Icons.favorite : Icons.favorite_border),
    );
  }
}

class _DetailHero extends StatelessWidget {
  const _DetailHero({
    required this.hairstyle,
    required this.tokens,
    required this.onTap,
  });

  final Hairstyle hairstyle;
  final StyleTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${hairstyle.name}，点击查看大图',
      child: Container(
        height: 232,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(tokens.radiusLg),
          boxShadow: tokens.shadow,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            RepaintBoundary(child: HairThumb(hairstyle: hairstyle, radius: 0)),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    Color(0x61000000),
                    Color(0x00000000),
                    Color(0xD1000000),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: <double>[0, .42, 1],
                ),
              ),
            ),
            Positioned(
              top: 11,
              left: 11,
              child: Wrap(
                spacing: 6,
                children: <Widget>[
                  _glassPill('难度 ${hairstyle.difficulty}/5'),
                  _glassPill('${hairstyle.minutes} 分钟'),
                ],
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(.34),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white24),
                ),
                child: Row(
                  children: const <Widget>[
                    Icon(Icons.fullscreen_rounded, size: 13, color: Colors.white),
                    SizedBox(width: 3),
                    Text(
                      '大图',
                      style: TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 15,
              right: 15,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    hairstyle.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -.6,
                      shadows: <Shadow>[
                        Shadow(color: Colors.black54, blurRadius: 10),
                      ],
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${hairstyle.gender} · ${hairstyle.lengths.take(2).join(' / ')} · ${hairstyle.occasions.take(2).join(' / ')}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xD1FFFFFF),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            // 覆盖在最上层的点击层：让水波纹可见，同时保留整卡可点。
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(tokens.radiusLg),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _glassPill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(.32),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ImmersiveFlowCard extends StatelessWidget {
  const _ImmersiveFlowCard({
    required this.guide,
    required this.tokens,
    required this.onTap,
  });

  final CraftGuide guide;
  final StyleTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final List<CraftStep> steps = guide.steps;
    final List<CraftPhase> phases = <CraftPhase>[];
    for (final CraftStep step in steps) {
      if (!phases.contains(step.phase)) phases.add(step.phase);
    }
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(tokens.radiusLg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 13),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: <Color>[Color(0xFF0A1427), Color(0xFF182545)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(tokens.radiusLg),
            border: Border.all(color: Colors.white12),
            boxShadow: tokens.shadow,
          ),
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
                      color: Colors.white.withOpacity(.08),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white24),
                    ),
                    child: const Icon(
                      Icons.view_carousel_outlined,
                      size: 18,
                      color: Color(0xFF8FB8FF),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          '沉浸式制作流程图',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            letterSpacing: .2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '全屏分步阅读 · ${steps.length} 步 · ${guide.durationLabel} · 左右滑动切换',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xB8FFFFFF),
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.1),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const <Widget>[
                        Text(
                          '进入',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (int i = 0; i < steps.length; i++)
                    Expanded(
                      child: Column(
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Container(
                                  height: 1.5,
                                  color: i == 0
                                      ? Colors.transparent
                                      : Colors.white.withOpacity(.22),
                                ),
                              ),
                              Container(
                                width: 23,
                                height: 23,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: craftFlowPhaseColor(steps[i].phase)
                                      .withOpacity(.24),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: craftFlowPhaseColor(steps[i].phase),
                                    width: 1.4,
                                  ),
                                ),
                                child: Text(
                                  '${i + 1}',
                                  style: TextStyle(
                                    color: craftFlowPhaseColor(steps[i].phase),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 1.5,
                                  color: i == steps.length - 1
                                      ? Colors.transparent
                                      : Colors.white.withOpacity(.22),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            craftPhaseLabel(steps[i].phase),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0x99FFFFFF),
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 11),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.06),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        children: phases
                            .map(
                              (CraftPhase phase) => Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      color: craftFlowPhaseColor(phase),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    craftPhaseLabel(phase),
                                    style: const TextStyle(
                                      color: Color(0xC7FFFFFF),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      '图例与步骤编号一一对应',
                      style: TextStyle(
                        color: Color(0x99FFFFFF),
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailActionBar extends StatelessWidget {
  const _DetailActionBar({
    required this.tokens,
    required this.onStart,
    required this.onBarber,
  });

  final StyleTokens tokens;
  final VoidCallback onStart;
  final VoidCallback onBarber;

  @override
  Widget build(BuildContext context) {
    return StickyActionBar(
      hint: '跟着分步流程做，每步都有通过标准',
      child: Row(
        children: <Widget>[
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onBarber,
              icon: const Icon(Icons.record_voice_over_outlined, size: 18),
              label: const Text('给理发师看'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              onPressed: onStart,
              icon: const Icon(Icons.play_arrow_rounded, size: 20),
              label: const Text('开始制作'),
            ),
          ),
        ],
      ),
    );
  }
}

class _BulletCard extends StatelessWidget {
  const _BulletCard({
    required this.tokens,
    required this.icon,
    required this.items,
  });

  final StyleTokens tokens;
  final IconData icon;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        children: <Widget>[
          for (int index = 0; index < items.length; index++) ...<Widget>[
            if (index != 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Divider(height: 1, color: tokens.outline),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(icon, size: 16, color: tokens.primary),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    items[index],
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.55,
                      color: tokens.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.tokens,
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  final StyleTokens tokens;
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final Widget button = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: tokens.card,
        shape: BoxShape.circle,
        border: Border.all(color: tokens.outline),
        boxShadow: tokens.shadow,
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Icon(icon, size: 18, color: tokens.primary),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

class _HeadFitNote extends StatelessWidget {
  const _HeadFitNote({required this.profile, required this.tokens});

  final HeadShapeProfile profile;
  final StyleTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: tokens.background,
        borderRadius: BorderRadius.circular(tokens.radiusXs),
        border: Border.all(color: tokens.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.threed_rotation, size: 13, color: tokens.textSecondary),
              const SizedBox(width: 5),
              Text(
                '针对你的${profile.name}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: tokens.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ...profile.solutions.take(2).map(
                (String line) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '· ',
                        style: TextStyle(fontSize: 11, color: tokens.textSecondary),
                      ),
                      Expanded(
                        child: Text(
                          line,
                          style: TextStyle(
                            fontSize: 10.5,
                            height: 1.5,
                            color: tokens.textPrimary,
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
}

class _FitBanner extends StatelessWidget {
  const _FitBanner({
    required this.hairstyle,
    required this.score,
    required this.reasons,
    required this.warnings,
    required this.tokens,
    required this.onTap,
  });

  final Hairstyle hairstyle;
  final int score;
  final List<String> reasons;
  final List<String> warnings;
  final StyleTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = score >= 88
        ? tokens.success
        : score >= 74
            ? tokens.primary
            : tokens.warning;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(13, 12, 10, 12),
      radius: tokens.radius,
      tint: Color.alphaBlend(
        color.withOpacity(tokens.isDark ? .14 : .06),
        tokens.card,
      ),
      border: false,
      elevated: false,
      child: Row(
        children: <Widget>[
          FitRing(score: score, size: 56, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '和你档案的匹配度',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  reasons.take(2).join('；'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.45,
                    color: tokens.textSecondary,
                  ),
                ),
                if (warnings.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 5),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(Icons.info_outline, size: 12, color: tokens.warning),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          warnings.first,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: tokens.warning,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: color.withOpacity(.75),
          ),
        ],
      ),
    );
  }
}

class TutorialScreen extends StatelessWidget {
  const TutorialScreen({super.key, required this.hairstyleId});

  final String hairstyleId;

  @override
  Widget build(BuildContext context) =>
      CraftFlowScreen(hairstyleId: hairstyleId);
}

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key, required this.hairstyleId});

  final String hairstyleId;

  @override
  Widget build(BuildContext context) {
    final Hairstyle? hairstyle = context.select<AppState, Hairstyle?>(
      (AppState state) => state.hairstyleById(hairstyleId),
    );
    if (hairstyle == null) {
      return const AppScaffold(
          title: '工具清单', body: Center(child: Text('未找到发型')));
    }
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final CraftGuide guide = guideForHairstyle(hairstyle);
    final Map<String, List<int>> toolSteps = <String, List<int>>{};
    for (int index = 0; index < guide.steps.length; index++) {
      for (final String tool in guide.steps[index].tools) {
        toolSteps.putIfAbsent(tool, () => <int>[]).add(index + 1);
      }
    }
    return AppScaffold(
      title: '开工检查',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(
            hairstyle.name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            '${guide.title} · ${guide.steps.length} 步 · ${guide.durationLabel}',
            style: TextStyle(color: tokens.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: '先确认头发条件'),
          const SizedBox(height: 8),
          ...guide.prerequisites.map(
            (String item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(Icons.check_box_outlined,
                        size: 18, color: tokens.primary),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(item, style: const TextStyle(height: 1.5))),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: '本流程会用到的工具'),
          const SizedBox(height: 16),
          ...toolSteps.entries.map(
            (MapEntry<String, List<int>> entry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading:
                      Icon(Icons.check_circle_outline, color: tokens.primary),
                  title: Text(entry.key),
                  subtitle: Text(
                    '用于第 ${entry.value.join('、')} 步；提前放在伸手可及的位置。',
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF9C5A20)
                  .withOpacity(tokens.isDark ? .14 : .08),
              borderRadius: BorderRadius.circular(tokens.radius),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(Icons.warning_amber_outlined,
                    size: 18, color: Color(0xFF9C5A20)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    guide.caution,
                    style: const TextStyle(fontSize: 12, height: 1.55),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CraftFlowScreen(hairstyleId: hairstyle.id),
              ),
            ),
            child: const Text('检查齐全，开始制作'),
          ),
        ],
      ),
    );
  }
}

class BarberScreen extends StatefulWidget {
  const BarberScreen({super.key, required this.hairstyleId});

  final String hairstyleId;

  @override
  State<BarberScreen> createState() => _BarberScreenState();
}

class _BarberScreenState extends State<BarberScreen> {
  late final PageController _controller = PageController();
  late final List<Hairstyle> _styles;
  int _index = 0;
  bool _showInfo = true;
  double _dim = 0;

  @override
  void initState() {
    super.initState();
    final AppState state = context.readAppState;
    final Hairstyle? current = state.hairstyleById(widget.hairstyleId);
    if (current == null) {
      _styles = state.hairstyles;
    } else {
      final List<Hairstyle> similar = state.hairstyles
          .where(
            (Hairstyle item) =>
                item.id != current.id && item.gender == current.gender,
          )
          .toList();
      _styles = <Hairstyle>[current, ...similar];
    }
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    _controller.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  List<String> _requirements(String script) {
    return script
        .split(RegExp(r'[，。；,]'))
        .map((String item) => item.trim())
        .where((String item) => item.isNotEmpty)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    if (_styles.isEmpty) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body:
            Center(child: Text('未找到发型', style: TextStyle(color: Colors.white))),
      );
    }
    final Hairstyle current = _styles[_index];
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: <Widget>[
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _showInfo = !_showInfo),
            child: PageView.builder(
              controller: _controller,
              itemCount: _styles.length,
              onPageChanged: (int index) => setState(() => _index = index),
              itemBuilder: (BuildContext context, int index) {
                final Hairstyle item = _styles[index];
                return Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: item.colors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: SafeArea(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              item.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              item.subtitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withOpacity(.82),
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: item.tags
                                  .map(
                                    (String tag) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(.18),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        tag,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          IgnorePointer(
            child: Container(color: Colors.black.withOpacity(_dim)),
          ),
          AnimatedOpacity(
            opacity: _showInfo ? 1 : 0,
            duration: AppMotion.of(context, AppMotion.fast),
            child: IgnorePointer(
              ignoring: !_showInfo,
              child: Column(
                children: <Widget>[
                  SafeArea(
                    child: Row(
                      children: <Widget>[
                        IconButton(
                          tooltip: '关闭',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close, color: Colors.white),
                        ),
                        Expanded(
                          child: Text(
                            '给理发师看 · ${_index + 1}/${_styles.length}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * .58,
                    ),
                    margin: const EdgeInsets.all(12),
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(.62),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  current.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              Text(
                                '${current.permDye} · 难度 ${difficultyLabel(current.difficulty)}',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(.7),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            '关键要求',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ..._requirements(current.barberScript).map(
                            (String item) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const Padding(
                                    padding: EdgeInsets.only(top: 2),
                                    child: Icon(
                                      Icons.check,
                                      size: 14,
                                      color: Color(0xE6FFFFFF),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      item,
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(.9),
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.brightness_6,
                                size: 18,
                                color: Color(0xE6FFFFFF),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '画面亮度',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(.8),
                                  fontSize: 12,
                                ),
                              ),
                              Expanded(
                                child: SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    activeTrackColor: tokens.accent,
                                    thumbColor: tokens.accent,
                                    inactiveTrackColor: Colors.white24,
                                  ),
                                  child: Slider(
                                    value: _dim,
                                    min: 0,
                                    max: .6,
                                    onChanged: (double value) =>
                                        setState(() => _dim = value),
                                  ),
                                ),
                              ),
                              Text(
                                '${(100 - _dim * 100).round()}%',
                                style: const TextStyle(
                                  color: Color(0xE6FFFFFF),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '点击画面隐藏信息 · 左右滑动切换相似发型',
                            style: TextStyle(
                              color: Colors.white.withOpacity(.55),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!_showInfo)
            const Positioned(
              left: 0,
              right: 0,
              bottom: 18,
              child: IgnorePointer(
                child: Center(
                  child: Text(
                    '点击画面显示信息',
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

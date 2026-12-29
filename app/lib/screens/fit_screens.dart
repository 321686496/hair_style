import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../fit_guides.dart';
import '../models.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/fit_visuals.dart';
import 'core_screens.dart';
import 'diagnosis_screen.dart';

enum FitKind { face, head, texture }

class FitGuideScreen extends StatelessWidget {
  const FitGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    // 只订阅偏好：收藏/浏览/打卡等状态变化不会重建整个诊断页。
    final UserPreferences prefs = context.select<AppState, UserPreferences>(
      (AppState state) => state.preferences,
    );
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: tokens.background,
        appBar: AppBar(
          title: const Text('适配诊断'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DetailChecklistScreen(),
                ),
              ),
              child: const Text('细节清单'),
            ),
          ],
          bottom: TabBar(
            indicatorColor: tokens.primary,
            indicatorSize: TabBarIndicatorSize.label,
            labelColor: tokens.primary,
            unselectedLabelColor: tokens.textSecondary,
            labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
            tabs: const <Widget>[
              Tab(text: '脸型'),
              Tab(text: '头型'),
              Tab(text: '发质'),
            ],
          ),
        ),
        body: TabBarView(
          children: <Widget>[
            _FaceTab(current: prefs.faceShape),
            _HeadTab(current: prefs.headShape),
            _TextureTab(current: prefs.hairTexture),
          ],
        ),
      ),
    );
  }
}

/// 诊断入口：用相机识别代替让用户对照选项挑选。
class _PhotoDiagnosisBanner extends StatelessWidget {
  const _PhotoDiagnosisBanner({required this.focus, required this.onDone});

  final FitKind focus;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final UserPreferences prefs = context.select<AppState, UserPreferences>(
      (AppState state) => state.preferences,
    );
    final bool hasFace = prefs.faceShape != '不限' && prefs.faceShape != '不确定';
    final bool hasHead = prefs.headShape != '不限' && prefs.headShape != '不确定';
    final bool hasTexture =
        prefs.hairTexture != '不限' && prefs.hairTexture != '不确定';
    final String focusText = focus == FitKind.face
        ? '正脸识别脸型 + 发质'
        : focus == FitKind.head
            ? '侧面 + 后脑识别头型'
            : '正脸发丝纹理识别发质';
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tokens.radius),
        gradient: LinearGradient(
          colors: <Color>[
            tokens.primary,
            Color.lerp(tokens.primary, tokens.accent, .48)!,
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
              const Icon(Icons.photo_camera_front_rounded,
                  size: 18, color: Colors.white),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  '拍 3 张照片，自动识别你的型',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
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
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const <Widget>[
                    Icon(Icons.cloud_off_rounded, size: 11, color: Colors.white),
                    SizedBox(width: 3),
                    Text(
                      '本机离线',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '不用自己对照选项去选：按引导拍$focusText，像素分析全部在手机内完成，不上传、不联网。',
            style: const TextStyle(
              color: Color(0xE6FFFFFF),
              fontSize: 11.5,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              _bannerChip('脸型', hasFace ? prefs.faceShape : '待识别'),
              _bannerChip('头型', hasHead ? prefs.headShape : '待识别'),
              _bannerChip('发质', hasTexture ? prefs.hairTexture : '待识别'),
            ],
          ),
          const SizedBox(height: 11),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: tokens.primary,
                minimumSize: const Size(0, 46),
              ),
              onPressed: onDone,
              icon: const Icon(Icons.camera_alt_rounded, size: 18),
              label: Text(hasFace && hasHead && hasTexture ? '重新拍照识别' : '开始拍照识别'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bannerChip(String label, String value) {
    final bool pending = value == '待识别';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(pending ? .10 : .18),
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
}

class _GuideIntro extends StatelessWidget {
  const _GuideIntro({
    required this.title,
    required this.body,
    required this.metric,
    required this.metricLabel,
  });

  final String title;
  final String body;
  final String metric;
  final String metricLabel;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tokens.radius),
        gradient: LinearGradient(
          colors: <Color>[
            tokens.primary,
            Color.lerp(tokens.primary, tokens.accent, .42)!,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: const TextStyle(
                    color: Color(0xE6FFFFFF),
                    fontSize: 11.5,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.14),
              borderRadius: BorderRadius.circular(tokens.radiusXs),
              border: Border.all(color: Colors.white24),
            ),
            child: Column(
              children: <Widget>[
                Text(
                  metric,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  metricLabel,
                  style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 9),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FaceTab extends StatelessWidget {
  const _FaceTab({required this.current});

  final String current;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: <Widget>[
        _PhotoDiagnosisBanner(
          focus: FitKind.face,
          onDone: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PhotoDiagnosisScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        const _GuideIntro(
          title: '先看脸型，再看发型',
          body: '脸型决定“哪里要收、哪里要补”。同样的短发，圆脸要拉高，长脸要留宽，剪法完全不同。',
          metric: '6',
          metricLabel: '种脸型',
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Text(
              '我的脸型：$current',
              style: TextStyle(
                color: tokens.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Text(
              '点开看适配与避雷',
              style: TextStyle(color: tokens.textSecondary, fontSize: 10.5),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: .92,
          ),
          itemCount: faceShapeProfiles.length,
          itemBuilder: (BuildContext context, int index) {
            final FaceShapeProfile item = faceShapeProfiles[index];
            final bool active = item.name == current;
            return _ProfileCard(
              active: active,
              title: item.name,
              tagline: item.tagline,
              visual: FaceShapeThumb(
                silhouette: item.silhouette,
                size: 52,
                active: active,
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => FitDetailScreen(kind: FitKind.face, id: item.id),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 18),
        AppCard(
          highlight: true,
          padding: const EdgeInsets.all(13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.straighten, size: 17, color: tokens.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '想确认自己的脸型？点上方「开始拍照识别」按引导拍一张正脸照，系统在本机自动算出脸型与发质，无需手动对照。',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.65,
                    color: tokens.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeadTab extends StatelessWidget {
  const _HeadTab({required this.current});

  final String current;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: <Widget>[
        _PhotoDiagnosisBanner(
          focus: FitKind.head,
          onDone: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PhotoDiagnosisScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        const _GuideIntro(
          title: '头型决定“后面怎么剪”',
          body: '脸型看正面，头型看侧面和后脑。扁头、尖头、宽头需要完全不同的体积分配，否则正面好看、侧面翻车。',
          metric: '6',
          metricLabel: '种头型',
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Text(
              '我的头型：$current',
              style: TextStyle(
                color: tokens.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Text(
              '看侧面轮廓示意',
              style: TextStyle(color: tokens.textSecondary, fontSize: 10.5),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: .86,
          ),
          itemCount: headShapeProfiles.length,
          itemBuilder: (BuildContext context, int index) {
            final HeadShapeProfile item = headShapeProfiles[index];
            final bool active = item.name == current;
            return _ProfileCard(
              active: active,
              title: item.name,
              tagline: item.tagline,
              visual: HeadShapeThumb(
                silhouette: item.silhouette,
                size: 58,
                active: active,
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => FitDetailScreen(kind: FitKind.head, id: item.id),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 18),
        AppCard(
          highlight: true,
          padding: const EdgeInsets.all(13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.threed_rotation, size: 17, color: tokens.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '想确认自己的头型？点上方「开始拍照识别」按引导拍侧面与后脑两张，系统在本机从轮廓弧度与对称度自动判断头型，无需手动选。',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.65,
                    color: tokens.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TextureTab extends StatelessWidget {
  const _TextureTab({required this.current});

  final String current;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: <Widget>[
        _PhotoDiagnosisBanner(
          focus: FitKind.texture,
          onDone: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PhotoDiagnosisScreen(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        const _GuideIntro(
          title: '发质决定“用什么、用多少”',
          body: '同一款发型，细软塌和粗硬多的做法相反：一个要撑根，一个要压服。先认清发质，再谈产品。',
          metric: '5',
          metricLabel: '种发质',
        ),
        const SizedBox(height: 14),
        ...textureProfiles.map((TextureProfile item) {
          final bool active = item.name == current;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              highlight: active,
              padding: const EdgeInsets.all(14),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      FitDetailScreen(kind: FitKind.texture, id: item.id),
                ),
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
                          color: tokens.primary.withOpacity(tokens.isDark ? .2 : .1),
                          borderRadius: BorderRadius.circular(tokens.radiusXs),
                        ),
                        child: Icon(
                          textureIcon(item.id),
                          size: 18,
                          color: tokens.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              item.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.tagline,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: tokens.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (active)
                        Icon(Icons.check_circle, size: 18, color: tokens.primary)
                      else
                        Icon(Icons.chevron_right,
                            size: 18, color: tokens.textSecondary),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: item.traits
                        .map(
                          (String trait) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: tokens.background,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              trait,
                              style: TextStyle(
                                fontSize: 11,
                                color: tokens.textSecondary,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.active,
    required this.title,
    required this.tagline,
    required this.visual,
    required this.onTap,
  });

  final bool active;
  final String title;
  final String tagline;
  final Widget visual;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return AppCard(
      onTap: onTap,
      highlight: active,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Center(child: visual),
          ),
          const SizedBox(height: 4),
          Row(
            children: <Widget>[
              Text(
                title,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
              ),
              if (active) ...<Widget>[
                const SizedBox(width: 4),
                Icon(Icons.check_circle, size: 13, color: tokens.primary),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            tagline,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              height: 1.4,
              color: tokens.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class FitDetailScreen extends StatelessWidget {
  const FitDetailScreen({super.key, required this.kind, required this.id});

  final FitKind kind;
  final String id;

  Future<void> _apply(BuildContext context, UserPreferences next) async {
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final AppState state = context.readAppState;
    await state.updatePreferences(next);
    navigator.pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('已更新适配档案')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    // 只订阅偏好（适配分与推荐结果都由它派生），其余状态变化不重建本页。
    final UserPreferences prefs = context.select<AppState, UserPreferences>(
      (AppState state) => state.preferences,
    );
    final AppState state = context.readAppState;
    FaceShapeProfile? face;
    HeadShapeProfile? head;
    TextureProfile? texture;
    if (kind == FitKind.face) {
      face = faceShapeProfiles.firstWhere((FaceShapeProfile item) => item.id == id);
    } else if (kind == FitKind.head) {
      head = headShapeProfiles.firstWhere((HeadShapeProfile item) => item.id == id);
    } else {
      texture = textureProfiles.firstWhere((TextureProfile item) => item.id == id);
    }

    final String name = face?.name ?? head?.name ?? texture!.name;
    final String tagline = face?.tagline ?? head?.tagline ?? texture!.tagline;
    final bool active = (kind == FitKind.face && prefs.faceShape == name) ||
        (kind == FitKind.head && prefs.headShape == name) ||
        (kind == FitKind.texture && prefs.hairTexture == name);

    final List<Hairstyle> matches = kind == FitKind.face
        ? state.shapesForFace(name, limit: 6)
        : kind == FitKind.head
            ? state.shapesForHead(name, limit: 6)
            : state.shapesForTexture(name, limit: 6);

    final Widget visual = kind == FitKind.face
        ? FaceShapeThumb(silhouette: face!.silhouette, size: 92, active: true)
        : kind == FitKind.head
            ? HeadShapeThumb(silhouette: head!.silhouette, size: 96, active: true)
            : Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tokens.primary.withOpacity(tokens.isDark ? .2 : .1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  textureIcon(texture!.id),
                  size: 30,
                  color: tokens.primary,
                ),
              );

    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(tokens.radius),
              gradient: LinearGradient(
                colors: <Color>[
                  tokens.primary,
                  Color.lerp(tokens.primary, tokens.accent, .42)!,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        tagline,
                        style: const TextStyle(
                          color: Color(0xE6FFFFFF),
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.14),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Text(
                          active ? '已设为我的档案' : '点下方按钮应用',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                visual,
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (face != null) ...<Widget>[
            _Section(
              title: '特征判断',
              body: face.traits,
              icon: Icons.visibility_outlined,
            ),
            const SizedBox(height: 10),
            AppCard(
              highlight: true,
              padding: const EdgeInsets.all(13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(Icons.flag_outlined, size: 16, color: tokens.primary),
                      const SizedBox(width: 6),
                      Text(
                        '造型目标',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: tokens.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(face.goal, style: const TextStyle(fontSize: 12.5, height: 1.65)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _PointList(
              title: '适合这样做',
              icon: Icons.check_circle_outline,
              color: tokens.success,
              points: face.works,
            ),
            const SizedBox(height: 10),
            _PointList(
              title: '尽量避开',
              icon: Icons.block,
              color: tokens.warning,
              points: face.avoid,
            ),
            const SizedBox(height: 10),
            _KeywordBlock(keywords: face.keywords),
            const SizedBox(height: 10),
            _ScriptBlock(script: face.barberScript),
          ],
          if (head != null) ...<Widget>[
            _Section(
              title: '特征判断',
              body: head.traits,
              icon: Icons.threed_rotation,
            ),
            const SizedBox(height: 10),
            _PointList(
              title: '剪法与打理对策',
              icon: Icons.build_outlined,
              color: tokens.primary,
              points: head.solutions,
            ),
            const SizedBox(height: 10),
            _PointList(
              title: '尽量避开',
              icon: Icons.block,
              color: tokens.warning,
              points: head.avoid,
            ),
            const SizedBox(height: 10),
            _ScriptBlock(script: head.barberScript),
          ],
          if (texture != null) ...<Widget>[
            _Section(
              title: '特征判断',
              body: texture.traits,
              icon: Icons.waves,
            ),
            const SizedBox(height: 10),
            _PointList(
              title: '洗护与打理',
              icon: Icons.spa_outlined,
              color: tokens.success,
              points: texture.care,
            ),
            const SizedBox(height: 10),
            _PointList(
              title: '尽量避开',
              icon: Icons.block,
              color: tokens.warning,
              points: texture.avoid,
            ),
          ],
          const SizedBox(height: 20),
          SectionHeader(
            title: '适配这款的 $name 发型',
            eyebrow: 'MATCHED',
            subtitle: '按适配分排序，可直接进入制作流程',
          ),
          const SizedBox(height: 10),
          ...matches.map(
            (Hairstyle item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => HairstyleDetailScreen(hairstyleId: item.id),
                  ),
                ),
                padding: const EdgeInsets.all(11),
                child: Row(
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: SizedBox(
                        width: 56,
                        height: 62,
                        child: Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: item.colors,
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                            ),
                            Image.asset(
                              tutorialStepAsset(item.id, 5),
                              fit: BoxFit.cover,
                              cacheWidth: 240,
                              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      ),
                    ),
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
                            item.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: tokens.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 5,
                            children: item.headShapes
                                .take(3)
                                .map(
                                  (String shape) => Text(
                                    shape,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: tokens.textSecondary,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                    FitScoreBadge(score: state.fitScore(item), compact: true),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: FilledButton(
            onPressed: active
                ? null
                : () {
                    if (kind == FitKind.face) {
                      _apply(context, prefs.copyWith(faceShape: name));
                    } else if (kind == FitKind.head) {
                      _apply(context, prefs.copyWith(headShape: name));
                    } else {
                      _apply(context, prefs.copyWith(hairTexture: name));
                    }
                  },
            child: Text(active ? '已在你的档案中' : '设为我的$name'),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body, required this.icon});

  final String title;
  final List<String> body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 16, color: tokens.textSecondary),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...body.map(
            (String line) => Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    margin: const EdgeInsets.only(top: 7),
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: tokens.textSecondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      line,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.6,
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
}

class _PointList extends StatelessWidget {
  const _PointList({
    required this.title,
    required this.icon,
    required this.color,
    required this.points,
  });

  final String title;
  final IconData icon;
  final Color color;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...points.map(
            (String line) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(icon, size: 13, color: color.withOpacity(.8)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      line,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.6,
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

class _KeywordBlock extends StatelessWidget {
  const _KeywordBlock({required this.keywords});

  final List<String> keywords;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            '搜索关键词',
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: keywords
                .map(
                  (String keyword) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.background,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: tokens.outline),
                    ),
                    child: Text(
                      keyword,
                      style: TextStyle(
                        fontSize: 11,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _ScriptBlock extends StatelessWidget {
  const _ScriptBlock({required this.script});

  final String script;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.softFill,
        borderRadius: BorderRadius.circular(tokens.radiusSm),
        border: Border.all(color: tokens.primary.withOpacity(.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.content_cut, size: 15, color: tokens.primary),
              const SizedBox(width: 6),
              Text(
                '和理发师这样说',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: tokens.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            script,
            style: const TextStyle(fontSize: 12.5, height: 1.7),
          ),
        ],
      ),
    );
  }
}

class DetailChecklistScreen extends StatefulWidget {
  const DetailChecklistScreen({super.key});

  @override
  State<DetailChecklistScreen> createState() => _DetailChecklistScreenState();
}

class _DetailChecklistScreenState extends State<DetailChecklistScreen> {
  final Set<String> _checked = <String>{};

  int get _total => detailStages.fold<int>(
        0,
        (int total, DetailStage stage) => total + stage.points.length,
      );

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final int checked = _checked.length;
    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        title: const Text('造型细节清单'),
        actions: <Widget>[
          TextButton(
            onPressed: () => setState(_checked.clear),
            child: const Text('重置'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(tokens.radius),
              gradient: LinearGradient(
                colors: <Color>[
                  tokens.primary,
                  Color.lerp(tokens.primary, tokens.accent, .4)!,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  '决定成品干不干净的 35 个细节',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  '和具体发型无关，但每一条都会直接影响最后的效果。建议第一次按顺序走一遍。',
                  style: TextStyle(
                    color: Color(0xE6FFFFFF),
                    fontSize: 11.5,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: _total == 0 ? 0 : checked / _total,
                    minHeight: 5,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '已确认 $checked / $_total',
                  style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 10.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...detailStages.map((DetailStage stage) {
            final int stageChecked = stage.points
                .asMap()
                .entries
                .where((MapEntry<int, DetailPoint> entry) =>
                    _checked.contains('${stage.id}-${entry.key}'))
                .length;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: const EdgeInsets.fromLTRB(14, 13, 14, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                stage.title,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                stage.subtitle,
                                style: TextStyle(
                                  color: tokens.textSecondary,
                                  fontSize: 10.5,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '$stageChecked/${stage.points.length}',
                          style: TextStyle(
                            color: tokens.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ...stage.points.asMap().entries.map(
                          (MapEntry<int, DetailPoint> entry) {
                            final String key = '${stage.id}-${entry.key}';
                            final bool done = _checked.contains(key);
                            return InkWell(
                              onTap: () => setState(() {
                                if (done) {
                                  _checked.remove(key);
                                } else {
                                  _checked.add(key);
                                }
                              }),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Icon(
                                      done
                                          ? Icons.check_circle
                                          : Icons.radio_button_unchecked,
                                      size: 17,
                                      color: done
                                          ? tokens.primary
                                          : tokens.textSecondary
                                              .withOpacity(.6),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            entry.value.title,
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              height: 1.5,
                                              fontWeight: FontWeight.w700,
                                              color: done
                                                  ? tokens.textSecondary
                                                  : tokens.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            entry.value.why,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              height: 1.55,
                                              color: tokens.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '判断：${entry.value.check}',
                                            style: TextStyle(
                                              fontSize: 11,
                                              height: 1.5,
                                              color: tokens.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}

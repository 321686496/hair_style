import 'dart:io';

import 'package:flutter/material.dart';

import '../craft_guides.dart';
import '../fit_guides.dart';
import '../models.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'core_screens.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialFilter = const StyleFilter()});

  final StyleFilter initialFilter;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  late StyleFilter _filter = widget.initialFilter;
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openFilter() async {
    final StyleFilter? result = await Navigator.of(context).push<StyleFilter>(
      MaterialPageRoute<StyleFilter>(
        builder: (_) => FilterScreen(initialFilter: _filter),
      ),
    );
    if (result != null) {
      setState(() => _filter = result);
    }
  }

  void _applyKeyword(String keyword) {
    _controller.text = keyword;
    setState(() => _query = keyword);
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watchAppState;
    final StyleTokens tokens = tokensFor(state.style);
    final List<Hairstyle> results =
        state.searchFiltered(filter: _filter, query: _query);
    final List<String> suggestions = state.styleTags.take(10).toList();
    return AppScaffold(
      title: '搜索',
      actions: <Widget>[
        TextButton.icon(
          onPressed: _openFilter,
          icon: const Icon(Icons.tune, size: 16),
          label: Text(_filter.isActive ? '筛选 ${_filter.activeCount}' : '筛选'),
        ),
      ],
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: (String value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: '搜发型、脸型、头型或场景',
                prefixIcon: Icon(Icons.search, size: 19, color: tokens.textSecondary),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
          if (_query.trim().isEmpty) ...<Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
              child: Row(
                children: <Widget>[
                  Icon(Icons.local_fire_department_outlined,
                      size: 15, color: tokens.textSecondary),
                  const SizedBox(width: 5),
                  Text(
                    '大家都在找',
                    style: TextStyle(color: tokens.textSecondary, fontSize: 11.5),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: suggestions
                    .map(
                      (String keyword) => SoftChip(
                        label: keyword,
                        icon: Icons.search,
                        dense: true,
                        onTap: () => _applyKeyword(keyword),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: <Widget>[
                Text(
                  '${results.length} 个结果',
                  style: TextStyle(
                    color: tokens.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                if (_filter.isActive)
                  Text(
                    '已应用 ${_filter.activeCount} 个筛选',
                    style: TextStyle(color: tokens.textSecondary, fontSize: 11),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: results.isEmpty
                ? EmptyState(
                    icon: Icons.search_off,
                    title: '没有找到匹配发型',
                    description: '试试减少筛选条件，或换一个更短的关键词。',
                    actionLabel: '清除筛选',
                    onAction: () => setState(() {
                      _filter = const StyleFilter();
                      _controller.clear();
                      _query = '';
                    }),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: results.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (BuildContext context, int index) {
                      final Hairstyle hairstyle = results[index];
                      return _SearchResultTile(
                        hairstyle: hairstyle,
                        score: state.fitScore(hairstyle),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                HairstyleDetailScreen(hairstyleId: hairstyle.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  const _SearchResultTile({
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
    final CraftGuide guide = guideForHairstyle(hairstyle);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(10),
      radius: tokens.radiusSm,
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 76,
              height: 82,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: hairstyle.colors,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  Image.asset(
                    tutorialStepAsset(hairstyle.id, 5),
                    fit: BoxFit.cover,
                    cacheWidth: 320,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ],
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
                    Expanded(
                      child: Text(
                        hairstyle.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    FitScoreBadge(score: score, compact: true),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  hairstyle.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: tokens.textSecondary, fontSize: 11.5),
                ),
                const SizedBox(height: 6),
                Text(
                  '${guide.steps.length} 步 · ${guide.durationLabel} · ${hairstyle.permDye}',
                  style: TextStyle(color: tokens.textSecondary, fontSize: 10.5),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, size: 18, color: tokens.textSecondary),
        ],
      ),
    );
  }
}

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key, this.initialFilter = const StyleFilter()});

  final StyleFilter initialFilter;

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  late StyleFilter _filter = widget.initialFilter;

  static const List<String> _genders = <String>['全部', '男', '女', '通用'];
  static const List<String> _lengths = <String>['超短发', '短发', '中发', '中长发', '长发'];
  static const List<String> _occasions = <String>[
    '通勤',
    '校园',
    '约会',
    '拍照',
    '运动',
    '旅行',
    '正式场合',
  ];
  static const List<String> _permDyes = <String>['全部', '不烫染', '需烫', '需染', '烫染'];
  static const List<String> _difficulties = <String>['全部', '低', '中', '高'];

  List<String> _toggle(List<String> current, String value) {
    final List<String> next = List<String>.from(current);
    if (next.contains(value)) {
      next.remove(value);
    } else {
      next.add(value);
    }
    return next;
  }

  Widget _section(String title, String hint, Widget content) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 2),
          Text(
            hint,
            style: TextStyle(color: tokens.textSecondary, fontSize: 11),
          ),
          const SizedBox(height: 9),
          content,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watchAppState;
    final StyleTokens tokens = tokensFor(state.style);
    final List<String> faceOptions = faceShapeNames
        .where((String item) => item != '不确定')
        .toList();
    final List<String> headOptions = headShapeNames
        .where((String item) => item != '不确定')
        .toList();
    final List<String> textureOptions = textureNames
        .where((String item) => item != '不确定')
        .toList();
    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        title: const Text('筛选'),
        actions: <Widget>[
          TextButton(
            onPressed: () => setState(() => _filter = const StyleFilter()),
            child: const Text('重置'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
        children: <Widget>[
          _section(
            '性别',
            '只看你需要的方向',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _genders
                  .map(
                    (String item) => SoftChip(
                      label: item,
                      selected: _filter.gender == item,
                      onTap: () =>
                          setState(() => _filter = _filter.copyWith(gender: item)),
                    ),
                  )
                  .toList(),
            ),
          ),
          _section(
            '脸型',
            '决定刘海走向与两侧留量',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: faceOptions
                  .map(
                    (String item) => SoftChip(
                      label: item,
                      selected: _filter.faceShapes.contains(item),
                      onTap: () => setState(
                        () => _filter = _filter.copyWith(
                          faceShapes: _toggle(_filter.faceShapes, item),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          _section(
            '头型',
            '决定后区体积与顶部高度',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: headOptions
                  .map(
                    (String item) => SoftChip(
                      label: item,
                      selected: _filter.headShapes.contains(item),
                      onTap: () => setState(
                        () => _filter = _filter.copyWith(
                          headShapes: _toggle(_filter.headShapes, item),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          _section(
            '发质',
            '细软塌与粗硬多的处理方式完全不同',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: textureOptions
                  .map(
                    (String item) => SoftChip(
                      label: item,
                      selected: _filter.textures.contains(item),
                      onTap: () => setState(
                        () => _filter = _filter.copyWith(
                          textures: _toggle(_filter.textures, item),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          _section(
            '发长',
            '可多选，结果取交集',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _lengths
                  .map(
                    (String item) => SoftChip(
                      label: item,
                      selected: _filter.lengths.contains(item),
                      onTap: () => setState(
                        () => _filter = _filter.copyWith(
                          lengths: _toggle(_filter.lengths, item),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          _section(
            '风格',
            '按你喜欢的标签挑',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: state.styleTags
                  .map(
                    (String item) => SoftChip(
                      label: item,
                      selected: _filter.tags.contains(item),
                      onTap: () => setState(
                        () => _filter = _filter.copyWith(
                          tags: _toggle(_filter.tags, item),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          _section(
            '场景',
            '通勤、约会或正式场合',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _occasions
                  .map(
                    (String item) => SoftChip(
                      label: item,
                      selected: _filter.occasions.contains(item),
                      onTap: () => setState(
                        () => _filter = _filter.copyWith(
                          occasions: _toggle(_filter.occasions, item),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Row(
            children: <Widget>[
              Expanded(
                child: _section(
                  '烫染',
                  '不想烫染就选不烫染',
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _permDyes
                        .map(
                          (String item) => SoftChip(
                            label: item,
                            selected: _filter.permDye == item,
                            dense: true,
                            onTap: () => setState(
                              () => _filter = _filter.copyWith(permDye: item),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ],
          ),
          _section(
            '打理难度',
            '低难度更适合每天自己动手',
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _difficulties
                  .map(
                    (String item) => SoftChip(
                      label: item,
                      selected: _filter.difficultyBand == item,
                      dense: true,
                      onTap: () => setState(
                        () => _filter = _filter.copyWith(difficultyBand: item),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: StickyActionBar(
        hint: '筛选会实时统计结果数量',
        child: Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed: () =>
                    setState(() => _filter = const StyleFilter()),
                child: const Text('清空条件'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(_filter),
                child: Text(
                  _filter.isActive
                      ? '查看 ${state.searchFiltered(filter: _filter).length} 款'
                      : '查看全部',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RecentViewsScreen extends StatelessWidget {
  const RecentViewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watchAppState;
    final StyleTokens tokens = tokensFor(state.style);
    final List<Hairstyle> recent = state.recentHairstyles;
    return AppScaffold(
      title: '最近浏览',
      body: recent.isEmpty
          ? EmptyState(
              icon: Icons.history,
              title: '还没有浏览记录',
              description: '看过的发型会自动记在这里，方便下次直接找到。',
              actionLabel: '去发型库看看',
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
                        '共 ${recent.length} 款',
                        style: TextStyle(
                          color: tokens.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '按浏览时间倒序',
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
                    itemCount: recent.length,
                    itemBuilder: (BuildContext context, int index) =>
                        HairstyleCard(
                      hairstyle: recent[index],
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => HairstyleDetailScreen(
                            hairstyleId: recent[index].id,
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

class ImageViewerScreen extends StatefulWidget {
  const ImageViewerScreen({
    super.key,
    this.hairstyleId,
    this.initialIndex = 0,
    this.imagePath,
  });

  final String? hairstyleId;
  final int initialIndex;
  final String? imagePath;

  @override
  State<ImageViewerScreen> createState() => _ImageViewerScreenState();
}

class _ImageViewerScreenState extends State<ImageViewerScreen> {
  late final PageController _controller =
      PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watchAppState;
    final Hairstyle? hairstyle = widget.hairstyleId == null
        ? null
        : state.hairstyleById(widget.hairstyleId!);
    final bool singleImage = widget.imagePath != null;
    final int count = singleImage ? 1 : 5;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: Row(
                children: <Widget>[
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                  Expanded(
                    child: Text(
                      hairstyle?.name ?? '打卡照片',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: count,
                onPageChanged: (int index) => setState(() => _index = index),
                itemBuilder: (BuildContext context, int index) {
                  if (singleImage) {
                    return InteractiveViewer(
                      maxScale: 4,
                      child: Center(
                        child: Image.file(
                          File(widget.imagePath!),
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Text(
                            '照片无法读取',
                            style: TextStyle(color: Colors.white54),
                          ),
                        ),
                      ),
                    );
                  }
                  final List<Color> colors =
                      hairstyle?.colors ?? const <Color>[Colors.black, Colors.grey];
                  return InteractiveViewer(
                    maxScale: 4,
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: colors,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                        ),
                        Image.asset(
                          tutorialStepAsset(hairstyle!.id, index + 1),
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            if (!singleImage)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: Column(
                  children: <Widget>[
                    Text(
                      '参考图 ${_index + 1}/$count',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List<Widget>.generate(
                        count,
                        (int i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: i == _index ? 18 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: i == _index ? Colors.white : Colors.white30,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (singleImage) const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
  late final List<String> _suggestions =
      context.readAppState.styleTags.take(10).toList(growable: false);
  String _query = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// 输入防抖：停止输入约 180ms 后再触发筛选，避免每个字符都重排列表。
  void _onQueryChanged(String value) {
    _debounce?.cancel();
    if (value.isEmpty) {
      setState(() => _query = value);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 180), () {
      if (mounted) setState(() => _query = value);
    });
  }

  Future<void> _openFilter() async {
    final StyleFilter? result = await showFilterSheet(
      context,
      initialFilter: _filter,
    );
    if (result != null && mounted) {
      setState(() => _filter = result);
    }
  }

  void _applyKeyword(String keyword) {
    _debounce?.cancel();
    _controller.text = keyword;
    setState(() => _query = keyword);
  }

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    context.select<AppState, String>((AppState s) => s.preferenceSignature);
    final AppState state = context.readAppState;
    final List<Hairstyle> results =
        state.searchFiltered(filter: _filter, query: _query);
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
              onChanged: _onQueryChanged,
              decoration: InputDecoration(
                hintText: '搜发型、脸型、头型或场景',
                prefixIcon: Icon(Icons.search, size: 19, color: tokens.textSecondary),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: '清空搜索',
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _debounce?.cancel();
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
                children: _suggestions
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
          HairThumb(
            hairstyle: hairstyle,
            width: 76,
            height: 82,
            radius: 8,
            monogram: false,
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

/// 打开筛选弹窗：底部浮起的圆角面板，带缩放回弹的 Pop 入场。
Future<StyleFilter?> showFilterSheet(
  BuildContext context, {
  StyleFilter initialFilter = const StyleFilter(),
}) {
  final bool reduceMotion = MediaQuery.of(context).disableAnimations;
  return showGeneralDialog<StyleFilter>(
    context: context,
    barrierDismissible: true,
    barrierLabel: '关闭筛选',
    barrierColor: Colors.black.withOpacity(.52),
    transitionDuration: reduceMotion ? Duration.zero : const Duration(milliseconds: 360),
    pageBuilder: (
      BuildContext dialogContext,
      Animation<double> _,
      Animation<double> __,
    ) {
      final StyleTokens tokens = tokensFor(dialogContext.watchStyle);
      final Size screen = MediaQuery.of(dialogContext).size;
      return Align(
        alignment: Alignment.bottomCenter,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: screen.height * .9,
                maxWidth: 640,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(tokens.radiusLg),
                child: Material(
                  color: tokens.surface,
                  child: _FilterPanel(
                    initialFilter: initialFilter,
                    inSheet: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> _,
      Widget child,
    ) {
      if (reduceMotion) return child;
      final Animation<double> fade = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOut,
      );
      final Animation<double> pop = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeInCubic,
      );
      final Animation<double> slide = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: fade,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, .07),
            end: Offset.zero,
          ).animate(slide),
          child: ScaleTransition(
            scale: Tween<double>(begin: .9, end: 1).animate(pop),
            alignment: Alignment.bottomCenter,
            child: child,
          ),
        ),
      );
    },
  );
}

class FilterScreen extends StatelessWidget {
  const FilterScreen({super.key, this.initialFilter = const StyleFilter()});

  final StyleFilter initialFilter;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(title: const Text('筛选')),
      body: _FilterPanel(initialFilter: initialFilter, inSheet: false),
    );
  }
}

class _FilterPanel extends StatefulWidget {
  const _FilterPanel({required this.initialFilter, required this.inSheet});

  final StyleFilter initialFilter;
  final bool inSheet;

  @override
  State<_FilterPanel> createState() => _FilterPanelState();
}

class _FilterPanelState extends State<_FilterPanel> {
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

  late final AppState _state;
  late final ValueNotifier<String> _gender;
  late final ValueNotifier<List<String>> _faceShapes;
  late final ValueNotifier<List<String>> _headShapes;
  late final ValueNotifier<List<String>> _textures;
  late final ValueNotifier<List<String>> _lengthsFilter;
  late final ValueNotifier<List<String>> _tags;
  late final ValueNotifier<List<String>> _occasionsFilter;
  late final ValueNotifier<String> _permDye;
  late final ValueNotifier<String> _difficulty;

  // 结果数量与“已选 N 项”只在字段真正变化时刷新。
  final ValueNotifier<int> _revision = ValueNotifier<int>(0);

  late final List<String> _faceOptions;
  late final List<String> _headOptions;
  late final List<String> _textureOptions;

  @override
  void initState() {
    super.initState();
    _state = context.readAppState;
    final StyleFilter initial = widget.initialFilter;
    _gender = ValueNotifier<String>(initial.gender);
    _faceShapes = ValueNotifier<List<String>>(initial.faceShapes);
    _headShapes = ValueNotifier<List<String>>(initial.headShapes);
    _textures = ValueNotifier<List<String>>(initial.textures);
    _lengthsFilter = ValueNotifier<List<String>>(initial.lengths);
    _tags = ValueNotifier<List<String>>(initial.tags);
    _occasionsFilter = ValueNotifier<List<String>>(initial.occasions);
    _permDye = ValueNotifier<String>(initial.permDye);
    _difficulty = ValueNotifier<String>(initial.difficultyBand);
    _faceOptions = faceShapeNames
        .where((String item) => item != '不确定')
        .toList(growable: false);
    _headOptions = headShapeNames
        .where((String item) => item != '不确定')
        .toList(growable: false);
    _textureOptions = textureNames
        .where((String item) => item != '不确定')
        .toList(growable: false);
  }

  @override
  void dispose() {
    _gender.dispose();
    _faceShapes.dispose();
    _headShapes.dispose();
    _textures.dispose();
    _lengthsFilter.dispose();
    _tags.dispose();
    _occasionsFilter.dispose();
    _permDye.dispose();
    _difficulty.dispose();
    _revision.dispose();
    super.dispose();
  }

  StyleFilter get _current => StyleFilter(
        gender: _gender.value,
        faceShapes: _faceShapes.value,
        headShapes: _headShapes.value,
        textures: _textures.value,
        lengths: _lengthsFilter.value,
        tags: _tags.value,
        occasions: _occasionsFilter.value,
        permDye: _permDye.value,
        difficultyBand: _difficulty.value,
        sort: widget.initialFilter.sort,
      );

  List<String> _toggled(List<String> current, String value) {
    final List<String> next = List<String>.from(current);
    if (next.contains(value)) {
      next.remove(value);
    } else {
      next.add(value);
    }
    return next;
  }

  void _reset() {
    _gender.value = '全部';
    _faceShapes.value = const <String>[];
    _headShapes.value = const <String>[];
    _textures.value = const <String>[];
    _lengthsFilter.value = const <String>[];
    _tags.value = const <String>[];
    _occasionsFilter.value = const <String>[];
    _permDye.value = '全部';
    _difficulty.value = '全部';
    _revision.value++;
  }

  Widget _singleSection({
    required String title,
    required String hint,
    required List<String> options,
    required ValueNotifier<String> selection,
    bool dense = false,
  }) {
    return _FilterSection(
      title: title,
      hint: hint,
      child: ValueListenableBuilder<String>(
        valueListenable: selection,
        builder: (BuildContext context, String selected, Widget? _) {
          return Wrap(
            spacing: 8,
            runSpacing: 2,
            children: options
                .map(
                  (String item) => SoftChip(
                    label: item,
                    dense: dense,
                    selected: selected == item,
                    onTap: () {
                      selection.value = item;
                      _revision.value++;
                    },
                  ),
                )
                .toList(growable: false),
          );
        },
      ),
    );
  }

  Widget _multiSection({
    required String title,
    required String hint,
    required List<String> options,
    required ValueNotifier<List<String>> selection,
  }) {
    return _FilterSection(
      title: title,
      hint: hint,
      child: ValueListenableBuilder<List<String>>(
        valueListenable: selection,
        builder: (BuildContext context, List<String> selected, Widget? _) {
          return Wrap(
            spacing: 8,
            runSpacing: 2,
            children: options
                .map(
                  (String item) => SoftChip(
                    label: item,
                    selected: selected.contains(item),
                    onTap: () {
                      selection.value = _toggled(selection.value, item);
                      _revision.value++;
                    },
                  ),
                )
                .toList(growable: false),
          );
        },
      ),
    );
  }

  Widget _footer(StyleTokens tokens, {required bool inSheet}) {
    final double horizontal = inSheet ? 14 : 16;
    return Container(
      padding: EdgeInsets.fromLTRB(horizontal, 9, horizontal, inSheet ? 10 : 12),
      decoration: BoxDecoration(
        color: inSheet ? tokens.surface : tokens.background,
        border: Border(
          top: BorderSide(color: tokens.outline.withOpacity(.8)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: <Widget>[
            OutlinedButton(
              onPressed: _reset,
              child: const Text('清空条件'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ValueListenableBuilder<int>(
                valueListenable: _revision,
                builder: (BuildContext context, int _, Widget? __) {
                  final StyleFilter current = _current;
                  final int count = _state.searchFiltered(filter: current).length;
                  return FilledButton(
                    onPressed: () => Navigator.of(context).pop(current),
                    child: Text(
                      current.isActive ? '查看 $count 款' : '查看全部 $count 款',
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final List<Widget> sections = <Widget>[
      _singleSection(
        title: '性别',
        hint: '只看你需要的方向',
        options: _genders,
        selection: _gender,
      ),
      _multiSection(
        title: '脸型',
        hint: '决定刘海走向与两侧留量',
        options: _faceOptions,
        selection: _faceShapes,
      ),
      _multiSection(
        title: '头型',
        hint: '决定后区体积与顶部高度',
        options: _headOptions,
        selection: _headShapes,
      ),
      _multiSection(
        title: '发质',
        hint: '细软塌与粗硬多的处理方式完全不同',
        options: _textureOptions,
        selection: _textures,
      ),
      _multiSection(
        title: '发长',
        hint: '可多选，结果取交集',
        options: _lengths,
        selection: _lengthsFilter,
      ),
      _multiSection(
        title: '风格',
        hint: '按你喜欢的标签挑',
        options: _state.styleTags,
        selection: _tags,
      ),
      _multiSection(
        title: '场景',
        hint: '通勤、约会或正式场合',
        options: _occasions,
        selection: _occasionsFilter,
      ),
      _singleSection(
        title: '烫染',
        hint: '不想烫染就选不烫染',
        options: _permDyes,
        selection: _permDye,
        dense: true,
      ),
      _singleSection(
        title: '打理难度',
        hint: '低难度更适合每天自己动手',
        options: _difficulties,
        selection: _difficulty,
        dense: true,
      ),
    ];

    final Widget list = ListView(
      padding: EdgeInsets.fromLTRB(
        widget.inSheet ? 14 : 16,
        widget.inSheet ? 6 : 8,
        widget.inSheet ? 14 : 16,
        6,
      ),
      children: sections,
    );

    if (!widget.inSheet) {
      return Column(
        children: <Widget>[
          Expanded(child: list),
          _footer(tokens, inSheet: false),
        ],
      );
    }

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 9, 6, 0),
          child: Column(
            children: <Widget>[
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: tokens.outline,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: <Widget>[
                  const Text(
                    '筛选',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -.4,
                    ),
                  ),
                  const SizedBox(width: 9),
                  ValueListenableBuilder<int>(
                    valueListenable: _revision,
                    builder: (BuildContext context, int _, Widget? __) {
                      final int active = _current.activeCount;
                      if (active == 0) return const SizedBox.shrink();
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.tintFill,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '已选 $active 项',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: tokens.primary,
                          ),
                        ),
                      );
                    },
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _reset,
                    child: const Text('重置'),
                  ),
                  IconButton(
                    tooltip: '关闭筛选',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(child: list),
        _footer(tokens, inSheet: true),
      ],
    );
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection({
    required this.title,
    required this.hint,
    required this.child,
  });

  final String title;
  final String hint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 11, 14, 6),
          decoration: BoxDecoration(
            color: tokens.card,
            borderRadius: BorderRadius.circular(tokens.radius),
            border: Border.all(color: tokens.outline.withOpacity(.85)),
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
              const SizedBox(height: 3),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class RecentViewsScreen extends StatelessWidget {
  const RecentViewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.select<AppState, String>((AppState s) => s.recentSignature);
    final AppState state = context.readAppState;
    final StyleTokens tokens = tokensFor(context.watchStyle);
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
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220,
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
    final Hairstyle? hairstyle = widget.hairstyleId == null
        ? null
        : context.select<AppState, Hairstyle?>(
            (AppState state) => state.hairstyleById(widget.hairstyleId!),
          );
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
                    tooltip: '关闭',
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
                          // 保留放大细节，但把解码宽度限制在 2.5 倍屏宽，避免大图占满内存。
                          cacheWidth: (MediaQuery.of(context).size.width *
                                  MediaQuery.of(context).devicePixelRatio *
                                  2.5)
                              .round()
                              .clamp(720, 2400),
                          gaplessPlayback: true,
                          excludeFromSemantics: true,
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
                          // 按屏幕宽度解码，翻页看图时不重复载入整张原图。
                          cacheWidth: (MediaQuery.of(context).size.width *
                                  MediaQuery.of(context).devicePixelRatio)
                              .round()
                              .clamp(320, 1600),
                          gaplessPlayback: true,
                          excludeFromSemantics: true,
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
                      style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List<Widget>.generate(
                        count,
                        (int i) => AnimatedContainer(
                          duration: AppMotion.of(context, AppMotion.fast),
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

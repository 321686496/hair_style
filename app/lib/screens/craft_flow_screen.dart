import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../craft_guides.dart';
import '../models.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/craft_visuals.dart';

/// 每一步在深色沉浸式页面里的识别色。
Color craftFlowPhaseColor(CraftPhase phase) {
  switch (phase) {
    case CraftPhase.assess:
      return const Color(0xFFF5B544);
    case CraftPhase.prepare:
      return const Color(0xFF4EA8FF);
    case CraftPhase.build:
      return const Color(0xFF8B7BFF);
    case CraftPhase.detail:
      return const Color(0xFFFF7A66);
    case CraftPhase.finish:
      return const Color(0xFF32C48D);
  }
}

IconData _phaseIcon(CraftPhase phase) {
  switch (phase) {
    case CraftPhase.assess:
      return Icons.fact_check_outlined;
    case CraftPhase.prepare:
      return Icons.water_drop_outlined;
    case CraftPhase.build:
      return Icons.architecture_outlined;
    case CraftPhase.detail:
      return Icons.auto_fix_high_outlined;
    case CraftPhase.finish:
      return Icons.verified_outlined;
  }
}

String _durationLabel(int seconds) {
  if (seconds < 60) return '$seconds 秒';
  return '约 ${(seconds / 60).ceil()} 分钟';
}

/// 全屏沉浸式制作流程：
/// - 顶部可点击步骤轨道，随时跳到任一步骤
/// - 中间左右滑动的分页，每页含本步矢量图解与一一对应图例
/// - 底部“从这一步开始制作”把选中的步骤索引带回制作页
class CraftFlowScreen extends StatefulWidget {
  const CraftFlowScreen({
    super.key,
    required this.hairstyleId,
    this.initialStep = 0,
  });

  final String hairstyleId;
  final int initialStep;

  @override
  State<CraftFlowScreen> createState() => _CraftFlowScreenState();
}

class _CraftFlowScreenState extends State<CraftFlowScreen> {
  PageController? _controller;
  int _index = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    final AppState state = Provider.of<AppState>(context, listen: false);
    final Hairstyle? hairstyle = state.hairstyleById(widget.hairstyleId);
    final int total = hairstyle == null
        ? 1
        : guideForHairstyle(hairstyle).steps.length;
    int start = widget.initialStep;
    if (start < 0) start = 0;
    if (start >= total) start = total - 1;
    _index = start;
    _controller = PageController(initialPage: start);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _jumpTo(int index) {
    final PageController? controller = _controller;
    if (controller == null || !controller.hasClients) {
      setState(() => _index = index);
      return;
    }
    controller.animateToPage(
      index,
      // 尊重系统「减弱动态效果」：开启时直接跳转，不做翻页动画。
      duration: AppMotion.of(context, const Duration(milliseconds: 300)),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Hairstyle? hairstyle = context.select<AppState, Hairstyle?>(
      (AppState state) => state.hairstyleById(widget.hairstyleId),
    );
    if (hairstyle == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0F1A),
        body: SafeArea(
          child: Center(
            child: Text('未找到发型', style: TextStyle(color: Colors.white)),
          ),
        ),
      );
    }
    final CraftGuide guide = guideForHairstyle(hairstyle);
    final int total = guide.steps.length;
    int index = _index;
    if (index < 0) index = 0;
    if (index >= total) index = total - 1;
    final CraftStep step = guide.steps[index];
    final Color phaseColor = craftFlowPhaseColor(step.phase);
    final Color deepA =
        Color.lerp(const Color(0xFF070C16), hairstyle.colors.first, .34)!;
    final Color deepB =
        Color.lerp(const Color(0xFF0C1322), hairstyle.colors.last, .26)!;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF070C16),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[deepA, deepB, const Color(0xFF070B14)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: <Widget>[
                _Header(
                  hairstyle: hairstyle,
                  guide: guide,
                  index: index,
                  total: total,
                  phaseColor: phaseColor,
                ),
                const SizedBox(height: 8),
                _StepRail(
                  guide: guide,
                  current: index,
                  activeColor: phaseColor,
                  onTap: _jumpTo,
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: total,
                    onPageChanged: (int value) =>
                        setState(() => _index = value),
                    itemBuilder: (BuildContext context, int i) => _StepPage(
                      hairstyle: hairstyle,
                      guide: guide,
                      index: i,
                      step: guide.steps[i],
                    ),
                  ),
                ),
                _BottomBar(
                  index: index,
                  total: total,
                  onPrev: index == 0 ? null : () => _jumpTo(index - 1),
                  onNext: index >= total - 1 ? null : () => _jumpTo(index + 1),
                  onStart: () => Navigator.of(context).pop<int>(index),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.hairstyle,
    required this.guide,
    required this.index,
    required this.total,
    required this.phaseColor,
  });

  final Hairstyle hairstyle;
  final CraftGuide guide;
  final int index;
  final int total;
  final Color phaseColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 14, 0),
      child: Row(
        children: <Widget>[
          IconButton(
            tooltip: '返回',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 18),
          ),
          const SizedBox(width: 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  hairstyle.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '沉浸式制作流程 · ${guide.title}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withOpacity(.62),
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: phaseColor.withOpacity(.16),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: phaseColor.withOpacity(.55)),
            ),
            child: Text(
              '${index + 1} / $total',
              style: TextStyle(
                color: phaseColor,
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepRail extends StatelessWidget {
  const _StepRail({
    required this.guide,
    required this.current,
    required this.activeColor,
    required this.onTap,
  });

  final CraftGuide guide;
  final int current;
  final Color activeColor;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 62,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: guide.steps.length,
        separatorBuilder: (_, __) => Container(
          width: 16,
          height: 1.4,
          margin: const EdgeInsets.only(bottom: 18),
          color: Colors.white.withOpacity(.18),
        ),
        itemBuilder: (BuildContext context, int i) {
          final CraftStep s = guide.steps[i];
          final bool active = i == current;
          final Color color = craftFlowPhaseColor(s.phase);
          return Semantics(
            button: true,
            selected: active,
            label:
                '第 ${i + 1} 步，${craftPhaseLabel(s.phase)}${active ? '，当前步骤' : ''}',
            child: ExcludeSemantics(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(i),
                child: SizedBox(
                  width: 46,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AnimatedContainer(
                        duration: AppMotion.of(
                          context,
                          const Duration(milliseconds: 180),
                        ),
                        width: active ? 34 : 28,
                        height: active ? 34 : 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active ? color : Colors.white.withOpacity(.07),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: active
                                ? Colors.white
                                : color.withOpacity(.55),
                            width: active ? 1.8 : 1.2,
                          ),
                          boxShadow: active
                              ? <BoxShadow>[
                                  BoxShadow(
                                    color: color.withOpacity(.55),
                                    blurRadius: 14,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : null,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            color: active
                                ? const Color(0xFF08101C)
                                : Colors.white.withOpacity(.9),
                            fontSize: active ? 13 : 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        craftPhaseLabel(s.phase),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: active
                              ? Colors.white
                              : Colors.white.withOpacity(.55),
                          fontSize: 9.5,
                          fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StepPage extends StatelessWidget {
  const _StepPage({
    required this.hairstyle,
    required this.guide,
    required this.index,
    required this.step,
  });

  final Hairstyle hairstyle;
  final CraftGuide guide;
  final int index;
  final CraftStep step;

  @override
  Widget build(BuildContext context) {
    final Color phaseColor = craftFlowPhaseColor(step.phase);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 26),
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: phaseColor.withOpacity(.18),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: phaseColor.withOpacity(.5)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(_phaseIcon(step.phase), size: 12, color: phaseColor),
                  const SizedBox(width: 4),
                  Text(
                    craftPhaseLabel(step.phase),
                    style: TextStyle(
                      color: phaseColor,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.07),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white.withOpacity(.14)),
              ),
              child: Text(
                'STEP ${(index + 1).toString().padLeft(2, '0')} / ${guide.steps.length.toString().padLeft(2, '0')}',
                style: TextStyle(
                  color: Colors.white.withOpacity(.82),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .6,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.timer_outlined,
                size: 13, color: Colors.white.withOpacity(.6)),
            const SizedBox(width: 3),
            Text(
              _durationLabel(step.seconds),
              style: TextStyle(
                color: Colors.white.withOpacity(.72),
                fontSize: 11,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          step.title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          step.goal,
          style: TextStyle(
            color: Colors.white.withOpacity(.78),
            fontSize: 13,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Icon(Icons.menu_book_rounded,
                size: 13, color: Colors.white.withOpacity(.6)),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                craftPhaseHint(step.phase),
                style: TextStyle(
                  color: Colors.white.withOpacity(.56),
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // 详细矢量图解 + 每一条编号图例
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withOpacity(.35),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: CraftDiagramView(guide: guide, step: step, index: index),
        ),
        const SizedBox(height: 12),
        _GlassCard(
          accent: const Color(0xFFFF7A66),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _label(Icons.touch_app_outlined, '具体动作', const Color(0xFFFF7A66)),
              const SizedBox(height: 8),
              Text(
                step.action,
                style: TextStyle(
                  color: Colors.white.withOpacity(.92),
                  fontSize: 13.5,
                  height: 1.75,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: _GlassCard(
                accent: const Color(0xFF4EA8FF),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _label(Icons.science_outlined, '用量', const Color(0xFF4EA8FF)),
                    const SizedBox(height: 7),
                    Text(
                      step.amount,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _GlassCard(
                accent: const Color(0xFFB28CFF),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _label(Icons.handyman_outlined, '工具', const Color(0xFFB28CFF)),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        for (final String tool in step.tools)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(.08),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                  color: Colors.white.withOpacity(.14)),
                            ),
                            child: Text(
                              tool,
                              style: TextStyle(
                                color: Colors.white.withOpacity(.88),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _GlassCard(
          accent: const Color(0xFF32C48D),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _label(Icons.rule, '通过标准 · 满足后再进下一步', const Color(0xFF32C48D)),
              const SizedBox(height: 8),
              Text(
                step.checkpoint,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  height: 1.7,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _GlassCard(
          accent: const Color(0xFFF5B544),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _label(Icons.alt_route, '没通过怎么办 · 留在本步补救', const Color(0xFFF5B544)),
              const SizedBox(height: 8),
              Text(
                step.rescue,
                style: TextStyle(
                  color: Colors.white.withOpacity(.88),
                  fontSize: 13,
                  height: 1.7,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _FlowRibbon(step: step),
      ],
    );
  }

  Widget _label(IconData icon, String text, Color color) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: .3,
            ),
          ),
        ),
      ],
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child, this.accent});

  final Widget child;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final Color border = accent?.withOpacity(.45) ?? Colors.white.withOpacity(.12);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.055),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: child,
    );
  }
}

class _FlowRibbon extends StatelessWidget {
  const _FlowRibbon({required this.step});

  final CraftStep step;

  @override
  Widget build(BuildContext context) {
    final List<_RibbonItem> items = <_RibbonItem>[
      _RibbonItem(
        '01',
        '准备',
        '${step.tools.take(2).join(' / ')}\n${step.amount}',
        132,
        const Color(0xFFFF7A66),
      ),
      _RibbonItem('02', '执行', step.goal, 148, const Color(0xFF4EA8FF)),
      _RibbonItem(
          '03', '检查', step.checkpoint, 156, const Color(0xFF32C48D)),
      const _RibbonItem(
        '04',
        '分支',
        '达标 → 进入下一步\n未达标 → 留在本步补救',
        140,
        Color(0xFFF5B544),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(Icons.account_tree_outlined,
                size: 14, color: Colors.white.withOpacity(.7)),
            const SizedBox(width: 5),
            Text(
              '本步流程 · 准备 → 执行 → 检查 → 分支',
              style: TextStyle(
                color: Colors.white.withOpacity(.78),
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Icon(Icons.arrow_forward_rounded,
                  size: 14, color: Colors.white.withOpacity(.35)),
            ),
            itemBuilder: (BuildContext context, int i) {
              final _RibbonItem item = items[i];
              return Container(
                width: item.width,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: item.color.withOpacity(.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: item.color.withOpacity(.42)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          item.index,
                          style: TextStyle(
                            color: item.color,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          item.label,
                          style: TextStyle(
                            color: item.color,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Text(
                        item.body,
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withOpacity(.86),
                          fontSize: 10.5,
                          height: 1.38,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RibbonItem {
  const _RibbonItem(
      this.index, this.label, this.body, this.width, this.color);

  final String index;
  final String label;
  final String body;
  final double width;
  final Color color;
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.index,
    required this.total,
    required this.onPrev,
    required this.onNext,
    required this.onStart,
  });

  final int index;
  final int total;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF080D17).withOpacity(.86),
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(.10)),
        ),
      ),
      child: Row(
        children: <Widget>[
          _NavButton(
            icon: Icons.arrow_back_rounded,
            tooltip: '上一步',
            onTap: onPrev,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              onPressed: onStart,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF0A0F1A),
                minimumSize: const Size(0, 46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 20),
              label: const Text('从这一步开始制作'),
            ),
          ),
          const SizedBox(width: 10),
          _NavButton(
            icon: Icons.arrow_forward_rounded,
            tooltip: '下一步',
            onTap: onNext,
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onTap != null;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withOpacity(enabled ? .08 : .03),
        shape: CircleBorder(
          side: BorderSide(
            color: Colors.white.withOpacity(enabled ? .22 : .08),
          ),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 46,
            height: 46,
            child: Icon(
              icon,
              size: 20,
              color: Colors.white.withOpacity(enabled ? .92 : .26),
            ),
          ),
        ),
      ),
    );
  }
}

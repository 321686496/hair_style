import 'package:flutter/material.dart';

import '../craft_guides.dart';
import '../theme.dart';
import 'craft_diagram.dart';
import 'craft_diagram_painter.dart';
import 'common.dart';

class CraftDiagramView extends StatelessWidget {
  const CraftDiagramView({
    super.key,
    required this.guide,
    required this.step,
    required this.index,
  });

  final CraftGuide guide;
  final CraftStep step;
  final int index;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final CraftDiagramSpec spec = buildCraftDiagramSpec(guide, step);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radius),
        border: Border.all(color: tokens.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: Row(
              children: <Widget>[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: tokens.primary.withOpacity(.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '步骤图解 ${(index + 1).toString().padLeft(2, '0')}',
                    style: TextStyle(
                      color: tokens.primary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    spec.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: tokens.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Text(
              spec.subtitle,
              style: TextStyle(
                color: tokens.textSecondary,
                fontSize: 11,
                height: 1.45,
              ),
            ),
          ),
          AspectRatio(
            aspectRatio: 360 / 220,
            child: CustomPaint(
              painter: CraftDiagramPainter(
                kind: step.diagram,
                guideId: guide.id,
                stepTitle: step.title,
                spec: spec,
              ),
              child: const SizedBox.expand(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(Icons.format_list_numbered_rounded,
                        size: 14, color: tokens.primary),
                    const SizedBox(width: 5),
                    Text(
                      '图例与图中编号一一对应',
                      style: TextStyle(
                        color: tokens.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final DiagramLegendItem item in spec.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 20,
                          height: 20,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: item.color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withOpacity(.85),
                              width: 1.2,
                            ),
                          ),
                          child: Text(
                            '${item.number}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: <InlineSpan>[
                                TextSpan(
                                  text: '${item.title}：',
                                  style: TextStyle(
                                    color: tokens.textPrimary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                TextSpan(
                                  text: item.detail,
                                  style: TextStyle(
                                    color: tokens.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            style: const TextStyle(
                              fontSize: 11.5,
                              height: 1.42,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CraftMiniFlow extends StatelessWidget {
  const CraftMiniFlow({super.key, required this.step});

  final CraftStep step;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(tokens.radius),
        border: Border.all(color: tokens.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.account_tree_outlined,
                  size: 16, color: tokens.primary),
              const SizedBox(width: 6),
              Text(
                '本步流程图',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: tokens.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '按顺序执行',
                style: TextStyle(fontSize: 11, color: tokens.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _FlowNode(
                  index: '01',
                  label: '准备',
                  body: '${step.tools.take(2).join(' / ')}\n${step.amount}',
                  color: tokens.primary,
                  tokens: tokens,
                  width: 132,
                ),
                _flowArrow(tokens),
                _FlowNode(
                  index: '02',
                  label: '执行',
                  body: step.goal,
                  color: tokens.accent,
                  tokens: tokens,
                  width: 146,
                ),
                _flowArrow(tokens),
                _FlowNode(
                  index: '03',
                  label: '检查',
                  body: step.checkpoint,
                  color: const Color(0xFF1F7A5C),
                  tokens: tokens,
                  width: 154,
                ),
                _flowArrow(tokens),
                _DecisionNode(step: step, tokens: tokens),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _flowArrow(StyleTokens tokens) {
    return Padding(
      padding: const EdgeInsets.only(top: 42),
      child: Icon(Icons.arrow_forward, size: 16, color: tokens.textSecondary),
    );
  }
}

class _FlowNode extends StatelessWidget {
  const _FlowNode({
    required this.index,
    required this.label,
    required this.body,
    required this.color,
    required this.tokens,
    required this.width,
  });

  final String index;
  final String label;
  final String body;
  final Color color;
  final StyleTokens tokens;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      constraints: const BoxConstraints(minHeight: 112),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(tokens.isDark ? .13 : .08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(.42)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                index,
                style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            body,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              height: 1.35,
              color: tokens.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DecisionNode extends StatelessWidget {
  const _DecisionNode({required this.step, required this.tokens});

  final CraftStep step;
  final StyleTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: tokens.primary, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.call_split, size: 14, color: tokens.primary),
              const SizedBox(width: 5),
              Text(
                '达标判断',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: tokens.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _Branch(
            label: '是',
            text: '进入下一步',
            color: const Color(0xFF1F7A5C),
            tokens: tokens,
          ),
          const SizedBox(height: 6),
          _Branch(
            label: '否',
            text: step.rescue,
            color: const Color(0xFF9C5A20),
            tokens: tokens,
          ),
        ],
      ),
    );
  }
}

class _Branch extends StatelessWidget {
  const _Branch({
    required this.label,
    required this.text,
    required this.color,
    required this.tokens,
  });

  final String label;
  final String text;
  final Color color;
  final StyleTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 16,
          height: 16,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: tokens.textSecondary,
              fontSize: 11,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}

class CraftPhaseRail extends StatelessWidget {
  const CraftPhaseRail({super.key, required this.guide, this.activePhase});

  final CraftGuide guide;
  final CraftPhase? activePhase;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    const List<CraftPhase> phases = CraftPhase.values;
    return Row(
      children: <Widget>[
        for (int index = 0; index < phases.length; index++) ...<Widget>[
          Expanded(
            child: _PhaseCell(
              phase: phases[index],
              count: guide.steps
                  .where((CraftStep step) => step.phase == phases[index])
                  .length,
              active: activePhase == phases[index],
              tokens: tokens,
            ),
          ),
          if (index != phases.length - 1)
            Container(
              width: 10,
              height: 1,
              color: tokens.outline,
              margin: const EdgeInsets.only(bottom: 18),
            ),
        ],
      ],
    );
  }
}

class _PhaseCell extends StatelessWidget {
  const _PhaseCell({
    required this.phase,
    required this.count,
    required this.active,
    required this.tokens,
  });

  final CraftPhase phase;
  final int count;
  final bool active;
  final StyleTokens tokens;

  @override
  Widget build(BuildContext context) {
    final Color color = active ? tokens.primary : tokens.textSecondary;
    return Column(
      children: <Widget>[
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? tokens.primary : tokens.surface,
            shape: BoxShape.circle,
            border: Border.all(color: active ? tokens.primary : tokens.outline),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              color: active ? tokens.onPrimary : tokens.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          craftPhaseLabel(phase),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: active ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class CraftStepBadge extends StatelessWidget {
  const CraftStepBadge({super.key, required this.step, required this.index});

  final CraftStep step;
  final int index;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return Row(
      children: <Widget>[
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tokens.textPrimary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '${index + 1}'.padLeft(2, '0'),
            style: TextStyle(
              color: tokens.background,
              fontSize: 13,
              fontWeight: FontWeight.w900,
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
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: tokens.primary.withOpacity(.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      craftPhaseLabel(step.phase),
                      style: TextStyle(
                        color: tokens.primary,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${(step.seconds / 60).ceil()} 分钟',
                    style: TextStyle(fontSize: 11, color: tokens.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                step.title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: tokens.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

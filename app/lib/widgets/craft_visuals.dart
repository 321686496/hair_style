import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../craft_guides.dart';
import '../providers/app_state.dart';
import '../theme.dart';

class CraftDiagramView extends StatelessWidget {
  const CraftDiagramView({super.key, required this.step, required this.colors});

  final CraftStep step;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watch<AppState>().style);
    final Color primary = colors.first;
    final Color accent = colors.length > 1 ? colors[1] : tokens.accent;
    return Container(
      height: 226,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tokens.radius),
        border: Border.all(color: tokens.outline),
        gradient: LinearGradient(
          colors: <Color>[
            primary.withOpacity(tokens.isDark ? .20 : .09),
            tokens.card,
            accent.withOpacity(tokens.isDark ? .10 : .16),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: CustomPaint(
              painter: _CraftDiagramPainter(
                kind: step.diagram,
                primary: primary,
                accent: accent,
                ink: tokens.textPrimary,
                muted: tokens.textSecondary,
                surface: tokens.card,
                isDark: tokens.isDark,
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: tokens.card.withOpacity(.82),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: tokens.outline),
              ),
              child: Text(
                '步骤图解',
                style: TextStyle(
                  color: tokens.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .6,
                ),
              ),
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
    final StyleTokens tokens = tokensFor(context.watch<AppState>().style);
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
                style: TextStyle(fontSize: 10, color: tokens.textSecondary),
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
                  color: const Color(0xFF2E7D5B),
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
                  fontSize: 10,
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
            color: const Color(0xFF2E7D5B),
            tokens: tokens,
          ),
          const SizedBox(height: 6),
          _Branch(
            label: '否',
            text: step.rescue,
            color: const Color(0xFFB46A2E),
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
              fontSize: 9,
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
              fontSize: 9.5,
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
    final StyleTokens tokens = tokensFor(context.watch<AppState>().style);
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
            fontSize: 9.5,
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
    final StyleTokens tokens = tokensFor(context.watch<AppState>().style);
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
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${(step.seconds / 60).ceil()} 分钟',
                    style: TextStyle(fontSize: 10, color: tokens.textSecondary),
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

class _CraftDiagramPainter extends CustomPainter {
  _CraftDiagramPainter({
    required this.kind,
    required this.primary,
    required this.accent,
    required this.ink,
    required this.muted,
    required this.surface,
    required this.isDark,
  });

  final CraftDiagram kind;
  final Color primary;
  final Color accent;
  final Color ink;
  final Color muted;
  final Color surface;
  final bool isDark;

  late Size size;
  late Paint stroke;
  late Paint thin;

  @override
  void paint(Canvas canvas, Size size) {
    this.size = size;
    stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2.2
      ..color = ink.withOpacity(.72);
    thin = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.2
      ..color = muted.withOpacity(.58);

    switch (kind) {
      case CraftDiagram.assessment:
        _assessment(canvas);
        break;
      case CraftDiagram.part:
        _part(canvas);
        break;
      case CraftDiagram.moisture:
        _moisture(canvas);
        break;
      case CraftDiagram.airflow:
        _airflow(canvas);
        break;
      case CraftDiagram.direction:
        _direction(canvas);
        break;
      case CraftDiagram.product:
        _product(canvas);
        break;
      case CraftDiagram.texture:
        _texture(canvas);
        break;
      case CraftDiagram.curl:
        _curl(canvas);
        break;
      case CraftDiagram.spray:
        _spray(canvas);
        break;
      case CraftDiagram.inspect:
        _inspect(canvas);
        break;
      case CraftDiagram.pin:
        _pin(canvas);
        break;
    }
  }

  void _assessment(Canvas canvas) {
    final Offset center = Offset(size.width * .5, size.height * .50);
    _frontHead(canvas, center, size.height * .29);
    final double left = size.width * .30;
    final double right = size.width * .70;
    _dashedLine(canvas, Offset(left, size.height * .33),
        Offset(right, size.height * .33), primary, 5);
    _dashedLine(canvas, Offset(left, size.height * .44),
        Offset(right, size.height * .44), accent, 5);
    _dashedLine(canvas, Offset(left + 18, size.height * .72),
        Offset(right - 18, size.height * .72), muted, 4);
    _label(canvas, '4cm', Offset(size.width * .72, size.height * .29), primary);
    _label(canvas, '7cm', Offset(size.width * .72, size.height * .40), accent);
    _dot(canvas, Offset(size.width * .52, size.height * .24), primary, 4);
    _label(canvas, '发旋', Offset(size.width * .56, size.height * .19), muted);
  }

  void _part(Canvas canvas) {
    final Rect head = Rect.fromCenter(
      center: Offset(size.width * .5, size.height * .52),
      width: size.width * .48,
      height: size.height * .68,
    );
    canvas.drawOval(head, Paint()..color = primary.withOpacity(.13));
    canvas.drawOval(head, stroke);
    canvas.save();
    canvas.clipPath(Path()..addOval(head));
    final Rect topZone = Rect.fromCenter(
      center: Offset(head.center.dx, head.top + head.height * .24),
      width: head.width * .78,
      height: head.height * .42,
    );
    canvas.drawOval(topZone, Paint()..color = primary.withOpacity(.30));
    canvas.drawRect(
      Rect.fromLTRB(
          head.left, head.top + head.height * .48, head.center.dx, head.bottom),
      Paint()..color = accent.withOpacity(.18),
    );
    canvas.drawRect(
      Rect.fromLTRB(head.center.dx, head.top + head.height * .48, head.right,
          head.bottom),
      Paint()..color = accent.withOpacity(.18),
    );
    canvas.drawRect(
      Rect.fromLTRB(
          head.left, head.top + head.height * .74, head.right, head.bottom),
      Paint()..color = ink.withOpacity(.09),
    );
    canvas.restore();
    canvas.drawLine(
      Offset(head.center.dx, head.top + 8),
      Offset(head.center.dx, head.bottom - 8),
      thin,
    );
    _clip(canvas, Offset(head.left + 8, head.top + head.height * .44));
    _clip(canvas, Offset(head.right - 8, head.top + head.height * .44));
    _clip(canvas, Offset(head.center.dx + 10, head.top + 8));
    _label(canvas, '头顶', Offset(head.center.dx + 8, head.top + 10), primary);
    _label(canvas, '侧区', Offset(head.left - 5, head.bottom - 22), accent);
    _label(canvas, '后区', Offset(head.center.dx + 8, head.bottom - 18), muted);
  }

  void _moisture(Canvas canvas) {
    final Offset center = Offset(size.width * .46, size.height * .49);
    _sideHead(canvas, center, size.height * .29, facingRight: true);
    for (int i = 0; i < 7; i++) {
      final double x = size.width * .24 + (i % 4) * 18;
      final double y = size.height * .20 + (i ~/ 4) * 24 + (i % 2) * 5;
      _drop(canvas, Offset(x, y), accent);
    }
    final Path towel = Path()
      ..moveTo(size.width * .60, size.height * .70)
      ..quadraticBezierTo(size.width * .76, size.height * .58, size.width * .86,
          size.height * .72)
      ..lineTo(size.width * .81, size.height * .84)
      ..quadraticBezierTo(size.width * .70, size.height * .77, size.width * .58,
          size.height * .82)
      ..close();
    canvas.drawPath(towel, Paint()..color = accent.withOpacity(.28));
    canvas.drawPath(towel, thin);
    _label(canvas, '七成湿', Offset(size.width * .10, size.height * .72), primary);
    _label(
        canvas, '按压，不揉搓', Offset(size.width * .62, size.height * .87), muted);
  }

  void _airflow(Canvas canvas) {
    final Offset center = Offset(size.width * .42, size.height * .50);
    _sideHead(canvas, center, size.height * .29, facingRight: true);
    _dryer(canvas, Offset(size.width * .78, size.height * .55),
        pointingLeft: true);
    _arrow(canvas, Offset(size.width * .63, size.height * .54),
        Offset(size.width * .44, size.height * .34), accent);
    _arrow(canvas, Offset(size.width * .61, size.height * .61),
        Offset(size.width * .36, size.height * .43), accent);
    _arrow(canvas, Offset(size.width * .61, size.height * .68),
        Offset(size.width * .39, size.height * .53), accent);
    _dashedLine(canvas, Offset(size.width * .61, size.height * .55),
        Offset(size.width * .71, size.height * .55), primary, 3);
    _label(
        canvas, '15cm', Offset(size.width * .63, size.height * .47), primary);
    _label(
        canvas, '先抬根，再顺尾', Offset(size.width * .08, size.height * .83), muted);
  }

  void _direction(Canvas canvas) {
    final Rect head = Rect.fromCenter(
      center: Offset(size.width * .5, size.height * .52),
      width: size.width * .46,
      height: size.height * .66,
    );
    canvas.drawOval(head, Paint()..color = primary.withOpacity(.10));
    canvas.drawOval(head, stroke);
    final Offset crown = Offset(head.center.dx, head.top + head.height * .30);
    _arrow(canvas, crown,
        Offset(head.center.dx - 48, head.top + head.height * .10), primary);
    _arrow(canvas, crown,
        Offset(head.center.dx + 48, head.top + head.height * .10), accent);
    _arrow(canvas, crown, Offset(head.center.dx, head.bottom - 18),
        primary.withOpacity(.8));
    _arrow(canvas, Offset(head.left + 18, head.top + head.height * .48),
        Offset(head.left + 26, head.bottom - 16), accent);
    _arrow(canvas, Offset(head.right - 18, head.top + head.height * .48),
        Offset(head.right - 26, head.bottom - 16), accent);
    _dot(canvas, crown, primary, 4);
    _label(canvas, '发旋', Offset(crown.dx + 7, crown.dy - 16), muted);
  }

  void _product(Canvas canvas) {
    final Path palm = Path()
      ..moveTo(size.width * .22, size.height * .54)
      ..quadraticBezierTo(size.width * .33, size.height * .30, size.width * .48,
          size.height * .40)
      ..quadraticBezierTo(size.width * .58, size.height * .45, size.width * .63,
          size.height * .62)
      ..quadraticBezierTo(size.width * .58, size.height * .85, size.width * .36,
          size.height * .83)
      ..quadraticBezierTo(size.width * .23, size.height * .79, size.width * .22,
          size.height * .54)
      ..close();
    canvas.drawPath(palm, Paint()..color = accent.withOpacity(.12));
    canvas.drawPath(palm, thin);
    canvas.drawCircle(Offset(size.width * .41, size.height * .56), 9,
        Paint()..color = accent.withOpacity(.55));
    _label(canvas, '0.5-0.8g', Offset(size.width * .34, size.height * .66),
        primary);
    for (int i = 0; i < 4; i++) {
      final double y = size.height * (.30 + i * .10);
      final Path strand = Path()
        ..moveTo(size.width * .70, y)
        ..cubicTo(size.width * .74, y - 8, size.width * .81, y + 10,
            size.width * .87, y);
      canvas.drawPath(
          strand,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = primary.withOpacity(.52));
    }
    _arrow(canvas, Offset(size.width * .58, size.height * .54),
        Offset(size.width * .69, size.height * .50), primary);
    _label(
        canvas, '掌心搓到透明', Offset(size.width * .25, size.height * .88), muted);
  }

  void _texture(Canvas canvas) {
    final Rect head = Rect.fromCenter(
      center: Offset(size.width * .50, size.height * .50),
      width: size.width * .48,
      height: size.height * .65,
    );
    canvas.drawOval(head, Paint()..color = primary.withOpacity(.10));
    canvas.drawOval(head, stroke);
    for (int i = 0; i < 6; i++) {
      final double x = head.left + 20 + i * (head.width - 40) / 5;
      final Path strand = Path()
        ..moveTo(x, head.top + head.height * .32)
        ..quadraticBezierTo(
            x + (i.isEven ? 12 : -12),
            head.top + head.height * .52,
            x + (i.isEven ? -4 : 4),
            head.top + head.height * .76);
      canvas.drawPath(
          strand,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round
            ..color = (i.isEven ? primary : accent).withOpacity(.72));
      _dot(canvas, Offset(x, head.top + head.height * .76), primary, 2.5);
    }
    _label(canvas, '大小不一', Offset(size.width * .64, head.top + 8), primary);
    _label(canvas, '只捏发尾', Offset(size.width * .16, head.bottom - 4), muted);
  }

  void _curl(Canvas canvas) {
    final Offset center = Offset(size.width * .44, size.height * .48);
    _frontHead(canvas, center, size.height * .27);
    for (int side = 0; side < 2; side++) {
      final double sign = side == 0 ? -1 : 1;
      for (int i = 0; i < 3; i++) {
        final Offset start =
            Offset(center.dx + sign * (52 + i * 9), center.dy - 18 + i * 18);
        final Path curl = Path()
          ..moveTo(start.dx, start.dy)
          ..cubicTo(start.dx + sign * 22, start.dy + 4, start.dx + sign * 20,
              start.dy + 24, start.dx + sign * 4, start.dy + 26)
          ..cubicTo(start.dx - sign * 10, start.dy + 28, start.dx - sign * 12,
              start.dy + 14, start.dx - sign * 2, start.dy + 10);
        canvas.drawPath(
            curl,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.1
              ..strokeCap = StrokeCap.round
              ..color = (i.isEven ? primary : accent).withOpacity(.70));
      }
    }
    final Path iron = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(size.width * .80, size.height * .60),
            width: 14,
            height: 74),
        const Radius.circular(7),
      ));
    canvas.drawPath(iron, Paint()..color = ink.withOpacity(.14));
    canvas.drawPath(iron, thin);
    _label(canvas, '热成型', Offset(size.width * .17, size.height * .82), primary);
    _label(canvas, '冷却后梳开', Offset(size.width * .60, size.height * .84), muted);
  }

  void _spray(Canvas canvas) {
    final Offset center = Offset(size.width * .44, size.height * .48);
    _sideHead(canvas, center, size.height * .27, facingRight: true);
    final Rect can = Rect.fromLTWH(size.width * .77, size.height * .32, 20, 52);
    canvas.drawRRect(RRect.fromRectAndRadius(can, const Radius.circular(5)),
        Paint()..color = primary.withOpacity(.20));
    canvas.drawRRect(
        RRect.fromRectAndRadius(can, const Radius.circular(5)), thin);
    final Path cone = Path()
      ..moveTo(size.width * .77, size.height * .39)
      ..lineTo(size.width * .58, size.height * .28)
      ..lineTo(size.width * .58, size.height * .56)
      ..close();
    canvas.drawPath(cone, Paint()..color = accent.withOpacity(.20));
    for (int i = 0; i < 7; i++) {
      _dot(
          canvas,
          Offset(size.width * (.64 + (i % 3) * .035),
              size.height * (.32 + i * .035)),
          accent,
          1.7);
    }
    _dashedLine(canvas, Offset(size.width * .64, size.height * .60),
        Offset(size.width * .76, size.height * .60), primary, 3);
    _label(
        canvas, '25cm', Offset(size.width * .66, size.height * .64), primary);
    _label(canvas, '少量、分区', Offset(size.width * .14, size.height * .82), muted);
  }

  void _inspect(Canvas canvas) {
    final List<String> labels = <String>['正面', '侧面', '后脑'];
    for (int i = 0; i < 3; i++) {
      final Offset center =
          Offset(size.width * (.22 + i * .28), size.height * .48);
      if (i == 1) {
        _sideHead(canvas, center, size.height * .19, facingRight: true);
      } else {
        _frontHead(canvas, center, size.height * .19);
      }
      final Paint check = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF2E7D5B);
      final Offset p = Offset(center.dx + 25, center.dy + 36);
      canvas.drawLine(p, p + const Offset(5, 6), check);
      canvas.drawLine(p + const Offset(5, 6), p + const Offset(14, -8), check);
      _label(
          canvas, labels[i], Offset(center.dx - 12, size.height * .73), muted);
    }
    final Path arc = Path()
      ..moveTo(size.width * .12, size.height * .86)
      ..quadraticBezierTo(size.width * .50, size.height * .94, size.width * .88,
          size.height * .86);
    canvas.drawPath(
        arc,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = primary.withOpacity(.45));
    _label(canvas, '360° 复核', Offset(size.width * .42, size.height * .87),
        primary);
  }

  void _pin(Canvas canvas) {
    final Offset center = Offset(size.width * .49, size.height * .44);
    _frontHead(canvas, center, size.height * .24);
    final Offset bun = Offset(center.dx, center.dy + 48);
    canvas.drawCircle(bun, 28, Paint()..color = primary.withOpacity(.18));
    canvas.drawCircle(bun, 28, stroke);
    final Path twist = Path()
      ..moveTo(bun.dx - 19, bun.dy - 4)
      ..cubicTo(bun.dx - 4, bun.dy - 20, bun.dx + 17, bun.dy - 6, bun.dx + 12,
          bun.dy + 12)
      ..cubicTo(bun.dx + 7, bun.dy + 25, bun.dx - 13, bun.dy + 20, bun.dx - 8,
          bun.dy + 8);
    canvas.drawPath(
        twist,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..color = accent.withOpacity(.78));
    for (int i = 0; i < 4; i++) {
      final double angle = -0.9 + i * 0.6;
      final Offset a = bun + Offset(math.cos(angle) * 34, math.sin(angle) * 34);
      final Offset b = bun + Offset(math.cos(angle) * 44, math.sin(angle) * 44);
      canvas.drawLine(
          a,
          b,
          Paint()
            ..strokeWidth = 1.6
            ..strokeCap = StrokeCap.round
            ..color = ink.withOpacity(.65));
    }
    _label(canvas, '底座', Offset(bun.dx + 34, bun.dy - 6), primary);
    _label(canvas, '夹发束根部', Offset(size.width * .26, size.height * .86), muted);
  }

  void _frontHead(Canvas canvas, Offset center, double radius) {
    final Rect head = Rect.fromCenter(
        center: center, width: radius * 1.42, height: radius * 2.0);
    canvas.drawOval(head, Paint()..color = primary.withOpacity(.10));
    canvas.drawOval(head, stroke);
    final Path hair = Path()
      ..moveTo(head.left + 6, center.dy - radius * .18)
      ..quadraticBezierTo(head.left + 12, head.top - 2, center.dx, head.top + 2)
      ..quadraticBezierTo(head.right - 12, head.top - 2, head.right - 6,
          center.dy - radius * .18);
    canvas.drawPath(
        hair,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..color = ink.withOpacity(.52));
    _dot(canvas, Offset(center.dx - radius * .32, center.dy + radius * .12),
        muted, 1.8);
    _dot(canvas, Offset(center.dx + radius * .32, center.dy + radius * .12),
        muted, 1.8);
    final Path jaw = Path()
      ..moveTo(head.left + 10, center.dy + radius * .18)
      ..quadraticBezierTo(center.dx, head.bottom + 2, head.right - 10,
          center.dy + radius * .18);
    canvas.drawPath(jaw, thin);
  }

  void _sideHead(Canvas canvas, Offset center, double radius,
      {required bool facingRight}) {
    final double sign = facingRight ? 1 : -1;
    final Rect skull = Rect.fromCenter(
        center: center, width: radius * 1.45, height: radius * 1.95);
    canvas.drawOval(skull, Paint()..color = primary.withOpacity(.10));
    canvas.drawOval(skull, stroke);
    final Path profile = Path()
      ..moveTo(center.dx + sign * radius * .48, center.dy - radius * .18)
      ..quadraticBezierTo(
          center.dx + sign * radius * .68,
          center.dy + radius * .05,
          center.dx + sign * radius * .53,
          center.dy + radius * .18)
      ..quadraticBezierTo(
          center.dx + sign * radius * .46,
          center.dy + radius * .27,
          center.dx + sign * radius * .50,
          center.dy + radius * .37)
      ..quadraticBezierTo(
          center.dx + sign * radius * .26,
          center.dy + radius * .68,
          center.dx - sign * radius * .28,
          center.dy + radius * .54);
    canvas.drawPath(profile, thin);
    final Path hair = Path()
      ..moveTo(center.dx - sign * radius * .56, center.dy - radius * .16)
      ..quadraticBezierTo(
          center.dx - sign * radius * .22,
          center.dy - radius * .82,
          center.dx + sign * radius * .30,
          center.dy - radius * .62)
      ..quadraticBezierTo(
          center.dx + sign * radius * .58,
          center.dy - radius * .45,
          center.dx + sign * radius * .53,
          center.dy - radius * .12);
    canvas.drawPath(
        hair,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..color = ink.withOpacity(.52));
    _dot(canvas, Offset(center.dx + sign * radius * .24, center.dy + 2), muted,
        1.8);
  }

  void _dryer(Canvas canvas, Offset center, {required bool pointingLeft}) {
    final double sign = pointingLeft ? -1 : 1;
    final Rect body = Rect.fromCenter(center: center, width: 36, height: 54);
    final Path shape = Path()
      ..addRRect(RRect.fromRectAndRadius(body, const Radius.circular(9)))
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: center + Offset(sign * 22, 0), width: 18, height: 22),
        const Radius.circular(5),
      ));
    canvas.drawPath(shape, Paint()..color = ink.withOpacity(.13));
    canvas.drawPath(shape, thin);
    final Path handle = Path()
      ..moveTo(center.dx - 7, center.dy + 24)
      ..lineTo(center.dx - 13, center.dy + 48)
      ..lineTo(center.dx + 4, center.dy + 48)
      ..lineTo(center.dx + 8, center.dy + 24);
    canvas.drawPath(handle, thin);
  }

  void _clip(Canvas canvas, Offset center) {
    final Rect rect = Rect.fromCenter(center: center, width: 14, height: 7);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        Paint()..color = ink.withOpacity(.16));
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)), thin);
  }

  void _arrow(Canvas canvas, Offset from, Offset to, Color color) {
    final Paint p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..color = color.withOpacity(.80);
    final Path path = Path()
      ..moveTo(from.dx, from.dy)
      ..quadraticBezierTo(
          (from.dx + to.dx) / 2 + 12, (from.dy + to.dy) / 2 - 12, to.dx, to.dy);
    canvas.drawPath(path, p);
    final double angle = math.atan2(
        to.dy - (from.dy + to.dy) / 2, to.dx - (from.dx + to.dx) / 2);
    final Path head = Path()
      ..moveTo(to.dx, to.dy)
      ..lineTo(
          to.dx - 8 * math.cos(angle - .45), to.dy - 8 * math.sin(angle - .45))
      ..moveTo(to.dx, to.dy)
      ..lineTo(
          to.dx - 8 * math.cos(angle + .45), to.dy - 8 * math.sin(angle + .45));
    canvas.drawPath(head, p);
  }

  void _dashedLine(
      Canvas canvas, Offset a, Offset b, Color color, double dash) {
    final Paint p = Paint()
      ..strokeWidth = 1.2
      ..color = color.withOpacity(.72);
    final double distance = (b - a).distance;
    final Offset step = (b - a) / distance;
    double drawn = 0;
    while (drawn < distance) {
      final Offset start = a + step * drawn;
      final Offset end = a + step * math.min(drawn + dash, distance);
      canvas.drawLine(start, end, p);
      drawn += dash * 2;
    }
  }

  void _drop(Canvas canvas, Offset center, Color color) {
    final Path drop = Path()
      ..moveTo(center.dx, center.dy - 5)
      ..quadraticBezierTo(
          center.dx + 5, center.dy + 2, center.dx, center.dy + 6)
      ..quadraticBezierTo(
          center.dx - 5, center.dy + 2, center.dx, center.dy - 5);
    canvas.drawPath(drop, Paint()..color = color.withOpacity(.55));
  }

  void _dot(Canvas canvas, Offset center, Color color, double radius) {
    canvas.drawCircle(center, radius, Paint()..color = color.withOpacity(.85));
  }

  void _label(Canvas canvas, String text, Offset offset, Color color) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style:
            TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _CraftDiagramPainter oldDelegate) {
    return oldDelegate.kind != kind ||
        oldDelegate.primary != primary ||
        oldDelegate.ink != ink ||
        oldDelegate.isDark != isDark;
  }
}

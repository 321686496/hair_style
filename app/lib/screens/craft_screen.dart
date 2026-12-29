import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../craft_guides.dart';
import '../fit_guides.dart';
import '../models.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/craft_visuals.dart';
import 'checkin_screens.dart';
import 'craft_flow_screen.dart';
import 'fit_screens.dart';

class HairstyleCraftScreen extends StatefulWidget {
  const HairstyleCraftScreen({
    super.key,
    required this.hairstyleId,
    this.initialStep = 0,
  });

  final String hairstyleId;
  final int initialStep;

  @override
  State<HairstyleCraftScreen> createState() => _HairstyleCraftScreenState();
}

class _HairstyleCraftScreenState extends State<HairstyleCraftScreen> {
  int _currentStep = 0;
  bool _stepInitialized = false;
  final Set<int> _completed = <int>{};
  final Set<String> _stageChecks = <String>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_stepInitialized) return;
    _stepInitialized = true;
    final Hairstyle? hairstyle =
        Provider.of<AppState>(context, listen: false).hairstyleById(
      widget.hairstyleId,
    );
    if (hairstyle == null) return;
    final int total = guideForHairstyle(hairstyle).steps.length;
    int start = widget.initialStep;
    if (start < 0) start = 0;
    if (start >= total) start = total - 1;
    _currentStep = start;
  }

  void _goToStep(int index) {
    setState(() => _currentStep = index);
  }

  Future<void> _showOverview(CraftGuide guide, Hairstyle hairstyle) async {
    final int? step = await Navigator.of(context).push<int>(
      MaterialPageRoute<int>(
        builder: (_) => CraftFlowScreen(
          hairstyleId: hairstyle.id,
          initialStep: _currentStep,
        ),
      ),
    );
    if (!mounted || step == null) return;
    _goToStep(step);
  }

  @override
  Widget build(BuildContext context) {
    final Hairstyle? hairstyle = context.select<AppState, Hairstyle?>(
      (AppState state) => state.hairstyleById(widget.hairstyleId),
    );
    if (hairstyle == null) {
      return const AppScaffold(
        title: '制作流程',
        body: Center(child: Text('未找到发型')),
      );
    }
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final CraftGuide guide = guideForHairstyle(hairstyle);
    final CraftStep step = guide.steps[_currentStep];
    final bool isLast = _currentStep == guide.steps.length - 1;
    final bool isCompleted = _completed.contains(_currentStep);

    return AppScaffold(
      title: '制作流程',
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const DetailChecklistScreen(),
            ),
          ),
          child: const Text('细节'),
        ),
        TextButton(
          onPressed: () => _showOverview(guide, hairstyle),
          child: const Text('总览'),
        ),
      ],
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                children: <Widget>[
                  _CraftHero(
                    hairstyle: hairstyle,
                    guide: guide,
                    currentStep: _currentStep,
                    completed: _completed.length,
                    tokens: tokens,
                  ),
                  const SizedBox(height: 12),
                  _ImmersiveDiagramEntry(
                    step: step,
                    index: _currentStep,
                    total: guide.steps.length,
                    onTap: () => _showOverview(guide, hairstyle),
                  ),
                  const SizedBox(height: 16),
                  CraftStepBadge(step: step, index: _currentStep),
                  const SizedBox(height: 10),
                  Text(
                    step.goal,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.55,
                      color: tokens.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _DetailBlock(
                    icon: Icons.touch_app_outlined,
                    label: '具体动作',
                    tokens: tokens,
                    child: Text(
                      step.action,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.75,
                        color: tokens.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: _DetailBlock(
                          icon: Icons.science_outlined,
                          label: '用量',
                          tokens: tokens,
                          child: Text(
                            step.amount,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              height: 1.55,
                              color: tokens.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DetailBlock(
                          icon: Icons.handyman_outlined,
                          label: '工具',
                          tokens: tokens,
                          child: Text(
                            step.tools.join(' · '),
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.55,
                              color: tokens.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _CheckpointBlock(step: step, tokens: tokens),
                  const SizedBox(height: 10),
                  _RescueBlock(step: step, tokens: tokens),
                  const SizedBox(height: 10),
                  _StepTimerCard(
                    // 每一步一个独立计时器实例，切步骤自动归零；
                    // 每秒只重建计时卡，不再重绘整页流程图。
                    key: ValueKey<int>(_currentStep),
                    target: step.seconds,
                    tokens: tokens,
                  ),
                  const SizedBox(height: 10),
                  _PhaseDetailCard(
                    stage: detailStageForPhase(step.phase),
                    tokens: tokens,
                    checked: _stageChecks,
                    onToggle: (String key) => setState(() {
                      if (_stageChecks.contains(key)) {
                        _stageChecks.remove(key);
                      } else {
                        _stageChecks.add(key);
                      }
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? tokens.primary.withOpacity(.10)
                          : tokens.card,
                      borderRadius: BorderRadius.circular(tokens.radius),
                      border: Border.all(
                        color: isCompleted ? tokens.primary : tokens.outline,
                      ),
                    ),
                    child: CheckboxListTile(
                      value: isCompleted,
                      onChanged: (_) {
                        setState(() {
                          if (isCompleted) {
                            _completed.remove(_currentStep);
                          } else {
                            _completed.add(_currentStep);
                          }
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(
                        isCompleted ? '本步已通过检查' : '完成并确认本步检查点',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: tokens.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        '只有达到检查点，再进入下一步。',
                        style: TextStyle(
                            color: tokens.textSecondary, fontSize: 11),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: BoxDecoration(
                color: tokens.surface,
                border: Border(top: BorderSide(color: tokens.outline)),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed:
                          _currentStep == 0 ? null : () => _goToStep(_currentStep - 1),
                      icon: const Icon(Icons.arrow_back, size: 16),
                      label: const Text('上一步'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: () {
                        if (isLast) {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute<void>(
                              builder: (_) => CheckInCaptureScreen(
                                presetHairstyleId: hairstyle.id,
                              ),
                            ),
                          );
                          return;
                        }
                        setState(() => _completed.add(_currentStep));
                        _goToStep(_currentStep + 1);
                      },
                      icon: Icon(isLast ? Icons.check : Icons.arrow_forward,
                          size: 16),
                      label: Text(isLast ? '完成并打卡' : '通过，下一步'),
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
}

class _CraftHero extends StatelessWidget {
  const _CraftHero({
    required this.hairstyle,
    required this.guide,
    required this.currentStep,
    required this.completed,
    required this.tokens,
  });

  final Hairstyle hairstyle;
  final CraftGuide guide;
  final int currentStep;
  final int completed;
  final StyleTokens tokens;

  @override
  Widget build(BuildContext context) {
    final Color deep = Color.lerp(hairstyle.colors.first, Colors.black, .38)!;
    final Color second = hairstyle.colors.last;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tokens.radius),
        gradient: LinearGradient(
          colors: <Color>[deep, Color.lerp(deep, second, .42)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'MAKE · ${guide.steps.length} STEPS',
            style: const TextStyle(
              color: Color(0xE6FFFFFF),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            hairstyle.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            guide.title,
            style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: <Widget>[
              _heroPill(Icons.schedule, guide.durationLabel),
              _heroPill(Icons.list_alt, '${guide.steps.length} 个步骤'),
              _heroPill(Icons.bolt, '难度 ${hairstyle.difficulty}/5'),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (currentStep + 1) / guide.steps.length,
                    minHeight: 5,
                    backgroundColor: Colors.white24,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${currentStep + 1}/${guide.steps.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '已完成 $completed 步 · 当前为第 ${currentStep + 1} 步',
            style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 10.5),
          ),
        ],
      ),
    );
  }

  Widget _heroPill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 12, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailBlock extends StatelessWidget {
  const _DetailBlock({
    required this.icon,
    required this.label,
    required this.child,
    required this.tokens,
    this.tint,
  });

  final IconData icon;
  final String label;
  final Widget child;
  final StyleTokens tokens;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final Color color = tint ?? tokens.primary;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tint == null
            ? tokens.card
            : color.withOpacity(tokens.isDark ? .13 : .07),
        borderRadius: BorderRadius.circular(tokens.radius),
        border: Border.all(
            color: tint == null ? tokens.outline : color.withOpacity(.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          child,
        ],
      ),
    );
  }
}

class _CheckpointBlock extends StatelessWidget {
  const _CheckpointBlock({required this.step, required this.tokens});

  final CraftStep step;
  final StyleTokens tokens;

  @override
  Widget build(BuildContext context) {
    return _DetailBlock(
      icon: Icons.rule,
      label: '通过标准 · 满足后再下一步',
      tint: const Color(0xFF1F7A5C),
      tokens: tokens,
      child: Text(
        step.checkpoint,
        style: TextStyle(
          fontSize: 13.5,
          height: 1.65,
          fontWeight: FontWeight.w600,
          color: tokens.textPrimary,
        ),
      ),
    );
  }
}

class _RescueBlock extends StatelessWidget {
  const _RescueBlock({required this.step, required this.tokens});

  final CraftStep step;
  final StyleTokens tokens;

  @override
  Widget build(BuildContext context) {
    return _DetailBlock(
      icon: Icons.alt_route,
      label: '没通过怎么办 · 留在本步补救',
      tint: const Color(0xFF9C5A20),
      tokens: tokens,
      child: Text(
        step.rescue,
        style: TextStyle(
          fontSize: 13,
          height: 1.65,
          color: tokens.textPrimary,
        ),
      ),
    );
  }
}

class _StepTimerCard extends StatefulWidget {
  const _StepTimerCard({
    super.key,
    required this.target,
    required this.tokens,
  });

  final int target;
  final StyleTokens tokens;

  @override
  State<_StepTimerCard> createState() => _StepTimerCardState();
}

class _StepTimerCardState extends State<_StepTimerCard> {
  Timer? _timer;
  int _elapsed = 0;
  bool _running = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _format(int seconds) {
    final int minutes = seconds ~/ 60;
    final int rest = seconds % 60;
    return '$minutes:${rest.toString().padLeft(2, '0')}';
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      _timer = null;
      setState(() => _running = false);
      return;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _elapsed++);
    });
  }

  void _reset() {
    _timer?.cancel();
    _timer = null;
    setState(() {
      _elapsed = 0;
      _running = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = widget.tokens;
    final int target = widget.target;
    final int elapsed = _elapsed;
    final bool running = _running;
    final double progress =
        target == 0 ? 0 : (elapsed / target).clamp(0.0, 1.0);
    final bool overtime = elapsed > target && target > 0;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusSm),
        border: Border.all(color: tokens.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.timer_outlined, size: 15, color: tokens.primary),
              const SizedBox(width: 6),
              Text(
                '本步计时',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: tokens.primary,
                ),
              ),
              const Spacer(),
              Text(
                '目标 ${_format(target)}',
                style: TextStyle(fontSize: 11, color: tokens.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Text(
                _format(elapsed),
                style: TextStyle(
                  fontSize: 26,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                  color: overtime ? tokens.warning : tokens.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    backgroundColor: tokens.outline,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      overtime ? tokens.warning : tokens.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _toggle,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(64, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                child: Text(running ? '暂停' : (elapsed == 0 ? '开始' : '继续')),
              ),
              IconButton(
                tooltip: '归零',
                onPressed: _reset,
                icon: const Icon(Icons.replay, size: 18),
                constraints: const BoxConstraints(
                  minWidth: 44,
                  minHeight: 44,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            overtime
                ? '已经超过建议时长。先看检查点是否通过，不要为了赶时间跳过。'
                : '按目标时长做，时间到了先做检查点判断，再决定是否继续。',
            style: TextStyle(
              fontSize: 11,
              height: 1.5,
              color: tokens.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhaseDetailCard extends StatelessWidget {
  const _PhaseDetailCard({
    required this.stage,
    required this.tokens,
    required this.checked,
    required this.onToggle,
  });

  final DetailStage? stage;
  final StyleTokens tokens;
  final Set<String> checked;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    if (stage == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
      decoration: BoxDecoration(
        color: tokens.softFill,
        borderRadius: BorderRadius.circular(tokens.radiusSm),
        border: Border.all(color: tokens.primary.withOpacity(.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.checklist, size: 15, color: tokens.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '本阶段别漏掉：${stage!.title}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: tokens.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            stage!.subtitle,
            style: TextStyle(fontSize: 11, color: tokens.textSecondary),
          ),
          const SizedBox(height: 5),
          ...stage!.points.asMap().entries.map(
                (MapEntry<int, DetailPoint> entry) {
                  final String key = '${stage!.id}-${entry.key}';
                  final bool done = checked.contains(key);
                  return InkWell(
                    onTap: () => onToggle(key),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Icon(
                            done
                                ? Icons.check_box
                                : Icons.check_box_outline_blank,
                            size: 15,
                            color: done
                                ? tokens.primary
                                : tokens.textSecondary.withOpacity(.55),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              entry.value.title,
                              style: TextStyle(
                                fontSize: 10.5,
                                height: 1.45,
                                color: done
                                    ? tokens.textSecondary
                                    : tokens.textPrimary,
                                decoration:
                                    done ? TextDecoration.lineThrough : null,
                              ),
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
    );
  }
}

class _ImmersiveDiagramEntry extends StatelessWidget {
  const _ImmersiveDiagramEntry({
    required this.step,
    required this.index,
    required this.total,
    required this.onTap,
  });

  final CraftStep step;
  final int index;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radius),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(tokens.radius),
            gradient: const LinearGradient(
              colors: <Color>[Color(0xFF0B1930), Color(0xFF243B6B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF0B1930).withOpacity(.24),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white24),
                ),
                child: const Icon(
                  Icons.fullscreen_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '第 ${index + 1} / $total 步 · 全屏沉浸式流程图',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      step.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xE6FFFFFF),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

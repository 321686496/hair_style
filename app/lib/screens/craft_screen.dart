import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../craft_guides.dart';
import '../fit_guides.dart';
import '../models.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/craft_visuals.dart';
import 'checkin_screens.dart';
import 'fit_screens.dart';

class HairstyleCraftScreen extends StatefulWidget {
  const HairstyleCraftScreen({super.key, required this.hairstyleId});

  final String hairstyleId;

  @override
  State<HairstyleCraftScreen> createState() => _HairstyleCraftScreenState();
}

class _HairstyleCraftScreenState extends State<HairstyleCraftScreen> {
  int _currentStep = 0;
  final Set<int> _completed = <int>{};
  final Set<String> _stageChecks = <String>{};
  Timer? _timer;
  int _elapsed = 0;
  bool _running = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _resetTimer() {
    _timer?.cancel();
    _timer = null;
    _elapsed = 0;
    _running = false;
  }

  void _toggleTimer() {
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

  void _goToStep(int index) {
    _resetTimer();
    setState(() => _currentStep = index);
  }

  String _clock(int seconds) {
    final int minutes = seconds ~/ 60;
    final int rest = seconds % 60;
    return '$minutes:${rest.toString().padLeft(2, '0')}';
  }

  void _showOverview(CraftGuide guide, Hairstyle hairstyle) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        final StyleTokens tokens = tokensFor(context.watchAppState.style);
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: .9,
          minChildSize: .55,
          maxChildSize: .96,
          builder: (BuildContext context, ScrollController controller) {
            return Container(
              decoration: BoxDecoration(
                color: tokens.background,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: Column(
                children: <Widget>[
                  const SizedBox(height: 8),
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: tokens.outline,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                '完整制作流程图',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: tokens.textPrimary,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.of(sheetContext).pop(),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                        Text(
                          '${hairstyle.name} · ${guide.title}',
                          style: TextStyle(color: tokens.textSecondary),
                        ),
                        const SizedBox(height: 10),
                        CraftPhaseRail(
                            guide: guide,
                            activePhase: guide.steps[_currentStep].phase),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: tokens.card,
                            borderRadius: BorderRadius.circular(tokens.radius),
                            border: Border.all(color: tokens.outline),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Icon(Icons.call_split,
                                  size: 16, color: tokens.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '每一步都是“准备 → 执行 → 检查 → 分支”。检查不通过时留在本步补救，不直接进入下一步。',
                                  style: TextStyle(
                                    color: tokens.textSecondary,
                                    fontSize: 11.5,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      controller: controller,
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 26),
                      children: <Widget>[
                        _FlowStartNode(tokens: tokens),
                        ...guide.steps.asMap().entries.map(
                              (MapEntry<int, CraftStep> entry) => _FlowStepNode(
                                index: entry.key,
                                step: entry.value,
                                current: entry.key == _currentStep,
                                completed: _completed.contains(entry.key),
                                last: entry.key == guide.steps.length - 1,
                                tokens: tokens,
                                onTap: () {
                                  _goToStep(entry.key);
                                  Navigator.of(sheetContext).pop();
                                },
                              ),
                            ),
                        _FlowEndNode(tokens: tokens),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watchAppState;
    final Hairstyle? hairstyle = state.hairstyleById(widget.hairstyleId);
    if (hairstyle == null) {
      return const AppScaffold(
        title: '制作流程',
        body: Center(child: Text('未找到发型')),
      );
    }
    final StyleTokens tokens = tokensFor(state.style);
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
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                    decoration: BoxDecoration(
                      color: tokens.card,
                      borderRadius: BorderRadius.circular(tokens.radius),
                      border: Border.all(color: tokens.outline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        CraftPhaseRail(guide: guide, activePhase: step.phase),
                        const SizedBox(height: 10),
                        Text(
                          craftPhaseHint(step.phase),
                          style: TextStyle(
                            color: tokens.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  CraftMiniFlow(step: step),
                  const SizedBox(height: 12),
                  CraftDiagramView(step: step, colors: hairstyle.colors),
                  const SizedBox(height: 8),
                  Text(
                    step.diagramNote,
                    style: TextStyle(
                      color: tokens.textSecondary,
                      fontSize: 11.5,
                      height: 1.5,
                    ),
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
                    elapsed: _elapsed,
                    target: step.seconds,
                    running: _running,
                    tokens: tokens,
                    onToggle: _toggleTimer,
                    onReset: () {
                      _resetTimer();
                      setState(() {});
                    },
                    format: _clock,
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
              color: Colors.white70,
              fontSize: 10,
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
            style: const TextStyle(color: Colors.white70, fontSize: 12.5),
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
            style: const TextStyle(color: Colors.white70, fontSize: 10.5),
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
              fontSize: 10,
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
      tint: const Color(0xFF2E7D5B),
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
      tint: const Color(0xFFB46A2E),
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

class _FlowStartNode extends StatelessWidget {
  const _FlowStartNode({required this.tokens});

  final StyleTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tokens.textPrimary,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.play_arrow, size: 16, color: tokens.background),
        ),
        const SizedBox(width: 10),
        Text(
          '开始：确认工具、用量与目标',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: tokens.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _FlowEndNode extends StatelessWidget {
  const _FlowEndNode({required this.tokens});

  final StyleTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tokens.primary,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.done_all, size: 16, color: tokens.onPrimary),
        ),
        const SizedBox(width: 10),
        Text(
          '完成：360° 复核后打卡',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: tokens.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _FlowStepNode extends StatelessWidget {
  const _FlowStepNode({
    required this.index,
    required this.step,
    required this.current,
    required this.completed,
    required this.last,
    required this.tokens,
    required this.onTap,
  });

  final int index;
  final CraftStep step;
  final bool current;
  final bool completed;
  final bool last;
  final StyleTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = current ? tokens.primary : tokens.textSecondary;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: 34,
            child: Column(
              children: <Widget>[
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: completed
                        ? tokens.primary
                        : current
                            ? tokens.primary.withOpacity(.18)
                            : tokens.card,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: current || completed
                          ? tokens.primary
                          : tokens.outline,
                    ),
                  ),
                  child: completed
                      ? Icon(Icons.check, size: 15, color: tokens.onPrimary)
                      : Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: color,
                          ),
                        ),
                ),
                Expanded(
                  child: Container(
                    width: 1.4,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: last ? Colors.transparent : tokens.outline,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: current ? tokens.primary.withOpacity(.07) : tokens.card,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: current
                            ? tokens.primary.withOpacity(.5)
                            : tokens.outline,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Text(
                              craftPhaseLabel(step.phase),
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: tokens.primary,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${(step.seconds / 60).ceil()} min',
                              style: TextStyle(
                                  fontSize: 9, color: tokens.textSecondary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          step.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: tokens.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          step.checkpoint,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            height: 1.45,
                            color: tokens.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Row(
                          children: <Widget>[
                            Icon(Icons.call_split,
                                size: 12, color: tokens.textSecondary),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '未通过 → 留在本步补救；通过 → ${last ? '完成打卡' : '进入下一步'}',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  color: tokens.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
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

class _StepTimerCard extends StatelessWidget {
  const _StepTimerCard({
    required this.elapsed,
    required this.target,
    required this.running,
    required this.tokens,
    required this.onToggle,
    required this.onReset,
    required this.format,
  });

  final int elapsed;
  final int target;
  final bool running;
  final StyleTokens tokens;
  final VoidCallback onToggle;
  final VoidCallback onReset;
  final String Function(int) format;

  @override
  Widget build(BuildContext context) {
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
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  color: tokens.primary,
                ),
              ),
              const Spacer(),
              Text(
                '目标 ${format(target)}',
                style: TextStyle(fontSize: 10, color: tokens.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Text(
                format(elapsed),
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
                onPressed: onToggle,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(58, 34),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  textStyle: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                child: Text(running ? '暂停' : (elapsed == 0 ? '开始' : '继续')),
              ),
              IconButton(
                tooltip: '归零',
                onPressed: onReset,
                icon: const Icon(Icons.replay, size: 17),
                padding: const EdgeInsets.only(left: 6),
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            overtime
                ? '已经超过建议时长。先看检查点是否通过，不要为了赶时间跳过。'
                : '按目标时长做，时间到了先做检查点判断，再决定是否继续。',
            style: TextStyle(fontSize: 9.5, height: 1.5, color: tokens.textSecondary),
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
            style: TextStyle(fontSize: 9.5, color: tokens.textSecondary),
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

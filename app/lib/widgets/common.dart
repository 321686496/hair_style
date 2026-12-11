import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../craft_guides.dart';
import '../models.dart';
import '../providers/app_state.dart';
import '../theme.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.bottom,
    this.leading,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? bottom;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: actions,
        leading: leading,
      ),
      body: body,
      bottomNavigationBar: bottom,
      floatingActionButton: floatingActionButton,
      backgroundColor: tokens.background,
    );
  }
}

/// 基础卡片：纸面质感 = 细描边 + 双层柔和投影，按下时有轻微回弹。
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.highlight = false,
    this.radius,
    this.elevated = true,
    this.tint,
    this.border = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final bool highlight;
  final double? radius;
  final bool elevated;
  final Color? tint;
  final bool border;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final double r = radius ?? tokens.radiusSm;
    final Color fill = tint ?? (highlight ? tokens.softFill : tokens.card);
    return Container(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(r),
        border: border
            ? Border.all(
                color: highlight
                    ? tokens.primary.withOpacity(.3)
                    : tokens.outline,
              )
            : null,
        boxShadow: elevated ? tokens.shadow : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(r),
          child: Padding(
            padding: padding ?? const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
  }
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color, this.icon});

  final String text;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final Color tint = color ?? tokens.textSecondary;
    final Widget label = Text(
      text.toUpperCase(),
      style: TextStyle(
        color: tint,
        fontSize: 9.5,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.6,
      ),
    );
    if (icon == null) return label;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 12, color: tint),
        const SizedBox(width: 5),
        label,
      ],
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.eyebrow,
    this.subtitle,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? eyebrow;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (eyebrow != null) ...<Widget>[
                Eyebrow(eyebrow!, color: tokens.primary),
                const SizedBox(height: 5),
              ],
              Text(
                title,
                style: TextStyle(
                  color: tokens.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -.4,
                ),
              ),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 3),
                Text(
                  subtitle!,
                  style: TextStyle(
                    color: tokens.textSecondary,
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (actionLabel != null)
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: onAction != null
                ? _SectionAction(label: actionLabel!, onTap: onAction!)
                : Text(
                    actionLabel!,
                    style: TextStyle(
                      color: tokens.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
          ),
      ],
    );
  }
}

class _SectionAction extends StatelessWidget {
  const _SectionAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return Material(
      color: tokens.tintFill,
      borderRadius: BorderRadius.circular(tokens.radiusPill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusPill),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(11, 6, 8, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                label,
                style: TextStyle(
                  color: tokens.primary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 2),
              Icon(Icons.arrow_forward, size: 12, color: tokens.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class SoftChip extends StatelessWidget {
  const SoftChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
    this.dense = false,
    this.color,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool dense;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final Color active = color ?? tokens.primary;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tokens.radiusPill),
        boxShadow: selected ? tokens.shadow : null,
      ),
      child: Material(
        color: selected ? active : tokens.surface,
        borderRadius: BorderRadius.circular(tokens.radiusPill),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(tokens.radiusPill),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: dense ? 11 : 13,
              vertical: dense ? 6 : 8,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(tokens.radiusPill),
              border: Border.all(
                color: selected ? active : tokens.outline,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(
                    icon,
                    size: dense ? 12 : 13,
                    color: selected ? tokens.onPrimary : tokens.textSecondary,
                  ),
                  const SizedBox(width: 5),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontSize: dense ? 11.5 : 12.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? tokens.onPrimary : tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class InfoPill extends StatelessWidget {
  const InfoPill({
    super.key,
    required this.icon,
    required this.label,
    this.tint,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final Color? tint;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final Color color = tint ?? tokens.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: filled
            ? color.withOpacity(tokens.isDark ? .18 : .09)
            : tokens.surface.withOpacity(tokens.isDark ? .5 : .9),
        borderRadius: BorderRadius.circular(tokens.radiusPill),
        border: Border.all(
          color: filled ? color.withOpacity(.22) : tokens.outline,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class FitScoreBadge extends StatelessWidget {
  const FitScoreBadge({
    super.key,
    required this.score,
    this.compact = false,
    this.onDark = false,
  });

  final int score;
  final bool compact;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final Color color = onDark
        ? Colors.white
        : score >= 88
            ? tokens.success
            : score >= 74
                ? tokens.primary
                : tokens.warning;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 8,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: onDark
            ? Colors.black.withOpacity(.38)
            : color.withOpacity(tokens.isDark ? .2 : .11),
        borderRadius: BorderRadius.circular(tokens.radiusPill),
        border: Border.all(
          color: onDark ? Colors.white24 : color.withOpacity(.36),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.bolt_rounded, size: compact ? 10 : 11, color: color),
          const SizedBox(width: 2),
          Text(
            '适配 $score',
            style: TextStyle(
              color: color,
              fontSize: compact ? 9.5 : 10.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

/// 适配分环形图，详情页与档案卡使用。
class FitRing extends StatelessWidget {
  const FitRing({
    super.key,
    required this.score,
    this.size = 62,
    this.label = '适配',
    this.color,
  });

  final int score;
  final double size;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final Color tint = color ??
        (score >= 88
            ? tokens.success
            : score >= 74
                ? tokens.primary
                : tokens.warning);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
          progress: (score.clamp(40, 100) - 40) / 60,
          color: tint,
          track: tokens.outline,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                '$score',
                style: TextStyle(
                  fontSize: size * .3,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -.5,
                  color: tint,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                label,
                style: TextStyle(fontSize: size * .13, color: tokens.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.color,
    required this.track,
  });

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final double stroke = size.width * .085;
    final Rect rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (size.width - stroke) / 2,
    );
    canvas.drawArc(
      rect,
      0,
      6.2831853,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    canvas.drawArc(
      rect,
      -1.5707963,
      6.2831853 * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.track != track;
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 62,
              height: 62,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tokens.tintFill,
                shape: BoxShape.circle,
                border: Border.all(color: tokens.primary.withOpacity(.14)),
              ),
              child: Icon(icon, size: 26, color: tokens.primary),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (description != null) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                description!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.6,
                  color: tokens.textSecondary,
                ),
              ),
            ],
            if (actionLabel != null) ...<Widget>[
              const SizedBox(height: 18),
              FilledButton.tonal(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class StyleChips extends StatelessWidget {
  const StyleChips({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watchAppState;
    if (compact) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: <Widget>[
          for (final AppStyle style in AppStyle.values)
            SoftChip(
              label: styleLabel(style),
              selected: state.style == style,
              dense: true,
              onTap: () => state.setStyle(style),
            ),
        ],
      );
    }
    return Row(
      children: <Widget>[
        for (final AppStyle style in AppStyle.values) ...<Widget>[
          Expanded(
            child: _StylePreviewTile(
              style: style,
              selected: state.style == style,
              onTap: () => state.setStyle(style),
            ),
          ),
          if (style != AppStyle.values.last) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _StylePreviewTile extends StatelessWidget {
  const _StylePreviewTile({
    required this.style,
    required this.selected,
    required this.onTap,
  });

  final AppStyle style;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final StyleTokens preview = tokensFor(style);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusSm),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: tokens.card,
            borderRadius: BorderRadius.circular(tokens.radiusSm),
            border: Border.all(
              color: selected ? tokens.primary : tokens.outline,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                height: 34,
                decoration: BoxDecoration(
                  color: preview.background,
                  borderRadius: BorderRadius.circular(tokens.radiusXs),
                  border: Border.all(color: preview.outline),
                ),
                child: Center(
                  child: Container(
                    width: 24,
                    height: 8,
                    decoration: BoxDecoration(
                      gradient: preview.brandGradient,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      styleLabel(style),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? tokens.textPrimary
                            : tokens.textSecondary,
                      ),
                    ),
                  ),
                  if (selected)
                    Icon(Icons.check_circle, size: 13, color: tokens.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension StyleContext on BuildContext {
  AppStyle get watchStyle => watch<AppState>().style;
  AppState get watchAppState => watch<AppState>();
  AppState get readAppState => read<AppState>();
}

String styleLabel(AppStyle style) {
  switch (style) {
    case AppStyle.editorial:
      return '杂志编辑';
    case AppStyle.warm:
      return '温润日常';
    case AppStyle.dark:
      return '暗色灵感';
  }
}

String difficultyLabel(int difficulty) => '$difficulty/5';

String formatDate(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

String tutorialStepAsset(String hairstyleId, int step) =>
    'assets/tutorial/$hairstyleId-step-$step.jpg';

Future<void> toggleFavoriteWithConfirm(
  BuildContext context,
  AppState state,
  Hairstyle hairstyle,
) async {
  if (!state.isFavorite(hairstyle.id)) {
    await state.toggleFavorite(hairstyle.id);
    return;
  }
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) => AlertDialog(
      title: const Text('取消收藏'),
      content: Text('确定把「${hairstyle.name}」移出收藏吗？'),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('保留'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('移出收藏'),
        ),
      ],
    ),
  );
  if (confirmed == true) {
    await state.toggleFavorite(hairstyle.id);
  }
}

/// 发型缩略图：图片缺失时用手绘渐变 + 首字，避免出现灰色空洞。
class HairThumb extends StatelessWidget {
  const HairThumb({
    super.key,
    required this.hairstyle,
    this.width,
    this.height,
    this.radius,
    this.monogram = true,
    this.fit = BoxFit.cover,
  });

  final Hairstyle hairstyle;
  final double? width;
  final double? height;
  final double? radius;
  final bool monogram;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final double r = radius ?? tokens.radiusSm;
    return ClipRRect(
      borderRadius: BorderRadius.circular(r),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: hairstyle.colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            if (monogram)
              Center(
                child: Text(
                  hairstyle.name.isEmpty ? '型' : hairstyle.name.substring(0, 1),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
              ),
            Image.asset(
              tutorialStepAsset(hairstyle.id, 5),
              fit: fit,
              cacheWidth: 640,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

class HairstyleCard extends StatelessWidget {
  const HairstyleCard({
    super.key,
    required this.hairstyle,
    this.onTap,
    this.showFavorite = true,
    this.showFit = true,
    this.imageHeight,
  });

  final Hairstyle hairstyle;
  final VoidCallback? onTap;
  final bool showFavorite;
  final bool showFit;
  final double? imageHeight;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final AppState state = context.watchAppState;
    final bool favorite = state.isFavorite(hairstyle.id);
    final CraftGuide guide = guideForHairstyle(hairstyle);
    final int score = state.fitScore(hairstyle);
    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      radius: tokens.radius,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            height: imageHeight ?? 168,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                HairThumb(hairstyle: hairstyle, radius: 0),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[
                        Colors.black.withOpacity(.28),
                        Colors.transparent,
                        Colors.black.withOpacity(.78),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const <double>[0, .42, 1],
                    ),
                  ),
                ),
                if (showFit)
                  Positioned(
                    top: 9,
                    left: 9,
                    child: FitScoreBadge(
                      score: score,
                      compact: true,
                      onDark: true,
                    ),
                  ),
                if (showFavorite)
                  Positioned(
                    top: 7,
                    right: 7,
                    child: Material(
                      color: Colors.black.withOpacity(.28),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => toggleFavoriteWithConfirm(
                          context,
                          state,
                          hairstyle,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            favorite ? Icons.favorite : Icons.favorite_border,
                            size: 15,
                            color: favorite
                                ? const Color(0xFFFF8A9B)
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: 11,
                  right: 11,
                  bottom: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        hairstyle.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          letterSpacing: -.2,
                          shadows: <Shadow>[
                            Shadow(color: Colors.black54, blurRadius: 8),
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${guide.steps.length} 步 · ${hairstyle.minutes} 分钟',
                        style: TextStyle(
                          color: Colors.white.withOpacity(.86),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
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
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    ...hairstyle.tags.take(2).map(
                          (String tag) => Padding(
                            padding: const EdgeInsets.only(right: 5),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: tokens.surfaceMuted,
                                borderRadius:
                                    BorderRadius.circular(tokens.radiusPill),
                              ),
                              child: Text(
                                tag,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: tokens.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                    const Spacer(),
                    Text(
                      difficultyLabel(hairstyle.difficulty),
                      style: TextStyle(
                        color: tokens.textSecondary,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 统一的底部操作条：详情页、编辑页的主操作都放在这里，避免 CTA 散落。
class StickyActionBar extends StatelessWidget {
  const StickyActionBar({
    super.key,
    required this.child,
    this.hint,
  });

  final Widget child;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return Container(
      decoration: BoxDecoration(
        color: tokens.surface,
        border: Border(top: BorderSide(color: tokens.outline)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(tokens.isDark ? .35 : .05),
            blurRadius: 18,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (hint != null) ...<Widget>[
                Text(
                  hint!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: tokens.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return Center(
      child: Container(
        width: 38,
        height: 4,
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: tokens.outline,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

/// 统一风格的底部弹层，替代各页面各自拼的 Container + showModalBottomSheet。
Future<T?> showAppSheet<T>(
  BuildContext context,
  Widget child, {
  bool isScrollControlled = false,
  double? maxHeight,
}) {
  final StyleTokens tokens = tokensFor(context.watchStyle);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(.42),
    builder: (BuildContext sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: Container(
        constraints: maxHeight == null
            ? null
            : BoxConstraints(maxHeight: maxHeight),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
        decoration: BoxDecoration(
          color: tokens.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(tokens.radiusLg),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SheetHandle(),
            Flexible(child: child),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
}

/// 分组列表：同组信息用一张卡 + 分隔线，减少"卡片墙"。
class AppListGroup extends StatelessWidget {
  const AppListGroup({
    super.key,
    required this.children,
    this.padding,
  });

  final List<Widget> children;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final List<Widget> spaced = <Widget>[];
    for (int index = 0; index < children.length; index++) {
      spaced.add(children[index]);
      if (index != children.length - 1) {
        spaced.add(
          Padding(
            padding: const EdgeInsets.only(left: 58),
            child: Divider(height: 1, color: tokens.outline),
          ),
        );
      }
    }
    return AppCard(
      padding: padding ?? const EdgeInsets.symmetric(vertical: 4),
      radius: tokens.radius,
      child: Column(children: spaced),
    );
  }
}

class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.tint,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? tint;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    final Color color = danger ? tokens.danger : (tint ?? tokens.primary);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withOpacity(tokens.isDark ? .18 : .09),
                  borderRadius: BorderRadius.circular(tokens.radiusXs),
                ),
                child: Icon(icon, size: 17, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: danger ? tokens.danger : tokens.textPrimary,
                      ),
                    ),
                    if (subtitle != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: tokens.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              trailing ??
                  Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: tokens.textSecondary,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 关键指标三连（难度 / 耗时 / 烫染），用分隔线而非三张卡片。
class MetricStrip extends StatelessWidget {
  const MetricStrip({super.key, required this.items});

  final List<MetricStripItem> items;

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 13),
      radius: tokens.radius,
      child: Row(
        children: <Widget>[
          for (int index = 0; index < items.length; index++) ...<Widget>[
            if (index != 0)
              Container(width: 1, height: 26, color: tokens.outline),
            Expanded(
              child: Column(
                children: <Widget>[
                  Text(
                    items[index].label,
                    style: TextStyle(
                      fontSize: 10,
                      color: tokens.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    items[index].value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class MetricStripItem {
  const MetricStripItem(this.label, this.value);

  final String label;
  final String value;
}

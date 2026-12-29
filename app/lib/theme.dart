import 'package:flutter/material.dart';

import 'models.dart';

/// LOGO 品牌五色：整套界面只从这五个颜色派生，不引入体系外的色相。
/// Ink 深炭黑 / Fog 冷米白 / Trace Green 苔绿 / Soft Green 浅苔绿 / Warm Gray 暖灰。
class BrandColor {
  const BrandColor._();

  static const Color ink = Color(0xFF101418);
  static const Color fog = Color(0xFFF4F1EB);
  static const Color traceGreen = Color(0xFF1F7A5C);
  static const Color softGreen = Color(0xFFD7EAE1);
  static const Color warmGray = Color(0xFF8A8F94);

  /// 在 Fog 纸面上达到 4.5:1 对比度的次级文字色（由 Warm Gray 压深）。
  static const Color stone = Color(0xFF58625F);
  static const Color stoneOnInk = Color(0xFFA9B4B1);
}

/// 统一的动效令牌：时长按距离与层级分档，并尊重系统"减弱动态效果"设置。
class AppMotion {
  const AppMotion._();

  /// 按压、选中态等即时反馈。
  static const Duration fast = Duration(milliseconds: 140);

  /// 常规状态切换、页面元素过渡。
  static const Duration base = Duration(milliseconds: 220);

  /// 大面积展开、页面切换。
  static const Duration slow = Duration(milliseconds: 320);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;

  /// 系统开启"减弱动态效果"时返回零时长，所有隐式动画都会立即到位。
  static Duration of(BuildContext context, Duration duration) {
    final bool reduced = MediaQuery.of(context).disableAnimations;
    return reduced ? Duration.zero : duration;
  }
}

/// 尺寸令牌：触控目标下限（iOS 44pt / Android 48dp，取 48 同时满足两端）。
class AppSizes {
  const AppSizes._();

  static const double minTouchTarget = 48;
  static const double iconSm = 14;
  static const double iconMd = 18;
  static const double iconLg = 22;
}

/// 全局设计令牌：颜色、圆角、阴影与间距都从这里出，避免各页面各写一套。
///
/// 所有派生值（淡色底、渐变、阴影）在构造时一次性算好并按主题缓存，
/// 避免每次 build 都重新分配 `BoxShadow` / `LinearGradient` / `Color`。
class StyleTokens {
  StyleTokens({
    required this.background,
    required this.surface,
    required this.card,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
    required this.outline,
    required this.radius,
    required this.isDark,
  })  : radiusSm = radius * .58,
        radiusXs = radius * .36,
        radiusLg = radius * 1.22,
        success = isDark ? const Color(0xFF7FD9B4) : BrandColor.traceGreen,
        warning = isDark ? const Color(0xFFE7B27A) : const Color(0xFF9C5A20),
        danger = isDark ? const Color(0xFFFF9A94) : const Color(0xFFB3261E),
        surfaceMuted = isDark
            ? Color.alphaBlend(Colors.white.withOpacity(.045), background)
            : Color.alphaBlend(textPrimary.withOpacity(.035), background),
        softFill = isDark
            ? Color.alphaBlend(Colors.white.withOpacity(.06), card)
            : Color.alphaBlend(primary.withOpacity(.055), card),
        tintFill = primary.withOpacity(isDark ? .18 : .09),
        accentFill = accent.withOpacity(isDark ? .18 : .08),
        shadow = isDark
            ? <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withOpacity(.4),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ]
            : <BoxShadow>[
                BoxShadow(
                  color: BrandColor.ink.withOpacity(.06),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: BrandColor.ink.withOpacity(.035),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
        shadowLifted = isDark
            ? <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withOpacity(.52),
                  blurRadius: 32,
                  offset: const Offset(0, 18),
                ),
              ]
            : <BoxShadow>[
                BoxShadow(
                  color: BrandColor.ink.withOpacity(.1),
                  blurRadius: 30,
                  offset: const Offset(0, 14),
                ),
                BoxShadow(
                  color: BrandColor.ink.withOpacity(.045),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
        brandGradient = LinearGradient(
          // 暗色主题下渐变起点压深一档，保证叠在渐变上的白色小字仍有足够对比度；
          // 交互主色仍使用提亮后的 primary。
          colors: <Color>[
            isDark ? const Color(0xFF1E6E55) : primary,
            Color.lerp(
              isDark ? const Color(0xFF1E6E55) : primary,
              accent,
              isDark ? .55 : .48,
            )!,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        paperGradient = LinearGradient(
          colors: <Color>[surface, background],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );

  final Color background;
  final Color surface;
  final Color card;
  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;
  final Color outline;
  final double radius;
  final bool isDark;

  final double radiusSm;
  final double radiusXs;
  final double radiusLg;
  double get radiusPill => 999;

  final Color success;
  final Color warning;
  final Color danger;

  /// 介于背景与卡片之间的浅色区块，用于分区、内嵌信息条。
  final Color surfaceMuted;

  final Color softFill;

  /// 品牌色淡底，用于选中态、标签与强调块。
  final Color tintFill;
  final Color accentFill;
  Color get hairline => outline;

  /// 一层贴地阴影 + 一层环境阴影，用 Ink 的冷调代替纯黑，让卡片像纸面一样浮起。
  final List<BoxShadow> shadow;
  final List<BoxShadow> shadowLifted;

  /// 品牌渐变：主色到强调色的低对比过渡，避免廉价的纯色大块。
  final LinearGradient brandGradient;
  final LinearGradient paperGradient;
}

final StyleTokens _editorialTokens = StyleTokens(
  background: BrandColor.fog,
  surface: const Color(0xFFFAF8F3),
  card: const Color(0xFFFFFFFF),
  primary: BrandColor.ink,
  onPrimary: BrandColor.fog,
  accent: BrandColor.traceGreen,
  textPrimary: BrandColor.ink,
  textSecondary: const Color(0xFF5B6266),
  outline: const Color(0xFFDDD8CD),
  radius: 16,
  isDark: false,
);

final StyleTokens _warmTokens = StyleTokens(
  // 默认主题：Fog 纸面 + Ink 文字 + Trace Green 主色，完整沿用 LOGO 配色。
  background: BrandColor.fog,
  surface: const Color(0xFFFCFBF8),
  card: const Color(0xFFFFFFFF),
  primary: BrandColor.traceGreen,
  onPrimary: const Color(0xFFFFFFFF),
  accent: BrandColor.ink,
  textPrimary: BrandColor.ink,
  textSecondary: BrandColor.stone,
  outline: const Color(0xFFE4DFD4),
  radius: 20,
  isDark: false,
);

final StyleTokens _darkTokens = StyleTokens(
  // 暗色场景：Ink 作底；主色提亮到 #34B58C，配深色前景，
  // 文字/图标对深底对比度约 7:1，按钮文字对主色同样约 7:1（均超过 4.5:1）。
  background: BrandColor.ink,
  surface: const Color(0xFF161C21),
  card: const Color(0xFF1B2329),
  primary: const Color(0xFF34B58C),
  onPrimary: const Color(0xFF0E1A16),
  accent: BrandColor.ink,
  textPrimary: BrandColor.fog,
  textSecondary: BrandColor.stoneOnInk,
  outline: const Color(0xFF2A343B),
  radius: 20,
  isDark: true,
);

final Map<AppStyle, StyleTokens> _tokensByStyle = <AppStyle, StyleTokens>{
  AppStyle.editorial: _editorialTokens,
  AppStyle.warm: _warmTokens,
  AppStyle.dark: _darkTokens,
};

/// 主题令牌查找：按主题缓存，O(1) 且零分配。
StyleTokens tokensFor(AppStyle style) => _tokensByStyle[style]!;

/// 把当前主题令牌注入组件树：只依赖它的组件在切换主题时才重建，
/// 不会因为收藏、打卡、浏览记录等状态变化而跟着重建。
class StyleScope extends InheritedWidget {
  const StyleScope({
    super.key,
    required this.style,
    required this.tokens,
    required super.child,
  });

  final AppStyle style;
  final StyleTokens tokens;

  static StyleScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StyleScope>();

  static StyleScope of(BuildContext context) {
    final StyleScope? scope = maybeOf(context);
    assert(scope != null, 'StyleScope not found in widget tree');
    return scope!;
  }

  @override
  bool updateShouldNotify(StyleScope oldWidget) =>
      oldWidget.style != style || oldWidget.tokens != tokens;
}

/// 统一的间距节奏（4 的倍数），页面里的 SizedBox 用这些常亮值。
class Gap {
  const Gap._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 22;
  static const double xxl = 30;
}

/// 页面级软过渡：淡入 + 轻微上移，替代默认的横向硬切。
class SoftPageTransitionsBuilder extends PageTransitionsBuilder {
  const SoftPageTransitionsBuilder();

  static final Animatable<Offset> _slide =
      Tween<Offset>(begin: const Offset(0, .02), end: Offset.zero)
          .chain(CurveTween(curve: Curves.easeOutCubic));

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // 尊重系统"减弱动态效果"：直接显示页面，不做位移与淡入。
    if (MediaQuery.of(context).disableAnimations) {
      return child;
    }
    return FadeTransition(
      opacity: animation.drive(CurveTween(curve: Curves.easeOutCubic)),
      child: SlideTransition(
        position: animation.drive(_slide),
        child: child,
      ),
    );
  }
}

/// ThemeData 创建成本较高，按主题缓存，避免状态变化时重复构造。
final Map<AppStyle, ThemeData> _themeCache = <AppStyle, ThemeData>{};

ThemeData themeFor(AppStyle style) =>
    _themeCache.putIfAbsent(style, () => _buildTheme(style));

ThemeData _buildTheme(AppStyle style) {
  final StyleTokens tokens = tokensFor(style);
  final Brightness brightness =
      tokens.isDark ? Brightness.dark : Brightness.light;
  final ColorScheme scheme = ColorScheme(
    brightness: brightness,
    primary: tokens.primary,
    onPrimary: tokens.onPrimary,
    secondary: tokens.accent,
    onSecondary: BrandColor.fog,
    error: tokens.danger,
    onError: Colors.white,
    surface: tokens.surface,
    onSurface: tokens.textPrimary,
    background: tokens.background,
    onBackground: tokens.textPrimary,
  );
  final TextTheme textTheme = TextTheme(
    displayLarge: TextStyle(
      fontSize: 36,
      height: 1.08,
      fontWeight: FontWeight.w900,
      letterSpacing: -1,
      color: tokens.textPrimary,
    ),
    displaySmall: TextStyle(
      fontSize: 30,
      height: 1.12,
      fontWeight: FontWeight.w900,
      letterSpacing: -.8,
      color: tokens.textPrimary,
    ),
    headlineMedium: TextStyle(
      fontSize: 23,
      height: 1.22,
      fontWeight: FontWeight.w900,
      letterSpacing: -.5,
      color: tokens.textPrimary,
    ),
    headlineSmall: TextStyle(
      fontSize: 19,
      height: 1.3,
      fontWeight: FontWeight.w800,
      letterSpacing: -.3,
      color: tokens.textPrimary,
    ),
    titleMedium: TextStyle(
      fontSize: 15,
      height: 1.4,
      fontWeight: FontWeight.w700,
      color: tokens.textPrimary,
    ),
    bodyLarge: TextStyle(
      fontSize: 15,
      height: 1.68,
      color: tokens.textPrimary,
    ),
    bodyMedium: TextStyle(
      fontSize: 13.5,
      height: 1.62,
      color: tokens.textPrimary,
    ),
    bodySmall: TextStyle(
      fontSize: 12.5,
      height: 1.55,
      color: tokens.textSecondary,
    ),
    labelLarge: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      letterSpacing: .2,
      color: tokens.textPrimary,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w800,
      letterSpacing: 1.0,
      color: tokens.textSecondary,
    ),
  );
  final ThemeData base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    textTheme: textTheme,
    scaffoldBackgroundColor: tokens.background,
    canvasColor: tokens.background,
    splashFactory: InkRipple.splashFactory,
    splashColor: tokens.primary.withOpacity(.06),
    highlightColor: tokens.primary.withOpacity(.05),
    hoverColor: tokens.primary.withOpacity(.03),
    focusColor: tokens.primary.withOpacity(.12),
    visualDensity: VisualDensity.standard,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.android: SoftPageTransitionsBuilder(),
        TargetPlatform.iOS: SoftPageTransitionsBuilder(),
        TargetPlatform.macOS: SoftPageTransitionsBuilder(),
        TargetPlatform.windows: SoftPageTransitionsBuilder(),
        TargetPlatform.linux: SoftPageTransitionsBuilder(),
        TargetPlatform.fuchsia: SoftPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: tokens.background,
      foregroundColor: tokens.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 18,
      toolbarHeight: 56,
      iconTheme: IconThemeData(color: tokens.textPrimary, size: 22),
      titleTextStyle: TextStyle(
        color: tokens.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w900,
        letterSpacing: -.4,
      ),
    ),
    cardTheme: CardTheme(
      color: tokens.card,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radius),
        side: BorderSide(color: tokens.outline),
      ),
      margin: EdgeInsets.zero,
    ),
    dividerTheme: DividerThemeData(
      color: tokens.outline,
      thickness: 1,
      space: 1,
    ),
    iconTheme: IconThemeData(color: tokens.textPrimary, size: 22),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      minVerticalPadding: 12,
      iconColor: tokens.textSecondary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radiusSm),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: tokens.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: TextStyle(
        color: tokens.textSecondary,
        fontSize: 13.5,
      ),
      labelStyle: TextStyle(color: tokens.textSecondary, fontSize: 13),
      prefixIconColor: tokens.textSecondary,
      suffixIconColor: tokens.textSecondary,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(tokens.radiusSm),
        borderSide: BorderSide(color: tokens.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(tokens.radiusSm),
        borderSide: BorderSide(color: tokens.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(tokens.radiusSm),
        borderSide: BorderSide(color: tokens.primary, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: tokens.primary,
        foregroundColor: tokens.onPrimary,
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusSm),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          letterSpacing: .2,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: tokens.textPrimary,
        backgroundColor: tokens.surface,
        minimumSize: const Size(0, 48),
        side: BorderSide(color: tokens.outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusSm),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: tokens.primary,
        minimumSize: const Size(44, 44),
        textStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: tokens.surface,
      selectedColor: tokens.primary,
      disabledColor: tokens.surface,
      labelStyle: TextStyle(
        color: tokens.textSecondary,
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
      ),
      secondaryLabelStyle: TextStyle(
        color: tokens.onPrimary,
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
      ),
      side: BorderSide(color: tokens.outline),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radiusPill),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      showCheckmark: false,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: tokens.surface,
      modalBackgroundColor: tokens.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(tokens.radiusLg),
        ),
      ),
    ),
    dialogTheme: DialogTheme(
      backgroundColor: tokens.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radius),
        side: BorderSide(color: tokens.outline),
      ),
      titleTextStyle: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w900,
        color: tokens.textPrimary,
        letterSpacing: -.2,
      ),
      contentTextStyle: TextStyle(
        fontSize: 13.5,
        height: 1.6,
        color: tokens.textSecondary,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: MaterialStateProperty.resolveWith<Color?>(
        (Set<MaterialState> states) => states.contains(MaterialState.selected)
            ? tokens.onPrimary
            : tokens.card,
      ),
      trackColor: MaterialStateProperty.resolveWith<Color?>(
        (Set<MaterialState> states) => states.contains(MaterialState.selected)
            ? tokens.primary
            : tokens.outline,
      ),
    ),
    tabBarTheme: TabBarTheme(
      labelColor: tokens.textPrimary,
      unselectedLabelColor: tokens.textSecondary,
      indicatorColor: tokens.primary,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: Colors.transparent,
      labelStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
      unselectedLabelStyle:
          const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: tokens.primary,
      linearTrackColor: tokens.outline,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: tokens.isDark ? BrandColor.fog : BrandColor.ink,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: TextStyle(
        color: tokens.isDark ? BrandColor.ink : BrandColor.fog,
        fontSize: 11.5,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: tokens.isDark ? tokens.textPrimary : BrandColor.ink,
      contentTextStyle: TextStyle(
        color: tokens.isDark ? BrandColor.ink : BrandColor.fog,
        fontSize: 13,
      ),
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radiusSm),
      ),
    ),
  );
  return base;
}

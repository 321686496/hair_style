import 'package:flutter/material.dart';

import 'models.dart';

/// 全局设计令牌：颜色、圆角、阴影与间距都从这里出，避免各页面各写一套。
class StyleTokens {
  const StyleTokens({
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
  });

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

  double get radiusSm => radius * .58;
  double get radiusXs => radius * .36;
  double get radiusLg => radius * 1.22;
  double get radiusPill => 999;

  Color get success => isDark ? const Color(0xFF6FD3A8) : const Color(0xFF1F7A5C);
  Color get warning => isDark ? const Color(0xFFE7B27A) : const Color(0xFFB4682A);
  Color get danger => isDark ? const Color(0xFFFF9A94) : const Color(0xFFB3261E);

  /// 介于背景与卡片之间的浅色区块，用于分区、内嵌信息条。
  Color get surfaceMuted => isDark
      ? Color.alphaBlend(Colors.white.withOpacity(.045), background)
      : Color.alphaBlend(textPrimary.withOpacity(.035), background);

  Color get softFill => isDark
      ? Color.alphaBlend(Colors.white.withOpacity(.06), card)
      : Color.alphaBlend(primary.withOpacity(.05), card);

  /// 品牌色淡底，用于选中态、标签与强调块。
  Color get tintFill => primary.withOpacity(isDark ? .18 : .08);
  Color get accentFill => accent.withOpacity(isDark ? .2 : .1);
  Color get hairline => outline;

  /// 一层贴地阴影 + 一层环境阴影，让卡片像印刷品一样"浮"在纸面上。
  List<BoxShadow> get shadow => isDark
      ? <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(.38),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ]
      : <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF2E2A22).withOpacity(.055),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: const Color(0xFF2E2A22).withOpacity(.035),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ];

  List<BoxShadow> get shadowLifted => isDark
      ? <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(.5),
            blurRadius: 32,
            offset: const Offset(0, 18),
          ),
        ]
      : <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF2E2A22).withOpacity(.09),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
          BoxShadow(
            color: const Color(0xFF2E2A22).withOpacity(.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ];

  /// 品牌渐变：主色到强调色的低对比过渡，避免廉价的纯色大块。
  LinearGradient get brandGradient => LinearGradient(
        colors: <Color>[
          primary,
          Color.lerp(primary, accent, isDark ? .55 : .48)!,
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  LinearGradient get paperGradient => LinearGradient(
        colors: <Color>[surface, background],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
}

StyleTokens tokensFor(AppStyle style) {
  switch (style) {
    case AppStyle.editorial:
      return const StyleTokens(
        background: Color(0xFFF4EFE6),
        surface: Color(0xFFFDFAF4),
        card: Color(0xFFFFFEFB),
        primary: Color(0xFF16211C),
        onPrimary: Color(0xFFF6F2EA),
        accent: Color(0xFFB4683C),
        textPrimary: Color(0xFF141815),
        textSecondary: Color(0xFF6A716A),
        outline: Color(0xFFE3DACA),
        radius: 18,
        isDark: false,
      );
    case AppStyle.warm:
      return const StyleTokens(
        background: Color(0xFFFAF5EC),
        surface: Color(0xFFFFFDF8),
        card: Color(0xFFFFFFFF),
        primary: Color(0xFF14513E),
        onPrimary: Color(0xFFFFFFFF),
        accent: Color(0xFFC8894B),
        textPrimary: Color(0xFF16201B),
        textSecondary: Color(0xFF6C736D),
        outline: Color(0xFFEADFD0),
        radius: 20,
        isDark: false,
      );
    case AppStyle.dark:
      return const StyleTokens(
        background: Color(0xFF090D0F),
        surface: Color(0xFF101619),
        card: Color(0xFF131C20),
        primary: Color(0xFF7FE0BE),
        onPrimary: Color(0xFF07110D),
        accent: Color(0xFFE9B77C),
        textPrimary: Color(0xFFF3F7F5),
        textSecondary: Color(0xFF9AA7A3),
        outline: Color(0xFF243038),
        radius: 20,
        isDark: true,
      );
  }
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

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final CurvedAnimation curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, .025),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

ThemeData themeFor(AppStyle style) {
  final StyleTokens tokens = tokensFor(style);
  final Brightness brightness =
      tokens.isDark ? Brightness.dark : Brightness.light;
  final ColorScheme scheme = ColorScheme(
    brightness: brightness,
    primary: tokens.primary,
    onPrimary: tokens.onPrimary,
    secondary: tokens.accent,
    onSecondary: tokens.isDark ? const Color(0xFF1B1207) : const Color(0xFF2A1B0E),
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
      height: 1.7,
      color: tokens.textPrimary,
    ),
    bodyMedium: TextStyle(
      fontSize: 13.5,
      height: 1.62,
      color: tokens.textPrimary,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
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
      fontSize: 10,
      fontWeight: FontWeight.w800,
      letterSpacing: 1.1,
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
    splashColor: tokens.primary.withOpacity(.05),
    highlightColor: tokens.primary.withOpacity(.04),
    hoverColor: tokens.primary.withOpacity(.03),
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
      titleSpacing: 16,
      toolbarHeight: 54,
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
      hintStyle: TextStyle(color: tokens.textSecondary, fontSize: 13.5),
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
        minimumSize: const Size(0, 50),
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
        color: tokens.textPrimary,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: TextStyle(color: tokens.background, fontSize: 11.5),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: tokens.textPrimary,
      contentTextStyle: TextStyle(color: tokens.background, fontSize: 13),
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radiusSm),
      ),
    ),
  );
  return base;
}

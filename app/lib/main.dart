import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'providers/app_state.dart';
import 'screens/checkin_screens.dart';
import 'screens/core_screens.dart';
import 'screens/fit_screens.dart';
import 'screens/legal_screens.dart';
import 'screens/user_screens.dart';
import 'theme.dart';
import 'widgets/brand.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // 立即启动首帧（启动页），本地数据在 AppState.init() 中异步读取，
  // 避免等待磁盘 I/O 阻塞冷启动。
  runApp(const StyleTraceApp());
}

/// 根组件只关心四件事：是否加载完成、是否已同意协议、是否完成引导、当前主题。
/// 用 Selector 精确订阅，收藏/打卡/浏览记录变化不会重建整个 MaterialApp。
class _RootConfig {
  const _RootConfig({
    required this.loaded,
    required this.consentAccepted,
    required this.onboarded,
    required this.style,
  });

  final bool loaded;
  final bool consentAccepted;
  final bool onboarded;
  final AppStyle style;

  @override
  bool operator ==(Object other) =>
      other is _RootConfig &&
      other.loaded == loaded &&
      other.consentAccepted == consentAccepted &&
      other.onboarded == onboarded &&
      other.style == style;

  @override
  int get hashCode =>
      Object.hash(loaded, consentAccepted, onboarded, style);
}

class StyleTraceApp extends StatelessWidget {
  const StyleTraceApp({super.key, this.prefs});

  /// 传入时同步加载（测试/热启动）；不传时异步初始化并展示启动页。
  final SharedPreferences? prefs;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>(
      create: (_) {
        final AppState state = AppState(prefs);
        if (prefs == null) {
          state.init();
        }
        return state;
      },
      child: Selector<AppState, _RootConfig>(
        selector: (_, AppState state) => _RootConfig(
          loaded: state.loaded,
          consentAccepted: state.consentAccepted,
          onboarded: state.onboarded,
          style: state.style,
        ),
        builder: (BuildContext context, _RootConfig config, _) {
          if (!config.loaded) {
            return const MaterialApp(
              debugShowCheckedModeBanner: false,
              home: SplashScreen(dark: false),
            );
          }
          return StyleScope(
            style: config.style,
            tokens: tokensFor(config.style),
            child: MaterialApp(
              title: '型迹 - 发型适配与打卡',
              debugShowCheckedModeBanner: false,
              theme: themeFor(config.style),
              builder: (BuildContext context, Widget? child) {
                // 限制系统字体缩放上限，避免超大字号把紧凑卡片撑破；
                // 同时保留用户放大文字的可读性收益。
                final MediaQueryData data = MediaQuery.of(context);
                final double scale = data.textScaleFactor.clamp(0.9, 1.3);
                return MediaQuery(
                  data: data.copyWith(textScaleFactor: scale),
                  child: child ?? const SizedBox.shrink(),
                );
              },
              // 合规门槛：首次启动（或协议版本更新后）必须先同意
              // 《用户协议》与《隐私政策》，之后才进入引导或首页。
              home: !config.consentAccepted
                  ? const PrivacyConsentScreen()
                  : config.onboarded
                      ? const HomeShell()
                      : const OnboardingScreen(),
            ),
          );
        },
      ),
    );
  }
}

/// 启动页：Fog 纸面居中品牌标，数据加载完成后由根组件切走。
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, required this.dark});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: dark ? BrandColor.ink : BrandColor.fog,
      body: Semantics(
        label: '型迹 - 发型适配与打卡 正在启动',
        child: Stack(
          children: <Widget>[
            Positioned(
              right: -70,
              top: -60,
              child: _SplashOrbit(
                diameter: 230,
                color: dark ? BrandColor.softGreen : BrandColor.traceGreen,
                alpha: .08,
              ),
            ),
            Positioned(
              left: -90,
              bottom: -80,
              child: _SplashOrbit(
                diameter: 280,
                color: dark ? BrandColor.softGreen : BrandColor.traceGreen,
                alpha: .06,
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  StyleTraceLogoRow(
                    markSize: 76,
                    dark: dark,
                    showSlogan: true,
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: 64,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        minHeight: 2.5,
                        backgroundColor: dark
                            ? BrandColor.fog.withOpacity(.14)
                            : BrandColor.ink.withOpacity(.08),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          dark ? BrandColor.softGreen : BrandColor.traceGreen,
                        ),
                      ),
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

class _SplashOrbit extends StatelessWidget {
  const _SplashOrbit({
    required this.diameter,
    required this.color,
    required this.alpha,
  });

  final double diameter;
  final Color color;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(alpha),
        border: Border.all(color: color.withOpacity(alpha * 1.6)),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _pageIndex = 0;

  static const List<Widget> _pages = <Widget>[
    HomeScreen(),
    LibraryScreen(),
    FitGuideScreen(),
    ProfileScreen(),
  ];

  /// 页面按需构建：首次进入某个 Tab 时才创建，冷启动只构建首页。
  final List<Widget?> _builtPages = List<Widget?>.filled(4, null);

  /// 底部栏第 3 个位置是"打卡"入口，其余位置对应页面索引。
  static const List<int?> _slotToPage = <int?>[0, 1, null, 2, 3];

  int get _activeSlot {
    final int slot = _slotToPage.indexOf(_pageIndex);
    return slot < 0 ? 3 : slot;
  }

  Widget _pageAt(int index) => _builtPages[index] ??= _pages[index];

  void _onTap(int slot) {
    if (slot == 2) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const CheckInCaptureScreen(),
        ),
      );
      return;
    }
    final int? page = _slotToPage[slot];
    if (page != null && page != _pageIndex) {
      setState(() => _pageIndex = page);
    }
  }

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = StyleScope.of(context).tokens;
    return Scaffold(
      backgroundColor: tokens.background,
      body: IndexedStack(
        index: _pageIndex,
        children: <Widget>[
          for (int index = 0; index < _pages.length; index++)
            index == _pageIndex || _builtPages[index] != null
                ? _pageAt(index)
                : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: _AppBottomBar(
        tokens: tokens,
        activeSlot: _activeSlot,
        onTap: _onTap,
      ),
    );
  }
}

class _AppBottomBar extends StatelessWidget {
  const _AppBottomBar({
    required this.tokens,
    required this.activeSlot,
    required this.onTap,
  });

  final StyleTokens tokens;
  final int activeSlot;
  final ValueChanged<int> onTap;

  static const List<String> _labels = <String>['首页', '发型库', '打卡', '诊断', '我的'];
  static const List<IconData> _icons = <IconData>[
    Icons.home_outlined,
    Icons.grid_view_rounded,
    Icons.camera_alt_rounded,
    Icons.face_retouching_natural_outlined,
    Icons.person_outline_rounded,
  ];
  static const List<IconData> _activeIcons = <IconData>[
    Icons.home_rounded,
    Icons.grid_view_rounded,
    Icons.camera_alt_rounded,
    Icons.face_retouching_natural,
    Icons.person_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: tokens.outline),
            boxShadow: tokens.shadowLifted,
          ),
          child: Row(
            children: <Widget>[
              for (int slot = 0; slot < _labels.length; slot++)
                Expanded(
                  child: slot == 2
                      ? _CaptureButton(tokens: tokens, onTap: () => onTap(2))
                      : _NavItem(
                          tokens: tokens,
                          label: _labels[slot],
                          icon: _icons[slot],
                          activeIcon: _activeIcons[slot],
                          active: activeSlot == slot,
                          onTap: () => onTap(slot),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tokens,
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.active,
    required this.onTap,
  });

  final StyleTokens tokens;
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = active ? tokens.primary : tokens.textSecondary;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: ExcludeSemantics(
        child: InkResponse(
          onTap: onTap,
          radius: 36,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              AnimatedContainer(
                duration: AppMotion.of(context, AppMotion.fast),
                curve: AppMotion.enter,
                width: 44,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? tokens.tintFill : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Icon(active ? activeIcon : icon, size: 20, color: color),
              ),
              const SizedBox(height: 4),
              AnimatedDefaultTextStyle(
                duration: AppMotion.of(context, AppMotion.fast),
                curve: AppMotion.enter,
                style: TextStyle(
                  fontSize: 11,
                  height: 1,
                  letterSpacing: .2,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  color: color,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CaptureButton extends StatelessWidget {
  const _CaptureButton({required this.tokens, required this.onTap});

  final StyleTokens tokens;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '打卡：记录今天的发型',
      child: ExcludeSemantics(
        child: InkResponse(
          onTap: onTap,
          radius: 40,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: tokens.brandGradient,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: tokens.surface,
                    width: 3,
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: tokens.primary.withOpacity(tokens.isDark ? .34 : .3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.camera_alt_rounded,
                  size: 20,
                  color: tokens.onPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '打卡',
                style: TextStyle(
                  fontSize: 11,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  color: tokens.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

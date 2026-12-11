import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/app_state.dart';
import 'screens/checkin_screens.dart';
import 'screens/core_screens.dart';
import 'screens/fit_screens.dart';
import 'screens/user_screens.dart';
import 'theme.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  runApp(StyleTraceApp(prefs: prefs));
}

class StyleTraceApp extends StatelessWidget {
  const StyleTraceApp({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>(
      create: (_) => AppState(prefs),
      child: Consumer<AppState>(
        builder: (BuildContext context, AppState state, _) {
          if (!state.loaded) {
            return const MaterialApp(
              home: Scaffold(body: Center(child: CircularProgressIndicator())),
            );
          }
          return MaterialApp(
            title: '型迹 StyleTrace',
            debugShowCheckedModeBanner: false,
            theme: themeFor(state.style),
            home:
                state.onboarded ? const HomeShell() : const OnboardingScreen(),
          );
        },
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

  /// 底部栏第 3 个位置是"打卡"入口，其余位置对应页面索引。
  static const List<int?> _slotToPage = <int?>[0, 1, null, 2, 3];

  int get _activeSlot {
    final int slot = _slotToPage.indexOf(_pageIndex);
    return slot < 0 ? 3 : slot;
  }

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
    if (page != null) {
      setState(() => _pageIndex = page);
    }
  }

  @override
  Widget build(BuildContext context) {
    final StyleTokens tokens = tokensFor(context.watchStyle);
    return Scaffold(
      backgroundColor: tokens.background,
      body: IndexedStack(index: _pageIndex, children: _pages),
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
    return Container(
      decoration: BoxDecoration(
        color: tokens.surface,
        border: Border(top: BorderSide(color: tokens.outline)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(tokens.isDark ? .4 : .05),
            blurRadius: 22,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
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
    return InkResponse(
      onTap: onTap,
      radius: 40,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            width: 40,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? tokens.tintFill : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Icon(active ? activeIcon : icon, size: 21, color: color),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              height: 1,
              fontWeight: active ? FontWeight.w800 : FontWeight.w600,
              color: color,
            ),
          ),
        ],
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
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            gradient: tokens.brandGradient,
            borderRadius: BorderRadius.circular(14),
            boxShadow: tokens.shadow,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Icon(
                Icons.camera_alt_rounded,
                size: 21,
                color: tokens.onPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          '打卡',
          style: TextStyle(
            fontSize: 10,
            height: 1,
            fontWeight: FontWeight.w700,
            color: tokens.textSecondary,
          ),
        ),
      ],
    );
  }
}

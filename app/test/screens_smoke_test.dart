import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:styletrace/compliance/legal_content.dart';
import 'package:styletrace/fit_guides.dart';
import 'package:styletrace/main.dart';
import 'package:styletrace/models.dart';
import 'package:styletrace/providers/app_state.dart';
import 'package:styletrace/screens/checkin_screens.dart';
import 'package:styletrace/screens/core_screens.dart';
import 'package:styletrace/screens/craft_screen.dart';
import 'package:styletrace/screens/discovery_screens.dart';
import 'package:styletrace/screens/fit_screens.dart';
import 'package:styletrace/screens/user_screens.dart';
import 'package:styletrace/theme.dart';

void main() {
  late AppState state;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    state = AppState(prefs);
    await state.completeOnboarding(
      UserPreferences(
        gender: '男',
        faceShape: '圆脸',
        headShape: '扁头',
        hairTexture: '细软塌',
        hairLength: '短发',
        occasion: '通勤',
      ),
    );
  });

  Widget wrap(Widget child) {
    return ChangeNotifierProvider<AppState>.value(
      value: state,
      child: MaterialApp(
        theme: themeFor(AppStyle.warm),
        home: child,
      ),
    );
  }

  Future<void> pumpScreen(WidgetTester tester, Widget child) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(wrap(child));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
  }

  testWidgets('首页在手机尺寸下无溢出', (WidgetTester tester) async {
    await pumpScreen(tester, const HomeScreen());
    expect(find.text('今天想换哪一种轮廓？'), findsOneWidget);
    expect(find.text('为你适配'), findsOneWidget);
  });

  testWidgets('发型库与筛选页可用', (WidgetTester tester) async {
    await pumpScreen(tester, const LibraryScreen());
    expect(find.text('发型库'), findsOneWidget);
    await pumpScreen(tester, const FilterScreen());
    expect(find.text('头型'), findsOneWidget);
    expect(find.text('发质'), findsOneWidget);
  });

  testWidgets('发型卡片在小屏与字体放大下无溢出', (WidgetTester tester) async {
    // 模拟图片中的小屏场景：瓦片高度不足时卡片底部不应溢出
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.15;
    addTearDown(tester.binding.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpScreen(tester, const LibraryScreen());
    expect(find.text('发型库'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('诊断页三个标签都能渲染', (WidgetTester tester) async {
    await pumpScreen(tester, const FitGuideScreen());
    expect(find.text('圆脸'), findsOneWidget);
    await tester.tap(find.text('头型'));
    await tester.pumpAndSettle();
    expect(find.text('扁头'), findsWidgets);
    await tester.tap(find.text('发质'));
    await tester.pumpAndSettle();
    expect(find.text('细软塌'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('脸型与头型详情页渲染', (WidgetTester tester) async {
    await pumpScreen(tester, const FitDetailScreen(kind: FitKind.face, id: 'round'));
    expect(find.text('圆脸'), findsWidgets);
    await pumpScreen(tester, const FitDetailScreen(kind: FitKind.head, id: 'flat'));
    expect(find.text('扁头'), findsWidgets);
    await pumpScreen(tester, const FitDetailScreen(kind: FitKind.texture, id: 'fine'));
    expect(find.text('细软塌'), findsWidgets);
  });

  testWidgets('造型细节清单可勾选', (WidgetTester tester) async {
    await pumpScreen(tester, const DetailChecklistScreen());
    expect(find.text('已确认 0 / 35'), findsOneWidget);
    await tester.tap(find.text(detailStages.first.points.first.title));
    await tester.pump();
    expect(find.text('已确认 1 / 35'), findsOneWidget);
  });

  testWidgets('详情页与制作流程可打开', (WidgetTester tester) async {
    await pumpScreen(tester, const HairstyleDetailScreen(hairstyleId: 'h-01'));
    expect(find.text('清爽纹理短发'), findsWidgets);
    await pumpScreen(tester, const HairstyleCraftScreen(hairstyleId: 'h-01'));
    await tester.scrollUntilVisible(
      find.textContaining('本阶段别漏掉'),
      280,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('本步计时'), findsOneWidget);
    expect(find.textContaining('本阶段别漏掉'), findsOneWidget);
  });

  testWidgets('搜索与收藏页渲染', (WidgetTester tester) async {
    await pumpScreen(tester, const SearchScreen());
    expect(find.textContaining('个结果'), findsOneWidget);
    await pumpScreen(tester, const FavoritesScreen());
    expect(find.text('收藏夹还是空的'), findsOneWidget);
    await pumpScreen(tester, const RecentViewsScreen());
    expect(find.text('还没有浏览记录'), findsOneWidget);
  });

  testWidgets('我的页面与档案编辑渲染', (WidgetTester tester) async {
    await pumpScreen(tester, const ProfileScreen());
    expect(find.text('我的型迹'), findsOneWidget);
    expect(find.text('我的适配档案'), findsOneWidget);
    await pumpScreen(tester, const PreferencesEditScreen());
    expect(find.text('编辑适配档案'), findsOneWidget);
  });

  testWidgets('底部导航可切换到诊断与我的', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'styletrace.consentVersion': kLegalVersion,
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(StyleTraceApp(prefs: prefs));
    await tester.pumpAndSettle();
    await tester.tap(find.text('稍后再说'));
    await tester.pumpAndSettle();
    expect(find.text('今天想换哪一种轮廓？'), findsOneWidget);

    await tester.tap(find.text('诊断'));
    await tester.pumpAndSettle();
    expect(find.text('适配诊断'), findsWidgets);

    await tester.tap(find.text('我的'));
    await tester.pumpAndSettle();
    expect(find.text('我的型迹'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('打卡录入页渲染', (WidgetTester tester) async {
    await pumpScreen(tester, const CheckInCaptureScreen());
    expect(find.textContaining('打卡'), findsWidgets);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:styletrace/compliance/legal_content.dart';
import 'package:styletrace/main.dart';
import 'package:styletrace/models.dart';
import 'package:styletrace/providers/app_state.dart';
import 'package:styletrace/screens/legal_screens.dart';
import 'package:styletrace/screens/user_screens.dart';
import 'package:styletrace/theme.dart';

void main() {
  Future<AppState> freshState() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return AppState(prefs);
  }

  Widget wrap(AppState state, Widget child) {
    return ChangeNotifierProvider<AppState>.value(
      value: state,
      child: MaterialApp(
        theme: themeFor(AppStyle.warm),
        home: child,
      ),
    );
  }

  testWidgets('首次启动展示隐私同意弹窗，未同意前不进入引导页', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(StyleTraceApp(prefs: prefs));
    await tester.pumpAndSettle();

    expect(find.text('欢迎使用型迹'), findsOneWidget);
    expect(find.text('隐私政策与用户协议'), findsOneWidget);
    expect(find.text('同意并继续'), findsOneWidget);
    expect(find.text('不同意并退出'), findsOneWidget);
    expect(find.text('我已阅读并同意《用户协议》与《隐私政策》'), findsOneWidget);
    // 空白复选框默认未勾选
    expect(find.byIcon(Icons.check_rounded), findsNothing);
    // 未同意前不出现引导页或首页
    expect(find.text('进入型迹'), findsNothing);
    expect(find.text('今天想换哪一种轮廓？'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('未勾选复选框时点击同意不会进入应用', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(StyleTraceApp(prefs: prefs));
    await tester.pumpAndSettle();
    await tester.tap(find.text('同意并继续'));
    await tester.pumpAndSettle();

    // 仍停留在同意页，且没有写入同意状态
    expect(find.text('欢迎使用型迹'), findsOneWidget);
    expect(find.text('稍后再说'), findsNothing);
    expect(prefs.getString('styletrace.consentVersion'), isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('勾选空白复选框并同意后进入引导页并持久化协议版本', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(StyleTraceApp(prefs: prefs));
    await tester.pumpAndSettle();
    // 勾选空白复选框：出现对勾
    await tester.tap(find.text('我已阅读并同意《用户协议》与《隐私政策》'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    await tester.tap(find.text('同意并继续'));
    await tester.pumpAndSettle();

    expect(find.text('稍后再说'), findsOneWidget);
    expect(prefs.getString('styletrace.consentVersion'), kLegalVersion);
    expect(tester.takeException(), isNull);
  });

  testWidgets('不同意并退出会先弹出确认框', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(StyleTraceApp(prefs: prefs));
    await tester.pumpAndSettle();
    await tester.tap(find.text('不同意并退出'));
    await tester.pumpAndSettle();

    expect(find.text('确定退出吗？'), findsOneWidget);
    await tester.tap(find.text('再想想'));
    await tester.pumpAndSettle();
    expect(find.text('欢迎使用型迹'), findsOneWidget);
    expect(prefs.getString('styletrace.consentVersion'), isNull);
  });

  testWidgets('协议版本升级后需要重新同意', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'styletrace.consentVersion': '2020-01-01',
      'styletrace.onboarded': true,
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(StyleTraceApp(prefs: prefs));
    await tester.pumpAndSettle();

    expect(find.text('欢迎使用型迹'), findsOneWidget);
    expect(find.text('今天想换哪一种轮廓？'), findsNothing);
  });

  testWidgets('同意弹窗的协议入口可打开内嵌协议页', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(StyleTraceApp(prefs: prefs));
    await tester.pumpAndSettle();

    await tester.tap(find.text('《隐私政策》'));
    await tester.pumpAndSettle();
    expect(find.text('型迹隐私政策'), findsWidgets);
    expect(find.text('引言'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('欢迎使用型迹'), findsOneWidget);

    await tester.tap(find.text('《用户协议》'));
    await tester.pumpAndSettle();
    expect(find.text('型迹用户协议'), findsWidgets);
    expect(find.text('协议的范围与接受'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('欢迎使用型迹'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('内嵌隐私政策与用户协议页渲染完整', (WidgetTester tester) async {
    final AppState state = await freshState();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(wrap(state, const LegalDocScreen(doc: privacyPolicy)));
    await tester.pump();
    expect(find.text('型迹隐私政策'), findsWidgets);
    expect(find.textContaining('版本 $kLegalVersionLabel'), findsWidgets);
    expect(find.text('引言'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(wrap(state, const LegalDocScreen(doc: userAgreement)));
    await tester.pump();
    expect(find.text('型迹用户协议'), findsWidgets);
    expect(find.text('协议的范围与接受'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('联系我们与问题反馈页展示邮箱与复制按钮', (WidgetTester tester) async {
    final AppState state = await freshState();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(wrap(state, const ContactScreen()));
    await tester.pump();
    expect(find.text('联系我们与问题反馈'), findsWidgets);
    expect(find.text(kContactEmail), findsOneWidget);
    expect(find.text('复制邮箱地址'), findsOneWidget);
    expect(find.text('常见问题'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('关于页展示应用信息并可打开协议全文', (WidgetTester tester) async {
    final AppState state = await freshState();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(wrap(state, const AboutScreen()));
    await tester.pump();
    expect(find.text(kAppDisplayName), findsWidgets);
    expect(find.text('$kAppVersionName（Build $kAppVersionCode）'), findsOneWidget);
    expect(find.text(kAppBundleName), findsOneWidget);
    final String librarySummary = '${state.hairstyles.length} 款 · 10 套工艺';
    expect(find.text(librarySummary), findsOneWidget);
    expect(find.text(kContactEmail), findsWidgets);
    // 关于页「开发者」与协议运营者使用同一主体名称，必须与 AGC 开发者信息一致
    expect(find.text('开发者'), findsOneWidget);
    expect(find.text(kAppOperator), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('隐私政策'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -140));
    await tester.pumpAndSettle();
    await tester.tap(find.text('隐私政策'));
    await tester.pumpAndSettle();
    expect(find.text('型迹隐私政策'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

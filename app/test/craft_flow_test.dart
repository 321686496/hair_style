import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:styletrace/craft_guides.dart';
import 'package:styletrace/models.dart';
import 'package:styletrace/providers/app_state.dart';
import 'package:styletrace/screens/core_screens.dart';
import 'package:styletrace/screens/craft_flow_screen.dart';
import 'package:styletrace/screens/craft_screen.dart';
import 'package:styletrace/theme.dart';
import 'package:styletrace/widgets/craft_diagram.dart';
import 'package:styletrace/widgets/craft_visuals.dart';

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

  test('所有工艺步骤图解都有标题与 4 条对应图例', () {
    const List<Color> palette = <Color>[dCoral, dSky, dMint, dAmber];
    for (final CraftGuide guide in craftGuides.values) {
      for (final CraftStep step in guide.steps) {
        final CraftDiagramSpec spec = buildCraftDiagramSpec(guide, step);
        expect(spec.title, isNotEmpty, reason: '${guide.id}/${step.title}');
        expect(spec.subtitle, isNotEmpty, reason: '${guide.id}/${step.title}');
        expect(spec.items.length, 4, reason: '${guide.id}/${step.title}');
        for (int i = 0; i < spec.items.length; i++) {
          final DiagramLegendItem item = spec.items[i];
          expect(item.number, i + 1, reason: '${guide.id}/${step.title}');
          expect(item.color, palette[i], reason: '${guide.id}/${step.title}');
          expect(item.title, isNotEmpty, reason: '${guide.id}/${step.title}');
          expect(item.detail, isNotEmpty, reason: '${guide.id}/${step.title}');
        }
      }
    }
  });

  testWidgets('沉浸式流程页渲染图解、图例与页码', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final Hairstyle hairstyle = state.hairstyleById('h-01')!;
    final CraftGuide guide = guideForHairstyle(hairstyle);
    final String total =
        guide.steps.length.toString().padLeft(2, '0');

    await tester.pumpWidget(wrap(const CraftFlowScreen(hairstyleId: 'h-01')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('沉浸式制作流程'), findsOneWidget);
    expect(find.text('1 / ${guide.steps.length}'), findsOneWidget);
    expect(find.text('STEP 01 / $total'), findsOneWidget);
    expect(find.text('从这一步开始制作'), findsOneWidget);
    expect(find.text('步骤图解 01'), findsOneWidget);
    expect(find.text('图例与图中编号一一对应'), findsWidgets);
    for (final DiagramLegendItem item in buildCraftDiagramSpec(
      guide,
      guide.steps.first,
    ).items) {
      expect(find.text('${item.number}'), findsWidgets);
    }
  });

  testWidgets('沉浸式流程可切换步骤并回传选中步骤', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final Hairstyle hairstyle = state.hairstyleById('h-01')!;
    final CraftGuide guide = guideForHairstyle(hairstyle);
    final int total = guide.steps.length;

    int? picked;
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (BuildContext context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  picked = await Navigator.of(context).push<int>(
                    MaterialPageRoute<int>(
                      builder: (_) => const CraftFlowScreen(
                        hairstyleId: 'h-01',
                        initialStep: 1,
                      ),
                    ),
                  );
                },
                child: const Text('打开沉浸式流程'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('打开沉浸式流程'));
    await tester.pumpAndSettle();
    expect(find.text('2 / $total'), findsOneWidget);

    await tester.tap(find.byTooltip('下一步'));
    await tester.pumpAndSettle();
    expect(find.text('3 / $total'), findsOneWidget);

    await tester.tap(find.text('从这一步开始制作'));
    await tester.pumpAndSettle();
    expect(picked, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('制作页不再用卡片图解，点击入口进入全屏沉浸式流程', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final Hairstyle hairstyle = state.hairstyleById('h-01')!;
    final CraftGuide guide = guideForHairstyle(hairstyle);

    await tester.pumpWidget(
      wrap(
        const HairstyleCraftScreen(hairstyleId: 'h-01', initialStep: 2),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(guide.steps[2].title), findsWidgets);
    expect(find.byType(CraftDiagramView), findsNothing);
    expect(find.textContaining('步骤图解'), findsNothing);
    expect(find.textContaining('全屏沉浸式流程图'), findsOneWidget);

    await tester.tap(find.textContaining('全屏沉浸式流程图'));
    await tester.pumpAndSettle();
    expect(find.byType(CraftFlowScreen), findsOneWidget);
    expect(find.byType(CraftDiagramView), findsOneWidget);
    expect(find.text('3 / ${guide.steps.length}'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('详情页点击开始制作直接进入全屏沉浸式流程', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      wrap(const HairstyleDetailScreen(hairstyleId: 'h-01')),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('开始制作'));
    await tester.pumpAndSettle();
    expect(find.byType(CraftFlowScreen), findsOneWidget);
    expect(find.byType(CraftDiagramView), findsOneWidget);
    expect(find.text('从这一步开始制作'), findsOneWidget);

    await tester.tap(find.text('从这一步开始制作'));
    await tester.pumpAndSettle();
    expect(find.byType(HairstyleCraftScreen), findsOneWidget);
    expect(find.byType(CraftDiagramView), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('发型详情页提供沉浸式流程入口', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      wrap(const HairstyleDetailScreen(hairstyleId: 'h-01')),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('沉浸式制作流程图'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('沉浸式制作流程图'));
    await tester.pumpAndSettle();
    expect(find.textContaining('沉浸式制作流程 ·'), findsOneWidget);
    expect(find.text('从这一步开始制作'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('所有步骤图解都能在制作页组件中完成绘制', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final List<Widget> views = <Widget>[];
    final Set<CraftDiagram> covered = <CraftDiagram>{};
    for (final CraftGuide guide in craftGuides.values) {
      for (int i = 0; i < guide.steps.length; i++) {
        final CraftStep step = guide.steps[i];
        if (covered.contains(step.diagram)) continue;
        covered.add(step.diagram);
        views.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: CraftDiagramView(guide: guide, step: step, index: i),
          ),
        );
      }
    }
    expect(covered.length, CraftDiagram.values.length);

    await tester.pumpWidget(
      wrap(
        SingleChildScrollView(
          child: Column(children: views),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('图例与图中编号一一对应'), findsNWidgets(views.length));
  });
}

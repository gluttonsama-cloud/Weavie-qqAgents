import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qq_prototype/screens/dynamic_list.dart';
import 'package:qq_prototype/state/app_state.dart';

void main() {
  Future<void> scrollToText(WidgetTester tester, String text) async {
    await tester.scrollUntilVisible(
      find.text(text),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('动态页：小沐多条动态显示设计图轻提示', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: MaterialApp(home: DynamicListScreen(onMenuTap: () {})),
      ),
    );

    await tester.pumpAndSettle();
    await scrollToText(tester, '小沐');

    expect(find.text('小沐'), findsOneWidget);
    expect(find.textContaining('终于报上了 AIGC 比赛了'), findsOneWidget);
    expect(find.byKey(const ValueKey('qzone_matcha_image_f0')), findsOneWidget);
    final xiaomuHint = find.byKey(const ValueKey('qzone_zhiyou_hint_f0'));
    expect(
      find.descendant(of: xiaomuHint, matching: find.text('这条动态有几件事可以记下')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: xiaomuHint, matching: find.text('记一下')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('qzone_hint_close_f0')), findsOneWidget);
    expect(find.text('帮我回'), findsNothing);
    expect(find.text('稍后'), findsNothing);
    expect(find.text('忽略'), findsNothing);
    expect(find.text('暂不回复'), findsNothing);
    expect(find.text('更自然'), findsNothing);
  });

  testWidgets('动态页：小沐记一下打开设计图底部确认面板并支持排除单条', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: MaterialApp(home: DynamicListScreen(onMenuTap: () {})),
      ),
    );

    await tester.pumpAndSettle();
    await scrollToText(tester, '小沐');
    final state = tester
        .element(find.byType(DynamicListScreen))
        .read<AppState>();
    final initialMemoryCount = state.memoriesForFriend('c11').length;

    final xiaomuHint = find.byKey(const ValueKey('qzone_zhiyou_hint_f0'));
    await tester.tap(
      find.descendant(of: xiaomuHint, matching: find.text('记一下')),
    );
    await tester.pumpAndSettle();

    final confirmPanel = find.byKey(
      const ValueKey('qzone_memory_confirm_panel'),
    );
    expect(confirmPanel, findsOneWidget);
    expect(find.text('帮你整理了几件事'), findsOneWidget);
    expect(find.text('来源：这条动态'), findsWidgets);
    expect(find.text('报名了 AIGC 比赛'), findsOneWidget);
    expect(find.text('这个月要赶作品'), findsOneWidget);
    expect(find.text('比赛结束后想去上海'), findsOneWidget);
    expect(find.text('喜欢抹茶拿铁'), findsOneWidget);
    expect(find.text('事件'), findsOneWidget);
    expect(find.text('近况'), findsOneWidget);
    expect(find.text('计划'), findsOneWidget);
    expect(find.text('喜好'), findsOneWidget);
    expect(find.byKey(const ValueKey('memory_save_current')), findsNothing);
    expect(find.text('确认记下 4 条'), findsOneWidget);

    await tester.tap(find.text('喜欢抹茶拿铁'));
    await tester.pumpAndSettle();

    expect(find.text('会记到 TA 的喜好里'), findsOneWidget);
    expect(find.text('编辑文字'), findsOneWidget);
    expect(find.text('不记这条'), findsOneWidget);
    await tester.tap(find.text('不记这条'));
    await tester.pumpAndSettle();

    expect(find.text('确认记下 3 条'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('qzone_memory_save_current')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('qzone_memory_save_current')));
    await tester.pumpAndSettle();

    expect(state.memoriesForFriend('c11'), hasLength(initialMemoryCount + 3));
    expect(find.text('已记下 3 条'), findsOneWidget);
    expect(find.text('查看'), findsOneWidget);
  });
}

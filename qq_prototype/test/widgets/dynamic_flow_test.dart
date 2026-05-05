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

  testWidgets('动态页：小雨低能量动态显示低压力动作组', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: MaterialApp(home: DynamicListScreen(onMenuTap: () {})),
      ),
    );

    await tester.pumpAndSettle();
    await scrollToText(tester, '今天真的累到不想说话。');

    expect(find.text('今天真的累到不想说话。'), findsOneWidget);
    expect(find.text('小雨刚发了低能量动态，适合轻轻关心一下。'), findsOneWidget);
    expect(find.text('记一下'), findsWidgets);
    expect(find.text('帮我回'), findsWidgets);
    expect(find.text('稍后'), findsWidgets);
    expect(find.text('忽略'), findsWidgets);
  });

  testWidgets('动态页：记一下打开复用的悬浮记忆卡组并逐条确认', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: MaterialApp(home: DynamicListScreen(onMenuTap: () {})),
      ),
    );

    await tester.pumpAndSettle();
    await scrollToText(tester, '今天真的累到不想说话。');
    final state = tester
        .element(find.byType(DynamicListScreen))
        .read<AppState>();
    expect(state.memoriesForFriend('c2'), isEmpty);

    final xiaoyuHint = find.ancestor(
      of: find.text('小雨刚发了低能量动态，适合轻轻关心一下。'),
      matching: find.byKey(const ValueKey('qzone_zhiyou_hint_f1')),
    );
    await tester.tap(
      find.descendant(of: xiaoyuHint, matching: find.text('记一下')),
    );
    await tester.pumpAndSettle();

    expect(find.text('心情状态'), findsOneWidget);
    expect(find.text('1 / 1'), findsOneWidget);
    expect(find.text('小雨刚发了低能量动态'), findsOneWidget);
    expect(find.byKey(const ValueKey('memory_save_current')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('memory_save_current')));
    await tester.pumpAndSettle();

    expect(state.memoriesForFriend('c2'), hasLength(1));
    expect(state.memoriesForFriend('c2').single.title, '小雨刚发了低能量动态');
  });

  testWidgets('动态页：帮我回打开 Action Dock，轻轻关心直接生成并显示微调', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: MaterialApp(home: DynamicListScreen(onMenuTap: () {})),
      ),
    );

    await tester.pumpAndSettle();
    await scrollToText(tester, '今天真的累到不想说话。');

    final xiaoyuHint = find.ancestor(
      of: find.text('小雨刚发了低能量动态，适合轻轻关心一下。'),
      matching: find.byKey(const ValueKey('qzone_zhiyou_hint_f1')),
    );
    await tester.tap(
      find.descendant(of: xiaoyuHint, matching: find.text('帮我回')),
    );
    await tester.pumpAndSettle();

    expect(find.text('想怎么关心一下？'), findsOneWidget);
    expect(find.text('轻轻关心'), findsOneWidget);
    expect(find.text('约个轻松活动'), findsOneWidget);
    expect(find.text('暂不回复'), findsOneWidget);

    await tester.tap(find.text('轻轻关心'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('更自然'), findsOneWidget);
    expect(find.text('更克制'), findsOneWidget);
    expect(find.text('稍微靠近'), findsOneWidget);
    expect(find.byKey(const ValueKey('dynamic_action_send')), findsOneWidget);
  });

  testWidgets('动态页：小雨邀约动作触发一次边界追问', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: MaterialApp(home: DynamicListScreen(onMenuTap: () {})),
      ),
    );

    await tester.pumpAndSettle();
    await scrollToText(tester, '今天真的累到不想说话。');

    final xiaoyuHint = find.ancestor(
      of: find.text('小雨刚发了低能量动态，适合轻轻关心一下。'),
      matching: find.byKey(const ValueKey('qzone_zhiyou_hint_f1')),
    );
    await tester.tap(
      find.descendant(of: xiaoyuHint, matching: find.text('帮我回')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('约个轻松活动'));
    await tester.pumpAndSettle();

    expect(find.text('这次邀约想留多少余地？'), findsOneWidget);
  });

  testWidgets('动态页：小林项目动态也由动态提示卡触发', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: MaterialApp(home: DynamicListScreen(onMenuTap: () {})),
      ),
    );

    await tester.pumpAndSettle();
    await scrollToText(tester, '答辩 PPT 初稿周五前得同步一下。');

    expect(find.text('答辩 PPT 初稿周五前得同步一下。'), findsOneWidget);
    expect(find.text('小林提到项目同步，可以顺手整理一下。'), findsOneWidget);
  });
}

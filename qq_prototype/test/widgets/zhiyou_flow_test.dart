import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qq_prototype/screens/chat_page.dart';
import 'package:qq_prototype/state/app_state.dart';

void main() {
  testWidgets('聊天记录链路：消息旁记一下进入轻确认卡', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: const MaterialApp(home: ChatPage(conversationId: 'conv_c1')),
      ),
    );

    await tester.pumpAndSettle();
    final state = tester.element(find.byType(ChatPage)).read<AppState>();

    expect(state.memoriesForFriend('c1'), isEmpty);
    expect(find.text('记一下'), findsOneWidget);
    expect(find.textContaining('要不要回一句生日祝福？'), findsNothing);

    await tester.tap(find.text('记一下'));
    await tester.pumpAndSettle();

    expect(find.text('织友会把这件事记到你的私有星图里'), findsOneWidget);
    expect(find.text('小陈生日将近'), findsOneWidget);
    expect(find.text('最近还在赶 AIGC 比赛'), findsOneWidget);
    expect(find.text('编辑'), findsOneWidget);
    expect(find.text('确认记下'), findsOneWidget);

    await tester.tap(find.text('确认记下'));
    await tester.pumpAndSettle();

    expect(find.text('已记到你的私有星图'), findsOneWidget);
    expect(state.memoriesForFriend('c1'), isNotEmpty);
  });

  testWidgets('聊天 AI 建议链路：织友按钮打开 Action Dock，不自动记录', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: const MaterialApp(home: ChatPage(conversationId: 'conv_c1')),
      ),
    );

    await tester.pumpAndSettle();
    final state = tester.element(find.byType(ChatPage)).read<AppState>();

    await tester.tap(find.byIcon(Icons.auto_awesome));
    await tester.pumpAndSettle();

    expect(find.textContaining('要不要回一句生日祝福？'), findsOneWidget);
    expect(find.text('A 轻松一点'), findsOneWidget);
    expect(find.text('B 走心一点'), findsOneWidget);
    expect(find.text('C 带上比赛梗'), findsOneWidget);
    expect(find.text('D 先不打扰'), findsOneWidget);
    expect(state.memoriesForFriend('c1'), isEmpty);

    await tester.tap(find.text('C 带上比赛梗'));
    await tester.pumpAndSettle();

    expect(find.textContaining('比赛和 ddl'), findsOneWidget);
    expect(find.text('更自然'), findsOneWidget);
    expect(find.text('更克制'), findsOneWidget);
    expect(find.text('稍微靠近'), findsOneWidget);
    expect(find.text('发送'), findsOneWidget);
    expect(state.memoriesForFriend('c1'), isEmpty);
  });

  testWidgets('无信号聊天：没有记录胶囊，织友按钮给克制反馈', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: const MaterialApp(home: ChatPage(conversationId: 'conv_c6')),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('记一下'), findsNothing);

    await tester.tap(find.byIcon(Icons.auto_awesome));
    await tester.pumpAndSettle();

    expect(find.text('暂时没有合适的建议'), findsOneWidget);
    expect(find.textContaining('要不要回一句生日祝福？'), findsNothing);
  });
}

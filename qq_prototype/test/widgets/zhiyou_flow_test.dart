import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qq_prototype/screens/chat_page.dart';
import 'package:qq_prototype/state/app_state.dart';

void main() {
  testWidgets('聊天记录链路：消息旁记一下打开悬浮记忆卡组', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: const MaterialApp(home: ChatPage(conversationId: 'conv_c1')),
      ),
    );

    await tester.pumpAndSettle();
    final state = tester.element(find.byType(ChatPage)).read<AppState>();
    final initialMemoryCount = state.memoriesForFriend('c1').length;

    expect(state.memoriesForFriend('c1'), hasLength(initialMemoryCount));
    expect(find.text('记一下'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.tap(find.text('记一下'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('重要日子'), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('小陈生日将近'), findsOneWidget);
    expect(find.text('生日当天可提醒你轻松祝福。'), findsOneWidget);
    expect(find.text('来自与小陈的聊天'), findsWidgets);
    expect(
      find.byKey(const ValueKey('memory_view_source_current')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('memory_ignore_current')), findsOneWidget);
    expect(find.byKey(const ValueKey('memory_edit_current')), findsOneWidget);
    expect(find.byKey(const ValueKey('memory_save_current')), findsOneWidget);
  });

  testWidgets('聊天记录卡组：背后露出的卡片高度与前卡保持一致', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: const MaterialApp(home: ChatPage(conversationId: 'conv_c1')),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('记一下'));
    await tester.pumpAndSettle();

    final frontHeight = tester
        .getSize(find.byKey(const ValueKey('memory_front_card')))
        .height;
    final peekHeight = tester
        .getSize(find.byKey(const ValueKey('memory_peek_card')))
        .height;

    expect((frontHeight - peekHeight).abs(), lessThanOrEqualTo(1));
  });

  testWidgets('聊天记录卡组：背后卡与前置卡使用同一套只读布局', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: const MaterialApp(home: ChatPage(conversationId: 'conv_c1')),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('记一下'));
    await tester.pumpAndSettle();

    final frontBox = tester.getTopLeft(
      find.byKey(const ValueKey('memory_front_card')),
    );
    final peekBox = tester.getTopLeft(
      find.byKey(const ValueKey('memory_peek_card')),
    );
    final frontTitleBox = tester.getTopLeft(find.text('小陈生日将近'));
    final peekTitleBox = tester.getTopLeft(find.text('小陈最近在赶 AIGC 比赛'));
    final frontSourceBox = tester.getTopLeft(
      find.byKey(const ValueKey('memory_source_current')),
    );
    final peekSourceBox = tester.getTopLeft(
      find.byKey(const ValueKey('memory_source_peek')),
    );
    final frontSaveBox = tester.getTopLeft(
      find.byKey(const ValueKey('memory_save_current')),
    );
    final peekSaveBox = tester.getTopLeft(
      find.byKey(const ValueKey('memory_save_peek')),
    );

    expect(
      (frontTitleBox.dy - frontBox.dy) - (peekTitleBox.dy - peekBox.dy),
      moreOrLessEquals(0, epsilon: 1),
    );
    expect(
      (frontSourceBox.dy - frontBox.dy) - (peekSourceBox.dy - peekBox.dy),
      moreOrLessEquals(0, epsilon: 1),
    );
    expect(
      (frontSaveBox.dy - frontBox.dy) - (peekSaveBox.dy - peekBox.dy),
      moreOrLessEquals(0, epsilon: 1),
    );
  });

  testWidgets('聊天记录卡组：记入当前卡后切到下一张且只保存一条', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: const MaterialApp(home: ChatPage(conversationId: 'conv_c1')),
      ),
    );

    await tester.pumpAndSettle();
    final state = tester.element(find.byType(ChatPage)).read<AppState>();
    final initialMemoryCount = state.memoriesForFriend('c1').length;

    await tester.tap(find.text('记一下'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('memory_save_current')));
    await tester.pumpAndSettle();

    expect(state.memoriesForFriend('c1'), hasLength(initialMemoryCount + 1));
    expect(state.memoriesForFriend('c1').last.title, '小陈生日将近');
    expect(find.text('近期事项'), findsOneWidget);
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('小陈最近在赶 AIGC 比赛'), findsOneWidget);
  });

  testWidgets('聊天记录卡组：修改态使用自然句 token 和时间提醒 chips', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: const MaterialApp(home: ChatPage(conversationId: 'conv_c1')),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('记一下'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('memory_edit_current')));
    await tester.pumpAndSettle();

    expect(find.text('记忆标题'), findsNothing);
    expect(find.text('补充说明'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('memory_friend_token')),
        matching: find.text('小陈'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('memory_event_token')),
        matching: find.text('生日'),
      ),
      findsOneWidget,
    );
    expect(find.text('下周三'), findsWidgets);
    expect(find.text('生日当天'), findsOneWidget);
    expect(find.text('不设时间'), findsOneWidget);
    expect(find.text('选日期'), findsOneWidget);
    expect(find.text('当天提醒'), findsOneWidget);
    expect(find.text('提前一天'), findsOneWidget);
    expect(find.text('仅记录'), findsOneWidget);
    expect(find.text('保存并记入'), findsOneWidget);

    await tester.tap(find.text('不设时间'));
    await tester.pumpAndSettle();

    final timeToken = find.byKey(const ValueKey('memory_time_token'));
    expect(timeToken, findsOneWidget);
    expect(
      find.descendant(of: timeToken, matching: find.text('不设时间')),
      findsOneWidget,
    );
  });

  testWidgets('聊天记录卡组：第二张近期事项编辑态展示关系和事项 token', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: const MaterialApp(home: ChatPage(conversationId: 'conv_c1')),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('记一下'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('memory_save_current')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('memory_edit_current')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('memory_friend_token')),
        matching: find.text('小陈'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('memory_topic_token')),
        matching: find.text('AIGC 比赛'),
      ),
      findsOneWidget,
    );
    expect(find.text('仅记录'), findsOneWidget);
    expect(find.text('选日期'), findsNothing);
  });

  testWidgets('聊天记录卡组：查看原文会高亮触发消息', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: const MaterialApp(home: ChatPage(conversationId: 'conv_c1')),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('记一下'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('memory_view_source_current')));
    await tester.pump();

    expect(
      find.byKey(const ValueKey('highlighted_source_message')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('highlighted_source_message')),
        matching: find.textContaining('下周三我生日'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('聊天记录卡组：第二张卡查看原文仍定位到证据消息', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: const MaterialApp(home: ChatPage(conversationId: 'conv_c1')),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('记一下'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('memory_save_current')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('memory_view_source_current')));
    await tester.pump();

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('highlighted_source_message')),
        matching: find.textContaining('下周三我生日'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('聊天记录卡组：卡片全部处理后清除原文高亮', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: const MaterialApp(home: ChatPage(conversationId: 'conv_c1')),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('记一下'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('memory_view_source_current')));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('highlighted_source_message')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('memory_ignore_current')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('memory_ignore_current')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('highlighted_source_message')),
      findsNothing,
    );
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
    final initialMemoryCount = state.memoriesForFriend('c1').length;

    await tester.tap(find.byIcon(Icons.auto_awesome));
    await tester.pumpAndSettle();

    expect(find.text('想怎么祝福小陈？'), findsOneWidget);
    expect(find.text('轻松一点'), findsOneWidget);
    expect(find.text('走心一点'), findsOneWidget);
    expect(find.text('带上比赛梗'), findsOneWidget);
    expect(find.text('发个表情包'), findsOneWidget);
    expect(find.text('暂不回复'), findsOneWidget);
    expect(state.memoriesForFriend('c1'), hasLength(initialMemoryCount));

    await tester.tap(find.text('带上比赛梗'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));

    final input = tester.widget<EditableText>(find.byType(EditableText));
    expect(input.controller.text, contains('比赛'));
    final originalDraftText = input.controller.text;
    expect(find.text('更自然'), findsOneWidget);
    expect(find.text('更克制'), findsOneWidget);
    expect(find.text('稍微靠近'), findsOneWidget);
    expect(find.byKey(const ValueKey('action_dock_send')), findsOneWidget);
    expect(state.memoriesForFriend('c1'), hasLength(initialMemoryCount));

    await tester.tap(find.text('更自然'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    final naturalInput = tester.widget<EditableText>(find.byType(EditableText));
    expect(naturalInput.controller.text, contains('给自己放个小假'));
    expect(naturalInput.controller.text, isNot(contains(originalDraftText)));
    final naturalDraftText = naturalInput.controller.text;

    await tester.tap(find.text('更克制'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    final restrainedInput = tester.widget<EditableText>(
      find.byType(EditableText),
    );
    expect(restrainedInput.controller.text, contains('今天先好好休息一下'));
    expect(
      restrainedInput.controller.text,
      isNot(contains(naturalDraftText)),
    );
  });

  testWidgets('聊天 AI 建议链路：表情包草稿不显示文字微调', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: const MaterialApp(home: ChatPage(conversationId: 'conv_c1')),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.auto_awesome));
    await tester.pumpAndSettle();
    await tester.tap(find.text('发个表情包'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));

    final input = tester.widget<EditableText>(find.byType(EditableText));
    expect(input.controller.text, '[生日快乐表情包]');
    expect(find.text('更自然'), findsNothing);
    expect(find.text('更克制'), findsNothing);
    expect(find.text('稍微靠近'), findsNothing);
    expect(find.byKey(const ValueKey('action_dock_send')), findsOneWidget);
  });

  testWidgets('聊天 AI 建议链路：张老师微调保持正式沟通文本', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: const MaterialApp(home: ChatPage(conversationId: 'conv_c5')),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.auto_awesome));
    await tester.pumpAndSettle();

    expect(find.text('想怎么回复张老师？'), findsOneWidget);
    await tester.tap(find.text('礼貌追问要求'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('更克制'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));

    final input = tester.widget<EditableText>(find.byType(EditableText));
    expect(input.controller.text, '收到老师。想确认一下，实验报告中的复杂度分析是否需要单独成节？');
    expect(input.controller.text, isNot(contains('不用急着回')));
    expect(input.controller.text, isNot(contains('生日')));
    expect(find.byKey(const ValueKey('action_dock_send')), findsOneWidget);
  });

  testWidgets('聊天 AI 建议链路：暂不回复关闭 dock 不生成草稿', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: const MaterialApp(home: ChatPage(conversationId: 'conv_c1')),
      ),
    );

    await tester.pumpAndSettle();
    final state = tester.element(find.byType(ChatPage)).read<AppState>();
    final initialMemoryCount = state.memoriesForFriend('c1').length;

    await tester.tap(find.byIcon(Icons.auto_awesome));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('action_dock_skip')));
    await tester.pumpAndSettle();

    expect(find.text('想怎么祝福小陈？'), findsNothing);
    final input = tester.widget<EditableText>(find.byType(EditableText));
    expect(input.controller.text, isEmpty);
    expect(state.memoriesForFriend('c1'), hasLength(initialMemoryCount));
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
    expect(find.text('想怎么祝福小陈？'), findsNothing);
  });

  testWidgets('阿杰久未联系：进入聊天直接展示卡片且不显示记一下胶囊', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: const MaterialApp(home: ChatPage(conversationId: 'conv_c4')),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('记一下'), findsNothing);
    expect(find.text('心情状态'), findsOneWidget);
    expect(find.text('已经 21 天没有联系了'), findsOneWidget);
    expect(find.text('1 / 1'), findsOneWidget);
  });

  testWidgets('阿杰旧聊天时间显示 4 月 14 日', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: const MaterialApp(home: ChatPage(conversationId: 'conv_c4')),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('4月14日'), findsWidgets);
    expect(find.text('7:47'), findsNothing);
    expect(find.text('9:47'), findsNothing);
  });
}

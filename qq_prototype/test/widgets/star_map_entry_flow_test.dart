import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qq_prototype/screens/main_tab_screen.dart';
import 'package:qq_prototype/screens/person_card_screen.dart';
import 'package:qq_prototype/state/app_state.dart';

void main() {
  Future<void> pumpStable(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2400));
    await tester.pump();
  }

  Future<void> pumpMain(WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: const MaterialApp(home: MainTabScreen()),
      ),
    );
    await pumpStable(tester);
  }

  Finder scrollableIn(Key key) {
    return find
        .descendant(of: find.byKey(key), matching: find.byType(Scrollable))
        .first;
  }

  testWidgets('联系人页顶部主入口进入浅色星图首页', (tester) async {
    await pumpMain(tester);

    await tester.tap(find.text('联系人'));
    await pumpStable(tester);

    expect(find.text('我的星图'), findsOneWidget);
    expect(find.text('最近与你有关'), findsOneWidget);

    await tester.tap(find.text('我的星图'));
    await pumpStable(tester);

    expect(find.text('星图'), findsWidgets);
    expect(find.text('今天与你有关'), findsOneWidget);
    expect(find.text('与你有关'), findsWidgets);
    expect(find.text('我的节点'), findsOneWidget);
    expect(find.text('主题'), findsOneWidget);
    expect(find.text('建议'), findsOneWidget);
  });

  testWidgets('消息页轻提示进入星图并可展开节点聚焦小雨', (tester) async {
    await pumpMain(tester);

    expect(find.textContaining('与你有关：AIGC 比赛 ddl 将近'), findsOneWidget);

    await tester.tap(find.text('查看星图'));
    await pumpStable(tester);

    await tester.scrollUntilVisible(
      find.text('点击展开关系星图'),
      220,
      scrollable: scrollableIn(const ValueKey('star_home_scroll')),
    );
    await pumpStable(tester);
    expect(find.text('点击展开关系星图'), findsOneWidget);
    await tester.tap(find.text('点击展开关系星图'));
    await pumpStable(tester);

    expect(find.text('有事相关'), findsOneWidget);
    expect(find.text('最近点亮'), findsOneWidget);
    expect(find.text('全部'), findsOneWidget);
    expect(find.text('同学'), findsWidgets);
    expect(find.text('朋友'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('star_node_c2')),
      220,
      scrollable: scrollableIn(const ValueKey('star_home_scroll')),
    );
    await pumpStable(tester);
    expect(find.byKey(const ValueKey('star_node_c2')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('star_node_c2')));
    await pumpStable(tester);
    await tester.scrollUntilVisible(
      find.text('星图建议'),
      220,
      scrollable: scrollableIn(const ValueKey('star_home_scroll')),
    );
    await pumpStable(tester);

    expect(find.text('小雨'), findsWidgets);
    expect(find.text('星图建议'), findsOneWidget);
    expect(find.text('查看人物卡'), findsOneWidget);
  });

  testWidgets('星图内主题页和建议页展示基础内容', (tester) async {
    await pumpMain(tester);

    await tester.tap(find.text('查看星图'));
    await pumpStable(tester);
    await tester.tap(find.text('主题'));
    await pumpStable(tester);

    expect(find.text('主题概览 · 4 个'), findsOneWidget);
    expect(find.text('AIGC 比赛'), findsOneWidget);
    expect(find.text('课程作业'), findsOneWidget);
    expect(find.text('项目答辩'), findsOneWidget);

    await tester.tap(find.text('AIGC 比赛'));
    await pumpStable(tester);
    expect(find.text('围绕比赛留下的人、记忆与事项'), findsOneWidget);
    expect(find.text('相关人物'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('最近记忆'),
      220,
      scrollable: scrollableIn(const ValueKey('star_theme_detail_scroll')),
    );
    await pumpStable(tester);
    expect(find.text('最近记忆'), findsOneWidget);
    expect(find.text('待处理'), findsOneWidget);
    expect(find.text('整理比赛作品说明'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('查看人物'),
      220,
      scrollable: scrollableIn(const ValueKey('star_theme_detail_scroll')),
    );
    await pumpStable(tester);
    expect(find.text('查看人物'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new).first);
    await pumpStable(tester);

    await tester.scrollUntilVisible(
      find.text('生日纪念'),
      220,
      scrollable: scrollableIn(const ValueKey('star_theme_scroll')),
    );
    await pumpStable(tester);
    expect(find.text('生日纪念'), findsOneWidget);

    await tester.tap(find.text('建议'));
    await pumpStable(tester);

    expect(find.text('优先处理'), findsOneWidget);
    expect(find.text('可以先联系'), findsOneWidget);
    expect(find.text('去处理'), findsOneWidget);
    expect(find.text('去联系'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('星图建议'),
      220,
      scrollable: scrollableIn(const ValueKey('star_suggestion_scroll')),
    );
    await pumpStable(tester);
    expect(find.text('星图建议'), findsOneWidget);
    expect(find.text('查看人物'), findsOneWidget);
    expect(find.text('生成祝福'), findsOneWidget);
  });

  testWidgets('人物卡提供在星图中查看回流入口', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>(
        create: (_) => AppState(),
        child: const MaterialApp(home: PersonCardScreen(friendId: 'c1')),
      ),
    );
    await pumpStable(tester);

    expect(find.text('在星图中查看'), findsOneWidget);

    await tester.ensureVisible(find.text('在星图中查看'));
    await pumpStable(tester);
    await tester.tap(find.widgetWithText(OutlinedButton, '在星图中查看'));
    await pumpStable(tester);
    await tester.scrollUntilVisible(
      find.text('星图建议'),
      220,
      scrollable: scrollableIn(const ValueKey('star_home_scroll')),
    );
    await pumpStable(tester);

    expect(find.text('星图'), findsWidgets);
    expect(find.text('小陈'), findsWidgets);
    expect(find.text('星图建议'), findsOneWidget);
  });
}

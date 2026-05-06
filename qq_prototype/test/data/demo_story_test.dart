import 'package:flutter_test/flutter_test.dart';
import 'package:qq_prototype/state/app_state.dart';

void main() {
  group('unified demo story', () {
    test('exposes the 8 core campus social demo threads', () {
      final state = AppState();

      expect(
        state.contacts.map((contact) => contact.name),
        containsAll(['小陈', '小雨', '小林', '阿杰', '张老师', '妈妈', '小红', '小沐']),
      );
      expect(state.getConversationById('conv_c1'), isNotNull);
      expect(state.getConversationById('conv_c2'), isNotNull);
      expect(state.getConversationById('conv_c3'), isNotNull);
      expect(state.getConversationById('conv_c4'), isNotNull);
      expect(state.getConversationById('conv_c5'), isNotNull);
      expect(state.getConversationById('conv_c6'), isNotNull);
      expect(state.getConversationById('grp_1'), isNotNull);
      expect(state.feedPosts.map((post) => post.author.name), contains('小沐'));
    });

    test(
      'star map projections are sourced from the same named demo people',
      () {
        final state = AppState();

        final todayText = state.starMapTodayItems
            .map((item) => '${item.title} ${item.subtitle} ${item.friendId}')
            .join('\n');
        expect(todayText, contains('数据结构实验报告'));
        expect(todayText, contains('小陈生日'));
        expect(todayText, contains('答辩 PPT'));
        expect(todayText, contains('小雨'));
        expect(todayText, contains('阿杰'));
        expect(todayText, isNot(contains('阿豪')));

        expect(state.starMapThemes.map((theme) => theme.title), [
          'AIGC 比赛',
          '课程作业',
          '项目答辩',
          '生日纪念',
        ]);

        final suggestionText = state.starMapSuggestions
            .map((suggestion) => '${suggestion.title} ${suggestion.detail}')
            .join('\n');
        expect(suggestionText, contains('张老师'));
        expect(suggestionText, contains('小林'));
        expect(suggestionText, contains('小雨'));
        expect(suggestionText, contains('小陈'));
        expect(suggestionText, contains('阿杰'));
        expect(suggestionText, isNot(contains('阿豪')));
      },
    );

    test('person cards for extended demo people have story-backed content', () {
      final state = AppState();

      expect(state.personCardForFriend('c5').summary, contains('数据结构'));
      expect(state.personCardForFriend('c6').summary, contains('家人'));
      expect(state.personCardForFriend('c8').summary, contains('摄影'));
      expect(state.personCardForFriend('c11').summary, contains('AIGC'));
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:qq_prototype/models/detected_signal.dart';
import 'package:qq_prototype/models/action_guide.dart';
import 'package:qq_prototype/models/qzone_dynamic.dart';
import 'package:qq_prototype/models/conversation.dart';
import 'package:qq_prototype/models/message.dart';
import 'package:qq_prototype/models/contact.dart';
import 'package:flutter/material.dart';
import 'package:qq_prototype/services/signal_detector.dart';

void main() {
  late SignalDetector detector;

  setUp(() {
    detector = SignalDetector();
  });

  group('detectForConversation', () {
    test('小陈聊天应返回 3 个信号（生日、AIGC 话题、赶比赛）', () {
      final conv = Conversation(
        id: 'conv_c1',
        type: ConversationType.private_,
        contact: Contact(
          id: 'c1',
          name: '小陈',
          avatarLetter: 'C',
          themeColor: Colors.amber,
          group: '大学同学',
          relationType: RelationType.friend,
        ),
        messages: [
          Message(
            text: '下周三我生日，不过估计还在赶 AIGC 比赛。',
            isMe: false,
            senderName: '小陈',
            timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
          ),
          Message(
            text: '这么惨？那到时候必须吃顿好的。',
            isMe: true,
            timestamp: DateTime.now().subtract(const Duration(minutes: 28)),
          ),
          Message(
            text: '哈哈，先活过这周再说。',
            isMe: false,
            senderName: '小陈',
            timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
          ),
        ],
      );

      final signals = detector.detectForConversation(conv);
      expect(signals.length, 3);

      final birthday = signals.firstWhere((s) => s.type == SignalType.birthday);
      expect(birthday.summary, contains('小陈'));
      expect(birthday.summary, contains('生日'));
      expect(birthday.sensitivity, SensitivityLevel.low);
      expect(birthday.confidence, 0.95);
      expect(birthday.suggestedScenario, ActionScenario.birthdayCare);

      final topic = signals.firstWhere((s) => s.type == SignalType.topic);
      expect(topic.summary, contains('AIGC'));

      final event = signals.firstWhere((s) => s.type == SignalType.event);
      expect(event.summary, contains('赶比赛'));
    });

    test('阿杰聊天应返回久未联系信号', () {
      final conv = Conversation(
        id: 'conv_c4',
        type: ConversationType.private_,
        contact: Contact(
          id: 'c4',
          name: '阿杰',
          avatarLetter: 'J',
          themeColor: Colors.blueGrey,
          group: '朋友',
          relationType: RelationType.friend,
        ),
        messages: [
          Message(
            text: '上次那个游戏更新你看了吗？',
            isMe: false,
            senderName: '阿杰',
            timestamp: DateTime.now().subtract(
              const Duration(days: 21, hours: 2),
            ),
          ),
          Message(
            text: '还没，感觉这次改动挺多。',
            isMe: true,
            timestamp: DateTime.now().subtract(const Duration(days: 21)),
          ),
        ],
      );

      final signals = detector.detectForConversation(conv);
      final reconnect = signals.where((s) => s.type == SignalType.reconnect);
      expect(reconnect.length, 1);
      expect(reconnect.first.suggestedScenario, ActionScenario.reconnect);
    });

    test('张老师聊天应返回课程 DDL 事项信号', () {
      final conv = Conversation(
        id: 'conv_c5',
        type: ConversationType.private_,
        contact: Contact(
          id: 'c5',
          name: '张老师',
          avatarLetter: 'Z',
          themeColor: Colors.indigo,
          group: '老师',
          relationType: RelationType.teacher,
        ),
        messages: [
          Message(
            text: '数据结构实验报告周五 23:59 前提交，注意别压到最后。',
            isMe: false,
            senderName: '张老师',
          ),
        ],
      );

      final signals = detector.detectForConversation(conv);
      final ddl = signals.where((signal) => signal.type == SignalType.project);

      expect(ddl.length, 1);
      expect(ddl.first.summary, '课程事项：数据结构实验报告周五截止');
      expect(ddl.first.sensitivity, SensitivityLevel.low);
      expect(ddl.first.suggestedScenario, ActionScenario.projectSync);
    });

    test('普通无关聊天应返回空数组', () {
      final conv = Conversation(
        id: 'conv_test',
        type: ConversationType.private_,
        contact: Contact(
          id: 'c99',
          name: '路人',
          avatarLetter: 'R',
          themeColor: Colors.grey,
          group: '其他',
          relationType: RelationType.friend,
        ),
        messages: [
          Message(text: '你好', isMe: false, senderName: '路人'),
          Message(text: '你好呀', isMe: true),
        ],
      );

      final signals = detector.detectForConversation(conv);
      expect(signals, isEmpty);
    });
  });

  group('detectForDynamic', () {
    test('小雨低能量动态应返回 1 个情绪信号和 lightCare 场景', () {
      final dynamic = QzoneDynamic(
        id: 'f1',
        friendId: 'c2',
        friendName: '小雨',
        avatar: 'Y',
        content: '今天真的累到不想说话。',
        publishedAt: DateTime.now(),
        detectedMemoryIds: [],
        isWoven: false,
      );

      final signals = detector.detectForDynamic(dynamic);
      expect(signals.length, 1);
      expect(signals.first.type, SignalType.emotion);
      expect(signals.first.suggestedScenario, ActionScenario.lightCare);
      expect(signals.first.sensitivity, SensitivityLevel.medium);
    });

    test('小林项目动态应返回 1 个项目信号和 projectSync 场景', () {
      final dynamic = QzoneDynamic(
        id: 'f2',
        friendId: 'c3',
        friendName: '小林',
        avatar: 'L',
        content: '答辩 PPT 初稿周五前得同步一下。',
        publishedAt: DateTime.now(),
        detectedMemoryIds: [],
        isWoven: false,
      );

      final signals = detector.detectForDynamic(dynamic);
      expect(signals.length, 1);
      expect(signals.first.type, SignalType.project);
      expect(signals.first.suggestedScenario, ActionScenario.projectSync);
    });

    test('小陈 AIGC ddl 动态应返回 event 信号', () {
      final dynamic = QzoneDynamic(
        id: 'f3',
        friendId: 'c1',
        friendName: '小陈',
        avatar: 'C',
        content: 'AIGC 比赛 ddl 又近了一点。',
        publishedAt: DateTime.now(),
        detectedMemoryIds: [],
        isWoven: false,
      );

      final signals = detector.detectForDynamic(dynamic);
      final event = signals.where((s) => s.type == SignalType.event);
      expect(event.length, 1);
      expect(event.first.summary, contains('AIGC'));
    });

    test('普通无关动态应返回空数组', () {
      final dynamic = QzoneDynamic(
        id: 'f99',
        friendId: 'c99',
        friendName: '路人',
        avatar: 'R',
        content: '天气不错。',
        publishedAt: DateTime.now(),
        detectedMemoryIds: [],
        isWoven: false,
      );

      final signals = detector.detectForDynamic(dynamic);
      expect(signals, isEmpty);
    });
  });
}

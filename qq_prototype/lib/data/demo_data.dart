import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../models/conversation.dart';
import '../models/message.dart';
import '../models/feed_post.dart';

class DemoData {
  static List<Contact> get contacts => [
      Contact(
        id: 'c1',
        name: '小陈',
        avatarLetter: 'C',
        themeColor: Colors.amber,
        group: '大学同学',
        relationType: RelationType.friend,
        signature: '手机在线 - WiFi',
      ),
    Contact(
      id: 'c2',
      name: '小雨',
      avatarLetter: 'Y',
      themeColor: Colors.pinkAccent,
      group: '朋友',
      relationType: RelationType.crush,
      signature: '音乐爱好者',
    ),
    Contact(
      id: 'c3',
      name: '小林',
      avatarLetter: 'L',
      themeColor: Colors.teal,
      group: '大学同学',
      relationType: RelationType.projectTeammate,
      signature: '代码狂人',
    ),
    Contact(
      id: 'c4',
      name: '阿杰',
      avatarLetter: 'J',
      themeColor: Colors.blueGrey,
      group: '朋友',
      relationType: RelationType.friend,
      onlineStatus: OnlineStatus.offline,
      signature: '21天未联系',
    ),
    Contact(
      id: 'c5',
      name: '张老师',
      avatarLetter: 'Z',
      themeColor: Colors.indigo,
      group: '老师',
      relationType: RelationType.teacher,
      signature: '数据结构与算法',
    ),
    Contact(
      id: 'c6',
      name: '妈妈',
      avatarLetter: 'M',
      themeColor: Colors.red,
      group: '家人',
      relationType: RelationType.family,
      signature: '',
    ),
    Contact(
      id: 'c7',
      name: '小明',
      avatarLetter: 'M',
      themeColor: Colors.green,
      group: '大学同学',
      relationType: RelationType.classmate,
      signature: '篮球少年',
    ),
    Contact(
      id: 'c8',
      name: '小红',
      avatarLetter: 'H',
      themeColor: Colors.orange,
      group: '大学同学',
      relationType: RelationType.friend,
      signature: '摄影达人',
    ),
    Contact(
      id: 'c9',
      name: '大伟',
      avatarLetter: 'W',
      themeColor: Colors.brown,
      group: '同事',
      relationType: RelationType.colleague,
      signature: '实习中',
    ),
    Contact(
      id: 'c10',
      name: '小美',
      avatarLetter: 'M',
      themeColor: Colors.purple,
      group: '朋友',
      relationType: RelationType.friend,
      onlineStatus: OnlineStatus.offline,
      signature: '旅行博主',
    ),
    Contact(
      id: 'c11',
      name: '小沐',
      avatarLetter: 'M',
      themeColor: Colors.deepOrange,
      group: '朋友',
      relationType: RelationType.friend,
      signature: '正在赶 AIGC 比赛',
    ),
  ];

  static List<Conversation> getConversations(List<Contact> contacts) {
    final c1 = contacts[0]; // 小陈
    final c2 = contacts[1]; // 小雨
    final c3 = contacts[2]; // 小林
    final c4 = contacts[3]; // 阿杰
    final c6 = contacts[5]; // 妈妈
    final c8 = contacts[7]; // 小红

    return [
      Conversation(
        id: 'conv_c1',
        type: ConversationType.private_,
        contact: c1,
        unreadCount: 0,
        messages: [
          Message(
            id: 'msg_c1_birthday_aigc',
            text: '下周三我生日，不过估计还在赶 AIGC 比赛。',
            isMe: false,
            senderName: '小陈',
            timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
          ),
          Message(
            id: 'msg_c1_user_reply_food',
            text: '这么惨？那到时候必须吃顿好的。',
            isMe: true,
            timestamp: DateTime.now().subtract(const Duration(minutes: 28)),
          ),
          Message(
            id: 'msg_c1_alive_week',
            text: '哈哈，先活过这周再说。',
            isMe: false,
            senderName: '小陈',
            timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
          ),
        ],
      ),
      Conversation(
        id: 'conv_c4',
        type: ConversationType.private_,
        contact: c4,
        unreadCount: 0,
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
      ),
      Conversation(
        id: 'conv_c2',
        type: ConversationType.private_,
        contact: c2,
        unreadCount: 0,
        messages: [
          Message(
            text: '周末那个歌单我听了，还挺舒服。',
            isMe: false,
            senderName: '小雨',
            timestamp: DateTime.now().subtract(const Duration(hours: 2)),
          ),
          Message(
            text: '对吧，我也觉得适合晚上听。',
            isMe: true,
            timestamp: DateTime.now().subtract(
              const Duration(hours: 1, minutes: 50),
            ),
          ),
        ],
      ),
      Conversation(
        id: 'conv_c3',
        type: ConversationType.private_,
        contact: c3,
        unreadCount: 0,
        messages: [
          Message(
            text: '答辩素材我先整理一版。',
            isMe: false,
            senderName: '小林',
            timestamp: DateTime.now().subtract(const Duration(hours: 3)),
          ),
          Message(
            text: '好，我这边看 PPT 结构。',
            isMe: true,
            timestamp: DateTime.now().subtract(
              const Duration(hours: 2, minutes: 50),
            ),
          ),
        ],
      ),
      Conversation(
        id: 'conv_c6',
        type: ConversationType.private_,
        contact: c6,
        unreadCount: 0,
        messages: [
          Message(
            text: '妈，晚上吃什么？',
            isMe: true,
            timestamp: DateTime.now().subtract(const Duration(days: 1)),
          ),
          Message(
            text: '红烧排骨，早点回来。',
            isMe: false,
            senderName: '妈妈',
            timestamp: DateTime.now().subtract(const Duration(hours: 23)),
          ),
        ],
      ),
      Conversation(
        id: 'grp_1',
        type: ConversationType.group,
        unreadCount: 3,
        groupInfo: GroupInfo(
          id: 'grp_1',
          name: 'AIGC 比赛项目组',
          themeColor: Colors.deepPurple,
          members: [c1, c3, c8],
          announcement: '比赛截止日期：5月15日，加油！',
        ),
        messages: [
          Message(
            text: '大家进度怎么样？',
            isMe: true,
            timestamp: DateTime.now().subtract(const Duration(hours: 5)),
          ),
          Message(
            text: '我这边模型训练差不多了。',
            isMe: false,
            senderName: '小陈',
            senderId: 'c1',
            timestamp: DateTime.now().subtract(
              const Duration(hours: 4, minutes: 30),
            ),
          ),
          Message(
            text: '前端页面还需要两天。',
            isMe: false,
            senderName: '小红',
            senderId: 'c8',
            timestamp: DateTime.now().subtract(const Duration(hours: 4)),
          ),
          Message(
            text: '答辩 PPT 初稿周五前得同步一下。',
            isMe: false,
            senderName: '小林',
            senderId: 'c3',
            timestamp: DateTime.now().subtract(const Duration(hours: 3)),
          ),
        ],
      ),
    ];
  }

  static List<FeedPost> getFeedPosts(List<Contact> contacts) {
    final c1 = contacts[0]; // 小陈
    final c2 = contacts[1]; // 小雨
    final c3 = contacts[2]; // 小林
    final c11 = contacts[10]; // 小沐

    return [
      FeedPost(
        id: 'f0',
        author: c11,
        content: '终于报上了 AIGC 比赛了，这个月要熬夜赶作品。等结束了想去上海玩几天，顺便喝我最近超爱的抹茶拿铁~',
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        hasImage: true,
        likeCount: 326,
        likedByNames: ['小可爱', '阿宁', '树袋熊'],
      ),
      FeedPost(
        id: 'f1',
        author: c2,
        content: '今天真的累到不想说话。',
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
        likeCount: 3,
        likedByNames: ['小陈', '小美', '阿杰'],
      ),
      FeedPost(
        id: 'f2',
        author: c3,
        content: '答辩 PPT 初稿周五前得同步一下。',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        likeCount: 5,
      ),
      FeedPost(
        id: 'f3',
        author: c1,
        content: 'AIGC 比赛 ddl 又近了一点。',
        timestamp: DateTime.now().subtract(const Duration(hours: 8)),
        likeCount: 20,
        likedByNames: ['小林', '小红', '阿杰', '小雨'],
      ),
    ];
  }
}

import 'package:flutter/material.dart';

import '../agent/person_card_view_model.dart';
import '../models/contact.dart';
import '../models/conversation.dart';
import '../models/feed_post.dart';
import '../models/message.dart';
import '../models/social_memory.dart';

class DemoStarMapItem {
  final String tag;
  final String title;
  final String subtitle;
  final String friendId;

  const DemoStarMapItem({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.friendId,
  });
}

class DemoStarMapTheme {
  final String title;
  final String subtitle;
  final IconData icon;
  final String stats;

  const DemoStarMapTheme({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.stats,
  });
}

class DemoThemePerson {
  final String friendId;
  final String role;

  const DemoThemePerson({required this.friendId, required this.role});
}

class DemoThemeMemory {
  final IconData icon;
  final String title;
  final String timeLabel;

  const DemoThemeMemory({
    required this.icon,
    required this.title,
    required this.timeLabel,
  });
}

class DemoThemeTodo {
  final String title;
  final String dueLabel;

  const DemoThemeTodo({required this.title, required this.dueLabel});
}

class DemoStarMapThemeDetail {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<DemoThemePerson> people;
  final List<String> chips;
  final String memoryCount;
  final String personCount;
  final String todoCount;
  final String reminderCount;
  final List<DemoThemeMemory> memories;
  final List<DemoThemeTodo> todos;
  final String suggestionTitle;
  final String suggestionDetail;
  final String primaryAction;

  const DemoStarMapThemeDetail({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.people,
    required this.chips,
    required this.memoryCount,
    required this.personCount,
    required this.todoCount,
    required this.reminderCount,
    required this.memories,
    required this.todos,
    required this.suggestionTitle,
    required this.suggestionDetail,
    required this.primaryAction,
  });
}

class DemoStarMapSuggestion {
  final String section;
  final String title;
  final String detail;
  final String friendId;
  final String actionLabel;

  const DemoStarMapSuggestion({
    required this.section,
    required this.title,
    required this.detail,
    required this.friendId,
    required this.actionLabel,
  });
}

class DemoPersonCardStory {
  final String summary;
  final List<String> keywords;
  final Map<String, String> basicInfoItems;
  final List<String> smallNotes;
  final String defaultSuggestion;

  const DemoPersonCardStory({
    required this.summary,
    required this.keywords,
    required this.basicInfoItems,
    required this.smallNotes,
    required this.defaultSuggestion,
  });
}

class DemoStory {
  static List<Contact> contacts() => [
    Contact(
      id: 'c1',
      name: '小陈',
      avatarLetter: 'C',
      themeColor: Colors.amber,
      group: '大学同学',
      relationType: RelationType.friend,
      signature: '生日将近 · 正在赶 AIGC 比赛',
      avatarUrl: 'https://i.pravatar.cc/150?u=xiaochen',
    ),
    Contact(
      id: 'c2',
      name: '小雨',
      avatarLetter: 'Y',
      themeColor: Colors.pinkAccent,
      group: '朋友',
      relationType: RelationType.crush,
      signature: '音乐爱好者 · 需要一点空间',
      avatarUrl: 'https://i.pravatar.cc/150?u=xiaoyv',
    ),
    Contact(
      id: 'c3',
      name: '小林',
      avatarLetter: 'L',
      themeColor: Colors.teal,
      group: '大学同学',
      relationType: RelationType.projectTeammate,
      signature: '项目答辩 · PPT 初稿周五同步',
      avatarUrl: 'https://i.pravatar.cc/150?u=xiaolin',
    ),
    Contact(
      id: 'c4',
      name: '阿杰',
      avatarLetter: 'J',
      themeColor: Colors.blueGrey,
      group: '朋友',
      relationType: RelationType.friend,
      onlineStatus: OnlineStatus.offline,
      signature: '21 天未联系 · 游戏共同话题',
    ),
    Contact(
      id: 'c5',
      name: '张老师',
      avatarLetter: 'Z',
      themeColor: Colors.indigo,
      group: '老师',
      relationType: RelationType.teacher,
      signature: '数据结构实验报告周五截止',
      avatarUrl: 'https://i.pravatar.cc/150?u=zhang',
    ),
    Contact(
      id: 'c6',
      name: '妈妈',
      avatarLetter: 'M',
      themeColor: Colors.red,
      group: '家人',
      relationType: RelationType.family,
      signature: '早点回家 · 天气转凉',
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
      signature: '摄影达人 · 前端页面还差两天',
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
      signature: '正在赶 AIGC 比赛 · 爱抹茶拿铁',
    ),
  ];

  static List<Conversation> conversations(List<Contact> contacts) {
    final byId = {for (final contact in contacts) contact.id: contact};
    final c1 = byId['c1']!;
    final c2 = byId['c2']!;
    final c3 = byId['c3']!;
    final c4 = byId['c4']!;
    final c5 = byId['c5']!;
    final c6 = byId['c6']!;
    final c8 = byId['c8']!;
    final now = DateTime.now();
    final ajieLastContactDay = DateTime(now.year, 4, 14);

    return [
      Conversation(
        id: 'conv_c1',
        type: ConversationType.private_,
        contact: c1,
        messages: [
          Message(
            id: 'msg_c1_birthday_aigc',
            text: '下周三我生日，不过估计还在赶 AIGC 比赛。',
            isMe: false,
            senderName: '小陈',
            timestamp: now.subtract(const Duration(minutes: 30)),
          ),
          Message(
            id: 'msg_c1_user_reply_food',
            text: '这么惨？那到时候必须吃顿好的。',
            isMe: true,
            timestamp: now.subtract(const Duration(minutes: 28)),
          ),
          Message(
            id: 'msg_c1_alive_week',
            text: '哈哈，先活过这周再说。',
            isMe: false,
            senderName: '小陈',
            timestamp: now.subtract(const Duration(minutes: 25)),
          ),
        ],
      ),
      Conversation(
        id: 'conv_c2',
        type: ConversationType.private_,
        contact: c2,
        messages: [
          Message(
            id: 'msg_c2_playlist',
            text: '周末那个歌单我听了，还挺舒服。',
            isMe: false,
            senderName: '小雨',
            timestamp: now.subtract(const Duration(hours: 2)),
          ),
          Message(
            id: 'msg_c2_playlist_reply',
            text: '对吧，我也觉得适合晚上听。',
            isMe: true,
            timestamp: now.subtract(const Duration(hours: 1, minutes: 50)),
          ),
        ],
      ),
      Conversation(
        id: 'conv_c3',
        type: ConversationType.private_,
        contact: c3,
        messages: [
          Message(
            id: 'msg_c3_materials',
            text: '答辩素材我先整理一版，PPT 初稿周五前同步。',
            isMe: false,
            senderName: '小林',
            timestamp: now.subtract(const Duration(hours: 3)),
          ),
          Message(
            id: 'msg_c3_reply',
            text: '好，我这边看 PPT 结构。',
            isMe: true,
            timestamp: now.subtract(const Duration(hours: 2, minutes: 50)),
          ),
        ],
      ),
      Conversation(
        id: 'conv_c4',
        type: ConversationType.private_,
        contact: c4,
        messages: [
          Message(
            id: 'msg_c4_game',
            text: '上次那个游戏更新你看了吗？',
            isMe: false,
            senderName: '阿杰',
            timestamp: ajieLastContactDay.add(const Duration(hours: 19)),
          ),
          Message(
            id: 'msg_c4_reply',
            text: '还没，感觉这次改动挺多。',
            isMe: true,
            timestamp: ajieLastContactDay.add(
              const Duration(hours: 21, minutes: 47),
            ),
          ),
        ],
      ),
      Conversation(
        id: 'conv_c5',
        type: ConversationType.private_,
        contact: c5,
        messages: [
          Message(
            id: 'msg_c5_report',
            text: '数据结构实验报告周五 23:59 前提交，注意别压到最后。',
            isMe: false,
            senderName: '张老师',
            timestamp: now.subtract(const Duration(hours: 6)),
          ),
          Message(
            id: 'msg_c5_reply',
            text: '收到老师，我今晚先把复杂度分析补上。',
            isMe: true,
            timestamp: now.subtract(const Duration(hours: 5, minutes: 50)),
          ),
        ],
      ),
      Conversation(
        id: 'conv_c6',
        type: ConversationType.private_,
        contact: c6,
        messages: [
          Message(
            id: 'msg_c6_dinner_me',
            text: '妈，晚上吃什么？',
            isMe: true,
            timestamp: now.subtract(const Duration(days: 1)),
          ),
          Message(
            id: 'msg_c6_dinner',
            text: '红烧排骨，早点回来。天气转凉了，记得多穿点。',
            isMe: false,
            senderName: '妈妈',
            timestamp: now.subtract(const Duration(hours: 23)),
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
            id: 'msg_grp_progress',
            text: '大家进度怎么样？',
            isMe: true,
            timestamp: now.subtract(const Duration(hours: 5)),
          ),
          Message(
            id: 'msg_grp_chen_model',
            text: '我这边模型训练差不多了。',
            isMe: false,
            senderName: '小陈',
            senderId: 'c1',
            timestamp: now.subtract(const Duration(hours: 4, minutes: 30)),
          ),
          Message(
            id: 'msg_grp_hong_frontend',
            text: '前端页面还需要两天，我先把展示页拍照素材补齐。',
            isMe: false,
            senderName: '小红',
            senderId: 'c8',
            timestamp: now.subtract(const Duration(hours: 4)),
          ),
          Message(
            id: 'msg_grp_lin_ppt',
            text: '答辩 PPT 初稿周五前得同步一下。',
            isMe: false,
            senderName: '小林',
            senderId: 'c3',
            timestamp: now.subtract(const Duration(hours: 3)),
          ),
        ],
      ),
    ];
  }

  static List<FeedPost> feedPosts(List<Contact> contacts) {
    final byId = {for (final contact in contacts) contact.id: contact};
    final now = DateTime.now();
    return [
      FeedPost(
        id: 'f0',
        author: byId['c11']!,
        content: '终于报上了 AIGC 比赛了，这个月要熬夜赶作品。等结束了想去上海玩几天，顺便喝我最近超爱的抹茶拿铁~',
        timestamp: now.subtract(const Duration(minutes: 5)),
        hasImage: true,
        likeCount: 326,
        likedByNames: ['小陈', '小雨', '小红'],
      ),
      FeedPost(
        id: 'f1',
        author: byId['c2']!,
        content: '今天真的累到不想说话。',
        timestamp: now.subtract(const Duration(minutes: 30)),
        likeCount: 3,
        likedByNames: ['小陈', '小美', '阿杰'],
      ),
      FeedPost(
        id: 'f2',
        author: byId['c3']!,
        content: '答辩 PPT 初稿周五前得同步一下。',
        timestamp: now.subtract(const Duration(hours: 2)),
        likeCount: 5,
        likedByNames: ['小陈', '小红'],
      ),
      FeedPost(
        id: 'f3',
        author: byId['c1']!,
        content: 'AIGC 比赛 ddl 又近了一点，生日愿望是先活过这周。',
        timestamp: now.subtract(const Duration(hours: 8)),
        likeCount: 20,
        likedByNames: ['小林', '小红', '阿杰', '小雨'],
      ),
      FeedPost(
        id: 'f4',
        author: byId['c8']!,
        content: '把项目展示页的照片素材修完了，前端页面再给我两天。',
        timestamp: now.subtract(const Duration(hours: 10)),
        likeCount: 12,
        likedByNames: ['小陈', '小林'],
      ),
    ];
  }

  static List<SocialMemory> seededMemories() {
    final now = DateTime.now();
    return [
      _memory(
        'm_c1_birthday',
        'c1',
        MemoryType.birthday,
        '小陈生日将近',
        '下周三是小陈生日，可以当天轻松祝福。',
        '下周三我生日，不过估计还在赶 AIGC 比赛。',
        now.subtract(const Duration(days: 1)),
        true,
      ),
      _memory(
        'm_c1_aigc',
        'c1',
        MemoryType.topic,
        '最近在准备 AIGC 比赛',
        '正在赶 AIGC 创意大赛初稿，压力比较大。',
        '下周三我生日，不过估计还在赶 AIGC 比赛。',
        now.subtract(const Duration(days: 1)),
        true,
      ),
      _memory(
        'm_c1_direct',
        'c1',
        MemoryType.preference,
        '喜欢简洁有效的表达方式',
        '在沟通和项目协作中更偏好直接、清楚的表达。',
        '直接沟通',
        now.subtract(const Duration(days: 2)),
        false,
      ),
      _memory(
        'm_c2_low_energy',
        'c2',
        MemoryType.dynamic,
        '今日情绪略显低落',
        '小雨发动态说很累，适合轻关心但不要追问太深。',
        '今天真的累到不想说话。',
        now,
        true,
      ),
      _memory(
        'm_c2_music',
        'c2',
        MemoryType.preference,
        '喜欢慢节奏歌单',
        '听完周末歌单后反馈舒服，适合用音乐轻轻接话。',
        '周末那个歌单我听了，还挺舒服。',
        now.subtract(const Duration(hours: 2)),
        false,
      ),
      _memory(
        'm_c3_ppt',
        'c3',
        MemoryType.promise,
        '答辩 PPT 初稿周五前同步',
        '小林负责先整理答辩素材，周五前需要同步 PPT 初稿。',
        '答辩 PPT 初稿周五前得同步一下。',
        now.subtract(const Duration(hours: 2)),
        true,
      ),
      _memory(
        'm_c4_long_unseen',
        'c4',
        MemoryType.status,
        '21 天未联系',
        '上次聊天停在游戏更新话题，可以顺着新赛季轻轻破冰。',
        '上次那个游戏更新你看了吗？',
        now.subtract(const Duration(days: 21)),
        true,
      ),
      _memory(
        'm_c5_report',
        'c5',
        MemoryType.event,
        '数据结构实验报告周五截止',
        '张老师提醒周五 23:59 前提交实验报告。',
        '数据结构实验报告周五 23:59 前提交，注意别压到最后。',
        now.subtract(const Duration(hours: 6)),
        true,
      ),
      _memory(
        'm_c6_dinner',
        'c6',
        MemoryType.status,
        '妈妈提醒早点回家',
        '晚饭是红烧排骨，天气转凉要多穿衣服。',
        '红烧排骨，早点回来。天气转凉了，记得多穿点。',
        now.subtract(const Duration(hours: 23)),
        false,
      ),
      _memory(
        'm_c8_frontend',
        'c8',
        MemoryType.promise,
        '前端页面还需要两天',
        '小红负责项目展示页前端和照片素材。',
        '前端页面还需要两天，我先把展示页拍照素材补齐。',
        now.subtract(const Duration(hours: 4)),
        true,
      ),
      _memory(
        'm_c11_signup',
        'c11',
        MemoryType.event,
        '报名了 AIGC 比赛',
        '小沐这个月会熬夜赶比赛作品。',
        '终于报上了 AIGC 比赛了，这个月要熬夜赶作品。',
        now.subtract(const Duration(minutes: 5)),
        true,
      ),
      _memory(
        'm_c11_matcha',
        'c11',
        MemoryType.preference,
        '喜欢抹茶拿铁',
        '动态里提到最近超爱抹茶拿铁。',
        '顺便喝我最近超爱的抹茶拿铁~',
        now.subtract(const Duration(minutes: 5)),
        false,
      ),
    ];
  }

  static List<DemoStarMapItem> starMapTodayItems() => const [
    DemoStarMapItem(
      tag: 'DDL',
      title: '【DDL】数据结构实验报告',
      subtitle: '周五 23:59 截止 · 张老师',
      friendId: 'c5',
    ),
    DemoStarMapItem(
      tag: '生日',
      title: '【生日】小陈生日将近',
      subtitle: '下周三 · 也还在赶 AIGC 比赛',
      friendId: 'c1',
    ),
    DemoStarMapItem(
      tag: '约定',
      title: '【约定】答辩 PPT 初稿同步',
      subtitle: '周五前 · 小林 / 项目群',
      friendId: 'c3',
    ),
    DemoStarMapItem(
      tag: '关心',
      title: '【关心】小雨今天有点累',
      subtitle: '适合轻轻问候，不要追问太深',
      friendId: 'c2',
    ),
    DemoStarMapItem(
      tag: '联系',
      title: '【联系】阿杰 21 天未联系',
      subtitle: '可以顺着游戏更新轻轻破冰',
      friendId: 'c4',
    ),
  ];

  static List<DemoStarMapTheme> starMapThemes() => const [
    DemoStarMapTheme(
      title: 'AIGC 比赛',
      subtitle: '一起做过的创作与挑战',
      icon: Icons.smart_toy_outlined,
      stats: '7 条记忆 · 4 位相关人 · 2 条待办 · 1 个提醒',
    ),
    DemoStarMapTheme(
      title: '课程作业',
      subtitle: '课堂学习与作业交流',
      icon: Icons.edit_note,
      stats: '5 条记忆 · 2 位相关人 · 1 条待办 · 1 个提醒',
    ),
    DemoStarMapTheme(
      title: '项目答辩',
      subtitle: '准备材料与答辩过程',
      icon: Icons.co_present_outlined,
      stats: '6 条记忆 · 3 位相关人 · 2 条待办 · 0 个提醒',
    ),
    DemoStarMapTheme(
      title: '生日纪念',
      subtitle: '关于生日的点滴与祝福',
      icon: Icons.cake_outlined,
      stats: '4 条记忆 · 3 位相关人 · 0 条待办 · 1 个提醒',
    ),
  ];

  static DemoStarMapThemeDetail themeDetail(String title) {
    return _themeDetails[title] ?? _themeDetails.values.first;
  }

  static const Map<String, DemoStarMapThemeDetail> _themeDetails = {
    'AIGC 比赛': DemoStarMapThemeDetail(
      title: 'AIGC 比赛',
      subtitle: '围绕比赛留下的人、记忆与事项',
      icon: Icons.smart_toy_outlined,
      people: [
        DemoThemePerson(friendId: 'c2', role: '队友'),
        DemoThemePerson(friendId: 'c1', role: '队友'),
        DemoThemePerson(friendId: 'c5', role: '指导老师'),
      ],
      chips: ['比赛准备', '作品展示'],
      memoryCount: '5 条记忆',
      personCount: '3 位相关人',
      todoCount: '1 条待办',
      reminderCount: '1 个提醒',
      memories: [
        DemoThemeMemory(
          icon: Icons.event_note_rounded,
          title: '小雨最近在准备 AIGC 比赛',
          timeLabel: '10:20',
        ),
        DemoThemeMemory(
          icon: Icons.chat_bubble_rounded,
          title: '小陈在讨论作品展示',
          timeLabel: '昨天 21:15',
        ),
      ],
      todos: [
        DemoThemeTodo(title: '整理比赛作品说明', dueLabel: '今天 18:00'),
        DemoThemeTodo(title: '确认报名材料截止时间', dueLabel: '明天 10:00'),
      ],
      suggestionTitle: '主题建议',
      suggestionDetail: '建议关注作品展示与答辩材料准备。',
      primaryAction: '去处理',
    ),
    '课程作业': DemoStarMapThemeDetail(
      title: '课程作业',
      subtitle: '围绕课程留下的人、记忆与事项',
      icon: Icons.edit_note,
      people: [
        DemoThemePerson(friendId: 'c5', role: '老师'),
        DemoThemePerson(friendId: 'c3', role: '同学'),
      ],
      chips: ['实验报告', '截止提醒'],
      memoryCount: '5 条记忆',
      personCount: '2 位相关人',
      todoCount: '1 条待办',
      reminderCount: '1 个提醒',
      memories: [
        DemoThemeMemory(
          icon: Icons.assignment_rounded,
          title: '张老师提醒实验报告周五截止',
          timeLabel: '今天',
        ),
        DemoThemeMemory(
          icon: Icons.chat_bubble_rounded,
          title: '小林提到可以一起核对结构',
          timeLabel: '昨天',
        ),
      ],
      todos: [
        DemoThemeTodo(title: '补完复杂度分析', dueLabel: '今晚'),
        DemoThemeTodo(title: '提交前检查格式', dueLabel: '周五 22:00'),
      ],
      suggestionTitle: '主题建议',
      suggestionDetail: '先处理实验报告，再和同学核对容易遗漏的部分。',
      primaryAction: '去处理',
    ),
    '项目答辩': DemoStarMapThemeDetail(
      title: '项目答辩',
      subtitle: '围绕答辩留下的人、记忆与事项',
      icon: Icons.co_present_outlined,
      people: [
        DemoThemePerson(friendId: 'c3', role: '项目队友'),
        DemoThemePerson(friendId: 'c8', role: '前端协作'),
        DemoThemePerson(friendId: 'c2', role: '材料协作'),
      ],
      chips: ['PPT 初稿', '展示页'],
      memoryCount: '6 条记忆',
      personCount: '3 位相关人',
      todoCount: '2 条待办',
      reminderCount: '0 个提醒',
      memories: [
        DemoThemeMemory(
          icon: Icons.slideshow_rounded,
          title: '小林说 PPT 初稿周五前同步',
          timeLabel: '今天',
        ),
        DemoThemeMemory(
          icon: Icons.web_rounded,
          title: '小红还需要两天补展示页',
          timeLabel: '昨天',
        ),
      ],
      todos: [
        DemoThemeTodo(title: '同步 PPT 初稿结构', dueLabel: '周五前'),
        DemoThemeTodo(title: '确认展示页素材', dueLabel: '明天'),
      ],
      suggestionTitle: '主题建议',
      suggestionDetail: '先和小林对齐 PPT 结构，再确认展示页素材会更稳。',
      primaryAction: '去联系',
    ),
    '生日纪念': DemoStarMapThemeDetail(
      title: '生日纪念',
      subtitle: '围绕生日留下的人、记忆与事项',
      icon: Icons.cake_outlined,
      people: [
        DemoThemePerson(friendId: 'c1', role: '朋友'),
        DemoThemePerson(friendId: 'c6', role: '家人'),
        DemoThemePerson(friendId: 'c4', role: '朋友'),
      ],
      chips: ['生日祝福', '轻松问候'],
      memoryCount: '4 条记忆',
      personCount: '3 位相关人',
      todoCount: '0 条待办',
      reminderCount: '1 个提醒',
      memories: [
        DemoThemeMemory(
          icon: Icons.cake_rounded,
          title: '小陈生日将近',
          timeLabel: '下周三',
        ),
        DemoThemeMemory(
          icon: Icons.chat_bubble_rounded,
          title: '小陈还在赶 AIGC 比赛',
          timeLabel: '昨天',
        ),
      ],
      todos: [DemoThemeTodo(title: '准备一句轻松生日祝福', dueLabel: '提前一天')],
      suggestionTitle: '主题建议',
      suggestionDetail: '祝福可以带一点比赛梗，轻松一点就好。',
      primaryAction: '生成祝福',
    ),
  };

  static List<DemoStarMapSuggestion> starMapSuggestions() => const [
    DemoStarMapSuggestion(
      section: '优先处理',
      title: '先处理数据结构实验报告',
      detail: '张老师提醒周五 23:59 前提交，今晚适合先补复杂度分析。',
      friendId: 'c5',
      actionLabel: '去处理',
    ),
    DemoStarMapSuggestion(
      section: '可以先联系',
      title: '和小林同步 PPT 初稿',
      detail: '项目群里提到周五前同步，先对一下结构会更稳。',
      friendId: 'c3',
      actionLabel: '去联系',
    ),
    DemoStarMapSuggestion(
      section: '可以先联系',
      title: '轻轻关心小雨',
      detail: '小雨今天有点累，适合一句不打扰的问候。',
      friendId: 'c2',
      actionLabel: '轻关心',
    ),
    DemoStarMapSuggestion(
      section: '星图建议',
      title: '给小陈准备轻松祝福',
      detail: '小陈生日将近，也还在赶 AIGC 比赛，可以带一点比赛梗。',
      friendId: 'c1',
      actionLabel: '生成祝福',
    ),
    DemoStarMapSuggestion(
      section: '星图建议',
      title: '顺着游戏话题找阿杰破冰',
      detail: '已经 21 天没联系，可以从上次游戏更新自然接起。',
      friendId: 'c4',
      actionLabel: '轻联系',
    ),
  ];

  static Map<String, DemoPersonCardStory> personCards() => const {
    'c1': DemoPersonCardStory(
      summary: '最近常聊创作比赛和 AI 产品设计，是一个偏创意实践型的朋友。',
      keywords: ['AIGC 比赛', '生日将近', '直接沟通'],
      basicInfoItems: {
        '生日': '下周三',
        '身份': '大学同学 / 创作搭子',
        '喜欢': 'AI 产品、轻松聚餐',
        '沟通偏好': '直接沟通',
        '常在线': '晚上',
        '聊得较多': 'AIGC、比赛、产品设计',
      },
      smallNotes: ['最近比赛压力偏高', '生日祝福可以轻松一点', '适合带一点比赛梗'],
      defaultSuggestion: '小陈生日将近，也还在赶 AIGC 比赛。可以先准备一句轻松祝福。',
    ),
    'c2': DemoPersonCardStory(
      summary: '最近情绪有些低落，是一个情感细腻且需要个人空间的朋友。',
      keywords: ['音乐爱好者', '情感细腻', '需要空间'],
      basicInfoItems: {
        '生日': '3月12日',
        '身份': '朋友 / 有好感',
        '喜欢': '慢节奏歌单',
        '沟通偏好': '委婉含蓄',
        '常在线': '晚上',
        '聊得较多': '音乐、心情、日常生活',
      },
      smallNotes: ['不喜欢被追问太深', '适合分享好听的歌', '轻关心比强邀约更稳'],
      defaultSuggestion: '小雨今天有点累。可以发一句不打扰的轻关心，或者分享一首舒服的歌。',
    ),
    'c3': DemoPersonCardStory(
      summary: '项目推进的核心成员，沟通风格高效，适合围绕进度和结构对齐。',
      keywords: ['PPT 初稿', '逻辑控', '稳重可靠'],
      basicInfoItems: {
        '生日': '8月15日',
        '身份': '项目队友 / 同学',
        '喜欢': '极简主义',
        '沟通偏好': '结果导向',
        '常在线': '工作时间',
        '聊得较多': '项目进度、PPT 结构、答辩材料',
      },
      smallNotes: ['喜欢提前规划', '说话言简意赅', '适合直接同步进度'],
      defaultSuggestion: '小林正在推进 PPT 初稿。现在适合约一个低压力的结构同步。',
    ),
    'c4': DemoPersonCardStory(
      summary: '已经 21 天没联系，关系没有变差，只是有一段时间没被照看。',
      keywords: ['游戏共同话题', '久未联系', '适合轻破冰'],
      basicInfoItems: {
        '生日': '11月11日',
        '身份': '朋友',
        '喜欢': '动作类游戏',
        '沟通偏好': '轻松直接',
        '常在线': '夜间',
        '聊得较多': '新游、赛季进度、电竞',
      },
      smallNotes: ['可以顺着上次游戏更新开场', '不用解释太多', '轻轻冒泡就够'],
      defaultSuggestion: '阿杰很久没冒泡了。可以从上次游戏更新自然接上。',
    ),
    'c5': DemoPersonCardStory(
      summary: '数据结构课老师，最近提醒实验报告截止，适合保持正式但不紧绷的沟通。',
      keywords: ['数据结构', '实验报告', '正式沟通'],
      basicInfoItems: {
        '身份': '老师',
        '课程': '数据结构与算法',
        '事项': '实验报告周五截止',
        '沟通偏好': '清楚说明进度',
      },
      smallNotes: ['回复要明确', '可以说明已收到', '不要拖到截止前才问'],
      defaultSuggestion: '张老师提醒了实验报告截止时间。可以先确认提交计划，语气保持正式自然。',
    ),
    'c6': DemoPersonCardStory(
      summary: '家人关系里的低压力日常线索，适合记录生活照顾，而不是做成任务压力。',
      keywords: ['家人', '晚饭', '天气提醒'],
      basicInfoItems: {'身份': '家人', '最近提到': '红烧排骨、早点回家', '提醒': '天气转凉多穿衣服'},
      smallNotes: ['回家时间可以提前说一声', '日常回应比正式建议更合适', '不用进入强行动引导'],
      defaultSuggestion: '妈妈提醒早点回家和多穿衣服。可以简单回一句，让她放心。',
    ),
    'c8': DemoPersonCardStory(
      summary: '摄影和前端展示都很可靠的同学，是 AIGC 项目里负责视觉呈现的一环。',
      keywords: ['摄影', '前端页面', '展示素材'],
      basicInfoItems: {
        '身份': '大学同学 / 项目队友',
        '喜欢': '摄影',
        '负责': '展示页与照片素材',
        '沟通偏好': '轻松同步',
      },
      smallNotes: ['可以夸一下素材质感', '同步时明确截止时间', '适合聊展示效果'],
      defaultSuggestion: '小红还需要两天做前端页面。可以先同步展示页结构，避免最后堆在一起。',
    ),
    'c11': DemoPersonCardStory(
      summary: '正在准备 AIGC 比赛，也提到了上海计划和抹茶拿铁，适合沉淀多条轻记忆。',
      keywords: ['AIGC 比赛', '上海计划', '抹茶拿铁'],
      basicInfoItems: {
        '身份': '朋友',
        '近况': '这个月赶比赛作品',
        '计划': '比赛结束后想去上海',
        '喜欢': '抹茶拿铁',
      },
      smallNotes: ['动态里一次出现多条可记信息', '喜好适合进入人物卡', '不要把比赛压力说重'],
      defaultSuggestion: '小沐的动态适合拆开记下：比赛、赶作品、上海计划和抹茶拿铁。',
    ),
  };

  static PersonCardViewModel fallbackPersonCard({
    required Contact? contact,
    required int temperature,
    required String temperatureLabel,
    required List<SocialMemory> memories,
  }) {
    return PersonCardViewModel(
      friendId: contact?.id ?? '_',
      displayName: contact?.name ?? '未知联系人',
      relationshipLabel: contact?.group ?? '普通朋友',
      temperatureLabel: temperatureLabel,
      temperatureValue: temperature,
      updatedText: '最近更新 今天',
      summary: '${contact?.name ?? '这位朋友'}还没有太多沉淀，适合从最近聊天和动态慢慢补充。',
      keywords: [contact?.relationLabel ?? '朋友'],
      basicInfoItems: {
        '身份': contact?.relationLabel ?? '朋友',
        '分组': contact?.group ?? '未分组',
      },
      memoryHighlights: memories.take(3).toList(),
      smallNotes: const ['可以先看看最近聊天', '只记录你确认过的信息', '不需要急着行动'],
      defaultSuggestion: '可以先从最近一次互动里记下一条轻记忆。',
      avatarLetter: contact?.avatarLetter ?? '?',
      signature: contact?.signature ?? '',
    );
  }

  static SocialMemory _memory(
    String id,
    String friendId,
    MemoryType type,
    String title,
    String detail,
    String sourceText,
    DateTime createdAt,
    bool affectsTemperature,
  ) {
    return SocialMemory(
      id: id,
      friendId: friendId,
      type: type,
      title: title,
      detail: detail,
      sourceText: sourceText,
      createdAt: createdAt,
      affectsTemperature: affectsTemperature,
      status: MemoryStatus.woven,
      visibility: MemoryVisibility.private,
      isProfileInfo: type == MemoryType.preference,
      profileField: type == MemoryType.preference ? 'likes' : null,
    );
  }
}

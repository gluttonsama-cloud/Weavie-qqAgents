import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/contact.dart';
import '../models/conversation.dart';
import '../models/message.dart';
import '../models/feed_post.dart';
import '../models/qzone_dynamic.dart';
import '../models/social_memory.dart';
import '../models/relationship.dart';
import '../agent/agent_suggestion.dart';
import '../services/temperature_engine.dart';
import '../agent/person_card_view_model.dart';
import '../data/demo_data.dart';

class AppState extends ChangeNotifier {
  // --- 联系人数据 (10 人，覆盖不同关系类型) ---
  final List<Contact> _contacts = DemoData.contacts;

  // --- 会话数据 ---
  late final List<Conversation> _conversations;

  // --- 动态数据 ---
  late final List<FeedPost> _feedPosts;

  // --- Agent 状态 ---
  final List<QzoneDynamic> _dynamics = [];
  final List<SocialMemory> _memories = [];
  final Map<String, AgentSuggestion> _suggestionsById = {};
  final Set<String> _dismissedQZonePrompts = {};
  final TemperatureEngine _temperatureEngine = TemperatureEngine();

  String? currentChatId;

  AppState() {
    _conversations = DemoData.getConversations(_contacts);
    _feedPosts = DemoData.getFeedPosts(_contacts);
    for (final post in _feedPosts) {
      _dynamics.add(_dynamicFromPost(post));
    }

    // 预置一些已织入的记忆数据，用于演示人物卡视觉效果
    _memories.addAll([
      SocialMemory(
        id: 'm_summary_c1',
        friendId: 'c1',
        type: MemoryType.topic,
        title: '喜欢简洁有效的表达方式',
        detail: '在沟通和项目协作中表现出极高的效率追求。',
        sourceText: '直接沟通',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        affectsTemperature: false,
        status: MemoryStatus.woven,
        visibility: MemoryVisibility.private,
      ),
      SocialMemory(
        id: 'm1',
        friendId: 'c1',
        type: MemoryType.topic,
        title: '最近在准备 AIGC 比赛',
        detail: '正在赶下周三的 AIGC 创意大赛初稿，压力比较大。',
        sourceText: '下周三我生日，不过估计还在赶 AIGC 比赛。',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        affectsTemperature: true,
        status: MemoryStatus.woven,
        visibility: MemoryVisibility.private,
      ),
      SocialMemory(
        id: 'm2',
        friendId: 'c1',
        type: MemoryType.topic,
        title: '常聊 AI 产品设计',
        detail: '对 AIGC 领域的产品落地有深厚兴趣。',
        sourceText: '最近在看 AI 相关的产品。',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        affectsTemperature: false,
        status: MemoryStatus.woven,
        visibility: MemoryVisibility.private,
      ),
      SocialMemory(
        id: 'm3',
        friendId: 'c2',
        type: MemoryType.dynamic,
        title: '今日情绪略显低落，需要安静空间',
        detail: '发动态表示“真的累到不想说话”，可能需要安静。',
        sourceText: '今天真的累到不想说话。',
        createdAt: DateTime.now(),
        affectsTemperature: true,
        status: MemoryStatus.woven,
        visibility: MemoryVisibility.private,
      ),
      SocialMemory(
        id: 'm4',
        friendId: 'c2',
        type: MemoryType.preference,
        title: '钟爱小众民谣与慢节奏的生活方式',
        detail: '喜欢小众民谣和咖啡馆，追求舒适的社交节奏。',
        sourceText: '发现了一家超棒的咖啡店，下次带你们去。',
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        affectsTemperature: false,
        status: MemoryStatus.woven,
        visibility: MemoryVisibility.private,
      ),
    ]);
  }

  // --- Getters ---
  List<Contact> get contacts => List.unmodifiable(_contacts);

  List<Conversation> get conversations {
    final sorted = List<Conversation>.from(_conversations);
    sorted.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.lastTimestamp.compareTo(a.lastTimestamp);
    });
    return sorted;
  }

  List<FeedPost> get feedPosts => List.unmodifiable(_feedPosts);
  Set<String> get dismissedQZonePrompts =>
      Set.unmodifiable(_dismissedQZonePrompts);

  // --- 联系人方法 ---
  Contact? getContactById(String id) {
    try {
      return _contacts.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Map<String, List<Contact>> get contactsByGroup {
    final map = <String, List<Contact>>{};
    for (final c in _contacts) {
      map.putIfAbsent(c.group, () => []).add(c);
    }
    return map;
  }

  List<Contact> searchContacts(String query) {
    if (query.isEmpty) return _contacts;
    return _contacts
        .where((c) => c.name.contains(query) || c.signature.contains(query))
        .toList();
  }

  // --- 会话方法 ---
  Conversation? getConversationById(String id) {
    try {
      return _conversations.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Conversation getOrCreatePrivateConversation(Contact contact) {
    final existing = _conversations.where(
      (c) => c.type == ConversationType.private_ && c.contact?.id == contact.id,
    );
    if (existing.isNotEmpty) return existing.first;
    final conv = Conversation(
      id: 'conv_${contact.id}',
      type: ConversationType.private_,
      contact: contact,
    );
    _conversations.add(conv);
    notifyListeners();
    return conv;
  }

  List<Conversation> get groupConversations =>
      _conversations.where((c) => c.isGroup).toList();

  void clearUnread(String convId) {
    final conv = getConversationById(convId);
    if (conv != null) {
      conv.unreadCount = 0;
      notifyListeners();
    }
  }

  void addMessage(String convId, Message msg) {
    final conv = getConversationById(convId);
    if (conv == null) return;
    conv.messages.add(msg);
    if (!msg.isMe && currentChatId != convId) conv.unreadCount++;
    notifyListeners();

    if (msg.isMe && conv.type == ConversationType.private_) {
      conv.isTyping = true;
      notifyListeners();
      Timer(const Duration(milliseconds: 1500), () {
        conv.isTyping = false;
        final reply = _getReply(conv.contact!.name);
        addMessage(
          convId,
          Message(text: reply, isMe: false, senderName: conv.contact!.name),
        );
      });
    }
  }

  List<Conversation> searchConversations(String query) {
    if (query.isEmpty) return conversations;
    return conversations.where((c) => c.displayName.contains(query)).toList();
  }

  String _getReply(String name) {
    final replies = {
      '小陈': '比赛快结束了，这周末一起庆祝吧！',
      '小雨': '谢谢你的关心，我今天好多了。',
      '小林': '好的，我晚点把代码 push 上去。',
      '阿杰': '好久不见！最近在忙什么呢？',
      '张老师': '好的同学，注意截止时间。',
      '妈妈': '记得多穿衣服，天气转凉了。',
      '小明': '今晚打球不？老地方见！',
      '小红': '哈哈，这个拍得不错吧！',
      '大伟': '收到，明天开会讨论一下。',
      '小美': '推荐你去那个小众景点，人少风景好！',
    };
    return replies[name] ?? '收到！';
  }

  // --- 动态方法 ---
  void toggleLike(String postId) {
    final post = _feedPosts.firstWhere((p) => p.id == postId);
    post.isLiked = !post.isLiked;
    post.likeCount += post.isLiked ? 1 : -1;
    notifyListeners();
  }

  void addComment(String postId, String content) {
    final post = _feedPosts.firstWhere((p) => p.id == postId);
    post.comments.add(Comment(authorName: '我', content: content));
    notifyListeners();
  }

  // --- 动态新消息 ---
  int _unreadDynamicCount = 4;
  int get unreadDynamicCount => _unreadDynamicCount;

  void refreshFeed() {
    if (_unreadDynamicCount <= 0) return;
    // 模拟插入一条新动态到顶部
    final randomAuthors = [
      _contacts[3],
      _contacts[8],
      _contacts[9],
    ]; // 阿杰、大伟、小美
    final randomContents = [
      '好久没发动态了，冒个泡。',
      '实习第一天，有点紧张但很期待！',
      '发现了一家超棒的咖啡店，下次带你们去。',
    ];
    final author = randomAuthors[_feedPosts.length % randomAuthors.length];
    final content = randomContents[_feedPosts.length % randomContents.length];
    final post = FeedPost(
      id: 'f_new_${DateTime.now().millisecondsSinceEpoch}',
      author: author,
      content: content,
      timestamp: DateTime.now(),
    );
    _feedPosts.insert(0, post);
    _dynamics.insert(0, _dynamicFromPost(post));
    _unreadDynamicCount = 0;
    notifyListeners();
  }

  // --- Agent 方法 ---

  void dismissQZonePrompt(String postId) {
    _dismissedQZonePrompts.add(postId);
    notifyListeners();
  }

  QzoneDynamic _dynamicFromPost(FeedPost post) {
    return QzoneDynamic(
      id: post.id,
      friendId: post.author.id,
      friendName: post.author.name,
      avatar: post.author.avatarLetter,
      content: post.content,
      publishedAt: post.timestamp,
      detectedMemoryIds: const [],
      isWoven: false,
    );
  }

  // --- 红点 ---
  int get totalUnreadMessages =>
      _conversations.fold(0, (sum, c) => sum + c.unreadCount);

  // --- Agent 状态 Getters ---
  List<QzoneDynamic> get dynamics => List.unmodifiable(_dynamics);
  List<SocialMemory> get memories => List.unmodifiable(_memories);
  Map<String, AgentSuggestion> get suggestionsById =>
      Map.unmodifiable(_suggestionsById);

  /// 添加一条动态。
  void addDynamic(QzoneDynamic dynamic) {
    _dynamics.add(dynamic);
    notifyListeners();
  }

  /// 根据 ID 获取动态对象。
  QzoneDynamic? getDynamicById(String id) {
    try {
      return _dynamics.firstWhere((d) => d.id == id);
    } catch (_) {
      return null;
    }
  }

  /// 获取某个好友的所有记忆。
  List<SocialMemory> memoriesForFriend(String friendId) {
    return _memories.where((m) => m.friendId == friendId).toList();
  }

  /// 获取某个好友的关系画像。
  RelationshipProfile profileForFriend(String friendId) {
    return _temperatureEngine.buildProfile(
      friendId: friendId,
      memories: memoriesForFriend(friendId),
    );
  }

  /// 添加候选建议。
  void addCandidateSuggestion(AgentSuggestion suggestion) {
    _suggestionsById[suggestion.id] = suggestion;
    notifyListeners();
  }

  /// 织入记忆：将候选记忆变为已织入。
  void weaveMemories(List<SocialMemory> candidateMemories) {
    for (final mem in candidateMemories) {
      final woven = mem.copyWith(status: MemoryStatus.woven);
      _memories.add(woven);
    }
    notifyListeners();
  }

  /// 织入动态：标记动态已织入。
  void weaveDynamic(String dynamicId, AgentSuggestion suggestion) {
    final idx = _dynamics.indexWhere((d) => d.id == dynamicId);
    if (idx >= 0) {
      final old = _dynamics[idx];
      _dynamics[idx] = QzoneDynamic(
        id: old.id,
        friendId: old.friendId,
        friendName: old.friendName,
        avatar: old.avatar,
        content: old.content,
        publishedAt: old.publishedAt,
        detectedMemoryIds: suggestion.candidateMemories
            .map((m) => m.id)
            .toList(),
        isWoven: true,
        suggestedScenario: suggestion.scenario,
      );
    }
    notifyListeners();
  }

  /// 获取某位好友的人物卡数据 (聚合层)
  PersonCardViewModel personCardForFriend(String friendId) {
    final contact = getContactById(friendId);
    final profile = profileForFriend(friendId);
    final memories = memoriesForFriend(friendId);

    // 基础数据补全
    String summary = '';
    List<String> keywords = [];
    Map<String, String> basicInfoItems = {};
    List<SocialMemory> memoryHighlights = [];
    List<String> smallNotes = [];
    String defaultSuggestion = '';

    if (friendId == 'c1') {
      summary = '最近常聊创作比赛和 AI 产品设计，是一个偏创意实践型的朋友。';
      keywords = ['AIGC 比赛', '直接沟通', '晚上在线'];
      basicInfoItems = {
        '生日': '5月27日',
        '身份': '同学 / 学生',
        '喜欢': '蜡笔小新',
        '沟通偏好': '直接沟通',
        '常在线': '晚上',
        '聊得较多': '创作比赛、AIGC、产品设计',
      };
      memoryHighlights = memories
          .where(
            (m) =>
                m.type == MemoryType.topic || m.type == MemoryType.preference,
          )
          .toList();
      smallNotes = ['最近提到项目比较忙', '晚上更容易接上话题', '可以直接聊方案，不用铺垫太久'];
      defaultSuggestion = 'TA 最近更关注项目推进。可以从 AIGC 比赛方案进度聊起。';
    } else if (friendId == 'c2') {
      summary = '最近情绪有些低落，是一个情感细腻且需要个人空间的朋友。';
      keywords = ['音乐爱好者', '情感细腻', '需要空间'];
      basicInfoItems = {
        '生日': '3月12日',
        '身份': '朋友 / 喜欢音乐',
        '喜欢': '慢节奏生活',
        '沟通偏好': '委婉含蓄',
        '常在线': '下班后',
        '聊得较多': '音乐、心情、日常生活',
      };
      smallNotes = ['对天气敏感', '不喜欢被打扰太深', '适合分享好听的歌'];
      defaultSuggestion = '小雨今天心情欠佳。可以分享一首轻快的音乐，或者简单问候一声。';
    } else if (friendId == 'c4') {
      summary = '已经有 21 天没联系了，他可能在忙新游戏的赛季，是一个可以突击邀约的朋友。';
      keywords = ['游戏大神', '久未露面', '偶尔深聊'];
      basicInfoItems = {
        '生日': '11月11日',
        '身份': '朋友',
        '喜欢': '动作类游戏',
        '沟通偏好': '直接约局',
        '常在线': '凌晨',
        '聊得较多': '新游、赛季进度、电竞',
      };
      smallNotes = ['赛季末会消失', '喜欢聊硬核游戏', '适合突击邀约'];
      defaultSuggestion = '阿杰已经很久没冒泡了。可以用最近的热门游戏话题作为开场。';
    } else if (friendId == 'c3') {
      summary = '项目推进的核心成员，沟通风格非常职业且高效，逻辑思维极强。';
      keywords = ['PPT 高手', '逻辑控', '稳重可靠'];
      basicInfoItems = {
        '生日': '8月15日',
        '身份': '项目队友 / 同学',
        '喜欢': '极简主义',
        '沟通偏好': '结果导向',
        '常在线': '工作时间',
        '聊得较多': '项目进度、PPT 结构、学术讨论',
      };
      smallNotes = ['喜欢提前规划', '说话言简意赅', '适合聊进度'];
      defaultSuggestion = '小林目前正在赶进度。如果有工作上的更新，现在是同步的好时机。';
    }

    return PersonCardViewModel(
      friendId: friendId,
      displayName: contact?.name ?? '未知联系人',
      relationshipLabel: contact?.group ?? '普通朋友',
      temperatureLabel: profile.recommendedAction,
      temperatureValue: profile.temperature,
      updatedText: '最近更新 今天',
      summary: summary,
      keywords: keywords,
      basicInfoItems: basicInfoItems,
      memoryHighlights: memoryHighlights,
      smallNotes: smallNotes,
      defaultSuggestion: defaultSuggestion,
      avatarLetter: contact?.avatarLetter ?? '?',
      signature: contact?.signature ?? '',
    );
  }
}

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
import '../data/demo_story.dart';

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

    _memories.addAll(DemoStory.seededMemories());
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
  List<DemoStarMapItem> get starMapTodayItems =>
      List.unmodifiable(DemoStory.starMapTodayItems());
  List<DemoStarMapTheme> get starMapThemes =>
      List.unmodifiable(DemoStory.starMapThemes());
  DemoStarMapThemeDetail starMapThemeDetail(String title) =>
      DemoStory.themeDetail(title);
  List<DemoStarMapSuggestion> get starMapSuggestions =>
      List.unmodifiable(DemoStory.starMapSuggestions());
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
    final story = DemoStory.personCards()[friendId];
    if (story == null) {
      return DemoStory.fallbackPersonCard(
        contact: contact,
        temperature: profile.temperature,
        temperatureLabel: profile.recommendedAction,
        memories: memories,
      );
    }
    final memoryHighlights = memories
        .where((m) => m.status == MemoryStatus.woven)
        .take(4)
        .toList();

    return PersonCardViewModel(
      friendId: friendId,
      displayName: contact?.name ?? '未知联系人',
      relationshipLabel: contact?.group ?? '普通朋友',
      temperatureLabel: profile.recommendedAction,
      temperatureValue: profile.temperature,
      updatedText: '最近更新 今天',
      summary: story.summary,
      keywords: story.keywords,
      basicInfoItems: story.basicInfoItems,
      memoryHighlights: memoryHighlights,
      smallNotes: story.smallNotes,
      defaultSuggestion: story.defaultSuggestion,
      avatarLetter: contact?.avatarLetter ?? '?',
      signature: contact?.signature ?? '',
    );
  }
}

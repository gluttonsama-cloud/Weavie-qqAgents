import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../agent/action_suggestion.dart';
import '../agent/memory_capture_suggestion.dart';
import '../agent/zhiyou_agent_orchestrator.dart';
import '../models/action_guide.dart';
import '../models/conversation.dart';
import '../state/app_state.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/input_bar.dart';
import '../widgets/zhiyou_memory_card_stack.dart';
import 'chat_settings_page.dart';
import 'group_info_page.dart';
import 'person_card_screen.dart';

class ChatPage extends StatefulWidget {
  final String conversationId;

  const ChatPage({super.key, required this.conversationId});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _scrollController = ScrollController();
  late final ZhiyouAgentOrchestrator _orchestrator;

  MemoryCaptureGroup? _availableMemoryGroup;
  MemoryCaptureGroup? _activeMemoryGroup;
  int _memoryCardIndex = 0;
  int _savedMemoryCount = 0;
  String? _highlightedSourceMessageId;
  int? _highlightedSourceIndex;
  Timer? _highlightTimer;
  ActionSuggestion? _actionSuggestion;
  ActionSelectionResult? _boundaryQuestion;
  GeneratedMessage? _draft;

  @override
  void initState() {
    super.initState();
    context.read<AppState>().currentChatId = widget.conversationId;
    _orchestrator = ZhiyouAgentOrchestrator(state: context.read<AppState>());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AppState>().clearUnread(widget.conversationId);
      _refreshMemoryCapture();
      _scrollToBottom(immediate: true);
    });
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _refreshMemoryCapture() {
    final group = _orchestrator.inspectChatForMemoryCapture(
      widget.conversationId,
    );
    setState(() {
      _availableMemoryGroup = group;
      if (_shouldAutoOpenMemoryGroup(group)) {
        _activeMemoryGroup = group;
        _memoryCardIndex = 0;
        _savedMemoryCount = 0;
      }
    });
  }

  bool _shouldAutoOpenMemoryGroup(MemoryCaptureGroup? group) {
    if (group == null || group.items.length != 1) return false;
    final item = group.items.single;
    return item.title.contains('没有联系') || item.title.contains('未联系');
  }

  void _scrollToBottom({bool immediate = false}) {
    if (!_scrollController.hasClients) return;
    final target = _scrollController.position.maxScrollExtent;
    if (immediate) {
      _scrollController.jumpTo(target);
    } else {
      _scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _openMemoryCards() {
    final group = _availableMemoryGroup;
    if (group == null) return;
    setState(() {
      _activeMemoryGroup = group;
      _memoryCardIndex = 0;
      _savedMemoryCount = 0;
      _highlightedSourceMessageId = null;
      _highlightedSourceIndex = null;
      _actionSuggestion = null;
      _boundaryQuestion = null;
      _draft = null;
    });
    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  void _saveMemoryCard(
    MemoryCaptureItem item, {
    String? title,
    String? description,
    String? timeHint,
    String? reminderMode,
  }) {
    final group = _activeMemoryGroup;
    if (group == null) return;

    _orchestrator.confirmMemoryCaptureItem(
      group,
      item.id,
      title: title,
      description: description,
      timeHint: timeHint,
      reminderMode: reminderMode,
    );
    _advanceMemoryCard(saved: true, savedTitle: title ?? item.title);
  }

  void _ignoreMemoryCard(MemoryCaptureItem item) {
    final group = _activeMemoryGroup;
    if (group == null) return;
    _orchestrator.ignoreMemoryCaptureItem(group, item.id);
    _advanceMemoryCard(saved: false);
  }

  void _advanceMemoryCard({required bool saved, String? savedTitle}) {
    final group = _activeMemoryGroup;
    if (group == null) return;

    if (saved && savedTitle != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('已记入：${_shortTitle(savedTitle)}'),
          duration: const Duration(milliseconds: 900),
        ),
      );
    }

    final nextIndex = _memoryCardIndex + 1;
    final nextSavedCount = _savedMemoryCount + (saved ? 1 : 0);
    if (nextIndex >= group.items.length) {
      setState(() {
        _activeMemoryGroup = null;
        _availableMemoryGroup = null;
        _savedMemoryCount = nextSavedCount;
        _highlightedSourceMessageId = null;
        _highlightedSourceIndex = null;
      });
      final message = nextSavedCount > 0
          ? '已记入 $nextSavedCount 条朋友记忆 · 查看星图'
          : '已处理这些朋友记忆';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
      return;
    }

    setState(() {
      _memoryCardIndex = nextIndex;
      _savedMemoryCount = nextSavedCount;
    });
  }

  String _shortTitle(String title) {
    return title.replaceAll('将近', '').replaceAll('最近在赶 AIGC 比赛', 'AIGC 比赛');
  }

  void _viewSource(String sourceId) {
    final conv = context.read<AppState>().getConversationById(
      widget.conversationId,
    );
    var sourceIndex = -1;
    if (conv != null) {
      sourceIndex = conv.messages.indexWhere(
        (message) => message.id == sourceId,
      );
    }
    setState(() {
      _highlightedSourceMessageId = sourceId;
      _highlightedSourceIndex = sourceIndex;
    });

    _highlightTimer?.cancel();
    _highlightTimer = Timer(const Duration(milliseconds: 2000), () {
      if (mounted && _highlightedSourceMessageId == sourceId) {
        setState(() {
          _highlightedSourceMessageId = null;
          _highlightedSourceIndex = null;
        });
      }
    });
  }

  void _previewFriendLink(String friendId) {
    final contact = context.read<AppState>().getContactById(friendId);
    if (contact == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${contact.name}的关系会同步到你的私有星图'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _handleZhiyouPressed() {
    final action = _orchestrator.inspectChatForAction(widget.conversationId);
    if (action == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('暂时没有合适的建议'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _actionSuggestion = action;
      _activeMemoryGroup = null;
      _highlightedSourceMessageId = null;
      _highlightedSourceIndex = null;
      _boundaryQuestion = null;
      _draft = null;
    });
    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  void _selectActionOption(ActionSuggestion action, ActionOption option) {
    final result = _orchestrator.selectActionOption(
      scenario: action.scenario,
      optionId: option.id,
    );

    setState(() {
      _boundaryQuestion = result.requiresBoundaryQuestion ? result : null;
      _draft = result.generatedMessage;
    });
  }

  void _selectBoundaryOption(ActionSuggestion action, ActionOption option) {
    final boundaryQuestion = _boundaryQuestion;
    if (boundaryQuestion == null) return;

    setState(() {
      _draft = _orchestrator.generateMessage(
        scenario: action.scenario,
        optionId: boundaryQuestion.option.id,
        boundaryOptionId: option.id,
      );
      _boundaryQuestion = null;
    });
  }

  void _openPersonCard(Conversation conv) {
    if (conv.isGroup) return;
    final friendId = conv.contact?.id;
    if (friendId == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PersonCardScreen(friendId: friendId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final conv = state.getConversationById(widget.conversationId);
        if (conv == null) {
          return const Scaffold(body: Center(child: Text('会话不存在')));
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF2F3F5),
          extendBodyBehindAppBar: true,
          appBar: _buildAppBar(conv, state),
          body: Column(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () => FocusScope.of(context).unfocus(),
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(
                      left: 12,
                      right: 12,
                      top: 100,
                      bottom: 20,
                    ),
                    itemCount: conv.messages.length,
                    itemBuilder: (context, index) {
                      final msg = conv.messages[index];
                      final showTime =
                          index == 0 ||
                          msg.timestamp
                                  .difference(
                                    conv.messages[index - 1].timestamp,
                                  )
                                  .inMinutes >
                              5;
                      final isHighlighted =
                          msg.id == _highlightedSourceMessageId &&
                          index == _highlightedSourceIndex;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showTime)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: Text(
                                  msg.timeLabel,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ),
                          Stack(
                            key: isHighlighted
                                ? const ValueKey('highlighted_source_message')
                                : null,
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(
                                left: -12,
                                right: -12,
                                top: -8,
                                bottom: -8,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 400),
                                  color: isHighlighted
                                      ? const Color(
                                          0xFF6550FF,
                                        ).withValues(alpha: 0.12)
                                      : Colors.transparent,
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ChatBubble(msg: msg, conv: conv),
                                  if (_shouldShowMemoryCapture(index, conv))
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        left: 44,
                                        top: 4,
                                      ),
                                      child: _RecordCapsule(
                                        onPressed: _openMemoryCards,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                      );
                    },
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  final offsetAnimation = Tween<Offset>(
                    begin: const Offset(0, 0.1),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  );
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: offsetAnimation,
                      child: child,
                    ),
                  );
                },
                child: _activeMemoryGroup != null
                    ? Column(
                        key: const ValueKey('active_memory_group_panel'),
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: ZhiyouMemoryCardStack(
                              group: _activeMemoryGroup!,
                              currentIndex: _memoryCardIndex,
                              onSwipe: (nextIndex) {
                                setState(() => _memoryCardIndex = nextIndex);
                              },
                              onSaveCurrent: _saveMemoryCard,
                              onIgnoreCurrent: _ignoreMemoryCard,
                              onViewSource: _viewSource,
                              onFriendLink: _previewFriendLink,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.settings_suggest_outlined,
                                  size: 14,
                                  color: const Color(
                                    0xFFA5A2AD,
                                  ).withValues(alpha: 0.8),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '织友已识别出 ${_activeMemoryGroup!.items.length} 条记忆，可选择记入你的记忆库中',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: const Color(
                                      0xFFA5A2AD,
                                    ).withValues(alpha: 0.8),
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right,
                                  size: 14,
                                  color: const Color(
                                    0xFFA5A2AD,
                                  ).withValues(alpha: 0.8),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
              InputBar(
                conv: conv,
                onSend: () {
                  Future.delayed(
                    const Duration(milliseconds: 100),
                    _scrollToBottom,
                  );
                },
                onZhiyouPressed: _handleZhiyouPressed,
                activeAction: _actionSuggestion,
                boundaryQuestion: _boundaryQuestion,
                draft: _draft,
                onCloseAction: () {
                  setState(() {
                    _actionSuggestion = null;
                    _boundaryQuestion = null;
                    _draft = null;
                  });
                },
                onSelectOption: (option) =>
                    _selectActionOption(_actionSuggestion!, option),
                onSelectBoundaryOption: (option) =>
                    _selectBoundaryOption(_actionSuggestion!, option),
                onAdjustDraft: (adjustment) {
                  if (_draft != null) {
                    setState(() {
                      _draft = _orchestrator.adjustDraft(_draft!, adjustment);
                    });
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(Conversation conv, AppState state) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight + 10),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: AppBar(
            backgroundColor: Colors.white.withValues(alpha: 0.8),
            elevation: 0,
            centerTitle: false, // 改为左对齐
            titleSpacing: 0, // 紧跟返回键
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.black,
                size: 22,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start, // 标题副标题靠左对齐
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      conv.isGroup ? conv.nameWithCount : conv.displayName,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (!conv.isGroup && conv.contact != null) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          '·',
                          style: TextStyle(
                            color: Color(0xFFCCCCCC),
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      Text(
                        '${state.personCardForFriend(conv.contact!.id).temperatureValue}℃',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w300,
                          color: Color(0xFF7B8DFF),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ] else
                      const Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: Icon(
                          Icons.hearing_outlined,
                          size: 16,
                          color: Color(0xFF999999),
                        ),
                      ),
                  ],
                ),
                if (!conv.isGroup && conv.contact?.signature != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFF26CE61),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        conv.contact!.signature,
                        style: const TextStyle(
                          color: Color(0xFF999999),
                          fontSize: 11,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        size: 14,
                        color: Color(0xFFCCCCCC),
                      ),
                    ],
                  ),
              ],
            ),
            actions: [
              if (!conv.isGroup)
                IconButton(
                  tooltip: 'TA的人物卡',
                  icon: const Icon(
                    Icons.contact_page_outlined,
                    color: Colors.black,
                    size: 24,
                  ),
                  onPressed: () => _openPersonCard(conv),
                ),
              IconButton(
                icon: const Icon(Icons.menu, color: Colors.black, size: 28),
                onPressed: () {
                  if (conv.isGroup) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GroupInfoPage(conversation: conv),
                      ),
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatSettingsPage(
                          conversationId: widget.conversationId,
                        ),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }

  bool _shouldShowMemoryCapture(int index, Conversation conv) {
    final group = _availableMemoryGroup;
    if (group == null || _activeMemoryGroup != null) return false;
    if (_shouldAutoOpenMemoryGroup(group)) return false;

    var lastMatchingIndex = -1;
    for (var i = 0; i < conv.messages.length; i++) {
      if (conv.messages[i].id == group.sourceId) {
        lastMatchingIndex = i;
      }
    }
    return index == lastMatchingIndex;
  }
}

class _RecordCapsule extends StatelessWidget {
  final VoidCallback onPressed;

  const _RecordCapsule({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0099FF),
        side: const BorderSide(color: Color(0xFFB7DAFF)),
        visualDensity: VisualDensity.compact,
      ),
      icon: const Icon(Icons.bookmark_add_outlined, size: 16),
      label: const Text('记一下'),
    );
  }
}

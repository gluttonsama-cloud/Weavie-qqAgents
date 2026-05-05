import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../agent/action_suggestion.dart';
import '../agent/agent_suggestion.dart';
import '../agent/memory_capture_suggestion.dart';
import '../agent/zhiyou_agent_orchestrator.dart';
import '../models/action_guide.dart';
import '../state/app_state.dart';
import '../widgets/qzone_zhiyou_hint_bar.dart';
import '../widgets/zhiyou_memory_card_stack.dart';
import 'profile_page.dart';

class DynamicListScreen extends StatefulWidget {
  final VoidCallback onMenuTap;
  const DynamicListScreen({super.key, required this.onMenuTap});

  @override
  State<DynamicListScreen> createState() => _DynamicListScreenState();
}

class _DynamicListScreenState extends State<DynamicListScreen> {
  final Map<String, AgentSuggestion> _dynamicSuggestions = {};
  final Set<String> _scannedPostIds = {};
  final TextEditingController _draftController = TextEditingController();
  final Set<String> _locallyDismissed = {};

  ZhiyouAgentOrchestrator? _orchestrator;
  MemoryCaptureGroup? _memoryGroup;
  int _memoryIndex = 0;
  ActionSuggestion? _actionSuggestion;
  ActionSelectionResult? _boundaryResult;
  GeneratedMessage? _draft;
  bool _scanScheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _orchestrator ??= ZhiyouAgentOrchestrator(state: context.read<AppState>());
    if (!_scanScheduled) {
      _scanScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scanDynamics();
      });
    }
  }

  @override
  void dispose() {
    _draftController.dispose();
    super.dispose();
  }

  void _scanDynamics() {
    final state = context.read<AppState>();
    var changed = false;
    for (final post in state.feedPosts) {
      if (_scannedPostIds.contains(post.id)) continue;
      _scannedPostIds.add(post.id);
      final suggestion = _orchestrator!.inspectDynamic(post.id);
      if (suggestion != null) {
        _dynamicSuggestions[post.id] = suggestion;
        changed = true;
      }
    }
    if (changed && mounted) setState(() {});
  }

  void _showCommentInput(BuildContext context, String postId) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: '评论...',
                    border: InputBorder.none,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  if (controller.text.trim().isNotEmpty) {
                    context.read<AppState>().addComment(
                      postId,
                      controller.text.trim(),
                    );
                    Navigator.pop(context);
                  }
                },
                child: const Text('发送'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openMemoryCapture(String postId) {
    final group = _orchestrator!.inspectDynamicForMemoryCapture(postId);
    if (group == null) return;
    setState(() {
      _memoryGroup = group;
      _memoryIndex = 0;
      _actionSuggestion = null;
      _boundaryResult = null;
      _draft = null;
      _draftController.clear();
    });
  }

  void _openActionDock(String postId) {
    final action = _orchestrator!.inspectDynamicForAction(postId);
    if (action == null) return;
    setState(() {
      _actionSuggestion = action;
      _boundaryResult = null;
      _draft = null;
      _draftController.clear();
      _memoryGroup = null;
    });
  }

  void _dismissPost(String postId) {
    context.read<AppState>().dismissQZonePrompt(postId);
    setState(() {
      _locallyDismissed.add(postId);
      _dynamicSuggestions.remove(postId);
    });
  }

  void _saveMemoryItem(
    MemoryCaptureItem item, {
    String? title,
    String? description,
    String? timeHint,
    String? reminderMode,
  }) {
    final group = _memoryGroup;
    if (group == null) return;
    _orchestrator!.confirmMemoryCaptureItem(
      group,
      item.id,
      title: title,
      description: description,
      timeHint: timeHint,
      reminderMode: reminderMode,
    );
    _advanceMemoryGroup();
  }

  void _ignoreMemoryItem(MemoryCaptureItem item) {
    _advanceMemoryGroup();
  }

  void _advanceMemoryGroup() {
    final group = _memoryGroup;
    if (group == null) return;
    if (_memoryIndex < group.items.length - 1) {
      setState(() => _memoryIndex += 1);
    } else {
      setState(() {
        _memoryGroup = null;
        _memoryIndex = 0;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('已记入星图')));
    }
  }

  void _selectActionOption(ActionOption option) {
    final action = _actionSuggestion;
    if (action == null) return;
    final result = _orchestrator!.selectActionOption(
      scenario: action.scenario,
      optionId: option.id,
    );
    if (result.requiresBoundaryQuestion) {
      setState(() {
        _boundaryResult = result;
        _draft = null;
        _draftController.clear();
      });
      return;
    }
    _setDraft(result.generatedMessage);
  }

  void _selectBoundaryOption(ActionOption option) {
    final action = _actionSuggestion;
    final boundary = _boundaryResult;
    if (action == null || boundary == null) return;
    _setDraft(
      _orchestrator!.generateMessage(
        scenario: action.scenario,
        optionId: boundary.option.id,
        boundaryOptionId: option.id,
      ),
    );
  }

  void _adjustDraft(DraftAdjustment adjustment) {
    final draft = _draft;
    if (draft == null) return;
    _setDraft(_orchestrator!.adjustDraft(draft, adjustment));
  }

  void _setDraft(GeneratedMessage? draft) {
    setState(() {
      _draft = draft;
      _boundaryResult = null;
      _draftController.text = draft?.text ?? '';
    });
  }

  void _closeActionDock() {
    setState(() {
      _actionSuggestion = null;
      _boundaryResult = null;
      _draft = null;
      _draftController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: 200,
                    pinned: true,
                    leading: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.white,
                      ),
                      onPressed: widget.onMenuTap,
                    ),
                    actions: [
                      IconButton(
                        icon: const Icon(
                          Icons.notifications_none,
                          color: Colors.white,
                        ),
                        onPressed: () {},
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.settings_outlined,
                          color: Colors.white,
                        ),
                        onPressed: () {},
                      ),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      background: Stack(
                        fit: StackFit.expand,
                        children: [
                          Container(
                            color: const Color(
                              0xFF0099FF,
                            ).withValues(alpha: 0.8),
                          ),
                          Positioned(
                            bottom: 20,
                            left: 20,
                            right: 20,
                            child: Row(
                              children: [
                                const CircleAvatar(
                                  radius: 35,
                                  backgroundColor: Colors.white,
                                  child: Icon(
                                    Icons.person,
                                    size: 40,
                                    color: Color(0xFF0099FF),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Demo User',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '访客总量 999+ . 今日访客 +10',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Container(
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _spaceAction(Icons.chat_bubble_outline, '说说'),
                          _spaceAction(Icons.book_outlined, '日志'),
                          _spaceAction(Icons.photo_outlined, '相册'),
                          _spaceAction(Icons.assignment_outlined, '留言'),
                          _spaceAction(Icons.menu, '更多'),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F6F8),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.camera_alt_outlined, color: Colors.grey),
                            SizedBox(width: 10),
                            Text(
                              '分享新鲜事...',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (state.unreadDynamicCount > 0)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Center(
                          child: GestureDetector(
                            onTap: () => state.refreshFeed(),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEBECEE),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${state.unreadDynamicCount}条新消息 >',
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final post = state.feedPosts[index];
                      return Container(
                        padding: const EdgeInsets.all(16),
                        color: Colors.white,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ProfilePage(contact: post.author),
                                ),
                              ),
                              child: CircleAvatar(
                                radius: 20,
                                backgroundColor: post.author.themeColor,
                                child: Text(
                                  post.author.avatarLetter,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        post.author.name,
                                        style: const TextStyle(
                                          color: Color(0xFF5B6A91),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const Icon(
                                        Icons.more_horiz,
                                        color: Colors.grey,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    post.content,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      height: 1.4,
                                    ),
                                  ),
                                  if (post.hasImage)
                                    Container(
                                      margin: const EdgeInsets.only(top: 8),
                                      height: 180,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[200],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.image,
                                        color: Colors.grey,
                                        size: 50,
                                      ),
                                    ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        post.timeLabel,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          GestureDetector(
                                            onTap: () =>
                                                state.toggleLike(post.id),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  post.isLiked
                                                      ? Icons.thumb_up
                                                      : Icons.thumb_up_off_alt,
                                                  color: post.isLiked
                                                      ? const Color(0xFF0099FF)
                                                      : Colors.grey,
                                                  size: 20,
                                                ),
                                                if (post.likeCount > 0)
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                          left: 4,
                                                        ),
                                                    child: Text(
                                                      '${post.likeCount}',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: post.isLiked
                                                            ? const Color(
                                                                0xFF0099FF,
                                                              )
                                                            : Colors.grey,
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 20),
                                          GestureDetector(
                                            onTap: () => _showCommentInput(
                                              context,
                                              post.id,
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.chat_bubble_outline,
                                                  color: Colors.grey,
                                                  size: 20,
                                                ),
                                                if (post.commentCount > 0)
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                          left: 4,
                                                        ),
                                                    child: Text(
                                                      '${post.commentCount}',
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 20),
                                          const Icon(
                                            Icons.share_outlined,
                                            color: Colors.grey,
                                            size: 20,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  // 织友动态轻浮条
                                  if (_dynamicSuggestions.containsKey(
                                        post.id,
                                      ) &&
                                      !state.dismissedQZonePrompts.contains(
                                        post.id,
                                      ) &&
                                      !_locallyDismissed.contains(post.id))
                                    QZoneZhiyouHintBar(
                                      post: post,
                                      suggestion: _dynamicSuggestions[post.id]!,
                                      onRemember: () =>
                                          _openMemoryCapture(post.id),
                                      onReply: () => _openActionDock(post.id),
                                      onLater: () => _dismissPost(post.id),
                                      onDismiss: () => _dismissPost(post.id),
                                    ),

                                  if (post.likedByNames.isNotEmpty ||
                                      post.comments.isNotEmpty)
                                    Container(
                                      margin: const EdgeInsets.only(top: 8),
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF5F6F8),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (post.likedByNames.isNotEmpty)
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                const Padding(
                                                  padding: EdgeInsets.only(
                                                    top: 2,
                                                  ),
                                                  child: Icon(
                                                    Icons.thumb_up,
                                                    size: 12,
                                                    color: Color(0xFF5B6A91),
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Expanded(
                                                  child: Text(
                                                    post.likedByNames.join(
                                                      ', ',
                                                    ),
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      color: Color(0xFF5B6A91),
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          if (post.likedByNames.isNotEmpty &&
                                              post.comments.isNotEmpty)
                                            const Divider(
                                              height: 12,
                                              color: Color(0xFFE0E0E0),
                                            ),
                                          ...post.comments.map(
                                            (comment) => Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 2,
                                                  ),
                                              child: RichText(
                                                text: TextSpan(
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.black87,
                                                  ),
                                                  children: [
                                                    TextSpan(
                                                      text:
                                                          '${comment.authorName}: ',
                                                      style: const TextStyle(
                                                        color: Color(
                                                          0xFF5B6A91,
                                                        ),
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    TextSpan(
                                                      text: comment.content,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  const SizedBox(height: 10),
                                  const Divider(
                                    color: Color(0xFFF0F0F0),
                                    thickness: 1,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }, childCount: state.feedPosts.length),
                  ),
                ],
              ),
              if (_memoryGroup != null)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 24,
                  child: ZhiyouMemoryCardStack(
                    group: _memoryGroup!,
                    currentIndex: _memoryIndex,
                    onSwipe: (index) => setState(() => _memoryIndex = index),
                    onSaveCurrent: _saveMemoryItem,
                    onIgnoreCurrent: _ignoreMemoryItem,
                    onViewSource: (_) {},
                    onFriendLink: (_) {},
                  ),
                ),
              if (_actionSuggestion != null)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 16,
                  child: _buildActionDock(),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionDock() {
    final action = _actionSuggestion!;
    final boundary = _boundaryResult;
    final draft = _draft;
    return Material(
      elevation: 10,
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFECEEF2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.auto_awesome,
                  color: Color(0xFF7667FF),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    action.plan.question,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF333333),
                    ),
                  ),
                ),
                TextButton(
                  key: const ValueKey('dynamic_action_skip'),
                  onPressed: _closeActionDock,
                  child: const Text('暂不回复'),
                ),
                IconButton(
                  onPressed: _closeActionDock,
                  icon: const Icon(Icons.close, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (boundary != null) ...[
              Text(
                boundary.boundaryQuestion ?? '',
                style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: boundary.boundaryOptions
                    .map(
                      (option) => _ActionChipButton(
                        label: option.label,
                        onTap: () => _selectBoundaryOption(option),
                      ),
                    )
                    .toList(),
              ),
            ] else if (draft == null) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: action.plan.options
                    .map(
                      (option) => _ActionChipButton(
                        label: option.label,
                        onTap: () => _selectActionOption(option),
                      ),
                    )
                    .toList(),
              ),
            ] else ...[
              TextField(
                controller: _draftController,
                minLines: 1,
                maxLines: 3,
                decoration: const InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  _draft = GeneratedMessage(
                    optionId: draft.optionId,
                    text: value,
                    tweaks: draft.tweaks,
                    adjustments: draft.adjustments,
                  );
                },
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ActionChipButton(
                    label: '更自然',
                    onTap: () => _adjustDraft(DraftAdjustment.natural),
                  ),
                  _ActionChipButton(
                    label: '更克制',
                    onTap: () => _adjustDraft(DraftAdjustment.restrained),
                  ),
                  _ActionChipButton(
                    label: '稍微靠近',
                    onTap: () => _adjustDraft(DraftAdjustment.closer),
                  ),
                  _ActionChipButton(
                    key: const ValueKey('dynamic_action_send'),
                    label: '发送',
                    onTap: () {
                      context.read<AppState>().addComment(
                        action.triggerId,
                        _draftController.text.trim(),
                      );
                      _closeActionDock();
                    },
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _spaceAction(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.black87, size: 24),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(color: Colors.black87, fontSize: 12),
        ),
      ],
    );
  }
}

class _ActionChipButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _ActionChipButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF333333),
        side: const BorderSide(color: Color(0xFFE7E9EF)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      ),
      child: Text(label),
    );
  }
}

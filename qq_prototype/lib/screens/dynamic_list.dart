import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../agent/agent_suggestion.dart';
import '../agent/memory_capture_suggestion.dart';
import '../agent/zhiyou_agent_orchestrator.dart';
import '../models/feed_post.dart';
import '../state/app_state.dart';
import '../widgets/qzone_memory_confirm_panel.dart';
import '../widgets/qzone_zhiyou_hint_bar.dart';
import 'profile_page.dart';
import 'star_map_screen.dart';

class DynamicListScreen extends StatefulWidget {
  final VoidCallback onMenuTap;
  const DynamicListScreen({super.key, required this.onMenuTap});

  @override
  State<DynamicListScreen> createState() => _DynamicListScreenState();
}

class _DynamicListScreenState extends State<DynamicListScreen> {
  final Map<String, AgentSuggestion> _dynamicSuggestions = {};
  final Set<String> _scannedPostIds = {};
  final Set<String> _locallyDismissed = {};
  final Map<String, int> _savedMemoryCounts = {};

  ZhiyouAgentOrchestrator? _orchestrator;
  MemoryCaptureGroup? _memoryGroup;
  String? _activeMemoryPostId;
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
      _activeMemoryPostId = postId;
    });
  }

  void _dismissPost(String postId) {
    context.read<AppState>().dismissQZonePrompt(postId);
    setState(() {
      _locallyDismissed.add(postId);
      _dynamicSuggestions.remove(postId);
    });
  }

  void _saveMemoryItems(List<MemoryCaptureItem> items) {
    final group = _memoryGroup;
    final postId = _activeMemoryPostId;
    if (group == null) return;
    for (final item in items) {
      _orchestrator!.confirmMemoryCaptureItem(group, item.id);
    }
    if (postId != null) {
      _savedMemoryCounts[postId] = items.length;
    }
    setState(() {
      _memoryGroup = null;
      _activeMemoryPostId = null;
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
                                  if (post.hasImage) _buildPostImage(post),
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
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 350),
                                    child: _shouldShowZhiyouHint(state, post.id)
                                        ? QZoneZhiyouHintBar(
                                            key: ValueKey('zhiyou_hint_${post.id}'),
                                            post: post,
                                            suggestion:
                                                _dynamicSuggestions[post.id]!,
                                            isSaved:
                                                _savedMemoryCounts.containsKey(
                                                  post.id,
                                                ),
                                            savedCount:
                                                _savedMemoryCounts[post.id] ??
                                                0,
                                            onRemember: () =>
                                                _openMemoryCapture(post.id),
                                            onViewSaved: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => StarMapScreen(
                                                  focusedFriendId:
                                                      post.author.id,
                                                ),
                                              ),
                                            ),
                                            onDismiss: () =>
                                                _dismissPost(post.id),
                                          )
                                        : const SizedBox.shrink(),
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
              // 织友确认面板背景遮罩
              Positioned.fill(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child:
                      _memoryGroup != null
                          ? GestureDetector(
                            key: const ValueKey('qzone_memory_overlay_actual'),
                            onTap:
                                () => setState(() {
                                  _memoryGroup = null;
                                  _activeMemoryPostId = null;
                                }),
                            child: Container(
                              color: Colors.black.withValues(alpha: 0.4),
                            ),
                          )
                          : const SizedBox.shrink(),
                ),
              ),
              // 织友确认面板
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 1),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutCubic,
                        ),
                      ),
                      child: child,
                    );
                  },
                  child:
                      _memoryGroup != null
                          ? QZoneMemoryConfirmPanel(
                            key: const ValueKey('qzone_memory_panel_actual'),
                            group: _memoryGroup!,
                            onConfirm: _saveMemoryItems,
                            onCancel:
                                () => setState(() {
                                  _memoryGroup = null;
                                  _activeMemoryPostId = null;
                                }),
                          )
                          : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool _shouldShowZhiyouHint(AppState state, String postId) {
    if (!_dynamicSuggestions.containsKey(postId)) return false;
    if (_savedMemoryCounts.containsKey(postId)) return true;
    return !state.dismissedQZonePrompts.contains(postId) &&
        !_locallyDismissed.contains(postId);
  }

  Widget _buildPostImage(FeedPost post) {
    if (post.id == 'f0') {
      return const _MatchaLatteImage(key: ValueKey('qzone_matcha_image_f0'));
    }
    return Container(
      key: ValueKey('qzone_image_${post.id}'),
      margin: const EdgeInsets.only(top: 8),
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFEFEFF1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.image, color: Colors.grey, size: 50),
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

class _MatchaLatteImage extends StatelessWidget {
  const _MatchaLatteImage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      height: 180,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF6F1E6), Color(0xFFE9F2F1), Color(0xFFD9EEF4)],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: -36,
            top: -28,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.42),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: 24,
            bottom: -18,
            child: Transform.rotate(
              angle: -0.14,
              child: Container(
                width: 72,
                height: 102,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7D9BD),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 190,
            bottom: 18,
            child: Transform.rotate(
              angle: 0.09,
              child: Container(
                width: 150,
                height: 92,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(
                    5,
                    (index) => Container(
                      width: 110,
                      height: 3,
                      color: const Color(0xFFD8D1C6),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 94,
            top: 28,
            child: Transform.rotate(
              angle: 0.05,
              child: Container(
                width: 112,
                height: 132,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.54),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(24),
                    top: Radius.circular(16),
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.78),
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      height: 36,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF3E8CF),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(13),
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            left: 18,
                            top: 11,
                            child: Container(
                              width: 58,
                              height: 10,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.68),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFFA5B16B),
                              Color(0xFF6F8845),
                              Color(0xFF526A39),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 164,
            top: 8,
            child: Transform.rotate(
              angle: -0.16,
              child: Container(
                width: 6,
                height: 112,
                decoration: BoxDecoration(
                  color: const Color(0xFFF4DEC0),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

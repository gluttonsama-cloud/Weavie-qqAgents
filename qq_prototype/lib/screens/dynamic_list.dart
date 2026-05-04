import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import 'profile_page.dart';

class DynamicListScreen extends StatelessWidget {
  final VoidCallback onMenuTap;
  const DynamicListScreen({super.key, required this.onMenuTap});

  void _showCommentInput(BuildContext context, String postId) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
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
                    context.read<AppState>().addComment(postId, controller.text.trim());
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

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(builder: (context, state, _) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: CustomScrollView(slivers: [
          SliverAppBar(
            expandedHeight: 200, pinned: true,
            leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white), onPressed: onMenuTap),
            actions: [
              IconButton(icon: const Icon(Icons.notifications_none, color: Colors.white), onPressed: () {}),
              IconButton(icon: const Icon(Icons.settings_outlined, color: Colors.white), onPressed: () {}),
            ],
            flexibleSpace: FlexibleSpaceBar(background: Stack(fit: StackFit.expand, children: [
              Container(color: const Color(0xFF0099FF).withValues(alpha: 0.8)),
              Positioned(bottom: 20, left: 20, right: 20, child: Row(children: [
                const CircleAvatar(radius: 35, backgroundColor: Colors.white, child: Icon(Icons.person, size: 40, color: Color(0xFF0099FF))),
                const SizedBox(width: 12),
                const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Demo User', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('访客总量 999+ . 今日访客 +10', style: TextStyle(color: Colors.white, fontSize: 12)),
                ]),
              ])),
            ])),
          ),
          SliverToBoxAdapter(child: Container(
            color: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              _spaceAction(Icons.chat_bubble_outline, '说说'),
              _spaceAction(Icons.book_outlined, '日志'),
              _spaceAction(Icons.photo_outlined, '相册'),
              _spaceAction(Icons.assignment_outlined, '留言'),
              _spaceAction(Icons.menu, '更多'),
            ]),
          )),
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: const Color(0xFFF5F6F8), borderRadius: BorderRadius.circular(8)),
              child: const Row(children: [Icon(Icons.camera_alt_outlined, color: Colors.grey), SizedBox(width: 10), Text('分享新鲜事...', style: TextStyle(color: Colors.grey))]),
            ),
          )),
          if (state.unreadDynamicCount > 0) SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Center(child: GestureDetector(
              onTap: () => state.refreshFeed(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: const Color(0xFFEBECEE), borderRadius: BorderRadius.circular(20)),
                child: Text('${state.unreadDynamicCount}条新消息 >', style: const TextStyle(color: Colors.black87, fontSize: 12)),
              ),
            )),
          )),
          SliverList(delegate: SliverChildBuilderDelegate(
            (context, index) {
              final post = state.feedPosts[index];
              return Container(
                padding: const EdgeInsets.all(16), color: Colors.white,
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfilePage(contact: post.author))),
                    child: CircleAvatar(radius: 20, backgroundColor: post.author.themeColor, child: Text(post.author.avatarLetter, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(post.author.name, style: const TextStyle(color: Color(0xFF5B6A91), fontWeight: FontWeight.bold, fontSize: 15)),
                      const Icon(Icons.more_horiz, color: Colors.grey),
                    ]),
                    const SizedBox(height: 8),
                    Text(post.content, style: const TextStyle(fontSize: 15, height: 1.4)),
                    if (post.hasImage) Container(
                      margin: const EdgeInsets.only(top: 8), height: 180, width: double.infinity,
                      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.image, color: Colors.grey, size: 50),
                    ),
                    const SizedBox(height: 12),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(post.timeLabel, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      Row(children: [
                        GestureDetector(
                          onTap: () => state.toggleLike(post.id),
                          child: Row(children: [
                            Icon(post.isLiked ? Icons.thumb_up : Icons.thumb_up_off_alt, color: post.isLiked ? const Color(0xFF0099FF) : Colors.grey, size: 20),
                            if (post.likeCount > 0) Padding(padding: const EdgeInsets.only(left: 4), child: Text('${post.likeCount}', style: TextStyle(fontSize: 12, color: post.isLiked ? const Color(0xFF0099FF) : Colors.grey))),
                          ]),
                        ),
                        const SizedBox(width: 20),
                        GestureDetector(
                          onTap: () => _showCommentInput(context, post.id),
                          child: Row(children: [
                            const Icon(Icons.chat_bubble_outline, color: Colors.grey, size: 20),
                            if (post.commentCount > 0) Padding(padding: const EdgeInsets.only(left: 4), child: Text('${post.commentCount}', style: const TextStyle(fontSize: 12, color: Colors.grey))),
                          ]),
                        ),
                        const SizedBox(width: 20),
                        const Icon(Icons.share_outlined, color: Colors.grey, size: 20),
                      ]),
                    ]),
                    if (post.likedByNames.isNotEmpty || post.comments.isNotEmpty) Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: const Color(0xFFF5F6F8), borderRadius: BorderRadius.circular(4)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        if (post.likedByNames.isNotEmpty) Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.thumb_up, size: 12, color: Color(0xFF5B6A91))),
                          const SizedBox(width: 6),
                          Expanded(child: Text(post.likedByNames.join(', '), style: const TextStyle(fontSize: 12, color: Color(0xFF5B6A91), fontWeight: FontWeight.w600))),
                        ]),
                        if (post.likedByNames.isNotEmpty && post.comments.isNotEmpty) const Divider(height: 12, color: Color(0xFFE0E0E0)),
                        ...post.comments.map((comment) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: RichText(text: TextSpan(style: const TextStyle(fontSize: 12, color: Colors.black87), children: [
                            TextSpan(text: '${comment.authorName}: ', style: const TextStyle(color: Color(0xFF5B6A91), fontWeight: FontWeight.bold)),
                            TextSpan(text: comment.content),
                          ])),
                        )),
                      ]),
                    ),
                    const SizedBox(height: 10),
                    const Divider(color: Color(0xFFF0F0F0), thickness: 1),
                  ])),
                ]),
              );
            },
            childCount: state.feedPosts.length,
          )),
        ]),
      );
    });
  }

  Widget _spaceAction(IconData icon, String label) {
    return Column(children: [Icon(icon, color: Colors.black87, size: 24), const SizedBox(height: 6), Text(label, style: const TextStyle(color: Colors.black87, fontSize: 12))]);
  }
}

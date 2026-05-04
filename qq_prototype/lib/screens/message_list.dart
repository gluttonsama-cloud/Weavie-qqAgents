import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../widgets/search_box.dart';
import 'chat_page.dart';

class MessageListScreen extends StatefulWidget {
  final VoidCallback onMenuTap;
  const MessageListScreen({super.key, required this.onMenuTap});
  @override
  State<MessageListScreen> createState() => _MessageListScreenState();
}

class _MessageListScreenState extends State<MessageListScreen> {
  String _searchQuery = '';

  void _showAddMenu(BuildContext ctx) {
    final RenderBox button = ctx.findRenderObject() as RenderBox;
    final RenderBox overlay = Overlay.of(ctx).context.findRenderObject() as RenderBox;
    final pos = RelativeRect.fromRect(
      Rect.fromPoints(button.localToGlobal(Offset.zero, ancestor: overlay), button.localToGlobal(button.size.bottomRight(Offset.zero), ancestor: overlay)),
      Offset.zero & overlay.size,
    );
    showMenu(context: ctx, position: pos.shift(const Offset(0, 50)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), items: [
      const PopupMenuItem(child: Row(children: [Icon(Icons.qr_code_scanner, size: 20), SizedBox(width: 10), Text('扫一扫')])),
      const PopupMenuItem(child: Row(children: [Icon(Icons.person_add_alt, size: 20), SizedBox(width: 10), Text('加好友/群')])),
      const PopupMenuItem(child: Row(children: [Icon(Icons.group_add_outlined, size: 20), SizedBox(width: 10), Text('发起群聊')])),
      const PopupMenuItem(child: Row(children: [Icon(Icons.computer, size: 20), SizedBox(width: 10), Text('面对面快传')])),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(builder: (context, state, _) {
      final convs = state.searchConversations(_searchQuery);
      return Scaffold(
        appBar: AppBar(
          title: const Text('消息', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          leading: GestureDetector(onTap: widget.onMenuTap, child: const Padding(padding: EdgeInsets.all(10.0), child: CircleAvatar(backgroundColor: Color(0xFF0099FF), child: Icon(Icons.person, color: Colors.white, size: 20)))),
          actions: [Builder(builder: (ctx) => IconButton(icon: const Icon(Icons.add, size: 28), onPressed: () => _showAddMenu(ctx)))],
        ),
        body: ListView.builder(
          itemCount: convs.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) return SearchBox(onChanged: (q) => setState(() => _searchQuery = q));
            final conv = convs[index - 1];
            return InkWell(
              onTap: () {
                state.clearUnread(conv.id);
                Navigator.push(context, MaterialPageRoute(builder: (_) => ChatPage(conversationId: conv.id)));
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(children: [
                  Stack(clipBehavior: Clip.none, children: [
                    Container(
                      width: 54, height: 54,
                      decoration: BoxDecoration(color: conv.themeColor, shape: conv.isGroup ? BoxShape.rectangle : BoxShape.circle, borderRadius: conv.isGroup ? BorderRadius.circular(8) : null),
                      child: Center(child: Text(conv.avatarLetter, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
                    ),
                    if (conv.unreadCount > 0) Positioned(right: -2, top: -2, child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white, width: 2)),
                      child: Text('${conv.unreadCount}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    )),
                  ]),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Expanded(child: Text(conv.displayName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                      Text(conv.lastTime, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ]),
                    const SizedBox(height: 4),
                    Text(conv.lastMessage, style: const TextStyle(fontSize: 13, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ])),
                ]),
              ),
            );
          },
        ),
      );
    });
  }
}

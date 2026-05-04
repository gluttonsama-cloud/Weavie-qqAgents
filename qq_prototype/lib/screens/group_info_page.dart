import 'package:flutter/material.dart';
import '../models/conversation.dart';

class GroupInfoPage extends StatelessWidget {
  final Conversation conversation;
  const GroupInfoPage({super.key, required this.conversation});

  @override
  Widget build(BuildContext context) {
    final group = conversation.groupInfo!;
    final allMembers = [
      _M(name: '我', letter: '我', color: Colors.blueGrey, status: '在线'),
      ...group.members.map((c) => _M(name: c.name, letter: c.avatarLetter, color: c.themeColor, status: c.onlineLabel)),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(title: Text('群聊信息 (${allMembers.length})', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, size: 20), onPressed: () => Navigator.pop(context))),
      body: ListView(children: [
        Container(color: Colors.white, padding: const EdgeInsets.all(20), child: Row(children: [
          Container(width: 64, height: 64, decoration: BoxDecoration(color: group.themeColor, borderRadius: BorderRadius.circular(12)), child: Center(child: Text(group.name[0], style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)))),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(group.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('${allMembers.length} 位成员', style: const TextStyle(fontSize: 13, color: Colors.grey)),
          ])),
        ])),
        if (group.announcement.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(color: Colors.white, padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [Icon(Icons.campaign_outlined, size: 18, color: Colors.orange), SizedBox(width: 8), Text('群公告', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600))]),
            const SizedBox(height: 10),
            Text(group.announcement, style: const TextStyle(fontSize: 14, height: 1.5)),
          ])),
        ],
        const SizedBox(height: 10),
        Container(color: Colors.white, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 8), child: Text('群成员 (${allMembers.length})', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
          ...allMembers.map((m) => ListTile(
            leading: CircleAvatar(backgroundColor: m.color, child: Text(m.letter, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
            title: Text(m.name), subtitle: Text(m.status, style: TextStyle(fontSize: 12, color: m.status == '手机在线' ? Colors.green : Colors.grey)),
          )),
          ListTile(leading: Container(width: 40, height: 40, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.grey[300]!)), child: const Icon(Icons.add, color: Colors.grey)), title: const Text('邀请新成员', style: TextStyle(color: Colors.grey))),
        ])),
        const SizedBox(height: 10),
        Container(color: Colors.white, child: ListTile(title: const Center(child: Text('退出群聊', style: TextStyle(color: Colors.red))), onTap: () {})),
        const SizedBox(height: 30),
      ]),
    );
  }
}

class _M { final String name, letter, status; final Color color; _M({required this.name, required this.letter, required this.color, required this.status}); }

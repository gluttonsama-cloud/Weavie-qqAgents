import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/contact.dart';
import '../state/app_state.dart';
import 'chat_page.dart';

class ProfilePage extends StatelessWidget {
  final Contact contact;
  const ProfilePage({super.key, required this.contact});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      appBar: AppBar(
        title: const Text('资料', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, size: 20), onPressed: () => Navigator.pop(context)),
      ),
      body: ListView(
        children: [
          // 头像区域
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(color: contact.themeColor, shape: BoxShape.circle),
                  child: Center(child: Text(contact.avatarLetter, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold))),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(contact.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(contact.onlineLabel, style: TextStyle(fontSize: 13, color: contact.onlineStatus == OnlineStatus.online ? Colors.green : Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // 基本信息
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _infoRow('关系', contact.relationLabel),
                _divider(),
                _infoRow('分组', contact.group),
                _divider(),
                if (contact.signature.isNotEmpty) ...[
                  _infoRow('签名', contact.signature),
                  _divider(),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          // --- 织友 Agent 预留区域 ---
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome, color: Colors.amber[700], size: 18),
                    const SizedBox(width: 8),
                    const Text('关系温度', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F6F8),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE0E0E0), style: BorderStyle.solid),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.thermostat_outlined, color: Colors.grey, size: 32),
                      SizedBox(height: 8),
                      Text('织友 Agent 接入后可用', style: TextStyle(color: Colors.grey, fontSize: 13)),
                      Text('将展示关系温度、最近记忆和推荐行动', style: TextStyle(color: Colors.grey, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // 操作按钮
          Container(
            color: Colors.white,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.chat_bubble_outline, color: Color(0xFF0099FF)),
                  title: const Text('发消息'),
                  onTap: () {
                    final state = context.read<AppState>();
                    final conv = state.getOrCreatePrivateConversation(contact);
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ChatPage(conversationId: conv.id)));
                  },
                ),
                _divider(),
                ListTile(
                  leading: const Icon(Icons.videocam_outlined, color: Color(0xFF0099FF)),
                  title: const Text('视频通话'),
                  onTap: () {},
                ),
                _divider(),
                ListTile(
                  leading: const Icon(Icons.phone_outlined, color: Color(0xFF0099FF)),
                  title: const Text('语音通话'),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          SizedBox(width: 60, child: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }

  Widget _divider() => const Divider(height: 1, indent: 20, endIndent: 20);
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import 'person_card_screen.dart';

class ChatSettingsPage extends StatelessWidget {
  final String conversationId;

  const ChatSettingsPage({super.key, required this.conversationId});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final conv = state.getConversationById(conversationId);
        if (conv == null) {
          return const Scaffold(body: Center(child: Text('会话不存在')));
        }
        final contact = conv.contact;

        return Scaffold(
          backgroundColor: const Color(0xFFF2F3F5),
          appBar: AppBar(
            title: const Text(
              '聊天设置',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            centerTitle: true,
            backgroundColor: Colors.white,
            elevation: 0,
          ),
          body: ListView(
            children: [
              const SizedBox(height: 12),
              // 第一块：个人资料与发起群聊
              _buildSection([
                if (contact != null)
                  _buildListTile(
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor: contact.themeColor,
                      child: Text(
                        contact.avatarLetter,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: contact.name,
                    showArrow: true,
                    onTap: () {
                      // 原生 QQ 这里点进去是资料卡
                    },
                  ),
                _buildListTile(
                  leading: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F3F5),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(Icons.add, color: Colors.grey, size: 28),
                  ),
                  title: '发起群聊',
                  showArrow: false,
                  onTap: () {},
                ),
              ]),
              const SizedBox(height: 12),
              // 第二块：查找聊天记录
              _buildSection([
                _buildListTile(
                  title: '查找聊天记录',
                  trailingText: '图片、视频、文件等',
                  showArrow: true,
                  onTap: () {},
                ),
              ]),
              const SizedBox(height: 12),
              // 第三块：设置项
              _buildSection([
                _buildSwitchTile('设为置顶', false, (v) {}),
                _buildListTile(
                  title: '特别关心',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        '未开启',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: Colors.grey,
                        size: 20,
                      ),
                    ],
                  ),
                  onTap: () {},
                ),
                if (contact != null)
                  _buildListTile(
                    title: 'TA 的人物卡',
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '微热 ${state.personCardForFriend(contact.id).temperatureValue}',
                          style: const TextStyle(
                            color: Colors.orange,
                            fontSize: 14,
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: Colors.grey,
                          size: 20,
                        ),
                      ],
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              PersonCardScreen(friendId: contact.id),
                        ),
                      );
                    },
                  ),
                _buildSwitchTile('隐藏会话', false, (v) {}),
                _buildSwitchTile('消息免打扰', false, (v) {}),
                _buildListTile(
                  title: '消息通知设置',
                  trailingText: '通知预览、提示音等',
                  showArrow: true,
                  onTap: () {},
                ),
              ]),
              const SizedBox(height: 12),
              // 第四块：背景
              _buildSection([
                _buildListTile(
                  title: '设置当前聊天背景',
                  showArrow: true,
                  onTap: () {},
                ),
              ]),
              const SizedBox(height: 12),
              // 第五块：删除
              _buildSection([
                _buildListTile(title: '删除聊天记录', showArrow: false, onTap: () {}),
              ]),
              const SizedBox(height: 24),
              Center(
                child: TextButton(
                  onPressed: () {},
                  child: const Text(
                    '被骚扰了？举报该用户',
                    style: TextStyle(color: Color(0xFF4B89DC), fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSection(List<Widget> children) {
    List<Widget> itemsWithDividers = [];
    for (int i = 0; i < children.length; i++) {
      itemsWithDividers.add(children[i]);
      if (i < children.length - 1) {
        itemsWithDividers.add(
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Divider(
              height: 0.5,
              color: Colors.grey.withValues(alpha: 0.1),
            ),
          ),
        );
      }
    }
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: itemsWithDividers),
    );
  }

  Widget _buildListTile({
    Widget? leading,
    required String title,
    String? trailingText,
    Widget? trailing,
    bool showArrow = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            if (leading != null) ...[leading, const SizedBox(width: 12)],
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 16, color: Colors.black),
              ),
            ),
            if (trailingText != null)
              Text(
                trailingText,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ?trailing,
            if (showArrow && trailing == null)
              const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 16, color: Colors.black),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: const Color(0xFF0099FF),
            activeTrackColor: const Color(0xFF0099FF).withValues(alpha: 0.5),
          ),
        ],
      ),
    );
  }
}

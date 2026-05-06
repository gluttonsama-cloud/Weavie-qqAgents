import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/contact.dart';
import '../state/app_state.dart';
import '../widgets/search_box.dart';
import 'chat_page.dart';
import 'profile_page.dart';
import 'star_map_screen.dart';

class ContactListScreen extends StatefulWidget {
  final VoidCallback onMenuTap;
  const ContactListScreen({super.key, required this.onMenuTap});
  @override
  State<ContactListScreen> createState() => _ContactListScreenState();
}

class _ContactListScreenState extends State<ContactListScreen> {
  int _tabIndex = 0;
  String _searchQuery = '';
  final _tabs = ['分组', '好友', '群聊', '频道', '机器人', '设备'];

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              '联系人',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            leading: GestureDetector(
              onTap: widget.onMenuTap,
              child: const Padding(
                padding: EdgeInsets.all(10.0),
                child: CircleAvatar(
                  backgroundColor: Color(0xFF0099FF),
                  child: Icon(Icons.person, color: Colors.white, size: 20),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.person_add_alt),
                onPressed: () {},
              ),
            ],
          ),
          body: Column(
            children: [
              SearchBox(onChanged: (q) => setState(() => _searchQuery = q)),
              _starMapEntry(),
              // 新朋友 / 群通知
              _entryItem(Icons.person_add, '新朋友'),
              _entryItem(Icons.notifications_outlined, '群通知'),
              const SizedBox(height: 8),
              // Tab 栏
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _tabs.length,
                  itemBuilder: (_, i) => GestureDetector(
                    onTap: () => setState(() => _tabIndex = i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _tabs[i],
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: _tabIndex == i
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: _tabIndex == i
                                  ? const Color(0xFF0099FF)
                                  : Colors.black87,
                            ),
                          ),
                          if (_tabIndex == i)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              width: 20,
                              height: 2,
                              color: const Color(0xFF0099FF),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
              // 内容区
              Expanded(child: _buildTabContent(state)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabContent(AppState state) {
    switch (_tabIndex) {
      case 0:
        return _buildGroupView(state);
      case 1:
        return _buildFriendView(state);
      case 2:
        return _buildGroupChatView(state);
      default:
        return Center(
          child: Text(
            '${_tabs[_tabIndex]} - 开发中',
            style: const TextStyle(color: Colors.grey),
          ),
        );
    }
  }

  // 分组视图
  Widget _buildGroupView(AppState state) {
    final groups = state.contactsByGroup;
    final filtered = _searchQuery.isEmpty ? groups : _filterGroups(groups);
    return ListView(
      children: filtered.entries
          .map(
            (e) => ExpansionTile(
              leading: const Icon(
                Icons.arrow_right,
                color: Colors.grey,
                size: 20,
              ),
              title: Text(e.key, style: const TextStyle(fontSize: 15)),
              trailing: Text(
                '${e.value.where((c) => c.onlineStatus == OnlineStatus.online).length}/${e.value.length}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              shape: const Border(),
              tilePadding: const EdgeInsets.symmetric(horizontal: 16),
              children: e.value.map((c) => _contactTile(c)).toList(),
            ),
          )
          .toList(),
    );
  }

  // 好友视图（平铺）
  Widget _buildFriendView(AppState state) {
    final contacts = state.searchContacts(_searchQuery);
    return ListView(children: contacts.map((c) => _contactTile(c)).toList());
  }

  // 群聊视图
  Widget _buildGroupChatView(AppState state) {
    final groups = state.groupConversations;
    return ListView(
      children: groups
          .map(
            (conv) => ListTile(
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: conv.themeColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    conv.avatarLetter,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              title: Text(
                conv.nameWithCount,
                style: const TextStyle(fontSize: 15),
              ),
              subtitle: Text(
                conv.lastMessage,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatPage(conversationId: conv.id),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _contactTile(Contact c) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: c.themeColor,
        child: Text(
          c.avatarLetter,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(c.name, style: const TextStyle(fontSize: 15)),
      subtitle: Text(
        c.signature.isNotEmpty ? c.signature : c.onlineLabel,
        style: TextStyle(
          fontSize: 12,
          color: c.onlineStatus == OnlineStatus.online
              ? Colors.green
              : Colors.grey,
        ),
      ),
      trailing: Text(
        c.relationLabel,
        style: const TextStyle(fontSize: 11, color: Colors.grey),
      ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProfilePage(contact: c)),
      ),
      onLongPress: () {
        // 长按直接发消息
        final state = context.read<AppState>();
        final conv = state.getOrCreatePrivateConversation(c);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ChatPage(conversationId: conv.id)),
        );
      },
    );
  }

  Widget _entryItem(IconData icon, String title) {
    return ListTile(
      leading: Icon(icon, color: Colors.black87, size: 24),
      title: Text(title, style: const TextStyle(fontSize: 16)),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 14,
        color: Colors.grey,
      ),
      dense: true,
    );
  }

  Widget _starMapEntry() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const StarMapScreen()),
        ),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFF8FBFF), Color(0xFFF1F5FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2EAF8)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4B89DC).withValues(alpha: 0.06),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF5AA9FF), Color(0xFF9C8CFF)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.auto_awesome, color: Colors.white),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '我的星图',
                      style: TextStyle(
                        color: Color(0xFF071D55),
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      '最近与你有关',
                      style: TextStyle(color: Color(0xFF7585A6), fontSize: 13),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '3 条事项 · 5 位相关人',
                      style: TextStyle(color: Color(0xFF9AA8C2), fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Text(
                '进入',
                style: TextStyle(
                  color: Color(0xFF0099FF),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: Color(0xFF7585A6)),
            ],
          ),
        ),
      ),
    );
  }

  Map<String, List<Contact>> _filterGroups(Map<String, List<Contact>> groups) {
    final result = <String, List<Contact>>{};
    for (final e in groups.entries) {
      final filtered = e.value
          .where((c) => c.name.contains(_searchQuery))
          .toList();
      if (filtered.isNotEmpty) result[e.key] = filtered;
    }
    return result;
  }
}

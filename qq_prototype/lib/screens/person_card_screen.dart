import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../agent/person_card_view_model.dart';
import '../models/social_memory.dart';

class PersonCardScreen extends StatefulWidget {
  final String friendId;

  const PersonCardScreen({super.key, required this.friendId});

  @override
  State<PersonCardScreen> createState() => _PersonCardScreenState();
}

class _PersonCardScreenState extends State<PersonCardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 1; // Default to '了解' as per screenshot, but PLAN says '相处'

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this, initialIndex: 1);
    _tabController.addListener(() {
      setState(() {
        _currentIndex = _tabController.index;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final vm = appState.personCardForFriend(widget.friendId);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('TA 的人物卡', style: TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.w600)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: kToolbarHeight + 20),
            _buildProfileHeader(vm),
            _buildTabs(),
            _buildContentPanel(vm),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(PersonCardViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF1F5FF),
            Color(0xFFFFFFFF),
            Color(0xFFF8FAFF),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3B82F6).withValues(alpha: 0.08),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Stack(
          children: [
            // Decorative Swirl/Glow
            Positioned(
              right: -40,
              top: -40,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFDCE7FF).withValues(alpha: 0.4),
                      const Color(0xFFDCE7FF).withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            // Quote Mark
            Positioned(
              right: 28,
              top: 32,
              child: Image.network(
                'https://api.iconify.design/ri:double-quotes-r.svg?color=%233b82f6&alpha=0.1',
                width: 64,
                height: 64,
                errorBuilder: (context, error, stackTrace) => Opacity(
                  opacity: 0.08,
                  child: Icon(Icons.format_quote_rounded, size: 80, color: Colors.blue.shade400),
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildAvatar(vm),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vm.displayName,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF111827),
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _buildTemperatureBadge(vm),
                            const SizedBox(height: 10),
                            Text(
                              '${vm.relationshipLabel} · 微热 ${vm.temperatureValue} · 最近更新 今天',
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade400, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Text(
                      vm.summary,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF374151),
                        height: 1.6,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _buildKeywordChip(vm.keywords[0]),
                      _buildKeywordChip(vm.keywords[1]),
                      _buildKeywordChip(vm.keywords[2]),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(PersonCardViewModel vm) {
    // Demo avatars
    String avatarUrl;
    if (vm.displayName.contains('小陈') || vm.displayName.contains('陈泽睿')) {
      avatarUrl = 'https://api.dicebear.com/7.x/adventurer/png?seed=Felix&backgroundColor=f8f9fa';
    } else if (vm.displayName.contains('小雨')) {
      avatarUrl = 'https://api.dicebear.com/7.x/adventurer/png?seed=Misty&backgroundColor=f8f9fa';
    } else if (vm.displayName.contains('阿杰')) {
      avatarUrl = 'https://api.dicebear.com/7.x/adventurer/png?seed=Jack&backgroundColor=f8f9fa';
    } else {
      avatarUrl = 'https://api.dicebear.com/7.x/adventurer/png?seed=Oliver&backgroundColor=f8f9fa';
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer Ring (Progress)
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.1), width: 3),
          ),
          child: CircularProgressIndicator(
            value: vm.temperatureValue / 100,
            strokeWidth: 3,
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
            backgroundColor: Colors.transparent,
          ),
        ),
        // Avatar Image
        Container(
          width: 82,
          height: 82,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: ClipOval(
            child: Image.network(
              avatarUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: Colors.blue.shade50,
                child: Center(
                  child: Text(
                    vm.displayName[0],
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.blue.shade300),
                  ),
                ),
              ),
            ),
          ),
        ),
        // Status Badge (Bell)
        Positioned(
          right: 4,
          bottom: 4,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(Icons.notifications_none_rounded, size: 10, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildTemperatureBadge(PersonCardViewModel vm) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFFEDD5), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.local_fire_department, size: 14, color: Colors.orange),
          const SizedBox(width: 2),
          Text(
            '微热 ${vm.temperatureValue}',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.orange),
          ),
          const SizedBox(width: 2),
          const Icon(Icons.chevron_right, size: 12, color: Colors.orange),
        ],
      ),
    );
  }

  Widget _buildKeywordChip(String label) {
    IconData icon;
    if (label.contains('比赛')) {
      icon = Icons.emoji_events_rounded;
    } else if (label.contains('沟通')) {
      icon = Icons.chat_bubble_rounded;
    } else if (label.contains('在线')) {
      icon = Icons.nightlight_rounded;
    } else {
      icon = Icons.bolt_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F8FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF3B82F6)),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF2563EB),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildTabItem('相处', 0),
          _buildTabItem('了解', 1),
          _buildTabItem('记忆', 2),
          _buildTabItem('小事', 3),
        ],
      ),
    );
  }

  Widget _buildTabItem(String label, int index) {
    bool isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Colors.black : Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 20,
            height: 3,
            decoration: BoxDecoration(
              color: isSelected ? Colors.blue : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentPanel(PersonCardViewModel vm) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.05),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: _currentIndex == 0
          ? _buildXiangChuPanel(vm)
          : _currentIndex == 1
              ? _buildLiaoJiePanel(vm)
              : _currentIndex == 2
                  ? _buildJiYiPanel(vm)
                  : _buildXiaoShiPanel(vm),
    );
  }

  Widget _buildXiangChuPanel(PersonCardViewModel vm) {
    return Container(
      key: const ValueKey(0),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FBFF),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            children: [
              // Panel Decoration
              Positioned(
                right: -10,
                bottom: -10,
                child: Opacity(
                  opacity: 0.03,
                  child: Icon(Icons.chat_bubble_rounded, size: 160, color: Colors.blue.shade600),
                ),
              ),
              Positioned(
                right: 60,
                bottom: 30,
                child: Opacity(
                  opacity: 0.03,
                  child: Icon(Icons.lightbulb_rounded, size: 100, color: Colors.blue.shade600),
                ),
              ),
              // Panel Content
              Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF8EBAFF), Color(0xFF4B89DC)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF4B89DC).withValues(alpha: 0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.favorite_rounded, size: 20, color: Colors.white),
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          '相处建议',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'TA 最近更关注项目推进。',
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF4B5563),
                        height: 1.7,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF4B5563),
                          height: 1.7,
                          fontWeight: FontWeight.w500,
                        ),
                        children: [
                          TextSpan(text: '可以这样开场：'),
                          TextSpan(
                            text: '“那个 AIGC 比赛方案后来怎么改的？”',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9), indent: 32, endIndent: 32),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.refresh_rounded, size: 20, color: Color(0xFF9CA3AF)),
                  label: const Text(
                    '换一条',
                    style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  width: 1.5,
                  height: 18,
                  color: const Color(0xFFF1F5F9),
                ),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.help_outline_rounded, size: 20, color: Color(0xFF9CA3AF)),
                  label: const Text(
                    '不太准',
                    style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildLiaoJiePanel(PersonCardViewModel vm) {
    return Container(
      key: const ValueKey(1),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FBFF),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 32, 32, 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDBEAFE),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.contact_page_rounded, size: 20, color: Color(0xFF3B82F6)),
                ),
                const SizedBox(width: 16),
                const Text(
                  '了解 TA',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF111827),
                  ),
                ),
              ],
            ),
          ),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 2.4,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            children: vm.basicInfoItems.entries.map((e) => _buildInfoItem(e.key, e.value)).toList(),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFF1F5F9), indent: 32, endIndent: 32),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: () {},
                  child: const Text(
                    '查看全部资料',
                    style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  width: 1.5,
                  height: 18,
                  color: const Color(0xFFF1F5F9),
                ),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.edit_rounded, size: 18, color: Color(0xFF9CA3AF)),
                  label: const Text(
                    '编辑',
                    style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    IconData icon;
    switch (label) {
      case '生日':
        icon = Icons.calendar_today_rounded;
        break;
      case '身份':
        icon = Icons.person_outline_rounded;
        break;
      case '喜欢':
        icon = Icons.favorite_outline_rounded;
        break;
      case '沟通偏好':
        icon = Icons.chat_bubble_outline_rounded;
        break;
      case '常在线':
        icon = Icons.access_time_rounded;
        break;
      case '聊得较多':
        icon = Icons.tag_rounded;
        break;
      default:
        icon = Icons.info_outline_rounded;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF93C5FD)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF), fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF374151), fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildJiYiPanel(PersonCardViewModel vm) {
    return Container(
      key: const ValueKey(2),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.book_outlined, size: 20, color: Colors.blue),
                ),
                const SizedBox(width: 12),
                const Text('记忆摘录', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          if (vm.memoryHighlights.isNotEmpty) ...[
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.format_quote, color: Colors.blue, size: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                        child: Text(
                          vm.memoryHighlights.first.title,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, height: 1.4),
                        ),
                      ),
                      const Align(
                        alignment: Alignment.centerRight,
                        child: Icon(Icons.format_quote, color: Colors.blue, size: 24),
                      ),
                      Text('来自聊天 · 最近确认', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                    ],
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Opacity(
                      opacity: 0.1,
                      child: Icon(Icons.menu_book, size: 80, color: Colors.blue.shade200),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ...vm.memoryHighlights.skip(1).map((m) => _buildJiYiItem(m.title, m.type)),
          ] else ...[
             const Padding(
               padding: EdgeInsets.all(40),
               child: Center(child: Text('暂无记忆数据', style: TextStyle(color: Colors.grey))),
             ),
          ],
          const Divider(height: 1),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () {},
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('全部记忆', style: TextStyle(color: Color(0xFF6B7280))),
                      Icon(Icons.chevron_right, size: 16, color: Colors.grey.shade400),
                    ],
                  ),
                ),
              ),
              Container(width: 1, height: 20, color: Colors.grey.shade200),
              Expanded(
                child: TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.settings_outlined, size: 16, color: Color(0xFF6B7280)),
                  label: const Text('管理', style: TextStyle(color: Color(0xFF6B7280))),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildJiYiItem(String text, MemoryType type) {
    IconData icon = switch (type) {
      MemoryType.event => Icons.calendar_today_outlined,
      MemoryType.topic => Icons.lightbulb_outline,
      _ => Icons.circle,
    };
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade100),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade400),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
          Icon(Icons.chevron_right, size: 16, color: Colors.grey.shade300),
        ],
      ),
    );
  }

  Widget _buildXiaoShiPanel(PersonCardViewModel vm) {
    return Container(
      key: const ValueKey(3),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.favorite, size: 20, color: Colors.blue),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('相处小事', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    Text('记录一些值得记得的相处细节', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                  ],
                ),
              ],
            ),
          ),
          ...vm.smallNotes.map((note) => _buildXiaoShiItem(note)),
          const Divider(height: 1),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () {},
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('${vm.smallNotes.length} 条', style: TextStyle(color: Colors.blue.shade700)),
                      Icon(Icons.chevron_right, size: 16, color: Colors.blue.shade200),
                    ],
                  ),
                ),
              ),
              Container(width: 1, height: 20, color: Colors.grey.shade200),
              Expanded(
                child: TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add_circle_outline, size: 16, color: Color(0xFF6B7280)),
                  label: const Text('新增', style: TextStyle(color: Color(0xFF6B7280))),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildXiaoShiItem(String note) {
    IconData icon;
    if (note.contains('忙')) {
      icon = Icons.description_outlined;
    } else if (note.contains('晚')) {
      icon = Icons.nightlight_outlined;
    } else if (note.contains('方案')) {
      icon = Icons.chat_bubble_outline;
    } else {
      icon = Icons.circle_outlined;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.blue.shade300),
          const SizedBox(width: 12),
          Expanded(child: Text(note, style: const TextStyle(fontSize: 14))),
          Icon(Icons.chevron_right, size: 16, color: Colors.grey.shade300),
        ],
      ),
    );
  }
}

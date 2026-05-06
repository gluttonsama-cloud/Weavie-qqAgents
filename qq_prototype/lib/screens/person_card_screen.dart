import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../agent/person_card_view_model.dart';
import '../models/social_memory.dart';
import 'star_map_screen.dart';

class PersonCardScreen extends StatefulWidget {
  final String friendId;

  const PersonCardScreen({super.key, required this.friendId});

  @override
  State<PersonCardScreen> createState() => _PersonCardScreenState();
}

class _PersonCardScreenState extends State<PersonCardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this, initialIndex: 0);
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
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'TA 的人物卡',
          style: GoogleFonts.notoSerifSc(
            color: Colors.black,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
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
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.shade900.withValues(alpha: 0.05),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: Stack(
          children: [
            // Background Gradient & Sparkles
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [const Color(0xFFF8FAFF), const Color(0xFFFFFFFF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
            // Quotes Decor
            Positioned(
              right: 20,
              top: 20,
              child: Opacity(
                opacity: 0.06,
                child: Icon(
                  Icons.format_quote_rounded,
                  size: 100,
                  color: Colors.blue.shade600,
                ),
              ),
            ),
            // Background Sparkles
            Positioned(
              right: 40,
              top: 140,
              child: Opacity(
                opacity: 0.4,
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 16,
                  color: Colors.blue.shade100,
                ),
              ),
            ),
            Positioned(
              left: 40,
              top: 100,
              child: Opacity(
                opacity: 0.2,
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 12,
                  color: Colors.blue.shade100,
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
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
                              style: GoogleFonts.notoSerifSc(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFF111827),
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _buildTemperatureBadge(vm),
                            const SizedBox(height: 12),
                            Text(
                              '${vm.relationshipLabel} · 微热 ${vm.temperatureValue} · 最近更新 今天',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF94A3B8),
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Padding(
                    padding: const EdgeInsets.only(right: 20),
                    child: Text(
                      vm.summary,
                      style: GoogleFonts.notoSerifSc(
                        fontSize: 15,
                        color: const Color(0xFF475569),
                        height: 1.85,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildKeywordChip(
                        vm.keywords[0],
                        const Color(0xFFEFF6FF),
                        const Color(0xFF3B82F6),
                        Icons.emoji_events_rounded,
                      ),
                      _buildKeywordChip(
                        vm.keywords[1],
                        const Color(0xFFF0F9FF),
                        const Color(0xFF0EA5E9),
                        Icons.chat_bubble_rounded,
                      ),
                      _buildKeywordChip(
                        vm.keywords[2],
                        const Color(0xFFF5F3FF),
                        const Color(0xFF6366F1),
                        Icons.nights_stay_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              StarMapScreen(focusedFriendId: vm.friendId),
                        ),
                      ),
                      icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                      label: const Text('在星图中查看'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF3B82F6),
                        side: const BorderSide(color: Color(0xFFBFDBFE)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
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
    String avatarUrl;
    if (vm.displayName.contains('小陈') || vm.displayName.contains('陈泽睿')) {
      avatarUrl =
          'https://img.onlinedown.net/v5/soft/202305/10/1683701655_958_464.jpg'; // Better Shin-chan avatar
    } else if (vm.displayName.contains('小雨')) {
      avatarUrl =
          'https://api.dicebear.com/7.x/adventurer/png?seed=Misty&backgroundColor=f8f9fa';
    } else if (vm.displayName.contains('阿杰')) {
      avatarUrl =
          'https://api.dicebear.com/7.x/adventurer/png?seed=Jack&backgroundColor=f8f9fa';
    } else {
      avatarUrl =
          'https://api.dicebear.com/7.x/adventurer/png?seed=Oliver&backgroundColor=f8f9fa';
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
            border: Border.all(
              color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
              width: 3,
            ),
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
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade300,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        // Status Badge (Bell)
        Positioned(
          right: 4,
          bottom: 10,
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.notifications_rounded,
              size: 12,
              color: Colors.white,
            ),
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
          const Icon(
            Icons.local_fire_department,
            size: 14,
            color: Colors.orange,
          ),
          const SizedBox(width: 2),
          Text(
            '微热 ${vm.temperatureValue}',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.orange,
            ),
          ),
          const SizedBox(width: 2),
          const Icon(Icons.chevron_right, size: 12, color: Colors.orange),
        ],
      ),
    );
  }

  Widget _buildKeywordChip(
    String text,
    Color bgColor,
    Color textColor,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: textColor),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: textColor,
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
          _buildTabItem('发现', 3),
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
            style: isSelected
                ? GoogleFonts.notoSerifSc(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Colors.black,
                  )
                : TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                    color: Colors.grey.shade600,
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
          : _buildFaXianPanel(vm),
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
                  child: Icon(
                    Icons.chat_bubble_rounded,
                    size: 160,
                    color: Colors.blue.shade600,
                  ),
                ),
              ),
              Positioned(
                right: 60,
                bottom: 30,
                child: Opacity(
                  opacity: 0.03,
                  child: Icon(
                    Icons.lightbulb_rounded,
                    size: 100,
                    color: Colors.blue.shade600,
                  ),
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
                                color: const Color(
                                  0xFF4B89DC,
                                ).withValues(alpha: 0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.favorite_rounded,
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          '相处建议',
                          style: GoogleFonts.notoSerifSc(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF111827),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'TA 最近更关注项目推进。',
                      style: GoogleFonts.notoSerifSc(
                        fontSize: 15,
                        color: const Color(0xFF475569),
                        height: 1.8,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    RichText(
                      text: TextSpan(
                        style: GoogleFonts.notoSerifSc(
                          fontSize: 15,
                          color: const Color(0xFF475569),
                          height: 1.8,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.2,
                        ),
                        children: [
                          const TextSpan(text: '可以这样开场：'),
                          TextSpan(
                            text: '“那个 AIGC 比赛方案后来怎么改的？”',
                            style: GoogleFonts.notoSerifSc(
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF1E293B),
                              backgroundColor: const Color(0xFFF1F5F9),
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
          const Divider(
            height: 1,
            color: Color(0xFFF1F5F9),
            indent: 32,
            endIndent: 32,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.refresh_rounded,
                      size: 20,
                      color: Color(0xFF9CA3AF),
                    ),
                    label: const Text(
                      '换一条',
                      style: TextStyle(
                        color: Color(0xFF9CA3AF),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 1.5,
                  height: 20,
                  color: const Color(0xFFF1F5F9),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.help_outline_rounded,
                      size: 20,
                      color: Color(0xFF9CA3AF),
                    ),
                    label: const Text(
                      '不太准',
                      style: TextStyle(
                        color: Color(0xFF9CA3AF),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
                  child: const Icon(
                    Icons.contact_page_rounded,
                    size: 20,
                    color: Color(0xFF3B82F6),
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  '了解 TA',
                  style: GoogleFonts.notoSerifSc(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF111827),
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
            children: vm.basicInfoItems.entries
                .map((e) => _buildInfoItem(e.key, e.value))
                .toList(),
          ),
          const SizedBox(height: 16),
          const Divider(
            height: 1,
            color: Color(0xFFF1F5F9),
            indent: 32,
            endIndent: 32,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Center(
                    child: TextButton(
                      onPressed: () {},
                      child: const Text(
                        '查看全部资料',
                        style: TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 1.5,
                  height: 20,
                  color: const Color(0xFFF1F5F9),
                ),
                Expanded(
                  child: Center(
                    child: TextButton.icon(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.edit_rounded,
                        size: 18,
                        color: Color(0xFF9CA3AF),
                      ),
                      label: const Text(
                        '编辑',
                        style: TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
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
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF9CA3AF),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF374151),
                    fontWeight: FontWeight.w600,
                  ),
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
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 28, 28, 4),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2FE),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    size: 20,
                    color: Color(0xFF0EA5E9),
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  '记忆摘录',
                  style: GoogleFonts.notoSerifSc(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF1E293B),
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          if (vm.memoryHighlights.isNotEmpty) ...[
            // 1. Featured Summary Section (Integrated into background)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Illustration background - Using the generated image
                  Positioned(
                    right: -40,
                    bottom: -30,
                    child: Opacity(
                      opacity: 0.15,
                      child: Image.file(
                        File(
                          r'C:\Users\arthur\.gemini\antigravity\brain\56908116-16c5-4e82-8d40-d0d2f081c73f\book_quill_illustration_1777972244925.png',
                        ),
                        width: 170,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                              Icons.menu_book_rounded,
                              size: 100,
                              color: Colors.blue,
                            ),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.format_quote_rounded,
                        color: Color(0xFFE0E7FF),
                        size: 36,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 8,
                          right: 40,
                          top: 2,
                          bottom: 2,
                        ),
                        child: Text(
                          vm.memoryHighlights.first.title,
                          style: GoogleFonts.notoSerifSc(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF0F172A),
                            height: 1.35,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 20),
                          child: Transform.rotate(
                            angle: 3.14,
                            child: const Icon(
                              Icons.format_quote_rounded,
                              color: Color(0xFFE0E7FF),
                              size: 36,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '来自聊天 · 最近确认',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade400,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // 2. Memory List Items (Individual white cards)
            ...vm.memoryHighlights
                .skip(1)
                .map((m) => _buildJiYiItem(m.title, m.type)),
          ] else ...[
            const Padding(
              padding: EdgeInsets.all(48),
              child: Center(
                child: Text(
                  '暂无记忆数据',
                  style: TextStyle(
                    color: Color(0xFF94A3B8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],

          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 24),
            child: Row(
              children: [
                TextButton(
                  onPressed: () {},
                  child: Row(
                    children: [
                      const Text(
                        '全部记忆',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: Colors.grey.shade300,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.settings_outlined,
                    size: 16,
                    color: Color(0xFF94A3B8),
                  ),
                  label: const Text(
                    '管理',
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _buildJiYiItem(String text, MemoryType type) {
    IconData icon = switch (type) {
      MemoryType.event => Icons.calendar_today_rounded,
      MemoryType.topic => Icons.lightbulb_outline_rounded,
      MemoryType.preference => Icons.auto_awesome_rounded,
      MemoryType.dynamic => Icons.rss_feed_rounded,
      _ => Icons.circle_rounded,
    };
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.01),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFFCBD5E1)),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF475569),
                fontWeight: FontWeight.w600,
                letterSpacing: -0.1,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: Colors.grey.shade300,
          ),
        ],
      ),
    );
  }

  Widget _buildFaXianPanel(PersonCardViewModel vm) {
    return Container(
      key: const ValueKey(3),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header with Illustration
          Stack(
            clipBehavior: Clip.none,
            children: [
              // Background Sparkles
              Positioned(
                right: 120,
                top: 20,
                child: Opacity(
                  opacity: 0.4,
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 14,
                    color: Colors.blue.shade100,
                  ),
                ),
              ),
              Positioned(
                right: 80,
                top: 40,
                child: Opacity(
                  opacity: 0.4,
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 10,
                    color: Colors.blue.shade100,
                  ),
                ),
              ),
              // Illustration
              Positioned(
                right: -10,
                top: -10,
                child: Opacity(
                  opacity: 0.9,
                  child: Image.file(
                    File(
                      r'C:\Users\arthur\.gemini\antigravity\brain\56908116-16c5-4e82-8d40-d0d2f081c73f\little_things_icon_3d_1777973653463.png',
                    ),
                    width: 150,
                    height: 120,
                    fit: BoxFit.contain,
                    color: Colors.white.withValues(alpha: 0.1),
                    colorBlendMode: BlendMode.dstATop, // This helps blending
                    errorBuilder: (context, error, stackTrace) =>
                        const SizedBox(width: 140, height: 100),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 32, 28, 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0E7FF).withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        size: 22,
                        color: Color(0xFF6366F1),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '相处发现',
                          style: GoogleFonts.notoSerifSc(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '织友为你发现的相处细节',
                          style: GoogleFonts.notoSerifSc(
                            fontSize: 13,
                            color: const Color(0xFF9CA3AF),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // List Items
          ...vm.smallNotes.map((note) => _buildFaXianItem(note)),

          const SizedBox(height: 8),
          const Divider(
            height: 1,
            color: Color(0xFFF1F5F9),
            indent: 24,
            endIndent: 24,
          ),

          // Footer
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Center(
                    child: TextButton(
                      onPressed: () {},
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${vm.smallNotes.length} 条',
                            style: const TextStyle(
                              color: Color(0xFF3B82F6),
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: Color(0xFFBFDBFE),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 1.5,
                  height: 20,
                  color: const Color(0xFFF1F5F9),
                ),
                Expanded(
                  child: Center(
                    child: TextButton.icon(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.add_circle_outline_rounded,
                        size: 20,
                        color: Color(0xFF9CA3AF),
                      ),
                      label: const Text(
                        '新增',
                        style: TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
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

  Widget _buildFaXianItem(String note) {
    IconData icon;
    if (note.contains('忙')) {
      icon = Icons.description_rounded;
    } else if (note.contains('晚')) {
      icon = Icons.nights_stay_rounded;
    } else if (note.contains('方案')) {
      icon = Icons.chat_bubble_rounded;
    } else {
      icon = Icons.circle_rounded;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF60A5FA)),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              note,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF334155),
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: Color(0xFFCBD5E1),
          ),
        ],
      ),
    );
  }
}

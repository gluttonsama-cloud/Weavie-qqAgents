import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/demo_story.dart';
import '../models/contact.dart';
import '../state/app_state.dart';
import '../widgets/star_map_canvas.dart';
import 'person_card_screen.dart';
import 'chat_page.dart';

const _zhiyouUiFontFallback = [
  'PingFang SC',
  'Microsoft YaHei',
  'Noto Sans CJK SC',
  'Source Han Sans SC',
  'Segoe UI',
  'sans-serif',
];

class StarMapScreen extends StatefulWidget {
  final String? focusedFriendId;

  const StarMapScreen({super.key, this.focusedFriendId});

  @override
  State<StarMapScreen> createState() => _StarMapScreenState();
}

class _StarMapScreenState extends State<StarMapScreen> {
  int _tabIndex = 0;
  bool _relatedExpanded = false;
  late bool _nodesExpanded;
  bool _recentView = false;
  String _group = '全部';
  String? _focusedFriendId;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _focusedFriendId = widget.focusedFriendId;
    _nodesExpanded = false;
    _relatedExpanded = false;
    _pageController = PageController(initialPage: _tabIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _CosmicBackground(),
          DefaultTextStyle.merge(
            style: const TextStyle(
              fontFamilyFallback: [
                '-apple-system',
                'BlinkMacSystemFont',
                'PingFang SC',
                'Helvetica Neue',
                'Microsoft YaHei',
                'Noto Sans CJK SC',
                'Source Han Sans SC',
                'Segoe UI',
                'sans-serif',
              ],
              height: 1.32,
              letterSpacing: 0,
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  Positioned(
                    right: 18,
                    top: 50,
                    child: Icon(
                      Icons.auto_awesome,
                      color: const Color(0xFF7B8DFF).withValues(alpha: 0.38),
                      size: 30,
                    ),
                  ),
                  Column(
                    children: [
                      _buildHeader(),
                      Expanded(
                        child: PageView(
                          controller: _pageController,
                          onPageChanged: (index) =>
                              setState(() => _tabIndex = index),
                          children: [
                            _StarHomePage(
                              relatedExpanded: _relatedExpanded,
                              nodesExpanded: _nodesExpanded,
                              recentView: _recentView,
                              group: _group,
                              focusedFriendId: _focusedFriendId,
                              onToggleRelated: () => setState(
                                () => _relatedExpanded = !_relatedExpanded,
                              ),
                              onToggleNodes: () => setState(() {
                                _nodesExpanded = !_nodesExpanded;
                                if (_nodesExpanded) {
                                  _relatedExpanded = false;
                                  _focusedFriendId = null;
                                }
                              }),
                              onViewChanged: (recent) =>
                                  setState(() => _recentView = recent),
                              onGroupChanged: (group) =>
                                  setState(() => _group = group),
                              onFocusFriend: (friendId) => setState(() {
                                // Focus friend behavior: expand nodes, collapse items
                                _nodesExpanded = true;
                                _relatedExpanded = false;
                                _focusedFriendId = friendId;
                              }),
                              onCloseFriend: () => setState(() {
                                _focusedFriendId = null;
                              }),
                            ),
                            const _ThemePage(),
                            const _SuggestionPage(),
                          ],
                        ),
                      ),
                      _buildInnerNav(),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 22, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Elegant Back Button
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.4),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: Color(0xFF10285F),
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _tabIndex == 2 ? '建议' : '星图',
                      style: const TextStyle(
                        fontSize: 35,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF10285F),
                        height: 1.1,
                        letterSpacing: 2.0,
                        fontFamilyFallback: [
                          'Noto Serif SC',
                          'Georgia',
                          'serif',
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Animated Sparkle Accent
                    _TitleSparkle(),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _tabIndex == 0
                      ? '今天与你有关'
                      : _tabIndex == 1
                      ? '看见关系背后的主题'
                      : '把关系和事项，变成下一步行动',
                  style: TextStyle(
                    color: const Color(0xFF7B8DFF).withValues(alpha: 0.8),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
          _HeaderActionIcon(icon: Icons.search, size: 28),
          _HeaderActionIcon(
            icon: Icons.chat_bubble_outline,
            size: 26,
            hasRedDot: true,
          ),
        ],
      ),
    );
  }

  Widget _buildInnerNav() {
    final items = [
      (Icons.auto_awesome, '星图'),
      (Icons.explore_outlined, '主题'),
      (Icons.lightbulb_outline, '建议'),
    ];
    return Container(
      margin: const EdgeInsets.fromLTRB(0, 0, 0, 0),
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6273A8).withValues(alpha: 0.12),
            blurRadius: 26,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (var i = 0; i < items.length; i++)
            GestureDetector(
              onTap: () {
                setState(() => _tabIndex = i);
                _pageController.animateToPage(
                  i,
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOutQuart,
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    items[i].$1,
                    color: _tabIndex == i
                        ? const Color(0xFF2676FF)
                        : const Color(0xFF7A869F),
                    size: 28,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    items[i].$2,
                    style: TextStyle(
                      color: _tabIndex == i
                          ? const Color(0xFF2676FF)
                          : const Color(0xFF7A869F),
                      fontSize: 14,
                      fontWeight: _tabIndex == i
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _tabIndex == i
                          ? const Color(0xFF2676FF)
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _StarHomePage extends StatelessWidget {
  final bool relatedExpanded;
  final bool nodesExpanded;
  final bool recentView;
  final String group;
  final String? focusedFriendId;
  final VoidCallback onToggleRelated;
  final VoidCallback onToggleNodes;
  final ValueChanged<bool> onViewChanged;
  final ValueChanged<String> onGroupChanged;
  final ValueChanged<String> onFocusFriend;
  final VoidCallback onCloseFriend;

  const _StarHomePage({
    required this.relatedExpanded,
    required this.nodesExpanded,
    required this.recentView,
    required this.group,
    required this.focusedFriendId,
    required this.onToggleRelated,
    required this.onToggleNodes,
    required this.onViewChanged,
    required this.onGroupChanged,
    required this.onFocusFriend,
    required this.onCloseFriend,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final focusContact = focusedFriendId == null
            ? null
            : state.getContactById(focusedFriendId!);

        return LayoutBuilder(
          builder: (context, constraints) {
            final fullHeight = constraints.maxHeight;
            const peekHeight = 280.0;
            const ghostlyHeight = 450.0; // INCREASED to prevent clipping

            return Stack(
              clipBehavior: Clip.none,
              children: [
                // 1. Background: Star Map Node Card
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOutCubic,
                  top: nodesExpanded
                      ? 0
                      : (relatedExpanded ? fullHeight : peekHeight + 14),
                  left: 18,
                  right: 18,
                  height: nodesExpanded ? fullHeight - 20 : ghostlyHeight,
                  child: _NodeCard(
                    expanded: nodesExpanded,
                    recentView: recentView,
                    group: group,
                    focusedFriendId: focusedFriendId,
                    onToggle: onToggleNodes,
                    onViewChanged: onViewChanged,
                    onGroupChanged: onGroupChanged,
                    onFocusFriend: onFocusFriend,
                    onCenterTap: onToggleNodes,
                  ),
                ),

                // 2. Foreground: Related Items Card
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOutCubic,
                  top: relatedExpanded
                      ? 0
                      : (nodesExpanded ? -peekHeight - 100 : 0),
                  left: 18,
                  right: 18,
                  height: relatedExpanded ? fullHeight - 20 : peekHeight,
                  child: _RelatedCard(
                    expanded: relatedExpanded,
                    onToggle: onToggleRelated,
                    onFocusFriend: onFocusFriend,
                  ),
                ),

                // 3. Focus Card (Floating popup)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutBack,
                  bottom: (focusContact != null && !relatedExpanded && nodesExpanded)
                      ? 0
                      : -650,
                  left: 18,
                  right: 18,
                  child: focusContact == null
                      ? const SizedBox()
                      : _FocusCard(
                          contact: focusContact,
                          onClose: onCloseFriend,
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _RelatedCard extends StatelessWidget {
  final bool expanded;
  final VoidCallback onToggle;
  final ValueChanged<String> onFocusFriend;

  const _RelatedCard({
    required this.expanded,
    required this.onToggle,
    required this.onFocusFriend,
  });

  @override
  Widget build(BuildContext context) {
    final storyItems = context.watch<AppState>().starMapTodayItems;
    final items = storyItems
        .map(
          (item) =>
              _RelatedItem(item.tag, item.title, item.subtitle, item.friendId),
        )
        .toList();
    final extraCount = (items.length - 2).clamp(0, items.length);

    // REDESIGN: Unified Flat Panel
    return _SoftCard(
      color: Colors.white.withValues(alpha: 0.7), // Lighter than main cards
      child: Column(
        children: [
          _SectionHeader(
            icon: Icons.auto_awesome,
            title: expanded ? '与你有关' : '与你有关 · ${items.length} 条',
            action: expanded ? '收起' : '查看全部',
            expanded: expanded,
            onTap: onToggle,
          ),
          const SizedBox(height: 4),
          Flexible(
            flex: expanded ? 1 : 0,
            fit: expanded ? FlexFit.tight : FlexFit.loose,
            child: SingleChildScrollView(
              physics: expanded ? null : const NeverScrollableScrollPhysics(),
              child: Column(
                children: [
                  if (expanded) ...[
                    for (int i = 0; i < items.length; i++) ...[
                      if (i > 0) const _ThinDivider(),
                      GestureDetector(
                        onTap: () => onFocusFriend(items[i].friendId),
                        child: _RelatedItemTile(item: items[i]),
                      ),
                    ],
                  ] else ...[
                    for (int i = 0; i < items.take(2).length; i++) ...[
                      if (i > 0) const _ThinDivider(),
                      GestureDetector(
                        onTap: () {
                          onToggle();
                          onFocusFriend(items[i].friendId);
                        },
                        child: _RelatedItemTile(item: items[i]),
                      ),
                    ],
                    const _ThinDivider(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
                      child: GestureDetector(
                        onTap: onToggle,
                        child: Row(
                          children: [
                            Text(
                              '还有 $extraCount 条重要事项...',
                              style: const TextStyle(
                                color: Color(0xFF7585A6),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            const Icon(
                              Icons.keyboard_arrow_down,
                              color: Color(0xFF7B8DFF),
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NodeCard extends StatelessWidget {
  final bool expanded;
  final bool recentView;
  final String group;
  final String? focusedFriendId;
  final VoidCallback onToggle;
  final ValueChanged<bool> onViewChanged;
  final ValueChanged<String> onGroupChanged;
  final ValueChanged<String> onFocusFriend;
  final VoidCallback onCenterTap;

  const _NodeCard({
    required this.expanded,
    required this.recentView,
    required this.group,
    required this.focusedFriendId,
    required this.onToggle,
    required this.onViewChanged,
    required this.onGroupChanged,
    required this.onFocusFriend,
    required this.onCenterTap,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final nodes = _buildNodes(state);
        return _SoftCard(
          child: Column(
            children: [
              _SectionHeader(
                icon: Icons.auto_awesome,
                title: '我的节点',
                action: expanded ? '收起' : '展开',
                expanded: expanded,
                onTap: onToggle,
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: expanded
                      ? null
                      : const NeverScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      if (expanded) ...[
                        const SizedBox(height: 14),
                        _SegmentedPill(
                          left: '有事相关',
                          right: '最近点亮',
                          rightSelected: recentView,
                          onChanged: onViewChanged,
                        ),
                        const SizedBox(height: 14),
                        _GroupFilter(
                          selected: group,
                          onChanged: onGroupChanged,
                        ),
                        const SizedBox(height: 8),
                        AspectRatio(
                          aspectRatio: 0.92,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 400),
                            switchInCurve: Curves.easeOut,
                            switchOutCurve: Curves.easeIn,
                            child: StarMapCanvas(
                              key: ValueKey('canvas_${group}_$recentView'),
                              nodes: nodes,
                              onNodeTap: onFocusFriend,
                              onCenterTap: onCenterTap,
                              isExpanded: expanded,
                            ),
                          ),
                        ),
                        Container(
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFE4EAF7)),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            '查看更多${group == '全部' ? '联系人' : group}  >',
                            style: const TextStyle(
                              color: Color(0xFF617193),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 280, // Slightly more room for the starfield
                          child: StarMapCanvas(
                            nodes: nodes,
                            onNodeTap: (_) {},
                            onCenterTap: onCenterTap,
                            isExpanded: false,
                          ),
                        ),
                        const SizedBox(height: 4), // Tighten gap
                        GestureDetector(
                          onTap: onToggle,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                '点击展开关系星图',
                                style: TextStyle(
                                  color: Color(0xFF7585A6),
                                  fontSize: 15, // Slightly smaller/cleaner
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFFE2E9F7), // Lighter
                                    width: 1.0, // Thinner
                                  ),
                                ),
                                child: const Icon(
                                  Icons.keyboard_arrow_down,
                                  color: Color(0xFF8DA3FF), // More ethereal
                                  size: 18,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24), // Bottom breathing room
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<StarMapPersonNode> _buildNodes(AppState state) {
    // 1. Collect candidate IDs
    final List<String> candidateIds = [];
    if (recentView) {
      candidateIds.addAll(['c4', 'c2', 'c8', 'c7', 'c1']);
    } else {
      candidateIds.addAll(['c1', 'c8', 'c3', 'c2', 'c4']);
    }

    if (expanded) {
      for (final c in state.contacts) {
        if (!candidateIds.contains(c.id)) candidateIds.add(c.id);
      }
    }

    final filteredIds = candidateIds.where((id) {
      if (group == '全部') return true;
      final contact = state.getContactById(id);
      if (contact == null) return false;
      if (group == '同学') return contact.group.contains('同学');
      return contact.group == group;
    }).toList();

    // 4. Sort and Limit to 6 nodes (By Importance/Temperature)
    filteredIds.sort((a, b) {
      final tempA = state.personCardForFriend(a).temperatureValue;
      final tempB = state.personCardForFriend(b).temperatureValue;
      return tempB.compareTo(tempA);
    });

    // Ensure focused friend is always visible if they exist
    List<String> displayIds = filteredIds;
    if (focusedFriendId != null && !displayIds.take(6).contains(focusedFriendId)) {
      // Find where they are and bring to front if they are in candidates
      if (displayIds.contains(focusedFriendId)) {
        displayIds.remove(focusedFriendId);
        displayIds.insert(0, focusedFriendId!);
      }
    }
    displayIds = displayIds.take(6).toList();

    // 3. Dynamic Organic Layout
    final nodes = <StarMapPersonNode>[];
    for (int i = 0; i < displayIds.length; i++) {
      final id = displayIds[i];
      final contact = state.getContactById(id);
      if (contact == null) continue;

      final card = state.personCardForFriend(id);
      final temperature = card.temperatureValue;

      // Radius based on temperature: 0.18 (hot) to 0.42 (cold)
      final radius = 0.42 - (temperature / 100.0 * 0.24);

      // Angle: distribute evenly but add a bit of deterministic jitter
      final baseAngle = (i * 2 * math.pi / displayIds.length) - (math.pi / 2);
      final jitter = (math.Random(id.hashCode).nextDouble() - 0.5) * 0.3;
      final angle = baseAngle + jitter;

      final nx = 0.5 + radius * math.cos(angle);
      final ny = 0.52 + radius * math.sin(angle);

      nodes.add(
        StarMapPersonNode(
          friendId: contact.id,
          name: contact.name,
          avatarLetter: contact.avatarLetter,
          color: contact.themeColor,
          status: recentView
              ? '${state.personCardForFriend(contact.id).temperatureValue}℃'
              : _getDemoStatus(id),
          x: nx,
          y: ny,
          highlighted: focusedFriendId == contact.id,
        ),
      );
    }
    return nodes;
  }

  String _getDemoStatus(String id) {
    const statuses = {
      'c1': '约定',
      'c8': '任务',
      'c3': 'DDL',
      'c2': '生日',
      'c4': '提醒',
      'c7': '最近联系',
    };
    return statuses[id] ?? '常联系';
  }
}

class _FocusCard extends StatelessWidget {
  final Contact contact;
  final VoidCallback? onClose;

  const _FocusCard({required this.contact, this.onClose});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final memories = state.memoriesForFriend(contact.id).take(2).toList();
    final card = state.personCardForFriend(contact.id);
    final focusSuggestion = state.starMapSuggestions
        .where((suggestion) => suggestion.friendId == contact.id)
        .firstOrNull;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6375AD).withValues(alpha: 0.15),
            blurRadius: 30,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle/Indicator
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5EBF7),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Header Section
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 38,
                      backgroundColor: contact.themeColor.withValues(
                        alpha: 0.15,
                      ),
                      child: CircleAvatar(
                        radius: 34,
                        backgroundColor: contact.themeColor,
                        child: Text(
                          contact.avatarLetter,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 24,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  contact.name,
                                  style: const TextStyle(
                                    color: Color(0xFF10285F),
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  maxLines: 1,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.auto_awesome,
                                size: 18,
                                color: Color(0xFF8EA4FF),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          // Use a Row for tags to force them into one line
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final tag in card.keywords.take(2))
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: _TagChip(
                                      label: tag,
                                      color: const Color(0xFFE8F1FF),
                                      textColor: const Color(0xFF2676FF),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Status Badge with constraints
                    if (focusSuggestion != null)
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F8FC),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                focusSuggestion.title.contains('生日')
                                    ? Icons.cake
                                    : Icons.calendar_today,
                                size: 14,
                                color: const Color(0xFF6F8DFF),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  focusSuggestion.title,
                                  style: const TextStyle(
                                    color: Color(0xFF10285F),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  maxLines: 1,
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                size: 14,
                                color: Color(0xFFA9B4CA),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),

                // Content that might overflow on small devices
                Flexible(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Memories Section
                        Row(
                          children: [
                            const Text(
                              '最近相关记忆',
                              style: TextStyle(
                                color: Color(0xFF10285F),
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.auto_awesome,
                              size: 14,
                              color: Color(0xFF8EA4FF),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: () {},
                              child: const Row(
                                children: [
                                  Text(
                                    '查看全部',
                                    style: TextStyle(
                                      color: Color(0xFF7585A6),
                                      fontSize: 14,
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right,
                                    size: 16,
                                    color: Color(0xFF7585A6),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFBFBFE),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFF0F3F9)),
                          ),
                          child: Column(
                            children: [
                              if (memories.isEmpty)
                                const Text(
                                  '暂无相关记忆',
                                  style: TextStyle(color: Color(0xFFA9B4CA)),
                                )
                              else
                                for (final memory in memories)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 6,
                                          height: 6,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF8EA4FF),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            memory.title,
                                            style: const TextStyle(
                                              color: Color(0xFF405174),
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Suggestions Section
                        const Row(
                          children: [
                            Text(
                              '星图建议',
                              style: TextStyle(
                                color: Color(0xFF10285F),
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: 6),
                            Icon(
                              Icons.auto_awesome,
                              size: 14,
                              color: Color(0xFF8EA4FF),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFFF2F5FB,
                            ).withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.auto_awesome,
                                size: 20,
                                color: Color(0xFF6F8DFF),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  focusSuggestion?.detail ??
                                      card.defaultSuggestion,
                                  style: const TextStyle(
                                    color: Color(0xFF405174),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Action Buttons
                        Row(
                          children: [
                            _ActionButton(
                              icon:
                                  focusSuggestion?.actionLabel.contains('祝福') ==
                                      true
                                  ? Icons.brush
                                  : Icons.card_giftcard,
                              label: focusSuggestion?.actionLabel ?? '发消息',
                              color: const Color(0xFFEEF2FF),
                              iconColor: const Color(0xFF5A75FF),
                            ),
                            const SizedBox(width: 12),
                            const _ActionButton(
                              icon: Icons.notifications_none,
                              label: '设提醒',
                              color: Color(0xFFF2F5FB),
                              iconColor: Color(0xFF617193),
                            ),
                            const SizedBox(width: 12),
                            _ActionButton(
                              icon: Icons.person_outline,
                              label: '查看人物卡',
                              color: const Color(0xFFF2F5FB),
                              iconColor: const Color(0xFF617193),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PersonCardScreen(friendId: contact.id),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // Close Button
            Positioned(
              right: -10,
              top: -10,
              child: IconButton(
                onPressed: onClose,
                icon: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF0F3F9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    size: 18,
                    color: Color(0xFF7585A6),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;

  const _TagChip({
    required this.label,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color iconColor;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: iconColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: iconColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemePage extends StatelessWidget {
  const _ThemePage();

  @override
  Widget build(BuildContext context) {
    final themes = context.watch<AppState>().starMapThemes;
    return ListView(
      key: const ValueKey('star_theme_scroll'),
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      children: [
        const _SummaryPill(
          icon: Icons.public,
          title: '主题概览 · 4 个',
          detail: '把人、记忆和事项重新归到同一主题里',
        ),
        const SizedBox(height: 14),
        for (final item in themes) ...[
          _ThemeTile(
            title: item.title,
            subtitle: item.subtitle,
            icon: item.icon,
            stats: item.stats,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => _ThemeDetailScreen(themeTitle: item.title),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _ThemeDetailScreen extends StatelessWidget {
  final String themeTitle;

  const _ThemeDetailScreen({required this.themeTitle});

  @override
  Widget build(BuildContext context) {
    final detail = context.watch<AppState>().starMapThemeDetail(themeTitle);
    return Scaffold(
      body: Stack(
        children: [
          const _CosmicBackground(),
          DefaultTextStyle.merge(
            style: const TextStyle(
              fontFamilyFallback: _zhiyouUiFontFallback,
              letterSpacing: 0,
              height: 1.32,
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _ThemeDetailHeader(detail: detail),
                  Expanded(
                    child: ListView(
                      key: const ValueKey('star_theme_detail_scroll'),
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                      children: [
                        _ThemeDetailHero(detail: detail),
                        const SizedBox(height: 20),
                        const _ThemeSectionTitle('相关人物'),
                        const SizedBox(height: 10),
                        _ThemePeopleStrip(people: detail.people),
                        const SizedBox(height: 20),
                        const _ThemeSectionTitle('最近记忆'),
                        const SizedBox(height: 10),
                        _ThemeMemoryCard(memories: detail.memories),
                        const SizedBox(height: 20),
                        const _ThemeSectionTitle('待处理'),
                        const SizedBox(height: 10),
                        _ThemeTodoCard(todos: detail.todos),
                        const SizedBox(height: 22),
                        _ThemeAdviceCard(detail: detail),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                  const _ThemeDetailBottomNav(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeDetailHeader extends StatelessWidget {
  final DemoStarMapThemeDetail detail;

  const _ThemeDetailHeader({required this.detail});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 22, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const SizedBox(
                  width: 42,
                  height: 42,
                  child: Icon(
                    Icons.arrow_back_ios_new,
                    color: Color(0xFF10285F),
                    size: 22,
                  ),
                ),
              ),
              const Spacer(),
              _HeaderActionIcon(icon: Icons.search, size: 28),
              _HeaderActionIcon(
                icon: Icons.chat_bubble_outline,
                size: 26,
                hasRedDot: true,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  detail.title,
                  style: const TextStyle(
                    fontSize: 43,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF10285F),
                    height: 1.08,
                    letterSpacing: 1.2,
                    fontFamilyFallback: ['Noto Serif SC', 'Georgia', 'serif'],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const _TitleSparkle(),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            detail.subtitle,
            style: const TextStyle(
              color: Color(0xFF65769B),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeDetailHero extends StatelessWidget {
  final DemoStarMapThemeDetail detail;

  const _ThemeDetailHero({required this.detail});

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
      child: Column(
        children: [
          Row(
            children: [
              // Robot Icon with Gradient (Reduced size for mobile)
              Container(
                width: 86,
                height: 86,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE9E8FF), Color(0xFFF4F6FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFD8D7FF), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8C90FF).withValues(alpha: 0.12),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    detail.icon,
                    color: const Color(0xFFFFFFFF),
                    size: 44,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Avatars in the middle
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final person in detail.people.take(2))
                      _ThemeHeroPerson(person: person),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Chips on the far right
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < detail.chips.length; i++) ...[
                    _ThemeChip(
                      label: detail.chips[i],
                      icon: detail.chips[i].contains('准备') || 
                            detail.chips[i].contains('比赛')
                          ? Icons.flag_rounded
                          : Icons.stars_rounded,
                    ),
                    if (i < detail.chips.length - 1) const SizedBox(height: 10),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(color: Color(0xFFE5EAF6), height: 1),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                _ThemeStat(Icons.menu_book_outlined, detail.memoryCount),
                const SizedBox(width: 12),
                _ThemeStat(Icons.group_outlined, detail.personCount),
                const SizedBox(width: 12),
                _ThemeStat(Icons.check_box_outlined, detail.todoCount),
                const SizedBox(width: 12),
                _ThemeStat(Icons.notifications_none, detail.reminderCount),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeHeroPerson extends StatelessWidget {
  final DemoThemePerson person;

  const _ThemeHeroPerson({required this.person});

  @override
  Widget build(BuildContext context) {
    final contact = context.watch<AppState>().getContactById(person.friendId);
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: contact?.themeColor.withValues(alpha: 0.1) ??
                  const Color(0xFFDDE4FF),
              width: 1,
            ),
          ),
          child: CircleAvatar(
            radius: 26,
            backgroundColor:
                contact?.themeColor.withValues(alpha: 0.14) ??
                const Color(0xFFEFF4FF),
            backgroundImage: contact?.avatarUrl != null
                ? NetworkImage(contact!.avatarUrl!)
                : null,
            child: contact?.avatarUrl == null
                ? Text(
                    contact?.avatarLetter ?? '?',
                    style: TextStyle(
                      color: contact?.themeColor ?? const Color(0xFF6D83FF),
                      fontWeight: FontWeight.w800,
                      fontSize: 19,
                    ),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          contact?.name ?? '相关人',
          style: const TextStyle(
            color: Color(0xFF10285F),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ThemePeopleStrip extends StatelessWidget {
  final List<DemoThemePerson> people;

  const _ThemePeopleStrip({required this.people});

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Row(
        children: [
          for (var i = 0; i < people.length; i++) ...[
            Expanded(child: _ThemePersonCell(person: people[i])),
            if (i < people.length - 1)
              Container(width: 1, height: 50, color: const Color(0xFFE7ECF7)),
          ],
        ],
      ),
    );
  }
}

class _ThemePersonCell extends StatelessWidget {
  final DemoThemePerson person;

  const _ThemePersonCell({required this.person});

  @override
  Widget build(BuildContext context) {
    final contact = context.watch<AppState>().getContactById(person.friendId);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor:
              contact?.themeColor.withValues(alpha: 0.14) ??
              const Color(0xFFEFF4FF),
          child: Text(
            contact?.avatarLetter ?? '?',
            style: TextStyle(
              color: contact?.themeColor ?? const Color(0xFF6D83FF),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                contact?.name ?? '相关人',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF10285F),
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F4FF),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  person.role,
                  style: const TextStyle(
                    color: Color(0xFF7A86B6),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ThemeMemoryCard extends StatelessWidget {
  final List<DemoThemeMemory> memories;

  const _ThemeMemoryCard({required this.memories});

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
      child: Column(
        children: memories.asMap().entries.map((entry) {
          final index = entry.key;
          final memory = entry.value;
          return Column(
            children: [
              _ThemeMemoryRow(memory: memory),
              if (index < memories.length - 1)
                const Divider(color: Color(0xFFE7ECF7), height: 1, indent: 58),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _ThemeMemoryRow extends StatelessWidget {
  final DemoThemeMemory memory;

  const _ThemeMemoryRow({required this.memory});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF8EA4FF), Color(0xFF73B8FF)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(memory.icon, color: Colors.white, size: 21),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              memory.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF405174),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            memory.timeLabel,
            style: const TextStyle(
              color: Color(0xFF8B98BD),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeTodoCard extends StatelessWidget {
  final List<DemoThemeTodo> todos;

  const _ThemeTodoCard({required this.todos});

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
      child: Column(
        children: todos.asMap().entries.map((entry) {
          final index = entry.key;
          final todo = entry.value;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 13),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0xFFA6B4DD),
                          width: 1.6,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Text(
                        todo.title,
                        style: const TextStyle(
                          color: Color(0xFF405174),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      todo.dueLabel,
                      style: const TextStyle(
                        color: Color(0xFF8B98BD),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (index < todos.length - 1)
                const Divider(color: Color(0xFFE7ECF7), height: 1, indent: 46),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _ThemeAdviceCard extends StatelessWidget {
  final DemoStarMapThemeDetail detail;

  const _ThemeAdviceCard({required this.detail});

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFF2F3FF),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF8994FF).withValues(alpha: 0.14),
                  blurRadius: 14,
                ),
              ],
            ),
            child: const Text(
              'AI',
              style: TextStyle(
                color: Color(0xFF717EFF),
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail.suggestionTitle,
                  style: const TextStyle(
                    color: Color(0xFF10285F),
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  detail.suggestionDetail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF617193),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _OutlineSuggestionButton(label: '查看人物', onPressed: () {}),
          const SizedBox(width: 10),
          SizedBox(
            width: 104,
            height: 44,
            child: _FilledSuggestionButton(
              label: detail.primaryAction,
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeChip extends StatelessWidget {
  final String label;
  final IconData? icon;

  const _ThemeChip({required this.label, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon ?? Icons.flag_rounded,
            size: 16,
            color: const Color(0xFF909ED4),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF6B7AA8),
              fontSize: 14,
              fontWeight: FontWeight.w700,
              fontFamilyFallback: _zhiyouUiFontFallback,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeStat extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ThemeStat(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: const Color(0xFF91A0C7)),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF617193),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ThemeSectionTitle extends StatelessWidget {
  final String title;

  const _ThemeSectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.auto_awesome, size: 16, color: Color(0xFF9BAEFF)),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF10285F),
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _ThemeDetailBottomNav extends StatelessWidget {
  const _ThemeDetailBottomNav();

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.auto_awesome, '星图'),
      (Icons.explore_outlined, '主题'),
      (Icons.lightbulb_outline, '建议'),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6273A8).withValues(alpha: 0.12),
            blurRadius: 26,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (var i = 0; i < items.length; i++)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  items[i].$1,
                  size: 28,
                  color: i == 1
                      ? const Color(0xFF2676FF)
                      : const Color(0xFF7A869F),
                ),
                const SizedBox(height: 4),
                Text(
                  items[i].$2,
                  style: TextStyle(
                    color: i == 1
                        ? const Color(0xFF2676FF)
                        : const Color(0xFF7A869F),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: i == 1
                        ? const Color(0xFF2676FF)
                        : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _SuggestionPage extends StatelessWidget {
  const _SuggestionPage();

  @override
  Widget build(BuildContext context) {
    final suggestions = context.watch<AppState>().starMapSuggestions;
    final priority = suggestions
        .where((suggestion) => suggestion.section == '优先处理')
        .toList();
    final contacts = suggestions
        .where((suggestion) => suggestion.section == '可以先联系')
        .toList();
    final advice = suggestions
        .where((suggestion) => suggestion.section == '星图建议')
        .toList();

    return ListView(
      key: const ValueKey('star_suggestion_scroll'),
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
      children: [
        _SummaryPill(
          icon: Icons.auto_awesome,
          title: '基于最近星图',
          detail: '${priority.length} 条待处理 · ${contacts.length} 位值得联系',
        ),
        const SizedBox(height: 22),
        const _LabeledSection(title: '优先处理'),
        const SizedBox(height: 12),
        if (priority.isNotEmpty) _PrioritySuggestionCard(item: priority.first),
        const SizedBox(height: 24),
        const _LabeledSection(title: '可以先联系'),
        const SizedBox(height: 12),
        if (contacts.isNotEmpty) _ContactSuggestionList(items: contacts),
        const SizedBox(height: 28),
        if (advice.isNotEmpty) _StarAdvicePanel(item: advice.first),
      ],
    );
  }
}

class _PrioritySuggestionCard extends StatelessWidget {
  final DemoStarMapSuggestion item;

  const _PrioritySuggestionCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final meta = _splitSuggestionText(item);

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 22, 20, 22),
      decoration: _suggestionCardDecoration(radius: 28),
      child: Row(
        children: [
          Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              color: const Color(0xFFF2F5FF),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE1E8FF), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF7B8CFF).withValues(alpha: 0.16),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF8FA5FF), Color(0xFF7A6DFF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.notes_rounded,
                color: Color(0xFFFAFBFF),
                size: 28,
              ),
            ),
          ),
          const SizedBox(width: 22),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meta.title,
                  style: const TextStyle(
                    color: Color(0xFF10285F),
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    fontFamilyFallback: _zhiyouUiFontFallback,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  meta.subtitle,
                  style: const TextStyle(
                    color: Color(0xFF6C7DA7),
                    fontSize: 15,
                    height: 1.55,
                    fontWeight: FontWeight.w500,
                    fontFamilyFallback: _zhiyouUiFontFallback,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 98,
            height: 48,
            child: _FilledSuggestionButton(
              label: item.actionLabel,
              onPressed: () {
                final state = context.read<AppState>();
                final contact = state.getContactById(item.friendId);
                if (contact != null) {
                  final conv = state.getOrCreatePrivateConversation(contact);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatPage(conversationId: conv.id),
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactSuggestionList extends StatelessWidget {
  final List<DemoStarMapSuggestion> items;

  const _ContactSuggestionList({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: _suggestionCardDecoration(radius: 26),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Column(
            children: [
              _ContactSuggestionRow(item: item),
              if (index < items.length - 1)
                const Divider(color: Color(0xFFE3E8F5), height: 22, indent: 74),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _ContactSuggestionRow extends StatelessWidget {
  final DemoStarMapSuggestion item;

  const _ContactSuggestionRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final contact = context.watch<AppState>().getContactById(item.friendId);
    final meta = _splitSuggestionText(item);

    return Row(
      children: [
        CircleAvatar(
          radius: 29,
          backgroundColor:
              contact?.themeColor.withValues(alpha: 0.14) ??
              const Color(0xFFEFF4FF),
          child: Text(
            contact?.avatarLetter ?? '?',
            style: TextStyle(
              color: contact?.themeColor ?? const Color(0xFF6F8DFF),
              fontSize: 19,
              fontWeight: FontWeight.w700,
              fontFamilyFallback: _zhiyouUiFontFallback,
              letterSpacing: 0,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: contact?.name ?? meta.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: '  一  ${meta.titleWithoutName}'),
                  ],
                ),
                style: const TextStyle(
                  color: Color(0xFF10285F),
                  fontSize: 17,
                  height: 1.25,
                  fontFamilyFallback: _zhiyouUiFontFallback,
                  letterSpacing: 0,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                meta.subtitle,
                style: const TextStyle(
                  color: Color(0xFF7382A7),
                  fontSize: 14,
                  height: 1.35,
                  fontWeight: FontWeight.w500,
                  fontFamilyFallback: _zhiyouUiFontFallback,
                  letterSpacing: 0,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _LightSuggestionButton(
          label: item.actionLabel,
          onPressed: () {
            final state = context.read<AppState>();
            final contact = state.getContactById(item.friendId);
            if (contact != null) {
              final conv = state.getOrCreatePrivateConversation(contact);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatPage(conversationId: conv.id),
                ),
              );
            }
          },
        ),
      ],
    );
  }
}

class _StarAdvicePanel extends StatelessWidget {
  final DemoStarMapSuggestion item;

  const _StarAdvicePanel({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFBFCFF), Color(0xFFF0EEFF)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Color(0xFFE4E7FF), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6879B8).withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned(
            right: 12,
            top: 12,
            child: Icon(Icons.auto_awesome, size: 12, color: Color(0xFFD6D8FF)),
          ),
          Positioned(right: -10, bottom: -14, child: _AdvicePlanet()),
          Padding(
            padding: const EdgeInsets.only(right: 76),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8EA4FF), Color(0xFF716BFF)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.auto_awesome,
                        color: Color(0xFFFAFBFF),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Text(
                      '星图建议',
                      style: TextStyle(
                        color: Color(0xFF10285F),
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        fontFamilyFallback: _zhiyouUiFontFallback,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  item.detail,
                  style: const TextStyle(
                    color: Color(0xFF53658F),
                    fontSize: 15,
                    height: 1.55,
                    fontWeight: FontWeight.w500,
                    fontFamilyFallback: _zhiyouUiFontFallback,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _OutlineSuggestionButton(
                      label: '查看人物',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                PersonCardScreen(friendId: item.friendId),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 104,
                      height: 44,
                      child: _FilledSuggestionButton(
                        label: item.actionLabel,
                        onPressed: () {
                          final state = context.read<AppState>();
                          final contact = state.getContactById(item.friendId);
                          if (contact != null) {
                            final conv = state.getOrCreatePrivateConversation(
                              contact,
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ChatPage(conversationId: conv.id),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilledSuggestionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _FilledSuggestionButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF7A8DFF),
        foregroundColor: const Color(0xFFFAFBFF),
        elevation: 0,
        padding: EdgeInsets.zero,
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          fontFamilyFallback: _zhiyouUiFontFallback,
          letterSpacing: 0,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      child: Text(
        label,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _LightSuggestionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _LightSuggestionButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      iconAlignment: IconAlignment.end,
      icon: const Icon(Icons.chevron_right, size: 20),
      label: Text(
        label,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
      ),
      style: TextButton.styleFrom(
        backgroundColor: const Color(0xFFF3F6FF),
        foregroundColor: const Color(0xFF53658F),
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          fontFamilyFallback: _zhiyouUiFontFallback,
          letterSpacing: 0,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

class _OutlineSuggestionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _OutlineSuggestionButton({
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      height: 44,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF7886D8),
          side: const BorderSide(color: Color(0xFFC8D0FF), width: 1.1),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            fontFamilyFallback: _zhiyouUiFontFallback,
            letterSpacing: 0,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.visible,
        ),
      ),
    );
  }
}

class _AdvicePlanet extends StatelessWidget {
  const _AdvicePlanet();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(118, 96),
      painter: _AdvicePlanetPainter(),
    );
  }
}

class _AdvicePlanetPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.56, size.height * 0.5);
    final ringPaint = Paint()
      ..color = const Color(0xFFE2E5FF).withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.42);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 118, height: 40),
      ringPaint,
    );
    canvas.restore();

    final glowPaint = Paint()
      ..color = const Color(0xFFB9C4FF).withValues(alpha: 0.28)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(center, 38, glowPaint);
    canvas.drawCircle(center, 34, Paint()..color = const Color(0xFFE8EAFF));
    canvas.drawCircle(
      center,
      29,
      Paint()..color = const Color(0xFFF5F6FF).withValues(alpha: 0.86),
    );

    final starPath = Path();
    for (var i = 0; i < 8; i++) {
      final angle = -math.pi / 2 + i * math.pi / 4;
      final radius = i.isEven ? 18.0 : 7.0;
      final point = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      if (i == 0) {
        starPath.moveTo(point.dx, point.dy);
      } else {
        starPath.lineTo(point.dx, point.dy);
      }
    }
    starPath.close();
    canvas.drawPath(starPath, Paint()..color = const Color(0xFFFFFFFF));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SuggestionTextParts {
  final String title;
  final String titleWithoutName;
  final String subtitle;

  const _SuggestionTextParts({
    required this.title,
    required this.titleWithoutName,
    required this.subtitle,
  });
}

_SuggestionTextParts _splitSuggestionText(DemoStarMapSuggestion item) {
  final title = item.title.replaceFirst('先处理', '').replaceFirst('给', '').trim();
  final titleWithoutName = title
      .replaceFirst(RegExp(r'^和?小林'), '')
      .replaceFirst(RegExp(r'^小雨'), '')
      .replaceFirst(RegExp(r'^小陈'), '')
      .trim();

  final subtitle = item.section == '优先处理'
      ? item.detail
            .replaceFirst('张老师提醒周五 23:59 前提交，', '周五 23:59 前 · 与张老师相关\n')
            .replaceFirst('今晚适合先', '今晚先')
            .replaceFirst('。', '')
      : item.detail.replaceFirst('。', '');

  return _SuggestionTextParts(
    title: title,
    titleWithoutName: titleWithoutName.isEmpty ? title : titleWithoutName,
    subtitle: subtitle,
  );
}

BoxDecoration _suggestionCardDecoration({required double radius}) {
  return BoxDecoration(
    color: const Color(0xFFFBFCFF).withValues(alpha: 0.96),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 1.2),
    boxShadow: [
      BoxShadow(
        color: const Color(0xFF6375AD).withValues(alpha: 0.08),
        blurRadius: 24,
        offset: const Offset(0, 10),
      ),
    ],
  );
}

class _SoftCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsets? padding;

  const _SoftCard({required this.child, this.color, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: color ?? Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.8),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6375AD).withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String action;
  final bool expanded;
  final VoidCallback onTap;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.action,
    required this.expanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF6F8DFF), size: 24),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF10285F),
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        TextButton.icon(
          onPressed: onTap,
          iconAlignment: IconAlignment.end,
          icon: Icon(
            expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
            color: const Color(0xFF7585A6),
          ),
          label: Text(
            action,
            style: const TextStyle(
              color: Color(0xFF7585A6),
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }
}

class _RelatedItem {
  final String tag;
  final String title;
  final String subtitle;
  final String friendId;

  const _RelatedItem(this.tag, this.title, this.subtitle, this.friendId);
}

class _RelatedItemTile extends StatelessWidget {
  final _RelatedItem item;

  const _RelatedItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final color = item.tag == 'DDL'
        ? const Color(0xFFFF4D4F)
        : item.tag == '生日'
        ? const Color(0xFFFF8A00)
        : const Color(0xFF2676FF);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      color: Colors.transparent,
      child: Row(
        children: [
          // Elegant minimal icon indicator
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 6,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        color: Color(0xFF10285F),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.tag,
                        style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.subtitle,
                  style: const TextStyle(
                    color: Color(0xFF7585A6),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFFC4D1EA), size: 20),
        ],
      ),
    );
  }
}

class _ThinDivider extends StatelessWidget {
  const _ThinDivider();
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      height: 1.2,
      color: const Color(0xFFE8EEF9),
    );
  }
}

class _SegmentedPill extends StatelessWidget {
  final String left;
  final String right;
  final bool rightSelected;
  final ValueChanged<bool> onChanged;

  const _SegmentedPill({
    required this.left,
    required this.right,
    required this.rightSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F5FB),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE2E8F5)),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOutCubic,
            alignment:
                rightSelected ? Alignment.centerRight : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6C86D9).withValues(alpha: 0.12),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _Segment(
                  label: left,
                  selected: !rightSelected,
                  onTap: () => onChanged(false),
                ),
              ),
              Expanded(
                child: _Segment(
                  label: right,
                  selected: rightSelected,
                  onTap: () => onChanged(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        alignment: Alignment.center,
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 250),
          style: TextStyle(
            color: selected ? const Color(0xFF2676FF) : const Color(0xFF5F6F91),
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            fontSize: 14,
          ),
          child: Text(label),
        ),
      ),
    );
  }
}

class _GroupFilter extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const _GroupFilter({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const groups = ['全部', '同学', '老师', '朋友', '家人'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (final group in groups)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _GroupItem(
                label: group,
                selected: selected == group,
                onTap: () => onChanged(group),
              ),
            ),
        ],
      ),
    );
  }
}

class _GroupItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _GroupItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE8F1FF) : const Color(0xFFF7F8FC),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? const Color(0xFFAFCBFF) : const Color(0xFFE4EAF7),
            width: 1.2,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: const Color(0xFF2676FF).withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 300),
          style: TextStyle(
            color: selected ? const Color(0xFF2676FF) : const Color(0xFF405174),
            fontSize: 14,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
          child: Text(label),
        ),
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;

  const _SummaryPill({
    required this.icon,
    required this.title,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 18, 14),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF6C86FF), Color(0xFFA592FF)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF7B91FF).withValues(alpha: 0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF10285F),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: const TextStyle(
                    color: Color(0xFF7A869F),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFFBAC5DE), size: 20),
        ],
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String stats;
  final VoidCallback onTap;

  const _ThemeTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.stats,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: _SoftCard(
        child: Row(
          children: [
            CircleAvatar(
              radius: 38,
              backgroundColor: const Color(0xFFE6EEFF),
              child: Icon(icon, color: const Color(0xFF6D83FF), size: 34),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFF10285F),
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Color(0xFF7585A6)),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    stats,
                    style: const TextStyle(
                      color: Color(0xFF7C8EB3),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF7585A6)),
          ],
        ),
      ),
    );
  }
}

class _LabeledSection extends StatelessWidget {
  final String title;

  const _LabeledSection({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: const Color(0xFF4A72FF),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF10285F),
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _CosmicBackground extends StatefulWidget {
  const _CosmicBackground();

  @override
  State<_CosmicBackground> createState() => _CosmicBackgroundState();
}

class _CosmicBackgroundState extends State<_CosmicBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _CosmicPainter(_controller.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class _CosmicPainter extends CustomPainter {
  final double animationValue;
  _CosmicPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Deep Space Gradient (Light Premium Theme)
    final bgRect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF2F6FF), Color(0xFFE8F0FF), Color(0xFFF5F2FF)],
      ).createShader(bgRect);
    canvas.drawRect(bgRect, bgPaint);

    // 2. Slow Moving Nebulae (Subtle Premium)
    final nebulaPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 90);

    // Nebula 1 (Soft Blue)
    final nebula1Pos = Offset(
      size.width * (0.2 + 0.12 * math.sin(animationValue * 2 * math.pi)),
      size.height * (0.3 + 0.12 * math.cos(animationValue * 2 * math.pi)),
    );
    canvas.drawCircle(
      nebula1Pos,
      size.width * 0.45,
      nebulaPaint..color = const Color(0xFFD9E6FF).withValues(alpha: 0.4),
    );

    // Nebula 2 (Soft Purple)
    final nebula2Pos = Offset(
      size.width * (0.8 - 0.12 * math.cos(animationValue * 2 * math.pi)),
      size.height * (0.7 - 0.12 * math.sin(animationValue * 2 * math.pi)),
    );
    canvas.drawCircle(
      nebula2Pos,
      size.width * 0.55,
      nebulaPaint..color = const Color(0xFFF0E6FF).withValues(alpha: 0.35),
    );

    // 3. Parallax Twinkling Starfield
    _drawStarLayer(canvas, size, 160, 0.6, 0.2, 0.02, animationValue, 101);
    _drawStarLayer(canvas, size, 80, 1.1, 0.4, 0.05, animationValue, 202);
    _drawStarLayer(canvas, size, 40, 1.8, 0.6, 0.12, animationValue, 303);
  }

  void _drawStarLayer(
    Canvas canvas,
    Size size,
    int count,
    double baseSize,
    double baseAlpha,
    double speed,
    double anim,
    int seed,
  ) {
    final random = math.Random(seed);
    final paint = Paint()..color = Colors.white;

    for (int i = 0; i < count; i++) {
      final x =
          (random.nextDouble() * size.width + anim * speed * size.width) %
          size.width;
      final y = random.nextDouble() * size.height;

      // Twinkle effect (More prominent on dark)
      final twinkle =
          0.4 + 0.6 * math.sin(anim * 20 * math.pi + random.nextDouble() * 20);
      final alpha = (baseAlpha * twinkle).clamp(0.1, 1.0);

      canvas.drawCircle(
        Offset(x, y),
        baseSize * (0.7 + 0.6 * random.nextDouble()),
        paint..color = Colors.white.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CosmicPainter oldDelegate) => true;
}

class _TitleSparkle extends StatefulWidget {
  const _TitleSparkle();
  @override
  State<_TitleSparkle> createState() => _TitleSparkleState();
}

class _TitleSparkleState extends State<_TitleSparkle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: 0.4 + 0.6 * _controller.value,
          child: Transform.scale(
            scale: 0.8 + 0.4 * _controller.value,
            child: CustomPaint(
              size: const Size(18, 18),
              painter: _SparklePainter(),
            ),
          ),
        );
      },
    );
  }
}

class _SparklePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF7B8DFF)
      ..style = PaintingStyle.fill;
    final path = Path();
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;

    path.moveTo(cx, cy - r);
    path.quadraticBezierTo(cx, cy, cx + r, cy);
    path.quadraticBezierTo(cx, cy, cx, cy + r);
    path.quadraticBezierTo(cx, cy, cx - r, cy);
    path.quadraticBezierTo(cx, cy, cx, cy - r);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HeaderActionIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final bool hasRedDot;

  const _HeaderActionIcon({
    required this.icon,
    this.size = 24,
    this.hasRedDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: Icon(icon, color: const Color(0xFF10285F), size: size),
          onPressed: () {},
        ),
        if (hasRedDot)
          Positioned(
            right: 12,
            top: 10,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFFFF4D4F),
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}

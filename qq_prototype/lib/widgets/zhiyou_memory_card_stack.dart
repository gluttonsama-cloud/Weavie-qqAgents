import 'dart:ui';

import 'package:flutter/material.dart';

import '../agent/memory_capture_suggestion.dart';

class ZhiyouMemoryCardStack extends StatefulWidget {
  final MemoryCaptureGroup group;
  final int currentIndex;
  final ValueChanged<int> onSwipe;
  final void Function(
    MemoryCaptureItem item, {
    String? title,
    String? description,
    String? timeHint,
    String? reminderMode,
  })
  onSaveCurrent;
  final ValueChanged<MemoryCaptureItem> onIgnoreCurrent;
  final ValueChanged<String> onViewSource;
  final ValueChanged<String> onFriendLink;

  const ZhiyouMemoryCardStack({
    super.key,
    required this.group,
    required this.currentIndex,
    required this.onSwipe,
    required this.onSaveCurrent,
    required this.onIgnoreCurrent,
    required this.onViewSource,
    required this.onFriendLink,
  });

  @override
  State<ZhiyouMemoryCardStack> createState() => _ZhiyouMemoryCardStackState();
}

class _ZhiyouMemoryCardStackState extends State<ZhiyouMemoryCardStack>
    with SingleTickerProviderStateMixin {
  bool _isEditing = false;
  String? _selectedTimeHint;
  String _selectedReminderMode = '仅记录';

  late AnimationController _animController;
  double _dragOffset = 0;
  double _settleStart = 0;
  double _settleTarget = 0;

  static const double _swipeThreshold = 80;
  static const double _maxDrag = 400;

  MemoryCaptureItem get _item => widget.group.items[widget.currentIndex];

  @override
  void initState() {
    super.initState();
    _selectedTimeHint = _item.timeHint;
    _selectedReminderMode = _item.reminderMode;
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    )..addListener(_onAnimate);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ZhiyouMemoryCardStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex ||
        oldWidget.group.items[oldWidget.currentIndex].id != _item.id) {
      _isEditing = false;
      _selectedTimeHint = _item.timeHint;
      _selectedReminderMode = _item.reminderMode;
      _dragOffset = 0;
    }
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_isEditing || _animController.isAnimating) return;
    setState(() {
      _dragOffset += details.delta.dx;
      final hasNext = widget.currentIndex < widget.group.items.length - 1;
      final hasPrev = widget.currentIndex > 0;
      if (!hasNext && _dragOffset < 0) _dragOffset += details.delta.dx * 0.25;
      if (!hasPrev && _dragOffset > 0) _dragOffset += details.delta.dx * 0.25;
      _dragOffset = _dragOffset.clamp(-_maxDrag, _maxDrag);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    if (_isEditing) return;
    final velocity = details.primaryVelocity ?? 0;
    bool shouldSwipe = false;
    int direction = 0;

    if (_dragOffset.abs() > _swipeThreshold || velocity.abs() > 600) {
      if (_dragOffset < 0 &&
          widget.currentIndex < widget.group.items.length - 1) {
        shouldSwipe = true;
        direction = -1;
      } else if (_dragOffset > 0 && widget.currentIndex > 0) {
        shouldSwipe = true;
        direction = 1;
      }
    }

    _settleStart = _dragOffset;
    if (shouldSwipe) {
      final sw = MediaQuery.sizeOf(context).width;
      _settleTarget = direction < 0 ? -sw : sw;
    } else {
      _settleTarget = 0;
    }

    _animController.forward(from: 0).then((_) {
      if (shouldSwipe) {
        widget.onSwipe(widget.currentIndex + (direction < 0 ? 1 : -1));
      }
      if (mounted) setState(() => _dragOffset = 0);
    });
  }

  void _onAnimate() {
    setState(() {
      _dragOffset = lerpDouble(
        _settleStart,
        _settleTarget,
        Curves.easeOutCubic.transform(_animController.value),
      )!;
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.group.items.length;
    final sw = MediaQuery.sizeOf(context).width;
    final progress = (_dragOffset / sw).clamp(-1.0, 1.0);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      // 增加高度，确保底部的按钮在 Hit Test 范围内
      height: _isEditing ? 460 : 320,
      child: GestureDetector(
        onHorizontalDragUpdate: _isEditing ? null : _onDragUpdate,
        onHorizontalDragEnd: _isEditing ? null : _onDragEnd,
        behavior: HitTestBehavior.translucent,
        child: Stack(
          clipBehavior: Clip.none,
          children: _buildLayers(total, sw, progress),
        ),
      ),
    );
  }

  List<Widget> _buildLayers(int total, double sw, double progress) {
    final layers = <Widget>[];

    // --- 核心：通过对称 Margin 实现布局平衡 ---
    // 之前是 left: 22, right: 64，总间距 86。
    // 现在左右平分，各占 43，实现完美对称。
    const sideMargin = 43.0;
    final cardWidth = sw - (sideMargin * 2);

    final hasNext = widget.currentIndex + 1 < total;
    final hasPrev = widget.currentIndex > 0;
    final leftProg = (-progress).clamp(0.0, 1.0);
    final rightProg = progress.clamp(0.0, 1.0);

    // --- 1. Previous Layer (reveals on drag-right) ---
    if (hasPrev && _dragOffset > 0) {
      final prev = widget.group.items[widget.currentIndex - 1];
      layers.add(
        Positioned(
          left: sideMargin,
          width: cardWidth,
          bottom: 0,
          child: IgnorePointer(
            child: Opacity(
              opacity: lerpDouble(0.4, 1.0, rightProg)!,
              child: Transform.scale(
                scale: lerpDouble(0.95, 1.0, rightProg)!,
                child: _readOnlyCard(prev, widget.currentIndex - 1, total),
              ),
            ),
          ),
        ),
      );
    }

    // --- 2. Next+1 Layer (Deep peek) ---
    if (widget.currentIndex + 2 < total && _dragOffset <= 0) {
      final item = widget.group.items[widget.currentIndex + 2];
      // 这里的起点是对称 margin 的位置加上一点偏移
      final peekLeft = sw - sideMargin - 20.0;
      final activeLeft = sw * 0.62;
      layers.add(
        Positioned(
          left: lerpDouble(peekLeft, activeLeft, leftProg)!,
          width: cardWidth,
          bottom: lerpDouble(0, 4.0, leftProg)!,
          child: IgnorePointer(
            child: Opacity(
              opacity: lerpDouble(0.15, 0.45, leftProg)!,
              child: Transform.scale(
                scale: 0.92,
                alignment: Alignment.bottomLeft,
                child: _readOnlyCard(item, widget.currentIndex + 2, total),
              ),
            ),
          ),
        ),
      );
    }

    // --- 3. Next Layer (Primary peek) ---
    if (hasNext) {
      final item = widget.group.items[widget.currentIndex + 1];
      // Peek 位置稍微往右偏，露出 43px
      final peekLeft = sw - sideMargin - 30.0;
      final activeLeft = sideMargin;

      final tx = lerpDouble(0, activeLeft - peekLeft, leftProg)!;
      final scale = lerpDouble(0.96, 1.0, leftProg)!;
      final opacity = _dragOffset <= 0
          ? lerpDouble(0.7, 1.0, leftProg)!
          : lerpDouble(0.7, 0.2, rightProg)!;

      layers.add(
        Positioned(
          left: peekLeft,
          width: cardWidth,
          bottom: 4.0,
          child: IgnorePointer(
            child: Transform.translate(
              offset: Offset(tx, 0), // 移除 ty，防止切换完成时产生纵向跳动
              child: Transform.scale(
                scale: scale,
                alignment: Alignment.bottomLeft,
                child: Opacity(
                  opacity: opacity.clamp(0.0, 1.0),
                  child: _readOnlyCard(item, widget.currentIndex + 1, total),
                ),
              ),
            ),
          ),
        ),
      );
    }

    // --- 4. Front Layer (Current) ---
    layers.add(
      Positioned(
        left: sideMargin,
        width: cardWidth,
        bottom: 0,
        child: Transform.translate(
          offset: Offset(_dragOffset, 0),
          child: _MemoryCard(
            item: _item,
            index: widget.currentIndex,
            total: total,
            isEditing: _isEditing,
            selectedTimeHint: _selectedTimeHint,
            selectedReminderMode: _selectedReminderMode,
            onEdit: () => setState(() => _isEditing = true),
            onCancelEdit: () => setState(() => _isEditing = false),
            onSelectTimeHint: (v) => setState(() => _selectedTimeHint = v),
            onPickDate: (v) => setState(() => _selectedTimeHint = v),
            onSelectReminderMode: (v) =>
                setState(() => _selectedReminderMode = v),
            onSave: () {
              widget.onSaveCurrent(
                _item,
                timeHint: _selectedTimeHint,
                reminderMode: _selectedReminderMode,
              );
            },
            onIgnore: () => widget.onIgnoreCurrent(_item),
            onViewSource: () => widget.onViewSource(_item.sourceId),
            onFriendLink: () => widget.onFriendLink(_item.friendId),
          ),
        ),
      ),
    );

    return layers;
  }

  Widget _readOnlyCard(MemoryCaptureItem item, int index, int total) {
    return ExcludeSemantics(
      child: _MemoryPreviewCard(item: item, index: index, total: total),
    );
  }
}

class _MemoryPreviewCard extends StatelessWidget {
  final MemoryCaptureItem item;
  final int index;
  final int total;

  const _MemoryPreviewCard({
    required this.item,
    required this.index,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEDEAFB)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7766AA).withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _MemoryTag(label: item.frontTag),
              const Spacer(),
              Text(
                '${index + 1} / $total',
                style: const TextStyle(fontSize: 13, color: Color(0xFF9A96A3)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            item.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF211C2E),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
              color: Color(0xFF777181),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemoryCard extends StatelessWidget {
  final MemoryCaptureItem item;
  final int index;
  final int total;
  final bool isEditing;
  final String? selectedTimeHint;
  final String selectedReminderMode;
  final VoidCallback onEdit;
  final VoidCallback onCancelEdit;
  final ValueChanged<String?> onSelectTimeHint;
  final ValueChanged<String> onPickDate;
  final ValueChanged<String> onSelectReminderMode;
  final VoidCallback onSave;
  final VoidCallback onIgnore;
  final VoidCallback onViewSource;
  final VoidCallback onFriendLink;

  const _MemoryCard({
    required this.item,
    required this.index,
    required this.total,
    required this.isEditing,
    required this.selectedTimeHint,
    required this.selectedReminderMode,
    required this.onEdit,
    required this.onCancelEdit,
    required this.onSelectTimeHint,
    required this.onPickDate,
    required this.onSelectReminderMode,
    required this.onSave,
    required this.onIgnore,
    required this.onViewSource,
    required this.onFriendLink,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7766AA).withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: const Color(0xFF7766AA).withValues(alpha: 0.12),
            blurRadius: 32,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFF0EDFF)),
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.fromLTRB(
            22,
            24,
            22,
            24,
          ), // 增加上下内边距，补回视觉上的呼吸感
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1EEFF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item.frontTag,
                      style: const TextStyle(
                        color: Color(0xFF8B6BFF),
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${index + 1} / $total',
                    style: const TextStyle(
                      color: Color(0xFFA5A2AD),
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (isEditing) ...[
                _EditableMemorySentence(
                  item: item,
                  selectedTimeHint: selectedTimeHint,
                  onFriendLink: onFriendLink,
                  onSelectTimeHint: onSelectTimeHint,
                ),
                const SizedBox(height: 14),
                Text(
                  item.description,
                  style: const TextStyle(
                    color: Color(0xFF77747D),
                    fontSize: 15,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 14),
                _ChipSection(
                  label: '时间',
                  values: _timeValues(item),
                  selected: selectedTimeHint ?? '不设时间',
                  onSelected: (v) => onSelectTimeHint(v == '不设时间' ? null : v),
                  trailingAction: item.frontTag == '重要日子'
                      ? _DatePickChip(onPicked: onPickDate)
                      : null,
                ),
                const SizedBox(height: 8),
                _ChipSection(
                  label: '提醒方式',
                  values: const ['当天提醒', '提前一天', '仅记录'],
                  selected: selectedReminderMode,
                  onSelected: onSelectReminderMode,
                ),
              ] else ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextButton(
                      onPressed: onFriendLink,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: Colors.black,
                      ),
                      child: Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1D1B20),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  item.description,
                  style: const TextStyle(
                    color: Color(0xFF79767F),
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      item.sourceLabel,
                      style: const TextStyle(
                        color: Color(0xFF9A96A3),
                        fontSize: 15,
                      ),
                    ),
                    const Text(
                      ' · ',
                      style: TextStyle(color: Color(0xFF9A96A3), fontSize: 15),
                    ),
                    InkWell(
                      onTap: onViewSource,
                      borderRadius: BorderRadius.circular(4),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        key: ValueKey('memory_view_source_current'),
                        child: Text(
                          '查看原文',
                          style: TextStyle(
                            color: Color(0xFF6550FF),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12), // 在按钮上方增加一点间距
              const SizedBox(height: 22),
              Row(
                children: [
                  TextButton(
                    key: isEditing
                        ? null
                        : const ValueKey('memory_ignore_current'),
                    onPressed: isEditing ? onCancelEdit : onIgnore,
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFA5A2AD),
                    ),
                    child: Text(isEditing ? '取消' : '忽略'),
                  ),
                  const Spacer(),
                  if (!isEditing)
                    TextButton(
                      key: const ValueKey('memory_edit_current'),
                      onPressed: onEdit,
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF6550FF),
                      ),
                      child: const Text('修改'),
                    ),
                  const SizedBox(width: 12),
                  _GradientButton(
                    key: const ValueKey('memory_save_current'),
                    onPressed: onSave,
                    text: isEditing ? '保存并记入' : '记入这条',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<String> _timeValues(MemoryCaptureItem item) =>
      item.frontTag == '重要日子' ? ['下周三', '生日当天', '不设时间'] : ['不设时间'];
}

// (Remaining sub-widgets kept for integrity)
class _MemoryTag extends StatelessWidget {
  final String label;
  const _MemoryTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1EEFF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF8B6BFF),
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _EditableMemorySentence extends StatelessWidget {
  final MemoryCaptureItem item;
  final String? selectedTimeHint;
  final VoidCallback onFriendLink;
  final ValueChanged<String?> onSelectTimeHint;
  const _EditableMemorySentence({
    required this.item,
    required this.selectedTimeHint,
    required this.onFriendLink,
    required this.onSelectTimeHint,
  });
  @override
  Widget build(BuildContext context) {
    final timeLabel = selectedTimeHint ?? '不设时间';
    if (item.frontTag == '重要日子') {
      return Wrap(
        spacing: 6,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _MemoryToken(
            key: const ValueKey('memory_friend_token'),
            label: item.friendName,
            onTap: onFriendLink,
          ),
          const _SentenceText('的'),
          const _MemoryToken(key: ValueKey('memory_event_token'), label: '生日'),
          const _SentenceText('在'),
          _MemoryToken(
            key: const ValueKey('memory_time_token'),
            label: timeLabel,
            onTap: () => onSelectTimeHint(selectedTimeHint),
          ),
        ],
      );
    }
    return Wrap(
      spacing: 6,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _MemoryToken(
          key: const ValueKey('memory_friend_token'),
          label: item.friendName,
          onTap: onFriendLink,
        ),
        const _SentenceText('最近在赶'),
        _MemoryToken(
          key: const ValueKey('memory_topic_token'),
          label: item.title.contains('AIGC')
              ? 'AIGC 比赛'
              : item.title.replaceFirst('${item.friendName}最近在赶 ', ''),
        ),
      ],
    );
  }
}

class _SentenceText extends StatelessWidget {
  final String text;
  const _SentenceText(this.text);
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: Color(0xFF1D1B20),
      fontSize: 18,
      fontWeight: FontWeight.w600,
    ),
  );
}

class _MemoryToken extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const _MemoryToken({super.key, required this.label, this.onTap});
  @override
  Widget build(BuildContext context) => ActionChip(
    label: Text(label),
    onPressed: onTap,
    visualDensity: VisualDensity.compact,
    backgroundColor: const Color(0xFFF1EEFF),
    side: BorderSide.none,
    labelStyle: const TextStyle(
      color: Color(0xFF6550FF),
      fontSize: 16,
      fontWeight: FontWeight.w700,
    ),
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  );
}

class _DatePickChip extends StatelessWidget {
  final ValueChanged<String> onPicked;
  const _DatePickChip({required this.onPicked});
  @override
  Widget build(BuildContext context) => ActionChip(
    label: const Text('选日期'),
    visualDensity: VisualDensity.compact,
    backgroundColor: Colors.white,
    side: const BorderSide(color: Color(0xFFD8DDF0)),
    onPressed: () async {
      final picked = await showDatePicker(
        context: context,
        initialDate: DateTime.now().add(const Duration(days: 7)),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 730)),
      );
      if (picked != null) onPicked('${picked.month}月${picked.day}日');
    },
  );
}

class _ChipSection extends StatelessWidget {
  final String label;
  final List<String> values;
  final String selected;
  final ValueChanged<String> onSelected;
  final Widget? trailingAction;
  const _ChipSection({
    required this.label,
    required this.values,
    required this.selected,
    required this.onSelected,
    this.trailingAction,
  });
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(color: Color(0xFF77747D), fontSize: 13),
      ),
      const SizedBox(height: 6),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final v in values)
            ChoiceChip(
              label: Text(v),
              selected: selected == v,
              onSelected: (_) => onSelected(v),
              visualDensity: VisualDensity.compact,
            ),
          ?trailingAction,
        ],
      ),
    ],
  );
}

class _GradientButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  const _GradientButton({
    super.key,
    required this.onPressed,
    required this.text,
  });
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      gradient: const LinearGradient(
        colors: [Color(0xFF7B61FF), Color(0xFF5D8BFF)],
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF5D8BFF).withValues(alpha: 0.3),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        minimumSize: const Size(0, 48),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
      ),
    ),
  );
}

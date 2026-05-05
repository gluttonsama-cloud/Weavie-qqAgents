import 'package:flutter/material.dart';

import '../agent/memory_capture_suggestion.dart';

class QZoneMemoryConfirmPanel extends StatefulWidget {
  final MemoryCaptureGroup group;
  final VoidCallback onCancel;
  final ValueChanged<List<MemoryCaptureItem>> onConfirm;

  const QZoneMemoryConfirmPanel({
    super.key,
    required this.group,
    required this.onCancel,
    required this.onConfirm,
  });

  @override
  State<QZoneMemoryConfirmPanel> createState() =>
      _QZoneMemoryConfirmPanelState();
}

class _QZoneMemoryConfirmPanelState extends State<QZoneMemoryConfirmPanel> {
  late final Set<String> _selectedIds;
  String? _expandedId;

  @override
  void initState() {
    super.initState();
    _selectedIds = widget.group.items.map((item) => item.id).toSet();
    _expandedId = null;
  }

  List<MemoryCaptureItem> get _selectedItems => widget.group.items
      .where((item) => _selectedIds.contains(item.id))
      .toList();

  @override
  Widget build(BuildContext context) {
    final selectedCount = _selectedIds.length;
    return Material(
      key: const ValueKey('qzone_memory_confirm_panel'),
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          boxShadow: [
            BoxShadow(
              color: Color(0x1F000000),
              blurRadius: 24,
              offset: Offset(0, -10),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD3D6DC),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                '帮你整理了几件事',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF242B3A),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                '来源：这条动态',
                style: TextStyle(fontSize: 13, color: Color(0xFF8D95A3)),
              ),
              const SizedBox(height: 18),
              ...widget.group.items.map(_buildRow),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: widget.onCancel,
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF222222),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('取消', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      key: const ValueKey('qzone_memory_save_current'),
                      onPressed: selectedCount == 0
                          ? null
                          : () => widget.onConfirm(_selectedItems),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1683FF),
                        disabledBackgroundColor: const Color(0xFFE1E6EF),
                        foregroundColor: Colors.white,
                        disabledForegroundColor: const Color(0xFF8D95A3),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: Text(
                        '确认记下 $selectedCount 条',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(MemoryCaptureItem item) {
    final selected = _selectedIds.contains(item.id);
    final expanded = _expandedId == item.id;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: expanded ? const Color(0xFFF7FBFF) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: expanded ? const Color(0xFFD5E8FF) : const Color(0xFFEAECEF),
        ),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() {
              _expandedId = expanded ? null : item.id;
            }),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => _toggleSelected(item.id),
                    child: _SelectCircle(selected: selected),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF30343B),
                      ),
                    ),
                  ),
                  _Tag(label: item.frontTag),
                  const SizedBox(width: 10),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_right,
                    color: const Color(0xFF9AA1AA),
                  ),
                ],
              ),
            ),
          ),
          if (expanded) _ExpandedDetail(item: item, onSkip: _skipItem),
        ],
      ),
    );
  }

  void _toggleSelected(String itemId) {
    setState(() {
      if (_selectedIds.contains(itemId)) {
        _selectedIds.remove(itemId);
      } else {
        _selectedIds.add(itemId);
      }
    });
  }

  void _skipItem(MemoryCaptureItem item) {
    setState(() {
      _selectedIds.remove(item.id);
      _expandedId = item.id;
    });
  }
}

class _SelectCircle extends StatelessWidget {
  final bool selected;

  const _SelectCircle({required this.selected});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: selected ? const Color(0xFF1683FF) : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? const Color(0xFF1683FF) : const Color(0xFFC8CDD5),
          width: 2,
        ),
      ),
      child: selected
          ? const Icon(Icons.check, size: 16, color: Colors.white)
          : null,
    );
  }
}

class _ExpandedDetail extends StatelessWidget {
  final MemoryCaptureItem item;
  final ValueChanged<MemoryCaptureItem> onSkip;

  const _ExpandedDetail({required this.item, required this.onSkip});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD9E9FF)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: Color(0xFFEAF4FF),
              shape: BoxShape.circle,
            ),
            child: Icon(
              item.frontTag == '喜好' ? Icons.favorite : Icons.auto_awesome,
              color: const Color(0xFF1683FF),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _detailTitle(item),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF333844),
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  '来源：这条动态',
                  style: TextStyle(fontSize: 12, color: Color(0xFF969DA8)),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    TextButton(onPressed: () {}, child: const Text('编辑文字')),
                    const SizedBox(width: 16),
                    Container(
                      width: 1,
                      height: 18,
                      color: const Color(0xFFE1E5EC),
                    ),
                    const SizedBox(width: 16),
                    TextButton(
                      key: ValueKey('qzone_memory_skip_${item.id}'),
                      onPressed: () => onSkip(item),
                      child: const Text('不记这条'),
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

  String _detailTitle(MemoryCaptureItem item) {
    if (item.frontTag == '喜好') return '会记到 TA 的喜好里';
    if (item.frontTag == '计划') return '会记到 TA 的近期计划里';
    if (item.frontTag == '事件') return '会记到 TA 的重要事件里';
    return '会记到 TA 的近况里';
  }
}

class _Tag extends StatelessWidget {
  final String label;

  const _Tag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF3FF),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, color: Color(0xFF2D8CFF)),
      ),
    );
  }
}

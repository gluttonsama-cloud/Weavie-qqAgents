import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/contact.dart';
import '../models/conversation.dart';
import '../models/message.dart';
import '../models/action_guide.dart';
import '../agent/action_suggestion.dart';
import '../state/app_state.dart';

class InputBar extends StatefulWidget {
  final Conversation conv;
  final VoidCallback onSend;
  final VoidCallback onZhiyouPressed;

  // AI 建议相关
  final ActionSuggestion? activeAction;
  final ActionSelectionResult? boundaryQuestion;
  final GeneratedMessage? draft;
  final VoidCallback? onCloseAction;
  final ValueChanged<ActionOption>? onSelectOption;
  final ValueChanged<ActionOption>? onSelectBoundaryOption;
  final ValueChanged<DraftAdjustment>? onAdjustDraft;

  const InputBar({
    super.key,
    required this.conv,
    required this.onSend,
    required this.onZhiyouPressed,
    this.activeAction,
    this.boundaryQuestion,
    this.draft,
    this.onCloseAction,
    this.onSelectOption,
    this.onSelectBoundaryOption,
    this.onAdjustDraft,
  });

  @override
  State<InputBar> createState() => _InputBarState();
}

class _InputBarState extends State<InputBar> {
  final _controller = TextEditingController();
  bool _showActions = false;
  bool _showMentionPicker = false;
  Timer? _typingTimer;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(InputBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 当有新草稿生成时，模拟打字机效果填入
    if (widget.draft != null && widget.draft != oldWidget.draft) {
      _animateTyping(widget.draft!.text);
    }
  }

  void _animateTyping(String fullText) {
    _typingTimer?.cancel();
    _controller.clear();
    int index = 0;
    const duration = Duration(milliseconds: 30);

    void nextChar() {
      if (!mounted) return;
      if (index < fullText.length) {
        _controller.text = fullText.substring(0, index + 1);
        _controller.selection = TextSelection.fromPosition(
          TextPosition(offset: _controller.text.length),
        );
        index++;
        _typingTimer = Timer(duration, nextChar);
      } else {
        _typingTimer = null;
      }
    }

    nextChar();
  }

  void _send() {
    if (_controller.text.trim().isEmpty) return;
    context.read<AppState>().addMessage(
      widget.conv.id,
      Message(text: _controller.text, isMe: true),
    );
    _controller.clear();
    widget.onSend();
    // 发送后关闭建议
    if (widget.onCloseAction != null) {
      widget.onCloseAction!();
    }
  }

  void _insertMention(Contact c) {
    final text = _controller.text;
    final lastAt = text.lastIndexOf('@');
    _controller.text = '${text.substring(0, lastAt)}@${c.name} ';
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: _controller.text.length),
    );
    setState(() => _showMentionPicker = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_showMentionPicker && widget.conv.isGroup) _buildMentionPicker(),

        // AI 建议扩展层 (带有更快的动效)
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (Widget child, Animation<double> animation) {
            final offsetAnimation =
                Tween<Offset>(
                  begin: const Offset(0, 0.1),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                );

            return FadeTransition(
              opacity: animation,
              child: SlideTransition(position: offsetAnimation, child: child),
            );
          },
          child: widget.activeAction != null
              ? KeyedSubtree(
                  key: ValueKey('action_${widget.activeAction!.id}'),
                  child: _buildActionExpansion(),
                )
              : const SizedBox.shrink(),
        ),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: Color(0xFFF0F0F0), width: 0.5),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.mic_none,
                  color: Colors.black87,
                  size: 28,
                ),
              ),
              // 将织友按钮移动到左侧，使其常驻且不占用发送按钮位置
              IconButton(
                onPressed: widget.onZhiyouPressed,
                icon: const Icon(
                  Icons.auto_awesome,
                  color: Color(0xFF0099FF),
                  size: 24,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F8FA),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: TextField(
                    controller: _controller,
                    maxLines: 5,
                    minLines: 1,
                    keyboardType: TextInputType.multiline,
                    onChanged: (text) {
                      if (widget.conv.isGroup && text.endsWith('@')) {
                        setState(() => _showMentionPicker = true);
                      } else if (_showMentionPicker) {
                        setState(() => _showMentionPicker = false);
                      }
                    },
                    decoration: const InputDecoration(
                      hintText: '',
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.emoji_emotions_outlined,
                  color: Colors.black87,
                  size: 28,
                ),
              ),
              // 使用 ValueListenableBuilder 确保切换绝对即时
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _controller,
                builder: (context, value, child) {
                  final hasText = value.text.isNotEmpty;
                  if (hasText) {
                    return Padding(
                      padding: const EdgeInsets.only(left: 4, right: 4),
                      child: ElevatedButton(
                        key: const ValueKey('action_dock_send'),
                        onPressed: _send,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF009BFF),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          minimumSize: const Size(60, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text(
                          '发送',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  } else {
                    return IconButton(
                      onPressed: () =>
                          setState(() => _showActions = !_showActions),
                      icon: Icon(
                        _showActions
                            ? Icons.cancel_outlined
                            : Icons.add_circle_outline,
                        color: Colors.black87,
                        size: 28,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          height: _showActions ? 220 : 0,
          color: const Color(0xFFF7F8FA),
          child: _showActions
              ? GridView.count(
                  crossAxisCount: 4,
                  padding: const EdgeInsets.all(20),
                  children: [
                    _act(Icons.image_outlined, '照片'),
                    _act(Icons.videocam_outlined, '拍摄'),
                    _act(Icons.phone_enabled_outlined, '语音通话'),
                    _act(Icons.videocam_rounded, '视频通话'),
                    _act(Icons.location_on_outlined, '位置'),
                    _act(Icons.folder_open_outlined, '文件'),
                    _act(Icons.card_giftcard, '红包'),
                    _act(Icons.swap_horiz, '转账'),
                  ],
                )
              : null,
        ),
      ],
    );
  }

  Widget _buildActionExpansion() {
    final action = widget.activeAction!;
    final draft = widget.draft;
    final boundaryQuestion = widget.boundaryQuestion;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 20),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFC),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 头部
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Color(0xFF6B62FF),
                  size: 24,
                ),
              ),
              const SizedBox(width: 8),
              _FloatingText(
                text: draft != null ? '已填入' : action.plan.question,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: draft != null
                      ? const Color(0xFF6B62FF)
                      : const Color(0xFF7F7F7F),
                ),
              ),
              const Spacer(),
              TextButton(
                key: const ValueKey('action_dock_skip'),
                onPressed: widget.onCloseAction,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF999999),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  minimumSize: const Size(0, 32),
                ),
                child: const Text('暂不回复', style: TextStyle(fontSize: 14)),
              ),
              IconButton(
                onPressed: widget.onCloseAction,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.close,
                  size: 20,
                  color: Color(0xFF999999),
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),

          if (draft == null) ...[
            const SizedBox(height: 16),
            if (boundaryQuestion == null)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: action.plan.options.map((opt) {
                  return _buildOptionChip(opt.label, () {
                    if (widget.onSelectOption != null) {
                      widget.onSelectOption!(opt);
                    }
                  });
                }).toList(),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  boundaryQuestion.boundaryQuestion ?? '',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF888888),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: boundaryQuestion.boundaryOptions.map((opt) {
                  return _buildOptionChip(opt.label, () {
                    if (widget.onSelectBoundaryOption != null) {
                      widget.onSelectBoundaryOption!(opt);
                    }
                  });
                }).toList(),
              ),
            ],
          ] else ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: draft.adjustments
                  .where((label) => label != '发送')
                  .map(
                    (label) => _buildOptionChip(label, () {
                      final adjustment = _adjustmentForLabel(label);
                      if (adjustment != null) {
                        widget.onAdjustDraft?.call(adjustment);
                      }
                    }),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  DraftAdjustment? _adjustmentForLabel(String label) => switch (label) {
    '更自然' => DraftAdjustment.natural,
    '更克制' => DraftAdjustment.restrained,
    '稍微靠近' => DraftAdjustment.closer,
    '更短' => DraftAdjustment.shorter,
    _ => null,
  };

  Widget _buildOptionChip(String label, VoidCallback onTap, {Key? key}) {
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFF2F2F2)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 13, color: Color(0xFF333333)),
        ),
      ),
    );
  }

  Widget _buildMentionPicker() {
    final members = widget.conv.groupInfo!.members;
    return Container(
      height: 120,
      color: Colors.white,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(10),
        children: members
            .map(
              (c) => GestureDetector(
                onTap: () => _insertMention(c),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    children: [
                      CircleAvatar(
                        backgroundColor: c.themeColor,
                        child: Text(
                          c.avatarLetter,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(c.name, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _act(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, size: 28, color: Colors.black87),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}

class _FloatingText extends StatefulWidget {
  final String text;
  final TextStyle style;

  const _FloatingText({required this.text, required this.style});

  @override
  State<_FloatingText> createState() => _FloatingTextState();
}

class _FloatingTextState extends State<_FloatingText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _setupAnimations();
    _controller.forward();
  }

  void _setupAnimations() {
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
  }

  @override
  void didUpdateWidget(_FloatingText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Text(widget.text, style: widget.style),
      ),
    );
  }
}

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../agent/action_suggestion.dart';
import '../agent/memory_capture_suggestion.dart';
import '../agent/zhiyou_agent_orchestrator.dart';
import '../models/action_guide.dart';
import '../models/conversation.dart';
import '../state/app_state.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/input_bar.dart';
import 'group_info_page.dart';
import 'profile_page.dart';

class ChatPage extends StatefulWidget {
  final String conversationId;

  const ChatPage({super.key, required this.conversationId});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _scrollController = ScrollController();
  late final ZhiyouAgentOrchestrator _orchestrator;

  MemoryCaptureSuggestion? _memoryCapture;
  ActionSuggestion? _actionSuggestion;
  ActionSelectionResult? _boundaryQuestion;
  GeneratedMessage? _draft;

  @override
  void initState() {
    super.initState();
    context.read<AppState>().currentChatId = widget.conversationId;
    _orchestrator = ZhiyouAgentOrchestrator(state: context.read<AppState>());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AppState>().clearUnread(widget.conversationId);
      _refreshMemoryCapture();
      _scrollToBottom(immediate: true);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _refreshMemoryCapture() {
    setState(() {
      _memoryCapture = _orchestrator.inspectChatForMemoryCapture(
        widget.conversationId,
      );
    });
  }

  void _scrollToBottom({bool immediate = false}) {
    if (!_scrollController.hasClients) return;
    final target = _scrollController.position.maxScrollExtent;
    if (immediate) {
      _scrollController.jumpTo(target);
    } else {
      _scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _handleZhiyouPressed() {
    final action = _orchestrator.inspectChatForAction(widget.conversationId);
    if (action == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('暂时没有合适的建议'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _actionSuggestion = action;
      _boundaryQuestion = null;
      _draft = null;
    });
    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  Future<void> _showMemoryCaptureDialog(MemoryCaptureSuggestion capture) async {
    final pageContext = context;
    var isEditing = false;
    final titleController = TextEditingController(text: capture.title);
    final detailController = TextEditingController(text: capture.detail);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('记一下'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(capture.privacyText),
                  const SizedBox(height: 16),
                  if (isEditing) ...[
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: '标题'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: detailController,
                      decoration: const InputDecoration(labelText: '补充'),
                      minLines: 2,
                      maxLines: 3,
                    ),
                  ] else ...[
                    Text(
                      titleController.text,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      detailController.text,
                      style: const TextStyle(color: Color(0xFF5F6368)),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setDialogState(() {
                      isEditing = !isEditing;
                    });
                  },
                  child: const Text('编辑'),
                ),
                FilledButton(
                  onPressed: () {
                    _orchestrator.confirmMemoryCapture(
                      capture,
                      title: titleController.text,
                      detail: detailController.text,
                    );
                    Navigator.of(dialogContext).pop();
                    setState(() {
                      _memoryCapture = null;
                    });
                    ScaffoldMessenger.of(
                      pageContext,
                    ).showSnackBar(const SnackBar(content: Text('已记到你的私有星图')));
                  },
                  child: const Text('确认记下'),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    detailController.dispose();
  }

  void _selectActionOption(ActionSuggestion action, ActionOption option) {
    final result = _orchestrator.selectActionOption(
      scenario: action.scenario,
      optionId: option.id,
    );

    setState(() {
      _boundaryQuestion = result.requiresBoundaryQuestion ? result : null;
      _draft = result.generatedMessage;
    });
  }

  void _selectBoundaryOption(ActionSuggestion action, ActionOption option) {
    final boundaryQuestion = _boundaryQuestion;
    if (boundaryQuestion == null) return;

    setState(() {
      _draft = _orchestrator.generateMessage(
        scenario: action.scenario,
        optionId: boundaryQuestion.option.id,
        boundaryOptionId: option.id,
      );
      _boundaryQuestion = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final conv = state.getConversationById(widget.conversationId);
        if (conv == null) {
          return const Scaffold(body: Center(child: Text('会话不存在')));
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF2F3F5),
          extendBodyBehindAppBar: true,
          appBar: _buildAppBar(conv),
          body: Column(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => FocusScope.of(context).unfocus(),
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(
                      left: 12,
                      right: 12,
                      top: 100,
                      bottom: 20,
                    ),
                    itemCount: conv.messages.length,
                    itemBuilder: (context, index) {
                      final msg = conv.messages[index];
                      final showTime =
                          index == 0 ||
                          msg.timestamp
                                  .difference(
                                    conv.messages[index - 1].timestamp,
                                  )
                                  .inMinutes >
                              5;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (showTime)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: Text(
                                  msg.timeLabel,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ),
                          ChatBubble(msg: msg, conv: conv),
                          if (_shouldShowMemoryCapture(conv, index))
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  left: 44,
                                  top: 4,
                                  bottom: 4,
                                ),
                                child: _RecordCapsule(
                                  onPressed: () =>
                                      _showMemoryCaptureDialog(_memoryCapture!),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              if (_actionSuggestion != null)
                _ActionDock(
                  action: _actionSuggestion!,
                  boundaryQuestion: _boundaryQuestion,
                  draft: _draft,
                  onClose: () {
                    setState(() {
                      _actionSuggestion = null;
                      _boundaryQuestion = null;
                      _draft = null;
                    });
                  },
                  onSelectOption: (option) =>
                      _selectActionOption(_actionSuggestion!, option),
                  onSelectBoundaryOption: (option) =>
                      _selectBoundaryOption(_actionSuggestion!, option),
                ),
              InputBar(
                conv: conv,
                onSend: () {
                  Future.delayed(
                    const Duration(milliseconds: 100),
                    _scrollToBottom,
                  );
                },
                onZhiyouPressed: _handleZhiyouPressed,
              ),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(Conversation conv) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: AppBar(
            backgroundColor: Colors.white.withValues(alpha: 0.7),
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.black,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Column(
              children: [
                Text(
                  conv.isGroup ? conv.nameWithCount : conv.displayName,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (!conv.isGroup)
                  Text(
                    conv.isTyping
                        ? '对方正在输入...'
                        : (conv.contact?.onlineLabel ?? ''),
                    style: TextStyle(
                      color: conv.isTyping
                          ? const Color(0xFF0099FF)
                          : Colors.grey,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.more_horiz, color: Colors.black),
                onPressed: () {
                  if (conv.isGroup) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GroupInfoPage(conversation: conv),
                      ),
                    );
                  } else if (conv.contact != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProfilePage(contact: conv.contact!),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _shouldShowMemoryCapture(Conversation conv, int index) {
    final capture = _memoryCapture;
    if (capture == null) return false;

    var lastMatchingIndex = -1;
    for (var i = 0; i < conv.messages.length; i++) {
      if (conv.messages[i].id == capture.triggerId) {
        lastMatchingIndex = i;
      }
    }
    return index == lastMatchingIndex;
  }
}

class _RecordCapsule extends StatelessWidget {
  final VoidCallback onPressed;

  const _RecordCapsule({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0099FF),
        side: const BorderSide(color: Color(0xFFB7DAFF)),
        visualDensity: VisualDensity.compact,
      ),
      icon: const Icon(Icons.bookmark_add_outlined, size: 16),
      label: const Text('记一下'),
    );
  }
}

class _ActionDock extends StatelessWidget {
  final ActionSuggestion action;
  final ActionSelectionResult? boundaryQuestion;
  final GeneratedMessage? draft;
  final VoidCallback onClose;
  final ValueChanged<ActionOption> onSelectOption;
  final ValueChanged<ActionOption> onSelectBoundaryOption;

  const _ActionDock({
    required this.action,
    required this.boundaryQuestion,
    required this.draft,
    required this.onClose,
    required this.onSelectOption,
    required this.onSelectBoundaryOption,
  });

  @override
  Widget build(BuildContext context) {
    final optionLabels = ['A', 'B', 'C', 'D'];
    final visibleOptions = _visibleOptions(action.plan.options);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5E5E5), width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.auto_awesome,
                  color: Color(0xFF0099FF),
                  size: 18,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    action.narration,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: '关闭',
                  visualDensity: VisualDensity.compact,
                  onPressed: onClose,
                  icon: const Icon(Icons.close, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (boundaryQuestion == null && draft == null)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < visibleOptions.length; i++)
                    _DockChip(
                      label: '${optionLabels[i]} ${visibleOptions[i].label}',
                      onPressed: () => onSelectOption(visibleOptions[i]),
                    ),
                ],
              ),
            if (boundaryQuestion != null) ...[
              Text(
                boundaryQuestion!.boundaryQuestion ?? '',
                style: const TextStyle(fontSize: 13, color: Color(0xFF5F6368)),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final option in boundaryQuestion!.boundaryOptions)
                    _DockChip(
                      label: option.label,
                      onPressed: () => onSelectBoundaryOption(option),
                    ),
                ],
              ),
            ],
            if (draft != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F8FA),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  draft!.text,
                  style: const TextStyle(fontSize: 14, height: 1.35),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final adjustment in draft!.adjustments)
                    _DockChip(label: adjustment, onPressed: () {}),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<ActionOption> _visibleOptions(List<ActionOption> options) {
    if (options.length <= 4) return options;
    final passiveOptions = options.where(
      (option) => option.depth == ActionOptionDepth.passive,
    );
    final lastOption = passiveOptions.isEmpty
        ? options.last
        : passiveOptions.last;
    return [...options.take(3), lastOption];
  }
}

class _DockChip extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _DockChip({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF202124),
        side: const BorderSide(color: Color(0xFFDADCE0)),
        visualDensity: VisualDensity.compact,
      ),
      child: Text(label),
    );
  }
}

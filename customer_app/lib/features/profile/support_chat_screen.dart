import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/color_constants.dart';

class ChatMessage {
  final String text;
  final String time;
  final bool isSent;

  ChatMessage({
    required this.text,
    required this.time,
    required this.isSent,
  });
}

class SupportChatScreen extends ConsumerStatefulWidget {
  const SupportChatScreen({super.key});

  @override
  ConsumerState<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends ConsumerState<SupportChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<ChatMessage> _messages = [
    ChatMessage(
      text: 'مرحباً! كيف يمكنني مساعدتك؟',
      time: '١٠:٣٠ ص',
      isSent: false,
    ),
    ChatMessage(
      text: 'مرحباً، أريد الاستفسار عن طلب #28594',
      time: '١٠:٣١ ص',
      isSent: true,
    ),
    ChatMessage(
      text: 'بالطبع، لحظة وسأفحص الطلب...',
      time: '١٠:٣٢ ص',
      isSent: false,
    ),
    ChatMessage(
      text: 'طلبك #28594 قيد التوصيل وسيصل خلال ٣٠ دقيقة',
      time: '١٠:٣٣ ص',
      isSent: false,
    ),
    ChatMessage(
      text: 'شكراً جزيلاً!',
      time: '١٠:٣٤ ص',
      isSent: true,
    ),
  ];

  bool _autoReplying = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty || _autoReplying) return;

    setState(() {
      _messages.add(ChatMessage(
        text: text,
        time: 'الآن',
        isSent: true,
      ));
    });
    _messageController.clear();
    _scrollToBottom();

    // Auto-reply after 1.5s
    _autoReplying = true;
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() {
          _messages.add(ChatMessage(
            text: 'شكراً لتواصلك! سنقوم بالرد عليك في أقرب وقت ممكن.',
            time: 'الآن',
            isSent: false,
          ));
          _autoReplying = false;
        });
        _scrollToBottom();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: true,
        title: Text(
          'الدعم الفني',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.textPrimary,
              ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            // Messages
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final message = _messages[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _buildMessageBubble(context, message),
                  );
                },
              ),
            ),
            // Input bar
            _buildInputBar(context),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(BuildContext context, ChatMessage message) {
    return Align(
      alignment: message.isSent ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: message.isSent ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: message.isSent ? const Radius.circular(18) : const Radius.circular(4),
            bottomRight: message.isSent ? const Radius.circular(4) : const Radius.circular(18),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: message.isSent ? Colors.white : AppColors.textPrimary,
                    height: 1.5,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              message.time,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: message.isSent
                        ? Colors.white.withValues(alpha: 0.7)
                        : AppColors.textMuted,
                    fontSize: 11,
                  ),
              textAlign: TextAlign.left,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Send button
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: IconButton(
              onPressed: _sendMessage,
              icon: Transform(
                alignment: Alignment.center,
                transform: Matrix4.rotationY(
                  TextDirection.rtl == TextDirection.rtl ? 3.14159 : 0,
                ),
                child: const Icon(Icons.arrow_forward, color: Colors.white, size: 22),
              ),
              padding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(width: 8),
          // Text field
          Expanded(
            child: TextField(
              controller: _messageController,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintText: 'اكتب رسالتك...',
                hintTextDirection: TextDirection.rtl,
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textMuted,
                    ),
                filled: true,
                fillColor: AppColors.surfaceVariant,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                  ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
        ],
      ),
    );
  }
}

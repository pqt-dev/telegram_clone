import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/di/injection.dart';
import '../../../../domain/entities/message.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../theme/app_colors.dart';
import 'chat_room_cubit.dart';
import 'chat_room_state.dart';
import 'widgets/message_bubble.dart';

class ChatRoomScreen extends StatefulWidget {
  final String conversationId;
  final String conversationName;

  const ChatRoomScreen({
    super.key,
    required this.conversationId,
    required this.conversationName,
  });

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  RealtimeChannel? _typingChannel;
  List<String> _typingNames = [];
  Timer? _typingTimer;
  bool _isTracking = false;

  @override
  void initState() {
    super.initState();
    _subscribeTyping();
  }

  void _subscribeTyping() {
    final client = Supabase.instance.client;
    final me = client.auth.currentUser;

    _typingChannel = client
        .channel('typing:${widget.conversationId}')
        .onPresenceSync((_) {
          final raw = _typingChannel?.presenceState();
          final presences = (raw != null && raw is Map)
              ? (raw as Map).values
                    .expand((v) => v is List ? v : [v])
                    .whereType<Presence>()
                    .toList()
              : <Presence>[];
          final names = presences
              .where((p) => p.payload['user_id'] != me?.id)
              .map((p) => p.payload['name'] as String? ?? 'Someone')
              .toList();
          if (mounted) setState(() => _typingNames = names);
        })
        .subscribe();
  }

  void _onTypingChanged(String text) {
    final client = Supabase.instance.client;
    final me = client.auth.currentUser;
    final name = me?.userMetadata?['display_name'] as String? ?? 'Someone';

    _typingTimer?.cancel();

    if (text.isNotEmpty) {
      if (!_isTracking) {
        _isTracking = true;
        _typingChannel?.track({'user_id': me?.id, 'name': name});
      }
      _typingTimer = Timer(const Duration(seconds: 2), () {
        _isTracking = false;
        _typingChannel?.untrack();
      });
    } else {
      _isTracking = false;
      _typingChannel?.untrack();
    }
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _typingChannel?.unsubscribe();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String get _typingLabel {
    if (_typingNames.isEmpty) return '';
    if (_typingNames.length == 1) return '${_typingNames[0]} is typing...';
    return 'several people are typing...';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocProvider(
      create: (_) =>
          getIt<ChatRoomCubit>()..loadMessages(widget.conversationId),
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: isDark
              ? AppColors.darkBackground
              : AppColors.lightChatBackground,
          appBar: _buildAppBar(isDark),
          body: Column(
            children: [
              Expanded(
                child: BlocConsumer<ChatRoomCubit, ChatRoomState>(
                  listener: (context, state) {
                    if (state is ChatRoomLoaded) _scrollToBottom();
                  },
                  builder: (context, state) {
                    return switch (state) {
                      ChatRoomLoading() => const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.telegramBlue,
                        ),
                      ),
                      ChatRoomLoaded(:final messages, :final readMessageIds) =>
                        _MessageList(
                          messages: messages,
                          readMessageIds: readMessageIds,
                          scrollController: _scrollController,
                        ),
                      ChatRoomError(:final message) => Center(
                        child: Text(message),
                      ),
                      _ => const SizedBox.shrink(),
                    };
                  },
                ),
              ),
              _MessageInput(
                controller: _controller,
                onTypingChanged: _onTypingChanged,
                onSend: (text) {
                  context.read<ChatRoomCubit>().sendMessage(
                    conversationId: widget.conversationId,
                    content: text,
                  );
                  _controller.clear();
                  _typingChannel?.untrack();
                  _isTracking = false;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isDark) {
    return AppBar(
      backgroundColor: AppColors.telegramBlue,
      elevation: 0,
      leadingWidth: 40,
      titleSpacing: 0,
      leading: const BackButton(color: AppColors.white),
      title: Row(
        children: [
          AppAvatar(
            name: widget.conversationName,
            size: 36,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.conversationName,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (_typingNames.isNotEmpty)
                  Text(
                    _typingLabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.white.withValues(alpha: 0.7),
                      fontStyle: FontStyle.italic,
                    ),
                  )
                else
                  Text(
                    'online',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.white.withValues(alpha: 0.7),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.call_outlined, color: AppColors.white),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.videocam_outlined, color: AppColors.white),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.more_vert, color: AppColors.white),
          onPressed: () {},
        ),
      ],
    );
  }
}

class _MessageList extends StatelessWidget {
  final List<MessageEntity> messages;
  final Set<String> readMessageIds;
  final ScrollController scrollController;

  const _MessageList({
    required this.messages,
    required this.readMessageIds,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final currentUserId = Supabase.instance.client.auth.currentUser?.id ?? '';

    if (messages.isEmpty) {
      return const Center(
        child: Text(
          'No messages yet.\nSay hello! 👋',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.secondaryText, fontSize: 15),
        ),
      );
    }

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final msg = messages[index];
        final isMe = msg.senderId == currentUserId;
        final isRead = isMe && readMessageIds.contains(msg.id);
        final showDate =
            index == 0 ||
            !_isSameDay(messages[index - 1].createdAt, msg.createdAt);

        return Column(
          children: [
            if (showDate) _DateDivider(date: msg.createdAt),
            MessageBubble(message: msg, isMe: isMe, isRead: isRead),
          ],
        );
      },
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _DateDivider extends StatelessWidget {
  final DateTime date;
  const _DateDivider({required this.date});

  @override
  Widget build(BuildContext context) {
    final label = _formatDate(date);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.white,
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    final now = DateTime.now();
    if (d.year == now.year && d.month == now.month && d.day == now.day) {
      return 'Today';
    }
    final yesterday = now.subtract(const Duration(days: 1));
    if (d.year == yesterday.year &&
        d.month == yesterday.month &&
        d.day == yesterday.day) {
      return 'Yesterday';
    }
    return DateFormat('MMMM d, yyyy').format(d);
  }
}

class _MessageInput extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSend;
  final ValueChanged<String>? onTypingChanged;

  const _MessageInput({
    required this.controller,
    required this.onSend,
    this.onTypingChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      color: isDark
          ? AppColors.darkSecondaryBackground
          : AppColors.lightBackground,
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            IconButton(
              icon: const Icon(
                Icons.attach_file,
                color: AppColors.secondaryText,
              ),
              onPressed: () {},
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurface
                      : AppColors.lightSecondaryBackground,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: controller,
                        maxLines: 5,
                        minLines: 1,
                        onChanged: onTypingChanged,
                        decoration: const InputDecoration(
                          hintText: 'Message',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          contentPadding: EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.emoji_emotions_outlined,
                        color: AppColors.secondaryText,
                      ),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: () {
                final text = controller.text.trim();
                if (text.isNotEmpty) onSend(text);
              },
              child: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.telegramBlue,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.send, color: AppColors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

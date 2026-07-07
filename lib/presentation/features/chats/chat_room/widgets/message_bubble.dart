import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../../domain/entities/message.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_motion.dart';

class MessageBubble extends StatefulWidget {
  const MessageBubble({super.key, required this.message, required this.isMe, this.isRead = false});

  final MessageEntity message;
  final bool isMe;
  final bool isRead;

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppDurations.slow);
    _fade = CurvedAnimation(parent: _controller, curve: AppCurves.enter);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(_fade);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: _buildBubble(context)),
    );
  }

  Widget _buildBubble(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bubbleColor = widget.isMe
        ? (isDark ? AppColors.outgoingBubbleDark : AppColors.outgoingBubble)
        : (isDark ? AppColors.incomingBubbleDark : AppColors.incomingBubble);
    final textColor = isDark ? AppColors.primaryTextDark : AppColors.primaryText;

    return Align(
      alignment: widget.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.75),
        margin: EdgeInsets.only(
          top: 2,
          bottom: 2,
          left: widget.isMe ? 64 : 8,
          right: widget.isMe ? 8 : 64,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(widget.isMe ? 16 : 4),
            bottomRight: Radius.circular(widget.isMe ? 4 : 16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.message.content ?? '',
              style: TextStyle(fontSize: 15, color: textColor, height: 1.4),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat('HH:mm').format(widget.message.createdAt),
                  style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
                ),
                if (widget.isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    widget.isRead ? Icons.done_all : Icons.done,
                    size: 14,
                    color: widget.isRead ? AppColors.telegramBlue : AppColors.secondaryText,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

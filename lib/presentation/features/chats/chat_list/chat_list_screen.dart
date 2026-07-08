import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/di/injection.dart';
import '../../../../domain/entities/contact.dart';
import '../../../../domain/entities/conversation.dart';
import '../../../../domain/repositories/chat/chat_repository.dart';
import '../../../../domain/repositories/contact/contact_repository.dart';
import '../../../core/platform/app_platform.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_fab.dart';
import '../../../core/widgets/app_loader.dart';
import '../../../core/widgets/glass_surface.dart';
import '../../../router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_typography.dart';
import 'chat_list_cubit.dart';
import 'chat_list_state.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ChatListCubit>()..loadConversations(),
      child: const _ChatListView(),
    );
  }
}

class _ChatListView extends StatefulWidget {
  const _ChatListView();

  @override
  State<_ChatListView> createState() => _ChatListViewState();
}

class _ChatListViewState extends State<_ChatListView> {
  bool _isSearching = false;
  String _query = '';
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _startSearch() {
    setState(() => _isSearching = true);
    _searchFocusNode.requestFocus();
  }

  void _stopSearch() {
    setState(() {
      _isSearching = false;
      _query = '';
      _searchController.clear();
    });
    _searchFocusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId =
        Supabase.instance.client.auth.currentUser?.id ?? '';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final rawAppBar = AppBar(
      backgroundColor: AppColors.telegramBlue.withValues(alpha: 0.72),
      elevation: 0,
      centerTitle: false,
      leadingWidth: _isSearching ? 40 : null,
      leading: _isSearching
          ? IconButton(
              icon: Icon(
                AppPlatform.isIOS ? CupertinoIcons.back : Icons.arrow_back,
                color: AppColors.white,
              ),
              onPressed: _stopSearch,
            )
          : null,
      title: _isSearching
          ? TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              autofocus: true,
              style: const TextStyle(color: AppColors.white, fontSize: 16),
              cursorColor: AppColors.white,
              decoration: InputDecoration(
                hintText: 'Search',
                hintStyle: TextStyle(
                  color: AppColors.white.withValues(alpha: 0.6),
                  fontSize: 16,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
            )
          : Text('Telegram', style: AppTypography.title.copyWith(color: AppColors.white)),
      actions: [
        if (_isSearching)
          IconButton(
            icon: Icon(AppPlatform.isIOS ? CupertinoIcons.clear : Icons.close, color: AppColors.white),
            onPressed: _stopSearch,
          )
        else ...[
          IconButton(
            icon: Icon(AppPlatform.isIOS ? CupertinoIcons.search : Icons.search, color: AppColors.white),
            onPressed: _startSearch,
          ),
          IconButton(
            icon: Icon(
              AppPlatform.isIOS ? CupertinoIcons.square_pencil : Icons.create_outlined,
              color: AppColors.white,
            ),
            onPressed: () => _showNewChatSheet(context),
          ),
          PopupMenuButton<void>(
            icon: Icon(
              AppPlatform.isIOS ? CupertinoIcons.ellipsis_circle : Icons.more_vert,
              color: AppColors.white,
            ),
            color: isDark ? AppColors.darkSecondaryBackground : AppColors.lightSecondaryBackground,
            itemBuilder: (context) => [
              PopupMenuItem<void>(
                onTap: () => context.push(AppRoutes.calls),
                child: Row(
                  children: [
                    Icon(
                      AppPlatform.isIOS ? CupertinoIcons.phone : Icons.call_outlined,
                      color: isDark ? AppColors.white : AppColors.primaryText,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Calls',
                      style: TextStyle(color: isDark ? AppColors.white : AppColors.primaryText),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.glassHighlight, width: 0.8)),
              ),
              child: rawAppBar,
            ),
          ),
        ),
      ),
      body: BlocBuilder<ChatListCubit, ChatListState>(
        builder: (context, state) {
          return switch (state) {
            ChatListLoading() => const Center(child: AppLoader()),
            ChatListLoaded(:final conversations) => _buildList(
                context,
                conversations,
                currentUserId,
              ),
            ChatListError(:final message) => Center(child: Text(message)),
            _ => const SizedBox.shrink(),
          };
        },
      ),
      floatingActionButton: _isSearching
          ? null
          : AppFab(
              icon: AppPlatform.isIOS ? CupertinoIcons.square_pencil : Icons.create,
              onPressed: () => _showNewChatSheet(context),
            ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List<ConversationEntity> conversations,
    String currentUserId,
  ) {
    final filtered = _query.isEmpty
        ? conversations
        : conversations.where((c) {
            final name = c.displayName(currentUserId).toLowerCase();
            final msg = (c.lastMessage?.content ?? '').toLowerCase();
            return name.contains(_query) || msg.contains(_query);
          }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _query.isEmpty
                  ? (AppPlatform.isIOS ? CupertinoIcons.chat_bubble : Icons.chat_bubble_outline)
                  : (AppPlatform.isIOS ? CupertinoIcons.search : Icons.search_off),
              size: 64,
              color: AppColors.secondaryText.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              _query.isEmpty ? 'No chats yet' : 'No results for "$_query"',
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return _ConversationList(conversations: filtered);
  }

  void _showNewChatSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _NewChatSheet(),
    );
  }
}

class _NewChatSheet extends StatefulWidget {
  const _NewChatSheet();

  @override
  State<_NewChatSheet> createState() => _NewChatSheetState();
}

class _NewChatSheetState extends State<_NewChatSheet> {
  List<ContactEntity> _contacts = [];
  bool _loading = true;
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    try {
      final contacts = await getIt<ContactRepository>().getContacts();
      if (mounted) {
        setState(() {
          _contacts = contacts;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openChat(ContactEntity contact) async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      final conv = await getIt<ChatRepository>().createDirectConversation(
        contact.user.id,
      );
      if (mounted) {
        Navigator.pop(context);
        context.push(
          AppRoutes.chatRoomPath(conv.id),
          extra: contact.displayName,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.error,
          ),
        );
        setState(() => _opening = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      child: DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.92,
        minChildSize: 0.4,
        expand: false,
        builder: (context, scrollController) {
          return Column(
              children: [
                // Handle bar
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.secondaryText.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                  child: Row(
                    children: [
                      const Text(
                        'New Message',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      AppButton(
                        title: 'Cancel',
                        variant: AppButtonVariant.text,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 0, thickness: 0.5),
                Expanded(
                  child: _loading
                      ? const Center(child: AppLoader())
                      : _contacts.isEmpty
                          ? const Center(
                              child: Text(
                                'No contacts yet.\nAdd contacts first.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppColors.secondaryText),
                              ),
                            )
                          : ListView.separated(
                              controller: scrollController,
                              itemCount: _contacts.length,
                              separatorBuilder: (_, _) => const Divider(
                                height: 0,
                                indent: 72,
                                thickness: 0.5,
                              ),
                              itemBuilder: (context, index) {
                                final c = _contacts[index];
                                return ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 4,
                                  ),
                                  leading: AppAvatar(
                                    name: c.displayName,
                                    imageUrl: c.user.avatarUrl,
                                    isOnline: c.user.isOnline,
                                    size: 46,
                                  ),
                                  title: Text(
                                    c.displayName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 16,
                                    ),
                                  ),
                                  subtitle: Text(
                                    c.user.phone,
                                    style: const TextStyle(
                                      color: AppColors.secondaryText,
                                      fontSize: 13,
                                    ),
                                  ),
                                  onTap: () => _openChat(c),
                                );
                              },
                            ),
                ),
              ],
            );
          },
        ),
    );
  }
}

class _ConversationList extends StatelessWidget {
  final List<ConversationEntity> conversations;
  const _ConversationList({required this.conversations});

  @override
  Widget build(BuildContext context) {
    final currentUserId =
        Supabase.instance.client.auth.currentUser?.id ?? '';

    return ListView.separated(
      itemCount: conversations.length,
      separatorBuilder: (context, index) => Divider(
        height: 0,
        thickness: 0.5,
        indent: 76,
        color: Theme.of(context).dividerColor,
      ),
      itemBuilder: (context, index) {
        final conv = conversations[index];
        return _ConversationTile(
          conversation: conv,
          currentUserId: currentUserId,
        );
      },
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final ConversationEntity conversation;
  final String currentUserId;

  const _ConversationTile({
    required this.conversation,
    required this.currentUserId,
  });

  String _formatTimestamp(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(date).inDays;

    if (diff == 0) {
      // Hôm nay: HH:mm
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h:$m';
    } else if (diff < 7) {
      // Trong tuần: tên thứ viết tắt
      const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return weekdays[dt.weekday - 1];
    } else {
      // Cũ hơn: dd/MM
      final d = dt.day.toString().padLeft(2, '0');
      final mo = dt.month.toString().padLeft(2, '0');
      return '$d/$mo';
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = conversation.displayName(currentUserId);
    final avatarUrl = conversation.displayAvatar(currentUserId);
    final lastMsg = conversation.lastMessage;
    final isOnline = conversation.isOnline(currentUserId);
    final timestamp = _formatTimestamp(conversation.lastMessageAt);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: () => context.push(
        AppRoutes.chatRoomPath(conversation.id),
        extra: name,
      ),
      child: SizedBox(
        height: 72,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              // Avatar với online indicator
              AppAvatar(
                name: name,
                imageUrl: avatarUrl,
                isOnline: isOnline,
                size: 54,
              ),
              const SizedBox(width: 12),
              // Content bên phải
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Dòng 1: Tên + timestamp
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: AppTypography.body.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.primaryTextDark
                                  : AppColors.primaryText,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          timestamp,
                          style: AppTypography.caption.copyWith(color: AppColors.secondaryText),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    // Dòng 2: Last message + unread badge
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            lastMsg?.content ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.secondary.copyWith(color: AppColors.secondaryText),
                          ),
                        ),
                        if (conversation.unreadCount > 0) ...[
                          const SizedBox(width: 6),
                          _UnreadBadge(count: conversation.unreadCount),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  final int count;
  const _UnreadBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    final label = count > 99 ? '99+' : '$count';
    return Container(
      constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: const BoxDecoration(
        color: AppColors.telegramBlue,
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

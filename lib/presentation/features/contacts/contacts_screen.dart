import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../domain/entities/contact.dart';
import '../../../domain/repositories/chat/chat_repository.dart';
import '../../core/platform/app_platform.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/app_bar_view.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_fab.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/app_text_field.dart';
import '../../router/app_routes.dart';
import '../../theme/app_colors.dart';
import 'contacts_cubit.dart';
import 'contacts_state.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ContactsCubit>()..loadContacts(),
      child: const _ContactsView(),
    );
  }
}

class _ContactsView extends StatefulWidget {
  const _ContactsView();

  @override
  State<_ContactsView> createState() => _ContactsViewState();
}

class _ContactsViewState extends State<_ContactsView> {
  bool _isSearching = false;
  String _query = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _startSearch() => setState(() => _isSearching = true);

  void _stopSearch() {
    setState(() {
      _isSearching = false;
      _query = '';
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(fontSize: 16),
                decoration: const InputDecoration(
                  hintText: 'Search contacts...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: AppColors.secondaryText),
                ),
                onChanged: (v) => setState(() => _query = v.toLowerCase()),
              )
            : const Text('Contacts'),
        actions: [
          if (_isSearching)
            TextButton(
              onPressed: _stopSearch,
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.telegramBlue),
              ),
            )
          else
            IconButton(
              icon: Icon(AppPlatform.isIOS ? CupertinoIcons.search : Icons.search),
              onPressed: _startSearch,
            ),
        ],
      ),
      body: BlocBuilder<ContactsCubit, ContactsState>(
        builder: (context, state) {
          return switch (state) {
            ContactsLoading() => const Center(child: AppLoader()),
            ContactsLoaded(:final contacts) => _buildList(contacts),
            ContactsError(:final message) => Center(child: Text(message)),
            _ => const SizedBox.shrink(),
          };
        },
      ),
      floatingActionButton: _isSearching
          ? null
          : AppFab(
              icon: Icons.person_add,
              onPressed: () => _openAddContact(context),
            ),
    );
  }

  Widget _buildList(List<ContactEntity> contacts) {
    final filtered = _query.isEmpty
        ? contacts
        : contacts.where((c) {
            final name = c.displayName.toLowerCase();
            final phone = c.user.phone.toLowerCase();
            return name.contains(_query) || phone.contains(_query);
          }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.person_search,
              size: 72,
              color: AppColors.secondaryText,
            ),
            const SizedBox(height: 16),
            Text(
              _query.isEmpty ? 'No contacts yet' : 'No results for "$_query"',
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.secondaryText,
              ),
            ),
          ],
        ),
      );
    }

    return _ContactList(contacts: filtered);
  }

  void _openAddContact(BuildContext context) {
    final cubit = context.read<ContactsCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => BlocProvider.value(value: cubit, child: const _AddContactScreen()),
      ),
    );
  }
}

class _AddContactScreen extends StatefulWidget {
  const _AddContactScreen();

  @override
  State<_AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<_AddContactScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _firstNameController.addListener(_onChanged);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _onChanged() => setState(() {});

  bool get _canSubmit =>
      _firstNameController.text.trim().isNotEmpty && _phoneController.text.trim().isNotEmpty;

  void _submit() {
    if (!_canSubmit) return;
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final name = [firstName, lastName].where((s) => s.isNotEmpty).join(' ');
    context.read<ContactsCubit>().addContact(
      _phoneController.text.trim(),
      name: name.isEmpty ? null : name,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayName = [
      _firstNameController.text.trim(),
      _lastNameController.text.trim(),
    ].where((s) => s.isNotEmpty).join(' ');

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightSecondaryBackground,
      appBar: AppBarView(
        title: 'New Contact',
        canBack: false,
        leading: IconButton(
          icon: Icon(AppPlatform.isIOS ? CupertinoIcons.xmark : Icons.close, color: AppColors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          AppButton(
            title: 'Create',
            variant: AppButtonVariant.text,
            titleColor: _canSubmit ? AppColors.white : AppColors.white.withValues(alpha: 0.5),
            onPressed: _canSubmit ? _submit : null,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 20),
          children: [
            // Avatar + First/Last name — mirrors Telegram's grouped contact-info row.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.glassTintDark : AppColors.glassTintLight,
                  borderRadius: BorderRadius.circular(16),
                  border: const Border.fromBorderSide(
                    BorderSide(color: AppColors.glassHighlight, width: 0.8),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AppAvatar(name: displayName, size: 56),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        children: [
                          _PlainNameField(
                            controller: _firstNameController,
                            hintText: 'First Name',
                            autofocus: true,
                            onChanged: (_) => setState(() {}),
                          ),
                          Divider(height: 1, color: Theme.of(context).dividerTheme.color),
                          _PlainNameField(
                            controller: _lastNameController,
                            hintText: 'Last Name (optional)',
                            onChanged: (_) => setState(() {}),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppTextField(
                controller: _phoneController,
                textInputType: TextInputType.phone,
                variant: AppTextFieldVariant.boxed,
                hintText: 'Mobile Number',
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _submit(),
                prefixIcon: const Icon(
                  Icons.phone_outlined,
                  color: AppColors.telegramBlue,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlainNameField extends StatelessWidget {
  const _PlainNameField({
    required this.controller,
    required this.hintText,
    this.autofocus = false,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hintText;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: autofocus,
      textCapitalization: TextCapitalization.words,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: AppColors.secondaryText),
        border: InputBorder.none,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
      ),
    );
  }
}

class _ContactList extends StatelessWidget {
  final List<ContactEntity> contacts;
  const _ContactList({required this.contacts});

  Map<String, List<ContactEntity>> _groupByLetter() {
    final grouped = <String, List<ContactEntity>>{};
    for (final c in contacts) {
      final letter = c.displayName[0].toUpperCase();
      grouped.putIfAbsent(letter, () => []).add(c);
    }
    return Map.fromEntries(
      grouped.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _groupByLetter();
    final keys = grouped.keys.toList();

    return ListView.builder(
      itemCount: keys.length + 1,
      itemBuilder: (context, index) {
        // Top utility items
        if (index == 0) {
          return Column(
            children: [
              ListTile(
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.telegramBlue.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.location_on_outlined,
                    color: AppColors.telegramBlue,
                  ),
                ),
                title: const Text(
                  'Find People Nearby',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                onTap: () {},
              ),
              const Divider(height: 0, indent: 76),
              ListTile(
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.telegramBlue.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_add_outlined,
                    color: AppColors.telegramBlue,
                  ),
                ),
                title: const Text(
                  'Invite Friends',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                onTap: () {},
              ),
              const Divider(height: 8),
            ],
          );
        }

        final sectionIndex = index - 1;
        final letter = keys[sectionIndex];
        final sectionContacts = grouped[letter]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: Text(
                letter,
                style: const TextStyle(
                  color: AppColors.telegramBlue,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            ...sectionContacts.map((c) => _ContactTile(contact: c)),
          ],
        );
      },
    );
  }
}

class _ContactTile extends StatefulWidget {
  final ContactEntity contact;
  const _ContactTile({required this.contact});

  @override
  State<_ContactTile> createState() => _ContactTileState();
}

class _ContactTileState extends State<_ContactTile> {
  bool _opening = false;

  Future<void> _openChat() async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      final repo = getIt<ChatRepository>();
      final conversation = await repo.createDirectConversation(
        widget.contact.user.id,
      );
      if (mounted) {
        context.push(
          AppRoutes.chatRoomPath(conversation.id),
          extra: widget.contact.displayName,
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
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: AppAvatar(
            name: widget.contact.displayName,
            imageUrl: widget.contact.user.avatarUrl,
            isOnline: widget.contact.user.isOnline,
            size: 48,
          ),
          title: Text(
            widget.contact.displayName,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
          ),
          subtitle: Text(
            widget.contact.user.phone,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 13,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  AppPlatform.isIOS ? CupertinoIcons.phone : Icons.call_outlined,
                  color: AppColors.telegramBlue,
                ),
                onPressed: () {},
              ),
              _opening
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: AppLoader(size: 20, strokeWidth: 2),
                    )
                  : IconButton(
                      icon: Icon(
                        AppPlatform.isIOS ? CupertinoIcons.chat_bubble : Icons.chat_bubble_outline,
                        color: AppColors.telegramBlue,
                      ),
                      onPressed: _openChat,
                    ),
            ],
          ),
        ),
        const Divider(height: 0, indent: 76),
      ],
    );
  }
}

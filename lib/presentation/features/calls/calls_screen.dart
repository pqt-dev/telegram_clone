import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

import '../../../core/di/injection.dart';
import '../../../domain/entities/call.dart';
import '../../theme/app_colors.dart';
import '../../core/platform/app_platform.dart';
import '../../core/widgets/app_avatar.dart';
import '../../core/widgets/app_bar_view.dart';
import '../../core/widgets/app_loader.dart';
import 'calls_cubit.dart';
import 'calls_state.dart';

class CallsScreen extends StatelessWidget {
  const CallsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CallsCubit>()..loadCalls(),
      child: const _CallsView(),
    );
  }
}

class _CallsView extends StatelessWidget {
  const _CallsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarView(
        title: 'Calls',
        canBack: false,
        actions: [
          IconButton(
            icon: Icon(AppPlatform.isIOS ? CupertinoIcons.phone : Icons.phone_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: BlocBuilder<CallsCubit, CallsState>(
        builder: (context, state) {
          return switch (state) {
            CallsLoading() => const Center(child: AppLoader()),
            CallsLoaded(:final calls) when calls.isEmpty => const _EmptyCalls(),
            CallsLoaded(:final calls) => _CallList(calls: calls),
            CallsError(:final message) => Center(child: Text(message)),
            _ => const SizedBox.shrink(),
          };
        },
      ),
    );
  }
}

class _EmptyCalls extends StatelessWidget {
  const _EmptyCalls();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            AppPlatform.isIOS ? CupertinoIcons.phone : Icons.call_outlined,
            size: 80,
            color: AppColors.secondaryText,
          ),
          const SizedBox(height: 16),
          const Text(
            'No calls yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your call history will appear here',
            style: TextStyle(fontSize: 14, color: AppColors.secondaryText),
          ),
        ],
      ),
    );
  }
}

class _CallList extends StatelessWidget {
  final List<CallEntity> calls;
  const _CallList({required this.calls});

  @override
  Widget build(BuildContext context) {
    final currentUserId =
        Supabase.instance.client.auth.currentUser?.id ?? '';

    return ListView.separated(
      itemCount: calls.length,
      separatorBuilder: (context, index) => const Divider(
        height: 0,
        indent: 76,
      ),
      itemBuilder: (context, index) => _CallTile(
        call: calls[index],
        currentUserId: currentUserId,
      ),
    );
  }
}

class _CallTile extends StatelessWidget {
  final CallEntity call;
  final String currentUserId;

  const _CallTile({required this.call, required this.currentUserId});

  @override
  Widget build(BuildContext context) {
    final isOutgoing = call.isOutgoing(currentUserId);
    final other = isOutgoing ? call.receiver : call.caller;
    final isMissed = call.status == CallStatus.missed && !isOutgoing;

    final IconData directionIcon;
    if (isOutgoing) {
      directionIcon = call.status == CallStatus.missed
          ? Icons.call_missed_outgoing
          : Icons.call_made;
    } else {
      directionIcon =
          isMissed ? Icons.call_missed : Icons.call_received;
    }

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: AppAvatar(
        name: other.displayName,
        imageUrl: other.avatarUrl,
        size: 50,
      ),
      title: Text(
        other.displayName,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 16,
          color: isMissed ? AppColors.error : null,
        ),
      ),
      subtitle: Row(
        children: [
          Icon(
            directionIcon,
            size: 14,
            color: isMissed ? AppColors.error : AppColors.telegramBlue,
          ),
          const SizedBox(width: 4),
          Text(
            _formatDate(call.startedAt),
            style: TextStyle(
              color: isMissed ? AppColors.error : AppColors.secondaryText,
              fontSize: 13,
            ),
          ),
          if (call.durationSeconds > 0) ...[
            const Text(
              ' · ',
              style: TextStyle(color: AppColors.secondaryText),
            ),
            Text(
              call.formattedDuration(),
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
      trailing: IconButton(
        icon: Icon(
          call.type == CallType.video
              ? (AppPlatform.isIOS ? CupertinoIcons.video_camera : Icons.videocam_outlined)
              : (AppPlatform.isIOS ? CupertinoIcons.phone : Icons.call_outlined),
          color: AppColors.telegramBlue,
        ),
        onPressed: () {},
      ),
    );
  }

  String _formatDate(DateTime d) {
    final now = DateTime.now();
    if (d.year == now.year && d.month == now.month && d.day == now.day) {
      return DateFormat('HH:mm').format(d);
    }
    return DateFormat('MMM d').format(d);
  }
}

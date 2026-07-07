import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class AppAvatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final bool isOnline;
  final double size;

  const AppAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.isOnline = false,
    this.size = 48,
  });

  Color _avatarColor() {
    // Telegram-style avatar colors
    const colors = [
      Color(0xFFFF7043), // deep orange
      Color(0xFFEC407A), // pink
      Color(0xFFAB47BC), // purple
      Color(0xFF7E57C2), // deep purple
      Color(0xFF42A5F5), // blue
      Color(0xFF26C6DA), // cyan
      Color(0xFF26A69A), // teal
      Color(0xFF66BB6A), // green
      Color(0xFFD4E157), // lime
      Color(0xFFFFCA28), // amber
      Color(0xFFFFA726), // orange
      Color(0xFF8D6E63), // brown
    ];
    final hash = name.runes.fold<int>(0, (h, c) => h * 31 + c);
    return colors[hash.abs() % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _AvatarImage(
          name: name,
          imageUrl: imageUrl,
          size: size,
          color: _avatarColor(),
        ),
        if (isOnline)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * 0.28,
              height: size * 0.28,
              decoration: BoxDecoration(
                color: AppColors.online,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AvatarImage extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final double size;
  final Color color;

  const _AvatarImage({
    required this.name,
    required this.imageUrl,
    required this.size,
    required this.color,
  });

  String get _initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return ClipOval(
        child: CachedNetworkImage(
          imageUrl: imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          placeholder: (_, _) => _InitialsAvatar(
            initials: _initials,
            size: size,
            color: color,
          ),
          errorWidget: (_, _, _) => _InitialsAvatar(
            initials: _initials,
            size: size,
            color: color,
          ),
        ),
      );
    }

    return _InitialsAvatar(initials: _initials, size: size, color: color);
  }
}

class _InitialsAvatar extends StatelessWidget {
  final String initials;
  final double size;
  final Color color;

  const _InitialsAvatar({
    required this.initials,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: AppColors.white,
          fontSize: size * 0.38,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

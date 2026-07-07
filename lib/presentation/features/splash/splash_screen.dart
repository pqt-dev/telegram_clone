import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/widgets/app_loader.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';
import '../../router/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      context.go(AppRoutes.chats);
    } else {
      context.go(AppRoutes.phone);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.telegramBlue,
      body: Stack(
        children: [
          const Center(child: _AnimatedLogo()),
          const Positioned(
            bottom: 48,
            left: 0,
            right: 0,
            child: Column(
              children: [
                AppLoader(size: 24, color: AppColors.white, strokeWidth: 2),
                SizedBox(height: 12),
                Text(
                  'from Telegram FZ-LLC',
                  style: TextStyle(color: AppColors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedLogo extends StatefulWidget {
  const _AnimatedLogo();

  @override
  State<_AnimatedLogo> createState() => _AnimatedLogoState();
}

class _AnimatedLogoState extends State<_AnimatedLogo> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppDurations.slow)..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: _controller, curve: AppCurves.enter);
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween(begin: 0.9, end: 1.0).animate(curved),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _TelegramLogo(),
            SizedBox(height: 20),
            Text(
              'Telegram',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 28,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TelegramLogo extends StatelessWidget {
  const _TelegramLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      decoration: const BoxDecoration(
        color: AppColors.white,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.send_rounded,
        size: 52,
        color: AppColors.telegramBlue,
      ),
    );
  }
}

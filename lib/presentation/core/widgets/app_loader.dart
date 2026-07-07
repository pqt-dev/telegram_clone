import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:telegram_clone/presentation/core/platform/app_platform.dart';

/// Telegram's own spinner is a thin blue arc, not Material's thick default
/// indicator or the previous `SpinKitWanderingCubes` (wrong shape entirely).
class AppLoader extends StatelessWidget {
  const AppLoader({super.key, this.size = 24, this.color, this.strokeWidth = 2.5});

  final double size;
  final Color? color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final resolvedColor = color ?? Theme.of(context).colorScheme.primary;
    if (AppPlatform.isIOS) {
      return CupertinoActivityIndicator(color: resolvedColor, radius: size / 2);
    }
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(strokeWidth: strokeWidth, color: resolvedColor),
    );
  }
}

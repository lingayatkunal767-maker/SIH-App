import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sih_app/features/jago/views/jago_screen.dart';
import 'package:sih_app/core/services/push_notification_service.dart';

/// Global floating assistant button permanently visible across all app screens
class GlobalJagoFab extends StatefulWidget {
  final Widget? child;
  final GlobalKey<NavigatorState>? navigatorKey;

  static final ValueNotifier<bool> isVisible = ValueNotifier<bool>(false);

  /// Show JAGO floating button on app screens
  static void show() {
    if (!isVisible.value) {
      isVisible.value = true;
    }
  }

  /// Hide JAGO floating button on login/registration/splash screens
  static void hide() {
    if (isVisible.value) {
      isVisible.value = false;
    }
  }

  const GlobalJagoFab({
    super.key,
    this.child,
    this.navigatorKey,
  });

  @override
  State<GlobalJagoFab> createState() => _GlobalJagoFabState();
}

class _GlobalJagoFabState extends State<GlobalJagoFab>
    with SingleTickerProviderStateMixin {
  static const Color _primaryRed = Color(0xFF8C3848);
  static const Color _darkRed = Color(0xFF4A1821);
  static const double _pillWidth = 118.0;
  static const double _pillHeight = 46.0;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Offsets from right and bottom edges for foolproof on-screen positioning
  double _right = 16.0;
  double _bottom = 96.0;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _openJago(BuildContext context) {
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}

    final nav = widget.navigatorKey?.currentState ??
        PushNotificationService().navigatorKey?.currentState ??
        Navigator.maybeOf(context, rootNavigator: true);

    if (nav != null) {
      nav.push(
        MaterialPageRoute(
          builder: (_) => const JagoScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (widget.child != null) widget.child!,
        ValueListenableBuilder<bool>(
          valueListenable: GlobalJagoFab.isVisible,
          builder: (context, visible, _) {
            if (!visible) return const SizedBox.shrink();

            final mediaQuery = MediaQuery.maybeOf(context);
            final viewInsets = mediaQuery?.viewInsets;
            final isKeyboardOpen = (viewInsets?.bottom ?? 0) > 80;

            if (isKeyboardOpen) return const SizedBox.shrink();

            final screenSize = mediaQuery?.size ?? const Size(360, 640);
            final double minRight = 12.0;
            final double maxRight = (screenSize.width - _pillWidth - 12.0).clamp(minRight, 400.0);
            final double minBottom = (mediaQuery?.padding.bottom ?? 0) + 16.0;
            final double maxBottom = (screenSize.height - _pillHeight - (mediaQuery?.padding.top ?? 0) - 24.0).clamp(minBottom, 800.0);

            final clampedRight = _right.clamp(minRight, maxRight);
            final clampedBottom = _bottom.clamp(minBottom, maxBottom);

            return Positioned(
              right: clampedRight,
              bottom: clampedBottom,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _openJago(context),
                onPanStart: (_) {
                  setState(() => _isDragging = true);
                },
                onPanUpdate: (details) {
                  setState(() {
                    _right = (_right - details.delta.dx).clamp(minRight, maxRight);
                    _bottom = (_bottom - details.delta.dy).clamp(minBottom, maxBottom);
                  });
                },
                onPanEnd: (_) {
                  // Snap smoothly to left edge or right edge
                  final screenWidth = screenSize.width;
                  final snapRight = (_right < screenWidth / 2) ? minRight : maxRight;
                  setState(() {
                    _isDragging = false;
                    _right = snapRight;
                  });
                },
                child: Material(
                  color: Colors.transparent,
                  elevation: 0,
                  child: AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _isDragging ? 1.08 : _pulseAnimation.value,
                        child: child,
                      );
                    },
                    child: Container(
                      width: _pillWidth,
                      height: _pillHeight,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [_primaryRed, _darkRed],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: _darkRed.withValues(alpha: 0.5),
                            blurRadius: 14,
                            spreadRadius: 1,
                            offset: const Offset(0, 4),
                          ),
                          const BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.4),
                          width: 1.5,
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.mic,
                            color: Colors.white,
                            size: 20,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'JAGO',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

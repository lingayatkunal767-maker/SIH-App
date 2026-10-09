import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sih_app/features/jago/views/jago_screen.dart';
import 'package:sih_app/core/services/push_notification_service.dart';

/// Global floating assistant button visible across all app screens
class GlobalJagoFab extends StatefulWidget {
  final Widget? child;
  final GlobalKey<NavigatorState>? navigatorKey;

  static final ValueNotifier<bool> isVisible = ValueNotifier<bool>(true);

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
  static const double _pillWidth = 124.0;
  static const double _pillHeight = 48.0;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Draggable position coordinates
  double _x = -1;
  double _y = -1;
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
    final mediaQuery = MediaQuery.of(context);
    final size = mediaQuery.size;
    final viewInsets = mediaQuery.viewInsets;
    final padding = mediaQuery.padding;

    // Hide when keyboard is open so it doesn't block textfields
    final bool isKeyboardOpen = viewInsets.bottom > 80;

    final double minX = 16.0;
    final double maxX = size.width - _pillWidth - 16.0;
    final double minY = padding.top + 16.0;
    final double maxY = size.height - padding.bottom - _pillHeight - 24.0;

    // Initialize default position on bottom-right
    if (_x == -1 && _y == -1) {
      _x = maxX;
      _y = size.height - _pillHeight - 110.0;
    } else {
      // Keep clamped if screen rotates or resizes
      _x = _x.clamp(minX, maxX);
      _y = _y.clamp(minY, maxY);
    }

    return Stack(
      children: [
        if (widget.child != null) widget.child!,
        ValueListenableBuilder<bool>(
          valueListenable: GlobalJagoFab.isVisible,
          builder: (context, visible, _) {
            if (!visible || isKeyboardOpen) return const SizedBox.shrink();

            return AnimatedPositioned(
              duration: _isDragging ? Duration.zero : const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              left: _x,
              top: _y,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _openJago(context),
                onPanStart: (_) {
                  setState(() => _isDragging = true);
                },
                onPanUpdate: (details) {
                  setState(() {
                    _x = (_x + details.delta.dx).clamp(minX, maxX);
                    _y = (_y + details.delta.dy).clamp(minY, maxY);
                  });
                },
                onPanEnd: (_) {
                  // Snap smoothly to closest edge (left or right dock)
                  final snapTargetX = (_x < size.width / 2) ? minX : maxX;
                  setState(() {
                    _isDragging = false;
                    _x = snapTargetX;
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
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [_primaryRed, _darkRed],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: _darkRed.withValues(alpha: 0.45),
                            blurRadius: 14,
                            spreadRadius: 1,
                            offset: const Offset(0, 5),
                          ),
                          const BoxShadow(
                            color: Color(0x26000000),
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.35),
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
                          SizedBox(width: 8),
                          Text(
                            'JAGO',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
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

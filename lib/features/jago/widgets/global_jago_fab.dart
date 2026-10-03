import 'package:flutter/material.dart';
import 'package:sih_app/features/jago/views/jago_screen.dart';

/// Global floating assistant button visible across app screens
class GlobalJagoFab extends StatefulWidget {
  final Widget? child;

  static final ValueNotifier<bool> isVisible = ValueNotifier<bool>(true);

  const GlobalJagoFab({super.key, this.child});

  @override
  State<GlobalJagoFab> createState() => _GlobalJagoFabState();
}

class _GlobalJagoFabState extends State<GlobalJagoFab>
    with SingleTickerProviderStateMixin {
  static const Color _brown = Color(0xFF5D3F2E);
  static const Color _darkBrown = Color(0xFF3E2723);

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Draggable position
  double _bottom = 90.0;
  double _right = 16.0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _openJago(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => const JagoScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (widget.child != null) widget.child!,
        ValueListenableBuilder<bool>(
          valueListenable: GlobalJagoFab.isVisible,
          builder: (context, visible, _) {
            if (!visible) return const SizedBox.shrink();

            return Positioned(
              bottom: _bottom,
              right: _right,
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    _bottom = (_bottom - details.delta.dy).clamp(70.0, MediaQuery.of(context).size.height - 120.0);
                    _right = (_right - details.delta.dx).clamp(10.0, MediaQuery.of(context).size.width - 80.0);
                  });
                },
                child: Material(
                  color: Colors.transparent,
                  elevation: 0,
                  child: AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _pulseAnimation.value,
                        child: child,
                      );
                    },
                    child: InkWell(
                      onTap: () => _openJago(context),
                      borderRadius: BorderRadius.circular(30),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [_brown, _darkBrown],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: _brown.withValues(alpha: 0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.smart_toy_outlined,
                              color: Colors.white,
                              size: 20,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'JAGO',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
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
              ),
            );
          },
        ),
      ],
    );
  }
}

/// JAGO Floating Action Button designed specifically for the Home Page
class JagoHomeFab extends StatefulWidget {
  const JagoHomeFab({super.key});

  @override
  State<JagoHomeFab> createState() => _JagoHomeFabState();
}

class _JagoHomeFabState extends State<JagoHomeFab>
    with SingleTickerProviderStateMixin {
  static const Color _brown = Color(0xFF5D3F2E);
  static const Color _darkBrown = Color(0xFF3E2723);

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.07).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _openJago(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const JagoScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) => Transform.scale(
        scale: _pulseAnimation.value,
        child: child,
      ),
      child: Material(
        color: Colors.transparent,
        elevation: 0,
        child: InkWell(
          onTap: () => _openJago(context),
          borderRadius: BorderRadius.circular(30),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_brown, _darkBrown],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: _brown.withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.smart_toy_outlined,
                  color: Colors.white,
                  size: 20,
                ),
                SizedBox(width: 8),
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
    );
  }
}


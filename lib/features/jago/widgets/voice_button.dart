import 'package:flutter/material.dart';

class JagoVoiceButton extends StatefulWidget {
  final bool isListening;
  final VoidCallback onTap;

  const JagoVoiceButton({
    super.key,
    required this.isListening,
    required this.onTap,
  });

  @override
  State<JagoVoiceButton> createState() => _JagoVoiceButtonState();
}

class _JagoVoiceButtonState extends State<JagoVoiceButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  static const Color _brown = Color(0xFF4B2127);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _scaleAnimation =
        Tween<double>(begin: 1.0, end: 1.25).animate(_animController);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isListening) {
      return AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: IconButton(
          icon: const Icon(Icons.mic, color: Colors.redAccent, size: 24),
          onPressed: widget.onTap,
          tooltip: 'Listening...',
        ),
      );
    }

    return IconButton(
      icon: const Icon(Icons.mic_none, color: _brown, size: 22),
      onPressed: widget.onTap,
      tooltip: 'Voice Input',
    );
  }
}

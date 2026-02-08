import 'package:flutter/material.dart';

/// Overlay widget for displaying attribute hints (Hint Type 2).
///
/// Shows a text description of a shared/distinct property at the
/// bottom of the screen with a smooth appear/disappear animation.
class HintOverlay extends StatelessWidget {
  /// The hint text to display (e.g., "All cards have the same color").
  final String? hintText;

  /// Whether any hint is currently active.
  final bool isVisible;

  const HintOverlay({
    super.key,
    this.hintText,
    this.isVisible = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: isVisible && hintText != null ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xDD1A1A2E),
              Color(0xDD16213E),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF00BFFF).withValues(alpha: 0.4),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00BFFF).withValues(alpha: 0.2),
              blurRadius: 12,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.lightbulb_outline_rounded,
              color: Color(0xFFFFD700),
              size: 22,
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                hintText ?? '',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

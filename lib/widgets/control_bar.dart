import 'package:flutter/material.dart';

/// Bottom control bar with buttons for Solve, Hint 1, and Hint 2.
///
/// Uses a frosted glass aesthetic to stay non-blocking over the camera feed.
class ControlBar extends StatelessWidget {
  /// Whether Solve mode is currently active.
  final bool isSolveActive;

  /// Whether Hint Type 1 is currently showing.
  final bool isHint1Active;

  /// Whether Hint Type 2 is currently showing.
  final bool isHint2Active;

  /// Callback when Solve toggle is pressed.
  final VoidCallback onSolveToggle;

  /// Callback when Hint 1 ("The Single") is pressed.
  final VoidCallback onHint1;

  /// Callback when Hint 2 ("The Attribute") is pressed.
  final VoidCallback onHint2;

  /// Whether any sets are available (to enable/disable buttons).
  final bool hasSets;

  const ControlBar({
    super.key,
    required this.isSolveActive,
    required this.isHint1Active,
    required this.isHint2Active,
    required this.onSolveToggle,
    required this.onHint1,
    required this.onHint2,
    this.hasSets = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Solve Toggle
          _ControlButton(
            icon: Icons.auto_fix_high_rounded,
            label: 'Solve',
            isActive: isSolveActive,
            activeColor: const Color(0xFFFF6B6B),
            onPressed: hasSets ? onSolveToggle : null,
          ),
          // Divider
          Container(
            width: 1,
            height: 36,
            color: Colors.white.withValues(alpha: 0.15),
          ),
          // Hint 1 - "The Single"
          _ControlButton(
            icon: Icons.touch_app_rounded,
            label: 'Hint: Card',
            isActive: isHint1Active,
            activeColor: const Color(0xFFFFD700),
            onPressed: hasSets ? onHint1 : null,
          ),
          // Divider
          Container(
            width: 1,
            height: 36,
            color: Colors.white.withValues(alpha: 0.15),
          ),
          // Hint 2 - "The Attribute"
          _ControlButton(
            icon: Icons.lightbulb_outline_rounded,
            label: 'Hint: Clue',
            isActive: isHint2Active,
            activeColor: const Color(0xFF00BFFF),
            onPressed: hasSets ? onHint2 : null,
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final Color activeColor;
  final VoidCallback? onPressed;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.activeColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final color = isActive
        ? activeColor
        : enabled
            ? Colors.white.withValues(alpha: 0.8)
            : Colors.white.withValues(alpha: 0.3);

    return GestureDetector(
      onTap: onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? activeColor.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

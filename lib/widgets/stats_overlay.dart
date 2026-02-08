import 'package:flutter/material.dart';

/// Overlay widget showing real-time stats like Set count and FPS.
///
/// Positioned at the top of the camera preview with a semi-transparent
/// background for readability without blocking the camera feed.
class StatsOverlay extends StatelessWidget {
  /// Number of valid Sets found in the current frame.
  final int setCount;

  /// Number of cards detected in the current frame.
  final int cardCount;

  /// Processing time for the last frame in milliseconds.
  final int processingTimeMs;

  /// Whether Solve mode is active.
  final bool isSolveMode;

  const StatsOverlay({
    super.key,
    required this.setCount,
    required this.cardCount,
    this.processingTimeMs = 0,
    this.isSolveMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: setCount > 0
              ? const Color(0xFF4ECDC4).withValues(alpha: 0.6)
              : Colors.white.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Set count badge
          _buildStatBadge(
            icon: Icons.style_rounded,
            value: '$setCount',
            label: setCount == 1 ? 'Set Found' : 'Sets Found',
            color: setCount > 0
                ? const Color(0xFF4ECDC4)
                : Colors.white.withValues(alpha: 0.5),
          ),
          const SizedBox(width: 16),
          // Card count
          _buildStatBadge(
            icon: Icons.credit_card_rounded,
            value: '$cardCount',
            label: 'Cards',
            color: Colors.white.withValues(alpha: 0.7),
          ),
          if (processingTimeMs > 0) ...[
            const SizedBox(width: 16),
            _buildStatBadge(
              icon: Icons.speed_rounded,
              value: '${processingTimeMs}ms',
              label: 'Latency',
              color: processingTimeMs < 100
                  ? const Color(0xFF4ECDC4)
                  : const Color(0xFFFF6B6B),
            ),
          ],
          if (isSolveMode) ...[
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B6B).withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'SOLVE',
                style: TextStyle(
                  color: Color(0xFFFF6B6B),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatBadge({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 6),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: color.withValues(alpha: 0.7),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../models/models.dart';
import 'card_overlay_painter.dart';

/// Widget that draws an animated overlay on top of the camera preview,
/// showing bounding boxes around detected cards.
///
/// Handles animation for pulsing hint highlights.
class CardOverlayWidget extends StatefulWidget {
  /// All detected cards from the current frame.
  final List<SetCard> detectedCards;

  /// Cards to highlight in Solve mode (all cards belonging to valid Sets).
  final Set<SetCard> highlightedCards;

  /// Single card to highlight for Hint Type 1.
  final SetCard? singleHintCard;

  /// Cards to highlight for Hint Type 2.
  final Set<SetCard> attributeHintCards;

  const CardOverlayWidget({
    super.key,
    required this.detectedCards,
    this.highlightedCards = const {},
    this.singleHintCard,
    this.attributeHintCards = const {},
  });

  @override
  State<CardOverlayWidget> createState() => _CardOverlayWidgetState();
}

class _CardOverlayWidgetState extends State<CardOverlayWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: CardOverlayPainter(
            detectedCards: widget.detectedCards,
            highlightedCards: widget.highlightedCards,
            singleHintCard: widget.singleHintCard,
            attributeHintCards: widget.attributeHintCards,
            animationValue: _pulseAnimation.value,
          ),
        );
      },
    );
  }
}

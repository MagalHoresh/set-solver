import 'package:flutter/material.dart';
import '../models/models.dart';

/// The display mode for a detected card's bounding box.
enum CardHighlightMode {
  /// Default detection outline (white/light gray).
  detected,

  /// Card belongs to a valid Set being shown in Solve mode (colored).
  solveHighlight,

  /// Card is the single hint card (Hint Type 1 - "The Single").
  singleHint,

  /// Card belongs to a Set being described by an attribute hint (Hint Type 2).
  attributeHint,
}

/// Custom painter that draws bounding boxes around detected cards
/// in the camera preview.
///
/// Supports multiple highlight modes:
/// - White outline for all detected cards
/// - Colored outlines for cards in valid Sets (Solve mode)
/// - Pulsing highlight for hint cards
class CardOverlayPainter extends CustomPainter {
  /// All detected cards to draw bounding boxes around.
  final List<SetCard> detectedCards;

  /// Cards to highlight as part of valid Sets (Solve mode).
  final Set<SetCard> highlightedCards;

  /// The single card to highlight for Hint Type 1.
  final SetCard? singleHintCard;

  /// Cards to highlight for Hint Type 2.
  final Set<SetCard> attributeHintCards;

  /// Animation value for pulsing effects (0.0 - 1.0).
  final double animationValue;

  /// Colors to cycle through for different Sets.
  static const List<Color> _setColors = [
    Color(0xFFFF6B6B), // Coral Red
    Color(0xFF4ECDC4), // Teal
    Color(0xFFFFE66D), // Yellow
    Color(0xFFA8E6CF), // Mint
    Color(0xFFFF8B94), // Pink
    Color(0xFF88D8B0), // Sea Green
  ];

  CardOverlayPainter({
    required this.detectedCards,
    this.highlightedCards = const {},
    this.singleHintCard,
    this.attributeHintCards = const {},
    this.animationValue = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw bounding boxes for all detected cards
    for (final card in detectedCards) {
      final mode = _getHighlightMode(card);
      _drawBoundingBox(canvas, size, card, mode);
    }
  }

  /// Determine the highlight mode for a specific card.
  CardHighlightMode _getHighlightMode(SetCard card) {
    if (singleHintCard != null && card == singleHintCard) {
      return CardHighlightMode.singleHint;
    }
    if (attributeHintCards.contains(card)) {
      return CardHighlightMode.attributeHint;
    }
    if (highlightedCards.contains(card)) {
      return CardHighlightMode.solveHighlight;
    }
    return CardHighlightMode.detected;
  }

  /// Draw a single bounding box around a detected card.
  void _drawBoundingBox(
    Canvas canvas,
    Size size,
    SetCard card,
    CardHighlightMode mode,
  ) {
    // Convert normalized coordinates to screen coordinates
    final rect = Rect.fromLTRB(
      card.boundingBox.left * size.width,
      card.boundingBox.top * size.height,
      card.boundingBox.right * size.width,
      card.boundingBox.bottom * size.height,
    );

    final Paint paint;
    final Paint? fillPaint;

    switch (mode) {
      case CardHighlightMode.detected:
        paint = Paint()
          ..color = Colors.white.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0;
        fillPaint = null;

      case CardHighlightMode.solveHighlight:
        final colorIndex =
            detectedCards.indexOf(card) % _setColors.length;
        paint = Paint()
          ..color = _setColors[colorIndex]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5;
        fillPaint = Paint()
          ..color = _setColors[colorIndex].withValues(alpha: 0.15);

      case CardHighlightMode.singleHint:
        final pulseOpacity = 0.5 + 0.5 * animationValue;
        paint = Paint()
          ..color = const Color(0xFFFFD700).withValues(alpha: pulseOpacity) // Gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.0;
        fillPaint = Paint()
          ..color = const Color(0xFFFFD700).withValues(alpha: 0.2 * pulseOpacity);

      case CardHighlightMode.attributeHint:
        paint = Paint()
          ..color = const Color(0xFF00BFFF).withValues(alpha: 0.9) // Deep Sky Blue
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5;
        fillPaint = Paint()
          ..color = const Color(0xFF00BFFF).withValues(alpha: 0.12);
    }

    // Draw rounded rectangle for a polished look
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(8.0));

    if (fillPaint != null) {
      canvas.drawRRect(rrect, fillPaint);
    }
    canvas.drawRRect(rrect, paint);

    // Draw corner markers for detected cards
    if (mode == CardHighlightMode.detected) {
      _drawCornerMarkers(canvas, rect, paint.color);
    }
  }

  /// Draw small corner brackets for a more technical/scanner feel.
  void _drawCornerMarkers(Canvas canvas, Rect rect, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    const markerLen = 12.0;

    // Top-left
    canvas.drawLine(
      rect.topLeft,
      rect.topLeft + const Offset(markerLen, 0),
      paint,
    );
    canvas.drawLine(
      rect.topLeft,
      rect.topLeft + const Offset(0, markerLen),
      paint,
    );

    // Top-right
    canvas.drawLine(
      rect.topRight,
      rect.topRight + const Offset(-markerLen, 0),
      paint,
    );
    canvas.drawLine(
      rect.topRight,
      rect.topRight + const Offset(0, markerLen),
      paint,
    );

    // Bottom-left
    canvas.drawLine(
      rect.bottomLeft,
      rect.bottomLeft + const Offset(markerLen, 0),
      paint,
    );
    canvas.drawLine(
      rect.bottomLeft,
      rect.bottomLeft + const Offset(0, -markerLen),
      paint,
    );

    // Bottom-right
    canvas.drawLine(
      rect.bottomRight,
      rect.bottomRight + const Offset(-markerLen, 0),
      paint,
    );
    canvas.drawLine(
      rect.bottomRight,
      rect.bottomRight + const Offset(0, -markerLen),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CardOverlayPainter oldDelegate) {
    return detectedCards != oldDelegate.detectedCards ||
        highlightedCards != oldDelegate.highlightedCards ||
        singleHintCard != oldDelegate.singleHintCard ||
        attributeHintCards != oldDelegate.attributeHintCards ||
        animationValue != oldDelegate.animationValue;
  }
}

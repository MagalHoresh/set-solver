import 'set_card.dart';
import 'card_set.dart';

/// Encapsulates the full result of a frame detection + set analysis cycle.
class DetectionResult {
  /// All cards detected in the current frame.
  final List<SetCard> detectedCards;

  /// All valid sets found among the detected cards.
  final List<CardSet> foundSets;

  /// Timestamp of when this detection was performed.
  final DateTime timestamp;

  /// Processing time in milliseconds.
  final int processingTimeMs;

  const DetectionResult({
    required this.detectedCards,
    required this.foundSets,
    required this.timestamp,
    this.processingTimeMs = 0,
  });

  /// Empty result with no detections.
  factory DetectionResult.empty() => DetectionResult(
        detectedCards: const [],
        foundSets: const [],
        timestamp: DateTime.now(),
      );

  /// Number of valid sets found.
  int get setCount => foundSets.length;

  /// Whether any sets were found.
  bool get hasSets => foundSets.isNotEmpty;

  /// All unique cards that belong to at least one valid set.
  Set<SetCard> get cardsInSets {
    final result = <SetCard>{};
    for (final cardSet in foundSets) {
      result.addAll(cardSet.cards);
    }
    return result;
  }
}

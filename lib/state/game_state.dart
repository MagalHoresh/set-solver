import 'package:flutter/foundation.dart';
import '../models/models.dart';

/// The interaction mode for the UI.
enum InteractionMode {
  /// Normal mode: just show detected cards and set count.
  normal,

  /// Solve mode: highlight all cards belonging to valid sets.
  solve,

  /// Hint Type 1: highlight a single card from a valid set.
  hintSingle,

  /// Hint Type 2: show an attribute hint text.
  hintAttribute,
}

/// Immutable state for the game/detection screen.
@immutable
class GameState {
  /// Current detection result from the latest processed frame.
  final DetectionResult detectionResult;

  /// Current interaction mode.
  final InteractionMode mode;

  /// The single card highlighted for Hint Type 1.
  final SetCard? singleHintCard;

  /// Cards highlighted for Hint Type 2.
  final Set<SetCard> attributeHintCards;

  /// Text for Hint Type 2.
  final String? attributeHintText;

  /// Whether the camera is initialized and streaming.
  final bool isCameraReady;

  /// Error message, if any.
  final String? errorMessage;

  const GameState({
    required this.detectionResult,
    this.mode = InteractionMode.normal,
    this.singleHintCard,
    this.attributeHintCards = const {},
    this.attributeHintText,
    this.isCameraReady = false,
    this.errorMessage,
  });

  /// Initial/empty state.
  factory GameState.initial() => GameState(
        detectionResult: DetectionResult.empty(),
      );

  /// Number of sets found.
  int get setCount => detectionResult.setCount;

  /// Whether any sets are available.
  bool get hasSets => detectionResult.hasSets;

  /// All cards in valid sets (for solve mode highlighting).
  Set<SetCard> get cardsInSets => detectionResult.cardsInSets;

  /// Whether solve mode is active.
  bool get isSolveMode => mode == InteractionMode.solve;

  /// Whether hint 1 is active.
  bool get isHint1Active => mode == InteractionMode.hintSingle;

  /// Whether hint 2 is active.
  bool get isHint2Active => mode == InteractionMode.hintAttribute;

  /// Create a copy with updated fields.
  GameState copyWith({
    DetectionResult? detectionResult,
    InteractionMode? mode,
    SetCard? singleHintCard,
    Set<SetCard>? attributeHintCards,
    String? attributeHintText,
    bool? isCameraReady,
    String? errorMessage,
    bool clearHints = false,
  }) {
    return GameState(
      detectionResult: detectionResult ?? this.detectionResult,
      mode: mode ?? this.mode,
      singleHintCard:
          clearHints ? null : (singleHintCard ?? this.singleHintCard),
      attributeHintCards:
          clearHints ? const {} : (attributeHintCards ?? this.attributeHintCards),
      attributeHintText:
          clearHints ? null : (attributeHintText ?? this.attributeHintText),
      isCameraReady: isCameraReady ?? this.isCameraReady,
      errorMessage: errorMessage,
    );
  }

  @override
  String toString() =>
      'GameState(mode=$mode, cards=${detectionResult.detectedCards.length}, '
      'sets=$setCount, cameraReady=$isCameraReady)';
}

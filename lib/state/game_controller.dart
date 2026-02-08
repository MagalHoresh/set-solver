import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../logic/logic.dart';
import '../services/services.dart';
import 'game_state.dart';

/// Controller that manages the game state and coordinates between
/// camera service, detection service, and UI.
///
/// Uses a [ValueNotifier] pattern for lightweight reactive state
/// management without heavy dependencies.
class GameController extends ChangeNotifier {
  final CameraService _cameraService = CameraService();
  final CardDetectionService _detectionService = CardDetectionService();
  final HintGenerator _hintGenerator = HintGenerator();

  StreamSubscription<CameraImage>? _frameSubscription;

  GameState _state = GameState.initial();

  /// Current game state (read-only).
  GameState get state => _state;

  /// The camera controller for the preview widget.
  CameraController? get cameraController => _cameraService.controller;

  /// Initialize the camera and start processing frames.
  Future<void> initialize() async {
    try {
      await _cameraService.initialize();
      _state = _state.copyWith(isCameraReady: true);
      notifyListeners();

      // Start streaming and processing frames
      await _cameraService.startImageStream();
      _frameSubscription = _cameraService.frameStream.listen(_onFrame);
    } catch (e) {
      _state = _state.copyWith(
        errorMessage: 'Camera initialization failed: $e',
      );
      notifyListeners();
    }
  }

  /// Process a single camera frame.
  Future<void> _onFrame(CameraImage frame) async {
    final result = await _detectionService.processFrame(frame);
    if (result == null) return; // Frame was skipped (throttled)

    _state = _state.copyWith(detectionResult: result);

    // If in hint/solve mode and sets changed, update hints
    if (_state.mode != InteractionMode.normal && result.hasSets) {
      _refreshHints();
    } else if (!result.hasSets) {
      // Clear hints if no sets are found
      _state = _state.copyWith(
        mode: InteractionMode.normal,
        clearHints: true,
      );
    }

    notifyListeners();
  }

  /// Toggle Solve mode: highlight all cards in valid Sets.
  void toggleSolveMode() {
    if (_state.mode == InteractionMode.solve) {
      _state = _state.copyWith(
        mode: InteractionMode.normal,
        clearHints: true,
      );
    } else {
      _state = _state.copyWith(
        mode: InteractionMode.solve,
        clearHints: true,
      );
    }
    notifyListeners();
  }

  /// Activate Hint Type 1: "The Single" — highlight one random card.
  void showHint1() {
    if (!_state.hasSets) return;

    final hintCard = _hintGenerator.generateSingleHint(
      _state.detectionResult.foundSets,
    );

    _state = _state.copyWith(
      mode: InteractionMode.hintSingle,
      singleHintCard: hintCard,
      attributeHintCards: const {},
      attributeHintText: null,
    );
    notifyListeners();
  }

  /// Activate Hint Type 2: "The Attribute" — show a text clue.
  void showHint2() {
    if (!_state.hasSets) return;

    final hintData = _hintGenerator.generateAttributeHintWithSet(
      _state.detectionResult.foundSets,
    );

    if (hintData != null) {
      _state = _state.copyWith(
        mode: InteractionMode.hintAttribute,
        attributeHintCards: hintData.set.cards.toSet(),
        attributeHintText: hintData.hint,
        singleHintCard: null,
      );
    }
    notifyListeners();
  }

  /// Clear all hints and return to normal mode.
  void clearHints() {
    _state = _state.copyWith(
      mode: InteractionMode.normal,
      clearHints: true,
    );
    notifyListeners();
  }

  /// Refresh hints when detection results update.
  void _refreshHints() {
    switch (_state.mode) {
      case InteractionMode.hintSingle:
        // Keep the same hint card if it's still detected
        if (_state.singleHintCard != null &&
            _state.detectionResult.detectedCards.contains(
              _state.singleHintCard,
            )) {
          return; // Hint is still valid
        }
        showHint1(); // Generate new hint
      case InteractionMode.hintAttribute:
        // Attribute hints stay as text, no need to refresh
        break;
      case InteractionMode.solve:
      case InteractionMode.normal:
        break;
    }
  }

  @override
  void dispose() {
    _frameSubscription?.cancel();
    _cameraService.dispose();
    super.dispose();
  }
}

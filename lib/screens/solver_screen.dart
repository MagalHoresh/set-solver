import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../state/state.dart';
import '../widgets/widgets.dart';

/// Main screen of the Set Solver app.
///
/// Displays:
/// - Full-screen camera preview as background
/// - Card detection overlay with bounding boxes
/// - Stats overlay (set count, card count, latency)
/// - Hint text overlay (when Hint Type 2 is active)
/// - Bottom control bar (Solve, Hint 1, Hint 2)
class SolverScreen extends StatefulWidget {
  const SolverScreen({super.key});

  @override
  State<SolverScreen> createState() => _SolverScreenState();
}

class _SolverScreenState extends State<SolverScreen> {
  late GameController _controller;

  @override
  void initState() {
    super.initState();
    _controller = GameController();
    _controller.addListener(_onStateChange);
    _controller.initialize();
  }

  void _onStateChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChange);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = _controller.state;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Layer 1: Camera Preview (full-screen background)
          _buildCameraPreview(state),

          // Layer 2: Card Detection Overlay (bounding boxes)
          if (state.isCameraReady)
            CardOverlayWidget(
              detectedCards: state.detectionResult.detectedCards,
              highlightedCards:
                  state.isSolveMode ? state.cardsInSets : const {},
              singleHintCard:
                  state.isHint1Active ? state.singleHintCard : null,
              attributeHintCards:
                  state.isHint2Active ? state.attributeHintCards : const {},
            ),

          // Layer 3: Stats Overlay (top)
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 0,
            right: 0,
            child: Center(
              child: StatsOverlay(
                setCount: state.setCount,
                cardCount: state.detectionResult.detectedCards.length,
                processingTimeMs:
                    state.detectionResult.processingTimeMs,
                isSolveMode: state.isSolveMode,
              ),
            ),
          ),

          // Layer 4: Hint Text Overlay (bottom area, above controls)
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Center(
              child: HintOverlay(
                hintText: state.attributeHintText,
                isVisible: state.isHint2Active,
              ),
            ),
          ),

          // Layer 5: Control Bar (bottom)
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 8,
            left: 0,
            right: 0,
            child: ControlBar(
              isSolveActive: state.isSolveMode,
              isHint1Active: state.isHint1Active,
              isHint2Active: state.isHint2Active,
              onSolveToggle: _controller.toggleSolveMode,
              onHint1: _controller.showHint1,
              onHint2: _controller.showHint2,
              hasSets: state.hasSets,
            ),
          ),

          // Error display
          if (state.errorMessage != null) _buildErrorOverlay(state.errorMessage!),
        ],
      ),
    );
  }

  /// Build the camera preview widget.
  Widget _buildCameraPreview(GameState state) {
    if (!state.isCameraReady || _controller.cameraController == null) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFF4ECDC4)),
            SizedBox(height: 16),
            Text(
              'Initializing Camera...',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
      );
    }

    final camera = _controller.cameraController!;

    // Maintain camera aspect ratio while filling the screen
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: camera.value.previewSize?.height ?? 1,
          height: camera.value.previewSize?.width ?? 1,
          child: CameraPreview(camera),
        ),
      ),
    );
  }

  /// Build an error overlay.
  Widget _buildErrorOverlay(String message) {
    return Positioned.fill(
      child: Container(
        color: Colors.black87,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Color(0xFFFF6B6B),
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    _controller.dispose();
                    _controller = GameController();
                    _controller.addListener(_onStateChange);
                    _controller.initialize();
                  },
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4ECDC4),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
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

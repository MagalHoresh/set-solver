import 'dart:async';
import 'dart:ui' show Size;
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

/// Service that manages the device camera and provides real-time frame streams.
///
/// Wraps the `camera` plugin and handles initialization, lifecycle,
/// and image streaming for card detection.
class CameraService {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _isInitialized = false;
  bool _isStreaming = false;

  /// Stream controller for camera frames.
  final _frameController = StreamController<CameraImage>.broadcast();

  /// Whether the camera has been initialized successfully.
  bool get isInitialized => _isInitialized;

  /// Whether the camera is currently streaming frames.
  bool get isStreaming => _isStreaming;

  /// The current camera controller (for preview widget).
  CameraController? get controller => _controller;

  /// Stream of camera frames for processing.
  Stream<CameraImage> get frameStream => _frameController.stream;

  /// Initialize the camera service.
  /// Selects the back camera and configures for real-time streaming.
  Future<void> initialize({
    ResolutionPreset resolution = ResolutionPreset.medium,
  }) async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        throw CameraException('noCameras', 'No cameras available on device');
      }

      // Prefer the back camera for card scanning.
      final backCamera = _cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras.first,
      );

      _controller = CameraController(
        backCamera,
        resolution,
        enableAudio: false, // No audio needed for card detection.
        imageFormatGroup: defaultTargetPlatform == TargetPlatform.iOS
            ? ImageFormatGroup.bgra8888
            : ImageFormatGroup.yuv420,
      );

      await _controller!.initialize();
      _isInitialized = true;
    } catch (e) {
      debugPrint('CameraService initialization error: $e');
      rethrow;
    }
  }

  /// Start streaming camera frames for real-time processing.
  ///
  /// The [onFrame] callback is invoked for each frame. To keep the
  /// camera feed fluid, ensure processing is fast or throttled.
  Future<void> startImageStream() async {
    if (!_isInitialized || _controller == null) {
      throw StateError('Camera not initialized. Call initialize() first.');
    }
    if (_isStreaming) return;

    await _controller!.startImageStream((CameraImage image) {
      if (!_frameController.isClosed) {
        _frameController.add(image);
      }
    });
    _isStreaming = true;
  }

  /// Stop the image stream.
  Future<void> stopImageStream() async {
    if (!_isStreaming || _controller == null) return;
    await _controller!.stopImageStream();
    _isStreaming = false;
  }

  /// Dispose of camera resources.
  Future<void> dispose() async {
    await stopImageStream();
    await _controller?.dispose();
    await _frameController.close();
    _controller = null;
    _isInitialized = false;
  }

  /// Get the camera sensor orientation for coordinate transformations.
  int get sensorOrientation =>
      _controller?.description.sensorOrientation ?? 0;

  /// Get the preview size for coordinate mapping.
  Size? get previewSize {
    if (_controller == null || !_controller!.value.isInitialized) return null;
    return _controller!.value.previewSize;
  }
}

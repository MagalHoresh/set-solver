import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import '../models/models.dart';
import '../logic/set_validator.dart';

/// Service responsible for detecting Set cards from camera frames.
///
/// Implements a pipeline:
/// 1. Image preprocessing (grayscale, Gaussian blur)
/// 2. Contour/card detection (find rectangular regions)
/// 3. Card classification (identify attributes)
/// 4. Set validation (find valid sets)
///
/// Currently uses image processing heuristics. Swap in a TFLite model
/// for production-quality detection by overriding [classifyCard].
class CardDetectionService {
  final SetValidator _validator = const SetValidator();
  bool _isProcessing = false;
  int _frameSkipCount = 0;

  /// How many frames to skip between processing (throttle).
  /// Process every Nth frame to keep the UI fluid.
  static const int _frameSkipInterval = 5;

  /// Whether the service is currently processing a frame.
  bool get isProcessing => _isProcessing;

  /// Process a camera frame and return detection results.
  ///
  /// Throttles processing to every [_frameSkipInterval] frames
  /// to keep the camera feed fluid (non-blocking UX).
  Future<DetectionResult?> processFrame(CameraImage frame) async {
    // Throttle: skip frames to maintain UI fluidity
    _frameSkipCount++;
    if (_frameSkipCount % _frameSkipInterval != 0) return null;
    if (_isProcessing) return null;

    _isProcessing = true;
    final stopwatch = Stopwatch()..start();

    try {
      // Step 1: Convert camera frame to processable image
      final image = await _convertCameraImage(frame);
      if (image == null) return DetectionResult.empty();

      // Step 2: Preprocess - Grayscale + Gaussian Blur
      final preprocessed = _preprocessImage(image);

      // Step 3: Detect card regions (contours)
      final cardRegions = _detectCardRegions(preprocessed, image);

      // Step 4: Classify each detected card
      final detectedCards = _classifyCards(cardRegions, image);

      // Step 5: Find all valid sets
      final validSets = _validator.findAllSets(detectedCards);

      stopwatch.stop();
      return DetectionResult(
        detectedCards: detectedCards,
        foundSets: validSets,
        timestamp: DateTime.now(),
        processingTimeMs: stopwatch.elapsedMilliseconds,
      );
    } catch (e) {
      debugPrint('CardDetection error: $e');
      return DetectionResult.empty();
    } finally {
      _isProcessing = false;
    }
  }

  /// Convert a [CameraImage] to the `image` package format for processing.
  Future<img.Image?> _convertCameraImage(CameraImage cameraImage) async {
    try {
      if (cameraImage.format.group == ImageFormatGroup.yuv420) {
        return _convertYUV420(cameraImage);
      } else if (cameraImage.format.group == ImageFormatGroup.bgra8888) {
        return _convertBGRA8888(cameraImage);
      }
      return null;
    } catch (e) {
      debugPrint('Image conversion error: $e');
      return null;
    }
  }

  /// Convert YUV420 (Android) to RGB image.
  img.Image _convertYUV420(CameraImage image) {
    final width = image.width;
    final height = image.height;
    final result = img.Image(width: width, height: height);

    final yPlane = image.planes[0].bytes;
    final uPlane = image.planes[1].bytes;
    final vPlane = image.planes[2].bytes;

    final yRowStride = image.planes[0].bytesPerRow;
    final uvRowStride = image.planes[1].bytesPerRow;
    final uvPixelStride = image.planes[1].bytesPerPixel ?? 1;

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final yIndex = y * yRowStride + x;
        final uvIndex = (y ~/ 2) * uvRowStride + (x ~/ 2) * uvPixelStride;

        final yVal = yPlane[yIndex];
        final uVal = uPlane[uvIndex];
        final vVal = vPlane[uvIndex];

        // YUV to RGB conversion
        int r = (yVal + 1.370705 * (vVal - 128)).round().clamp(0, 255);
        int g = (yVal - 0.337633 * (uVal - 128) - 0.698001 * (vVal - 128))
            .round()
            .clamp(0, 255);
        int b = (yVal + 1.732446 * (uVal - 128)).round().clamp(0, 255);

        result.setPixelRgba(x, y, r, g, b, 255);
      }
    }
    return result;
  }

  /// Convert BGRA8888 (iOS) to RGB image.
  img.Image _convertBGRA8888(CameraImage image) {
    final bytes = image.planes[0].bytes;
    final width = image.width;
    final height = image.height;
    final result = img.Image(width: width, height: height);

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final idx = (y * image.planes[0].bytesPerRow) + (x * 4);
        if (idx + 3 < bytes.length) {
          final b = bytes[idx];
          final g = bytes[idx + 1];
          final r = bytes[idx + 2];
          result.setPixelRgba(x, y, r, g, b, 255);
        }
      }
    }
    return result;
  }

  /// Preprocessing pipeline: Grayscale → Gaussian Blur.
  ///
  /// This reduces noise and lighting/glare issues on card surfaces,
  /// improving contour detection accuracy significantly.
  img.Image _preprocessImage(img.Image source) {
    // Convert to grayscale to eliminate color noise
    final grayscale = img.grayscale(source);

    // Apply Gaussian blur to reduce glare and smooth edges
    // Radius of 2 balances noise reduction with detail preservation
    final blurred = img.gaussianBlur(grayscale, radius: 2);

    return blurred;
  }

  /// Detect rectangular card regions in the preprocessed image.
  ///
  /// Uses edge detection and contour finding to locate card boundaries.
  /// Returns normalized bounding boxes (0.0 to 1.0).
  List<Rect> _detectCardRegions(img.Image preprocessed, img.Image original) {
    final width = original.width.toDouble();
    final height = original.height.toDouble();

    // Apply Sobel edge detection
    final edges = img.sobel(preprocessed);

    // Find contours using a simplified threshold-based approach
    final regions = <Rect>[];
    final visited = List.generate(
      edges.height,
      (_) => List.filled(edges.width, false),
    );

    // Threshold the edge image to find strong edges
    const edgeThreshold = 50;

    for (int y = 0; y < edges.height; y += 8) {
      for (int x = 0; x < edges.width; x += 8) {
        if (visited[y][x]) continue;

        final pixel = edges.getPixel(x, y);
        final luminance = img.getLuminance(pixel);

        if (luminance > edgeThreshold) {
          // Flood-fill to find connected region
          final region = _floodFillRegion(edges, x, y, visited, edgeThreshold);

          if (region != null) {
            // Normalize to 0..1
            final normalized = Rect.fromLTRB(
              region.left / width,
              region.top / height,
              region.right / width,
              region.bottom / height,
            );

            // Filter: cards should be rectangular with reasonable aspect ratio
            final aspectRatio = normalized.width / normalized.height;
            final area = normalized.width * normalized.height;

            if (area > 0.01 &&
                area < 0.25 &&
                aspectRatio > 0.4 &&
                aspectRatio < 2.5) {
              regions.add(normalized);
            }
          }
        }
      }
    }

    // Merge overlapping regions and limit to 12 cards
    final merged = _mergeOverlappingRegions(regions);
    return merged.take(12).toList();
  }

  /// Simple flood-fill to find a connected edge region's bounding box.
  Rect? _floodFillRegion(
    img.Image edges,
    int startX,
    int startY,
    List<List<bool>> visited,
    int threshold,
  ) {
    double minX = startX.toDouble();
    double minY = startY.toDouble();
    double maxX = startX.toDouble();
    double maxY = startY.toDouble();
    int pixelCount = 0;

    final stack = <(int, int)>[(startX, startY)];

    while (stack.isNotEmpty && pixelCount < 5000) {
      final (x, y) = stack.removeLast();

      if (x < 0 || x >= edges.width || y < 0 || y >= edges.height) continue;
      if (visited[y][x]) continue;

      final pixel = edges.getPixel(x, y);
      final luminance = img.getLuminance(pixel);
      if (luminance <= threshold) continue;

      visited[y][x] = true;
      pixelCount++;

      minX = min(minX, x.toDouble());
      minY = min(minY, y.toDouble());
      maxX = max(maxX, x.toDouble());
      maxY = max(maxY, y.toDouble());

      // Check 4-connected neighbors (using step size for efficiency)
      stack.add((x + 4, y));
      stack.add((x - 4, y));
      stack.add((x, y + 4));
      stack.add((x, y - 4));
    }

    if (pixelCount < 20) return null;
    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }

  /// Merge overlapping bounding boxes into single regions.
  List<Rect> _mergeOverlappingRegions(List<Rect> regions) {
    if (regions.isEmpty) return regions;

    final merged = <Rect>[];
    final used = List.filled(regions.length, false);

    for (int i = 0; i < regions.length; i++) {
      if (used[i]) continue;

      var current = regions[i];
      used[i] = true;

      bool foundOverlap;
      do {
        foundOverlap = false;
        for (int j = i + 1; j < regions.length; j++) {
          if (used[j]) continue;
          if (_overlaps(current, regions[j])) {
            current = current.expandToInclude(regions[j]);
            used[j] = true;
            foundOverlap = true;
          }
        }
      } while (foundOverlap);

      merged.add(current);
    }

    // Sort by area (largest first) — bigger regions are more likely cards
    merged.sort((a, b) =>
        (b.width * b.height).compareTo(a.width * a.height));

    return merged;
  }

  /// Check if two rectangles overlap.
  bool _overlaps(Rect a, Rect b) {
    return a.left < b.right &&
        a.right > b.left &&
        a.top < b.bottom &&
        a.bottom > b.top;
  }

  /// Classify detected card regions into SetCard objects.
  ///
  /// In production, this would use a TFLite model. For now, uses
  /// color histogram analysis as a heuristic classifier.
  List<SetCard> _classifyCards(List<Rect> regions, img.Image original) {
    final cards = <SetCard>[];

    for (final region in regions) {
      final card = _classifySingleCard(region, original);
      if (card != null) {
        cards.add(card);
      }
    }

    return cards;
  }

  /// Classify a single card region by analyzing its pixel content.
  ///
  /// This is the heuristic classifier — replace with TFLite inference
  /// for production accuracy.
  SetCard? _classifySingleCard(Rect normalizedRegion, img.Image image) {
    final x1 = (normalizedRegion.left * image.width).round().clamp(0, image.width - 1);
    final y1 = (normalizedRegion.top * image.height).round().clamp(0, image.height - 1);
    final x2 = (normalizedRegion.right * image.width).round().clamp(0, image.width - 1);
    final y2 = (normalizedRegion.bottom * image.height).round().clamp(0, image.height - 1);

    if (x2 - x1 < 10 || y2 - y1 < 10) return null;

    // Analyze dominant color
    int totalR = 0, totalG = 0, totalB = 0;
    int sampleCount = 0;

    for (int y = y1; y < y2; y += 3) {
      for (int x = x1; x < x2; x += 3) {
        final pixel = image.getPixel(x, y);
        totalR += pixel.r.toInt();
        totalG += pixel.g.toInt();
        totalB += pixel.b.toInt();
        sampleCount++;
      }
    }

    if (sampleCount == 0) return null;

    final avgR = totalR ~/ sampleCount;
    final avgG = totalG ~/ sampleCount;
    final avgB = totalB ~/ sampleCount;

    // Determine color based on dominant channel
    int colorVal;
    if (avgR > avgG && avgR > avgB) {
      colorVal = 0; // Red
    } else if (avgG > avgR && avgG > avgB) {
      colorVal = 1; // Green
    } else {
      colorVal = 2; // Purple
    }

    // Determine shape from aspect ratio and edge density
    final aspectRatio = (x2 - x1) / (y2 - y1);
    int shapeVal;
    if (aspectRatio < 0.7) {
      shapeVal = 0; // Diamond (tall)
    } else if (aspectRatio > 1.3) {
      shapeVal = 1; // Squiggle (wide)
    } else {
      shapeVal = 2; // Oval (square-ish)
    }

    // Determine number from the region's relative area
    final area = normalizedRegion.width * normalizedRegion.height;
    int numberVal;
    if (area < 0.04) {
      numberVal = 0; // One shape
    } else if (area < 0.08) {
      numberVal = 1; // Two shapes
    } else {
      numberVal = 2; // Three shapes
    }

    // Determine shading from pixel variance
    int varianceSum = 0;
    for (int y = y1; y < y2; y += 5) {
      for (int x = x1; x < x2; x += 5) {
        final pixel = image.getPixel(x, y);
        final gray = (pixel.r * 0.299 + pixel.g * 0.587 + pixel.b * 0.114).round();
        final diff = gray - ((avgR * 299 + avgG * 587 + avgB * 114) ~/ 1000);
        varianceSum += diff * diff;
      }
    }
    final variance = varianceSum ~/ max(1, sampleCount ~/ 3);
    int shadingVal;
    if (variance < 500) {
      shadingVal = 0; // Solid (low variance)
    } else if (variance < 2000) {
      shadingVal = 1; // Striped (medium variance)
    } else {
      shadingVal = 2; // Empty (high variance)
    }

    return SetCard.fromValues(
      color: colorVal,
      shape: shapeVal,
      number: numberVal,
      shading: shadingVal,
      boundingBox: normalizedRegion,
      confidence: 0.7, // Heuristic confidence
    );
  }
}

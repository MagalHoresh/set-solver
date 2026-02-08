import 'dart:ui';
import 'card_attributes.dart';

/// Represents a single Set card with its four attributes and
/// its detected position in the camera frame.
class SetCard {
  final CardColor color;
  final CardShape shape;
  final CardNumber number;
  final CardShading shading;

  /// Bounding box of the detected card in the camera frame,
  /// normalized to [0, 1] relative to frame dimensions.
  final Rect boundingBox;

  /// Confidence score from the detection model (0.0 - 1.0).
  final double confidence;

  const SetCard({
    required this.color,
    required this.shape,
    required this.number,
    required this.shading,
    required this.boundingBox,
    this.confidence = 1.0,
  });

  /// Creates a card from raw integer attribute values (0, 1, 2).
  factory SetCard.fromValues({
    required int color,
    required int shape,
    required int number,
    required int shading,
    Rect boundingBox = Rect.zero,
    double confidence = 1.0,
  }) {
    return SetCard(
      color: CardColor.fromValue(color),
      shape: CardShape.fromValue(shape),
      number: CardNumber.fromValue(number),
      shading: CardShading.fromValue(shading),
      boundingBox: boundingBox,
      confidence: confidence,
    );
  }

  /// Returns a list of the 4 attribute values for Set validation.
  List<int> get attributeValues => [
        color.value,
        shape.value,
        number.value,
        shading.value,
      ];

  /// Human-readable description of the card.
  String get description =>
      '${number.displayValue} ${shading.name} ${color.name} ${shape.name}(s)';

  @override
  String toString() => 'SetCard($description)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SetCard &&
          runtimeType == other.runtimeType &&
          color == other.color &&
          shape == other.shape &&
          number == other.number &&
          shading == other.shading;

  @override
  int get hashCode =>
      color.hashCode ^ shape.hashCode ^ number.hashCode ^ shading.hashCode;

  /// Creates a copy of this card with an updated bounding box.
  SetCard copyWithBoundingBox(Rect newBox) {
    return SetCard(
      color: color,
      shape: shape,
      number: number,
      shading: shading,
      boundingBox: newBox,
      confidence: confidence,
    );
  }
}

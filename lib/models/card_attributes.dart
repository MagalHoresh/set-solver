/// Enum representing the color attribute of a Set card.
/// Values are assigned 0, 1, 2 for the mod-3 validation algorithm.
enum CardColor {
  red(0),
  green(1),
  purple(2);

  const CardColor(this.value);
  final int value;

  static CardColor fromValue(int v) => CardColor.values[v % 3];
}

/// Enum representing the shape attribute of a Set card.
enum CardShape {
  diamond(0),
  squiggle(1),
  oval(2);

  const CardShape(this.value);
  final int value;

  static CardShape fromValue(int v) => CardShape.values[v % 3];
}

/// Enum representing the number attribute of a Set card (1, 2, or 3 shapes).
enum CardNumber {
  one(0),
  two(1),
  three(2);

  const CardNumber(this.value);
  final int value;

  static CardNumber fromValue(int v) => CardNumber.values[v % 3];

  int get displayValue => value + 1;
}

/// Enum representing the shading attribute of a Set card.
enum CardShading {
  solid(0),
  striped(1),
  empty(2);

  const CardShading(this.value);
  final int value;

  static CardShading fromValue(int v) => CardShading.values[v % 3];
}

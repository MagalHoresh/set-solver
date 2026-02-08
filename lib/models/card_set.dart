import 'set_card.dart';

/// Represents a valid "Set" — a group of three cards where, for each
/// of the four attributes, the values are either all the same or all different.
class CardSet {
  final SetCard card1;
  final SetCard card2;
  final SetCard card3;

  const CardSet({
    required this.card1,
    required this.card2,
    required this.card3,
  });

  /// All three cards in this set.
  List<SetCard> get cards => [card1, card2, card3];

  /// Returns true if this set contains the given card.
  bool contains(SetCard card) =>
      card1 == card || card2 == card || card3 == card;

  /// Returns a human-readable description of the shared/different attributes.
  /// Used for Hint Type 2 ("The Attribute").
  List<String> get attributeHints {
    final hints = <String>[];
    final labels = ['color', 'shape', 'number', 'shading'];

    for (int i = 0; i < 4; i++) {
      final a = card1.attributeValues[i];
      final b = card2.attributeValues[i];
      final c = card3.attributeValues[i];

      if (a == b && b == c) {
        hints.add('All cards have the same ${labels[i]}');
      } else if (a != b && b != c && a != c) {
        hints.add('All cards have different ${labels[i]}s');
      }
    }
    return hints;
  }

  @override
  String toString() => 'CardSet(${card1.description}, '
      '${card2.description}, ${card3.description})';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CardSet) return false;
    // Sets are equal if they contain the same three cards regardless of order
    final myCards = {card1, card2, card3};
    final otherCards = {other.card1, other.card2, other.card3};
    return myCards.length == otherCards.length &&
        myCards.containsAll(otherCards);
  }

  @override
  int get hashCode {
    final sorted = [card1.hashCode, card2.hashCode, card3.hashCode]..sort();
    return sorted[0] ^ sorted[1] ^ sorted[2];
  }
}

import '../models/models.dart';

/// Core Set game logic engine.
///
/// Uses the mathematical property that a valid Set satisfies:
///   (A + B + C) mod 3 == 0
/// for each of the four attributes (color, shape, number, shading)
/// when attributes are encoded as 0, 1, 2.
class SetValidator {
  const SetValidator();

  /// Validates whether three cards form a valid Set.
  ///
  /// For each attribute, the sum of the three card values must be
  /// divisible by 3. This elegantly captures the rule that values
  /// must be "all the same" or "all different":
  /// - All same: 0+0+0=0, 1+1+1=3, 2+2+2=6 → all ≡ 0 (mod 3)
  /// - All different: 0+1+2=3 → ≡ 0 (mod 3)
  /// - Any other combo: fails the check
  bool isValidSet(SetCard a, SetCard b, SetCard c) {
    final aVals = a.attributeValues;
    final bVals = b.attributeValues;
    final cVals = c.attributeValues;

    for (int i = 0; i < 4; i++) {
      if ((aVals[i] + bVals[i] + cVals[i]) % 3 != 0) {
        return false;
      }
    }
    return true;
  }

  /// Finds all valid Sets among a list of detected cards.
  ///
  /// Uses a triple nested loop to check all C(n,3) combinations.
  /// For 12 cards, this is C(12,3) = 220 checks — very fast.
  List<CardSet> findAllSets(List<SetCard> cards) {
    final sets = <CardSet>[];
    final n = cards.length;

    for (int i = 0; i < n - 2; i++) {
      for (int j = i + 1; j < n - 1; j++) {
        for (int k = j + 1; k < n; k++) {
          if (isValidSet(cards[i], cards[j], cards[k])) {
            sets.add(CardSet(
              card1: cards[i],
              card2: cards[j],
              card3: cards[k],
            ));
          }
        }
      }
    }

    return sets;
  }

  /// Given two cards, computes the unique third card that would
  /// complete a valid Set. Useful for advanced hint features.
  SetCard computeThirdCard(SetCard a, SetCard b) {
    final third = <int>[];
    for (int i = 0; i < 4; i++) {
      // The third value must make the sum ≡ 0 (mod 3)
      // third = (3 - (a + b) % 3) % 3  which simplifies to:
      third.add((6 - a.attributeValues[i] - b.attributeValues[i]) % 3);
    }
    return SetCard.fromValues(
      color: third[0],
      shape: third[1],
      number: third[2],
      shading: third[3],
    );
  }
}

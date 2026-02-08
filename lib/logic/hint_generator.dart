import 'dart:math';
import '../models/models.dart';

/// Generates hints about found Sets for the user.
///
/// Supports two hint types:
/// - Hint Type 1 ("The Single"): Highlights one random card from a valid set.
/// - Hint Type 2 ("The Attribute"): Describes a shared/distinct property.
class HintGenerator {
  final Random _random;

  HintGenerator({Random? random}) : _random = random ?? Random();

  /// Hint Type 1: "The Single"
  /// Returns one random card from a randomly chosen valid set.
  SetCard? generateSingleHint(List<CardSet> sets) {
    if (sets.isEmpty) return null;
    final chosenSet = sets[_random.nextInt(sets.length)];
    final cards = chosenSet.cards;
    return cards[_random.nextInt(cards.length)];
  }

  /// Hint Type 2: "The Attribute"
  /// Returns a text description of a shared or distinct attribute
  /// from a randomly chosen valid set.
  String? generateAttributeHint(List<CardSet> sets) {
    if (sets.isEmpty) return null;
    final chosenSet = sets[_random.nextInt(sets.length)];
    final hints = chosenSet.attributeHints;
    if (hints.isEmpty) return null;
    return hints[_random.nextInt(hints.length)];
  }

  /// Returns the CardSet used for the attribute hint, so the UI
  /// can optionally highlight the related cards.
  ({CardSet set, String hint})? generateAttributeHintWithSet(
      List<CardSet> sets) {
    if (sets.isEmpty) return null;
    final chosenSet = sets[_random.nextInt(sets.length)];
    final hints = chosenSet.attributeHints;
    if (hints.isEmpty) return null;
    return (set: chosenSet, hint: hints[_random.nextInt(hints.length)]);
  }
}

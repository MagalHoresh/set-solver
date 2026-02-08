import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:set_solver/models/models.dart';
import 'package:set_solver/logic/set_validator.dart';

void main() {
  const validator = SetValidator();

  // Helper to create a card with given attribute values
  SetCard card(int color, int shape, int number, int shading) {
    return SetCard.fromValues(
      color: color,
      shape: shape,
      number: number,
      shading: shading,
      boundingBox: Rect.zero,
    );
  }

  group('SetValidator - isValidSet', () {
    test('all same attributes is a valid set', () {
      // All same: 0+0+0 = 0 ≡ 0 (mod 3) for each attribute
      final a = card(0, 0, 0, 0);
      final b = card(0, 0, 0, 0);
      final c = card(0, 0, 0, 0);
      expect(validator.isValidSet(a, b, c), isTrue);
    });

    test('all different attributes is a valid set', () {
      // All different: 0+1+2 = 3 ≡ 0 (mod 3) for each attribute
      final a = card(0, 0, 0, 0);
      final b = card(1, 1, 1, 1);
      final c = card(2, 2, 2, 2);
      expect(validator.isValidSet(a, b, c), isTrue);
    });

    test('mixed same and different attributes is valid', () {
      // Color: all same (0,0,0), Shape: all different (0,1,2)
      // Number: all same (1,1,1), Shading: all different (0,1,2)
      final a = card(0, 0, 1, 0);
      final b = card(0, 1, 1, 1);
      final c = card(0, 2, 1, 2);
      expect(validator.isValidSet(a, b, c), isTrue);
    });

    test('invalid set - two same one different color', () {
      // Color: 0+0+1 = 1 ≢ 0 (mod 3) → INVALID
      final a = card(0, 0, 0, 0);
      final b = card(0, 1, 1, 1);
      final c = card(1, 2, 2, 2);
      expect(validator.isValidSet(a, b, c), isFalse);
    });

    test('invalid set - fails on one attribute', () {
      // Color: all different (0,1,2) ✓
      // Shape: all different (0,1,2) ✓
      // Number: 0+1+0 = 1 ✗ (two same, one different)
      // Shading: all different (0,1,2) ✓
      final a = card(0, 0, 0, 0);
      final b = card(1, 1, 1, 1);
      final c = card(2, 2, 0, 2);
      expect(validator.isValidSet(a, b, c), isFalse);
    });

    test('classic Set example - 3 red solid diamonds (1,2,3)', () {
      // Same color (red=0), same shape (diamond=0), same shading (solid=0)
      // Different number: 0,1,2
      final a = card(0, 0, 0, 0);
      final b = card(0, 0, 1, 0);
      final c = card(0, 0, 2, 0);
      expect(validator.isValidSet(a, b, c), isTrue);
    });
  });

  group('SetValidator - findAllSets', () {
    test('finds no sets in incompatible cards', () {
      final cards = [
        card(0, 0, 0, 0),
        card(0, 0, 0, 1),
        card(1, 0, 0, 0),
      ];
      expect(validator.findAllSets(cards), isEmpty);
    });

    test('finds one set in three compatible cards', () {
      final cards = [
        card(0, 0, 0, 0),
        card(1, 1, 1, 1),
        card(2, 2, 2, 2),
      ];
      final sets = validator.findAllSets(cards);
      expect(sets.length, equals(1));
    });

    test('finds multiple sets in a board of 12 cards', () {
      // Create a diverse board
      final cards = [
        card(0, 0, 0, 0), // 1 red solid diamond
        card(0, 0, 1, 0), // 2 red solid diamonds
        card(0, 0, 2, 0), // 3 red solid diamonds
        card(1, 1, 0, 1), // 1 green striped squiggle
        card(1, 1, 1, 1), // 2 green striped squiggles
        card(1, 1, 2, 1), // 3 green striped squiggles
        card(2, 2, 0, 2), // 1 purple empty oval
        card(2, 2, 1, 2), // 2 purple empty ovals
        card(2, 2, 2, 2), // 3 purple empty ovals
        card(0, 1, 0, 2), // 1 red striped squiggle empty shading... nah
        card(1, 2, 1, 0), // mixed
        card(2, 0, 2, 1), // mixed
      ];
      final sets = validator.findAllSets(cards);
      expect(sets.length, greaterThanOrEqualTo(3));
      // The first 3 are a set, next 3 are a set, next 3 are a set
      // Plus cross-group sets like cards 0,4,8 (all diff everything)
    });

    test('handles fewer than 3 cards gracefully', () {
      expect(validator.findAllSets([card(0, 0, 0, 0)]), isEmpty);
      expect(
          validator.findAllSets([card(0, 0, 0, 0), card(1, 1, 1, 1)]), isEmpty);
    });

    test('handles empty list', () {
      expect(validator.findAllSets([]), isEmpty);
    });
  });

  group('SetValidator - computeThirdCard', () {
    test('computes correct third card for all-different set', () {
      final a = card(0, 0, 0, 0);
      final b = card(1, 1, 1, 1);
      final expected = card(2, 2, 2, 2);

      final computed = validator.computeThirdCard(a, b);
      expect(computed.color, equals(expected.color));
      expect(computed.shape, equals(expected.shape));
      expect(computed.number, equals(expected.number));
      expect(computed.shading, equals(expected.shading));
    });

    test('computes correct third card for all-same set', () {
      final a = card(1, 1, 1, 1);
      final b = card(1, 1, 1, 1);
      final expected = card(1, 1, 1, 1);

      final computed = validator.computeThirdCard(a, b);
      expect(computed.color, equals(expected.color));
      expect(computed.shape, equals(expected.shape));
    });

    test('computed third card forms a valid set', () {
      final a = card(0, 1, 2, 0);
      final b = card(1, 0, 2, 1);
      final c = validator.computeThirdCard(a, b);

      expect(validator.isValidSet(a, b, c), isTrue);
    });
  });

  group('CardSet - attributeHints', () {
    test('generates correct hints for all-same attributes', () {
      final set = CardSet(
        card1: card(0, 0, 0, 0),
        card2: card(0, 0, 1, 1),
        card3: card(0, 0, 2, 2),
      );
      final hints = set.attributeHints;
      expect(hints, contains('All cards have the same color'));
      expect(hints, contains('All cards have the same shape'));
      expect(hints, contains('All cards have different numbers'));
      expect(hints, contains('All cards have different shadings'));
    });

    test('generates correct hints for all-different attributes', () {
      final set = CardSet(
        card1: card(0, 0, 0, 0),
        card2: card(1, 1, 1, 1),
        card3: card(2, 2, 2, 2),
      );
      final hints = set.attributeHints;
      expect(hints.length, equals(4));
      for (final hint in hints) {
        expect(hint, contains('different'));
      }
    });
  });
}

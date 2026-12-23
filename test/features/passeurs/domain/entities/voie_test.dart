// Tests des quatre voies : le souffle du rang 1 et la lecture d'un code.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';

void main() {
  group('souffle du rang 1', () {
    for (final (voie, souffle) in [
      (Voie.veneur, 30),
      (Voie.pisteur, 22),
      (Voie.lanternier, 16),
      (Voie.heraut, 24),
    ]) {
      test('${voie.name} commence avec $souffle', () {
        expect(voie.souffleRang1, souffle);
      });
    }
  });

  group('depuisCode', () {
    test('retrouve la voie portant ce code', () {
      expect(Voie.depuisCode('lanternier'), Voie.lanternier);
    });

    test('ignore la casse et les espaces autour', () {
      expect(Voie.depuisCode('  Heraut '), Voie.heraut);
    });

    test('renvoie null pour un code inconnu', () {
      expect(Voie.depuisCode('sorcier'), isNull);
    });
  });

  group('souffle maximum d’un rang', () {
    for (final (voie, gain) in [
      (Voie.veneur, 10),
      (Voie.pisteur, 8),
      (Voie.lanternier, 6),
      (Voie.heraut, 8),
    ]) {
      test('${voie.name} gagne $gain de souffle par rang', () {
        expect(voie.gainSouffleParRang, gain);
        expect(voie.souffleMaximum(1), voie.souffleRang1);
        expect(voie.souffleMaximum(2), voie.souffleRang1 + gain);
        expect(voie.souffleMaximum(5), voie.souffleRang1 + 4 * gain);
      });
    }
  });
}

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
}

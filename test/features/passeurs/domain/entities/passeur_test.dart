// Tests de la jauge de souffle d'un passeur : part du souffle maximum de son rang.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';

void main() {
  Passeur veneur({required int rang, required int souffle}) => Passeur(
    pseudonyme: 'Corbeau-gris',
    voie: Voie.veneur,
    rang: rang,
    renom: 0,
    souffleActuel: souffle,
  );

  test('le souffle maximum dépend de la voie et du rang', () {
    expect(veneur(rang: 1, souffle: 30).souffleMaximum, 30);
    expect(veneur(rang: 3, souffle: 30).souffleMaximum, 50);
  });

  test('le taux de souffle est la part du maximum', () {
    expect(veneur(rang: 1, souffle: 30).tauxDeSouffle, 1);
    expect(veneur(rang: 1, souffle: 15).tauxDeSouffle, 0.5);
    expect(veneur(rang: 1, souffle: 0).tauxDeSouffle, 0);
  });

  test('un souffle au-dessus du maximum est ramené à 1', () {
    expect(veneur(rang: 1, souffle: 99).tauxDeSouffle, 1);
  });
}

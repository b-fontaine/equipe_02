// Tests du cas d'usage LireHistoriquePasseur : les traversées d'un seul passeur, les plus récentes d'abord.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/issue_traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/usecases/lire_historique_passeur.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  const passeur = Passeur(
    id: 1,
    pseudonyme: 'Corbeau-gris',
    voie: Voie.veneur,
    rang: 1,
    renom: 0,
    souffleActuel: 30,
  );

  Traversee uneTraversee(int passeurId, int eclat) => Traversee(
    passeurId: passeurId,
    routeId: 7,
    eclat: eclat,
    total: eclat + 6,
    issue: IssueTraversee.tenue,
    soufflePerdu: 0,
    renomGagne: 20,
    rangAvant: 1,
    rangApres: 1,
    jugeLe: DateTime.utc(2026, 12, 23),
  );

  test(
    'ne renvoie que les traversées du passeur, les plus récentes d’abord',
    () async {
      final traversees = FausseTraverseesRepository();
      await traversees.enregistrerJugement(uneTraversee(1, 11), passeur);
      await traversees.enregistrerJugement(uneTraversee(2, 12), passeur);
      await traversees.enregistrerJugement(uneTraversee(1, 13), passeur);

      final historique = await LireHistoriquePasseur(traversees)(1);

      expect(historique.map((t) => t.eclat), [13, 11]);
    },
  );

  test('un passeur sans traversée a un historique vide', () async {
    final historique = await LireHistoriquePasseur(
      FausseTraverseesRepository(),
    )(1);

    expect(historique, isEmpty);
  });
}

// Tests des statistiques de l'historique : jugements, passages tenus et taux de réussite.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/issue_traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/regles/statistiques.dart';

Traversee unJugement(IssueTraversee issue) => Traversee(
  passeurId: 1,
  routeId: 1,
  eclat: 11,
  total: 17,
  issue: issue,
  soufflePerdu: 0,
  renomGagne: 0,
  rangAvant: 1,
  rangApres: 1,
  jugeLe: DateTime.utc(2026, 12, 23),
);

void main() {
  test('un historique vide n’a ni jugement ni taux', () {
    final stats = statistiques(const []);

    expect((stats.jugements, stats.tenus, stats.tauxDeReussite), (0, 0, 0));
  });

  test('compte les passages tenus, pleine lune comprise', () {
    final stats = statistiques([
      unJugement(IssueTraversee.tenue),
      unJugement(IssueTraversee.tenuePleineLune),
      unJugement(IssueTraversee.rompue),
      unJugement(IssueTraversee.rompueLuneNoire),
    ]);

    expect((stats.jugements, stats.tenus, stats.tauxDeReussite), (4, 2, 50));
  });

  test('le taux est arrondi à l’entier le plus proche', () {
    final deuxSurTrois = statistiques([
      unJugement(IssueTraversee.tenue),
      unJugement(IssueTraversee.tenue),
      unJugement(IssueTraversee.rompue),
    ]);

    expect(deuxSurTrois.tauxDeReussite, 67);
  });

  test('tout tenu donne 100 %', () {
    expect(
      statistiques([unJugement(IssueTraversee.tenue)]).tauxDeReussite,
      100,
    );
  });
}

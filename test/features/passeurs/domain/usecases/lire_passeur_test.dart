// Tests des cas d'usage de lecture : consulter une fiche, et refus d'une fiche inconnue.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/erreur_metier.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/lire_passeur.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  const corbeau = Passeur(
    id: 1,
    pseudonyme: 'Corbeau-gris',
    voie: Voie.veneur,
    rang: 1,
    renom: 0,
    souffleActuel: 30,
  );

  test('renvoie la fiche demandée', () async {
    final lire = LirePasseur(FaussePasseursRepository([corbeau]));

    expect(await lire(1), corbeau);
  });

  test('refuse une fiche inconnue avec le code passeur_introuvable', () async {
    final lire = LirePasseur(FaussePasseursRepository());

    await expectLater(
      lire(99),
      throwsA(
        isA<ErreurMetier>().having(
          (e) => e.code,
          'code',
          'passeur_introuvable',
        ),
      ),
    );
  });
}

// Tests du PasseursCubit avec blocTest : pour chaque action, la suite d'états attendue.
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/inscrire_passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/lire_passeurs.dart';
import 'package:projet_fil_rouge/features/passeurs/presentation/passeurs_cubit.dart';
import 'package:projet_fil_rouge/features/passeurs/presentation/passeurs_state.dart';

import '../../../helpers/fausses_pieces.dart';

void main() {
  const corbeau = Passeur(
    id: 1,
    pseudonyme: 'Corbeau-gris',
    voie: Voie.veneur,
    rang: 1,
    renom: 0,
    souffleActuel: 30,
  );
  late FaussePasseursRepository repository;

  setUp(() => repository = FaussePasseursRepository([corbeau]));

  PasseursCubit construire({Role role = Role.greffier}) => PasseursCubit(
    lirePasseurs: LirePasseurs(repository),
    inscrirePasseur: InscrirePasseur(
      repository,
      UtilisateurCourantSimule(role: role),
    ),
  );

  blocTest<PasseursCubit, PasseursState>(
    'inscrire est refusé à un passeur : alerte, registre inchangé',
    build: () => construire(role: Role.passeur),
    seed: () => const PasseursPret(passeurs: [corbeau]),
    act: (cubit) => cubit.inscrire(pseudonyme: 'Brume-07', voie: Voie.pisteur),
    expect: () => [
      isA<PasseursPret>()
          .having((s) => s.passeurs, 'passeurs', [corbeau])
          .having((s) => s.alerte, 'alerte', contains('Accès refusé')),
    ],
    verify: (_) => expect(repository.enregistres, [corbeau]),
  );

  blocTest<PasseursCubit, PasseursState>(
    'charger affiche le chargement, puis les passeurs',
    build: construire,
    act: (cubit) => cubit.charger(),
    expect: () => [
      const PasseursChargement(),
      const PasseursPret(passeurs: [corbeau]),
    ],
  );

  blocTest<PasseursCubit, PasseursState>(
    'inscrire ajoute le passeur à la liste',
    build: construire,
    seed: () => const PasseursPret(passeurs: [corbeau]),
    act: (cubit) => cubit.inscrire(pseudonyme: 'Brume-07', voie: Voie.pisteur),
    expect: () => [
      isA<PasseursPret>()
          .having((s) => s.passeurs.map((p) => p.pseudonyme), 'pseudonymes', [
            'Brume-07',
            'Corbeau-gris',
          ])
          .having((s) => s.alerte, 'alerte', isNull),
    ],
  );

  blocTest<PasseursCubit, PasseursState>(
    'inscrire un pseudonyme vide affiche une alerte et laisse la liste',
    build: construire,
    seed: () => const PasseursPret(passeurs: [corbeau]),
    act: (cubit) => cubit.inscrire(pseudonyme: ' ', voie: Voie.veneur),
    expect: () => [
      isA<PasseursPret>()
          .having((s) => s.passeurs, 'passeurs', [corbeau])
          .having((s) => s.alerte, 'alerte', contains('pseudonyme')),
    ],
  );

  blocTest<PasseursCubit, PasseursState>(
    'inscrire un pseudonyme déjà pris affiche une alerte',
    build: construire,
    seed: () => const PasseursPret(passeurs: [corbeau]),
    act: (cubit) =>
        cubit.inscrire(pseudonyme: 'Corbeau-gris', voie: Voie.heraut),
    expect: () => [
      isA<PasseursPret>()
          .having((s) => s.passeurs, 'passeurs', [corbeau])
          .having((s) => s.alerte, 'alerte', contains('déjà')),
    ],
  );
}

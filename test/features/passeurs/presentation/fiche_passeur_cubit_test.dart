// Tests du FichePasseurCubit avec blocTest : lecture, modification et suppression d'une fiche.
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/accorder_repos.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/lire_passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/modifier_passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/supprimer_passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/presentation/fiche_passeur_cubit.dart';
import 'package:projet_fil_rouge/features/passeurs/presentation/fiche_passeur_state.dart';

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
  const brume = Passeur(
    id: 2,
    pseudonyme: 'Brume-07',
    voie: Voie.pisteur,
    rang: 1,
    renom: 0,
    souffleActuel: 22,
  );
  const epuise = Passeur(
    id: 3,
    pseudonyme: 'Lanterne-pâle',
    voie: Voie.lanternier,
    rang: 1,
    renom: 0,
    souffleActuel: 0,
  );
  late FaussePasseursRepository repository;

  setUp(() => repository = FaussePasseursRepository([corbeau, brume]));

  FichePasseurCubit construire({
    int passeurId = 1,
    Role role = Role.greffier,
    String identifiant = 'pseudo-demo-1',
  }) {
    final utilisateur = UtilisateurCourantSimule(
      identifiant: identifiant,
      role: role,
    );
    return FichePasseurCubit(
      passeurId: passeurId,
      lirePasseur: LirePasseur(repository),
      modifierPasseur: ModifierPasseur(repository, utilisateur),
      supprimerPasseur: SupprimerPasseur(repository, utilisateur),
      accorderRepos: AccorderRepos(repository, utilisateur),
    );
  }

  blocTest<FichePasseurCubit, FichePasseurState>(
    'accorder un repos remet un passeur épuisé au souffle maximum de son rang',
    build: () {
      repository = FaussePasseursRepository([epuise]);
      return construire(passeurId: 3);
    },
    seed: () => const FichePrete(passeur: epuise),
    act: (cubit) => cubit.accorderRepos(),
    expect: () => [FichePrete(passeur: epuise.copyWith(souffleActuel: 16))],
  );

  blocTest<FichePasseurCubit, FichePasseurState>(
    'accorder un repos à un passeur en forme affiche une alerte',
    build: construire,
    seed: () => const FichePrete(passeur: corbeau),
    act: (cubit) => cubit.accorderRepos(),
    expect: () => [
      isA<FichePrete>()
          .having((s) => s.passeur, 'passeur', corbeau)
          .having((s) => s.alerte, 'alerte', contains('épuisé')),
    ],
  );

  blocTest<FichePasseurCubit, FichePasseurState>(
    'accorder un repos est refusé à un passeur : alerte, souffle inchangé',
    build: () {
      repository = FaussePasseursRepository([epuise]);
      return construire(passeurId: 3, role: Role.passeur);
    },
    seed: () => const FichePrete(passeur: epuise),
    act: (cubit) => cubit.accorderRepos(),
    expect: () => [
      isA<FichePrete>()
          .having((s) => s.passeur.souffleActuel, 'souffle', 0)
          .having((s) => s.alerte, 'alerte', contains('Accès refusé')),
    ],
  );

  blocTest<FichePasseurCubit, FichePasseurState>(
    'charger affiche le chargement, puis la fiche',
    build: construire,
    act: (cubit) => cubit.charger(),
    expect: () => [const FicheChargement(), const FichePrete(passeur: corbeau)],
  );

  blocTest<FichePasseurCubit, FichePasseurState>(
    'charger une fiche inconnue affiche une erreur',
    build: () => construire(passeurId: 99),
    act: (cubit) => cubit.charger(),
    expect: () => [const FicheChargement(), isA<FicheErreur>()],
  );

  blocTest<FichePasseurCubit, FichePasseurState>(
    'renommer affiche la fiche modifiée',
    build: construire,
    seed: () => const FichePrete(passeur: corbeau),
    act: (cubit) => cubit.renommer('Corbeau-blanc'),
    expect: () => [
      FichePrete(passeur: corbeau.copyWith(pseudonyme: 'Corbeau-blanc')),
    ],
  );

  blocTest<FichePasseurCubit, FichePasseurState>(
    'renommer avec le pseudonyme d’un autre affiche une alerte',
    build: construire,
    seed: () => const FichePrete(passeur: corbeau),
    act: (cubit) => cubit.renommer('Brume-07'),
    expect: () => [
      isA<FichePrete>()
          .having((s) => s.passeur, 'passeur', corbeau)
          .having((s) => s.alerte, 'alerte', contains('déjà')),
    ],
  );

  blocTest<FichePasseurCubit, FichePasseurState>(
    'supprimer retire la fiche du registre et signale la suppression',
    build: construire,
    seed: () => const FichePrete(passeur: corbeau),
    act: (cubit) => cubit.supprimer(),
    expect: () => [const FicheSupprimee()],
    verify: (_) => expect(repository.enregistres, [brume]),
  );

  blocTest<FichePasseurCubit, FichePasseurState>(
    'renommer est refusé à un passeur qui n’est pas propriétaire : alerte, fiche inchangée',
    build: () => construire(role: Role.passeur),
    seed: () => const FichePrete(passeur: corbeau),
    act: (cubit) => cubit.renommer('Corbeau-blanc'),
    expect: () => [
      isA<FichePrete>()
          .having((s) => s.passeur, 'passeur', corbeau)
          .having((s) => s.alerte, 'alerte', contains('Accès refusé')),
    ],
    verify: (_) => expect(repository.enregistres.first, corbeau),
  );

  blocTest<FichePasseurCubit, FichePasseurState>(
    'supprimer est refusé à un passeur : alerte, fiche conservée',
    build: () => construire(role: Role.passeur),
    seed: () => const FichePrete(passeur: corbeau),
    act: (cubit) => cubit.supprimer(),
    expect: () => [
      isA<FichePrete>().having(
        (s) => s.alerte,
        'alerte',
        contains('Accès refusé'),
      ),
    ],
    verify: (_) => expect(repository.enregistres, hasLength(2)),
  );
}

// Tests du FichePasseurCubit avec blocTest : lecture, modification et suppression d'une fiche.
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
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
  late FaussePasseursRepository repository;

  setUp(() => repository = FaussePasseursRepository([corbeau, brume]));

  FichePasseurCubit construire() => FichePasseurCubit(
    passeurId: 1,
    lirePasseur: LirePasseur(repository),
    modifierPasseur: ModifierPasseur(repository),
    supprimerPasseur: SupprimerPasseur(repository),
  );

  blocTest<FichePasseurCubit, FichePasseurState>(
    'charger affiche le chargement, puis la fiche',
    build: construire,
    act: (cubit) => cubit.charger(),
    expect: () => [const FicheChargement(), const FichePrete(passeur: corbeau)],
  );

  blocTest<FichePasseurCubit, FichePasseurState>(
    'charger une fiche inconnue affiche une erreur',
    build: () => FichePasseurCubit(
      passeurId: 99,
      lirePasseur: LirePasseur(repository),
      modifierPasseur: ModifierPasseur(repository),
      supprimerPasseur: SupprimerPasseur(repository),
    ),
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
}

// Tests du HistoriquePasseurCubit avec blocTest : charger les traversées d'un passeur.
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/issue_traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/usecases/lire_historique_passeur.dart';
import 'package:projet_fil_rouge/features/traversees/presentation/historique_passeur_cubit.dart';
import 'package:projet_fil_rouge/features/traversees/presentation/historique_passeur_state.dart';

import '../../../helpers/fausses_pieces.dart';

void main() {
  const passeur = Passeur(
    id: 1,
    pseudonyme: 'Corbeau-gris',
    voie: Voie.veneur,
    rang: 1,
    renom: 0,
    souffleActuel: 30,
  );
  final traversee = Traversee(
    passeurId: 1,
    routeId: 7,
    eclat: 11,
    total: 17,
    issue: IssueTraversee.tenue,
    soufflePerdu: 0,
    renomGagne: 20,
    rangAvant: 1,
    rangApres: 1,
    jugeLe: DateTime.utc(2026, 12, 23),
  );
  late FausseTraverseesRepository traversees;
  late Traversee enregistree;

  setUp(() async {
    traversees = FausseTraverseesRepository();
    enregistree = await traversees.enregistrerJugement(traversee, passeur);
  });

  HistoriquePasseurCubit construire(int passeurId) => HistoriquePasseurCubit(
    passeurId: passeurId,
    lireHistoriquePasseur: LireHistoriquePasseur(traversees),
  );

  blocTest<HistoriquePasseurCubit, HistoriquePasseurState>(
    'charger affiche le chargement, puis les traversées du passeur',
    build: () => construire(1),
    act: (cubit) => cubit.charger(),
    expect: () => [
      const HistoriqueChargement(),
      HistoriquePret([enregistree]),
    ],
  );

  blocTest<HistoriquePasseurCubit, HistoriquePasseurState>(
    'charger un passeur sans traversée affiche un historique vide',
    build: () => construire(2),
    act: (cubit) => cubit.charger(),
    expect: () => [const HistoriqueChargement(), const HistoriquePret([])],
  );
}

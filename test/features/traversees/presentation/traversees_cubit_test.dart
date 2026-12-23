// Tests du TraverseesCubit avec blocTest : chargement des choix et jugement d'une traversée.
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/lire_passeurs.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/nature_peril.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/route_brume.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/usecases/lire_routes.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/issue_traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/usecases/juger_une_traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/usecases/lire_traversees.dart';
import 'package:projet_fil_rouge/features/traversees/presentation/traversees_cubit.dart';
import 'package:projet_fil_rouge/features/traversees/presentation/traversees_state.dart';

import '../../../helpers/fausses_pieces.dart';

void main() {
  const veneur = Passeur(
    id: 1,
    pseudonyme: 'Corbeau-gris',
    voie: Voie.veneur,
    rang: 1,
    renom: 0,
    souffleActuel: 30,
  );
  const route = RouteBrume(
    id: 7,
    nature: NaturePeril.bete,
    peril: 17,
    usure: 3,
    renomPromis: 20,
  );
  late FaussePasseursRepository passeurs;
  late FausseRoutesRepository routes;
  late FausseTraverseesRepository traversees;

  setUp(() {
    passeurs = FaussePasseursRepository([veneur]);
    routes = FausseRoutesRepository([route]);
    traversees = FausseTraverseesRepository(passeurs);
  });

  TraverseesCubit construire({Role role = Role.greffier}) => TraverseesCubit(
    lirePasseurs: LirePasseurs(passeurs),
    lireRoutes: LireRoutes(routes),
    lireTraversees: LireTraversees(traversees),
    jugerUneTraversee: JugerUneTraversee(
      passeurs: passeurs,
      routes: routes,
      traversees: traversees,
      utilisateur: UtilisateurCourantSimule(role: role),
      horloge: FausseHorloge(DateTime.utc(2026, 12, 23, 9)),
    ),
  );

  blocTest<TraverseesCubit, TraverseesState>(
    'charger affiche le chargement, puis les passeurs, les routes et l’historique',
    build: construire,
    act: (cubit) => cubit.charger(),
    expect: () => [
      const TraverseesChargement(),
      const TraverseesPret(passeurs: [veneur], routes: [route], traversees: []),
    ],
  );

  blocTest<TraverseesCubit, TraverseesState>(
    'juger affiche le dernier jugement et l’historique à jour',
    build: construire,
    seed: () => const TraverseesPret(
      passeurs: [veneur],
      routes: [route],
      traversees: [],
    ),
    act: (cubit) => cubit.juger(passeurId: 1, routeId: 7, eclat: 11),
    expect: () => [
      isA<TraverseesPret>()
          .having((s) => s.dernier?.total, 'total', 17)
          .having((s) => s.dernier?.issue, 'issue', IssueTraversee.tenue)
          .having((s) => s.traversees.length, 'historique', 1)
          .having((s) => s.alerte, 'alerte', isNull),
    ],
  );

  blocTest<TraverseesCubit, TraverseesState>(
    'juger un éclat invalide affiche une alerte et aucune traversée',
    build: construire,
    seed: () => const TraverseesPret(
      passeurs: [veneur],
      routes: [route],
      traversees: [],
    ),
    act: (cubit) => cubit.juger(passeurId: 1, routeId: 7, eclat: 21),
    expect: () => [
      isA<TraverseesPret>()
          .having((s) => s.traversees, 'historique', isEmpty)
          .having((s) => s.alerte, 'alerte', contains('éclat')),
    ],
  );

  blocTest<TraverseesCubit, TraverseesState>(
    'juger un passeur épuisé affiche une alerte et aucune traversée',
    build: () {
      passeurs = FaussePasseursRepository([veneur.copyWith(souffleActuel: 0)]);
      return construire();
    },
    seed: () => TraverseesPret(
      passeurs: [veneur.copyWith(souffleActuel: 0)],
      routes: const [route],
      traversees: const [],
    ),
    act: (cubit) => cubit.juger(passeurId: 1, routeId: 7, eclat: 11),
    expect: () => [
      isA<TraverseesPret>()
          .having((s) => s.traversees, 'historique', isEmpty)
          .having((s) => s.alerte, 'alerte', contains('épuisé')),
    ],
  );

  blocTest<TraverseesCubit, TraverseesState>(
    'juger un passage qui change le rang affiche le renom gagné et le nouveau rang',
    build: () {
      passeurs = FaussePasseursRepository([veneur.copyWith(renom: 90)]);
      traversees = FausseTraverseesRepository(passeurs);
      return construire();
    },
    seed: () => TraverseesPret(
      passeurs: [veneur.copyWith(renom: 90)],
      routes: const [route],
      traversees: const [],
    ),
    act: (cubit) => cubit.juger(passeurId: 1, routeId: 7, eclat: 11),
    expect: () => [
      isA<TraverseesPret>()
          .having((s) => s.dernier?.renomGagne, 'renom gagné', 20)
          .having((s) => s.dernier?.rangApres, 'rang après', 2)
          .having((s) => s.passeurs.single.rang, 'rang du passeur lu', 2),
    ],
  );

  blocTest<TraverseesCubit, TraverseesState>(
    'juger est refusé à un passeur : alerte, aucune traversée',
    build: () => construire(role: Role.passeur),
    seed: () => const TraverseesPret(
      passeurs: [veneur],
      routes: [route],
      traversees: [],
    ),
    act: (cubit) => cubit.juger(passeurId: 1, routeId: 7, eclat: 11),
    expect: () => [
      isA<TraverseesPret>()
          .having((s) => s.dernier, 'dernier', isNull)
          .having((s) => s.traversees, 'historique', isEmpty)
          .having((s) => s.alerte, 'alerte', contains('Accès refusé')),
    ],
    verify: (_) => expect(traversees.enregistrees, isEmpty),
  );
}

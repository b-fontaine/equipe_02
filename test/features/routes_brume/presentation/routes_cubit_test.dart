// Tests du RoutesCubit avec blocTest : pour chaque action, la suite d'états attendue.
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/nature_peril.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/route_brume.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/usecases/lire_routes.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/usecases/ouvrir_route.dart';
import 'package:projet_fil_rouge/features/routes_brume/presentation/routes_cubit.dart';
import 'package:projet_fil_rouge/features/routes_brume/presentation/routes_state.dart';

import '../../../helpers/fausses_pieces.dart';

void main() {
  const existante = RouteBrume(
    id: 1,
    nature: NaturePeril.bete,
    peril: 17,
    usure: 3,
    renomPromis: 20,
  );
  late FausseRoutesRepository repository;

  setUp(() => repository = FausseRoutesRepository([existante]));

  RoutesCubit construire({Role role = Role.greffier}) => RoutesCubit(
    lireRoutes: LireRoutes(repository),
    ouvrirRoute: OuvrirRoute(repository, UtilisateurCourantSimule(role: role)),
  );

  blocTest<RoutesCubit, RoutesState>(
    'charger affiche le chargement, puis les routes',
    build: construire,
    act: (cubit) => cubit.charger(),
    expect: () => [
      const RoutesChargement(),
      const RoutesPret(routes: [existante]),
    ],
  );

  blocTest<RoutesCubit, RoutesState>(
    'ouvrir ajoute la route à la liste',
    build: construire,
    seed: () => const RoutesPret(routes: [existante]),
    act: (cubit) => cubit.ouvrir(
      nature: NaturePeril.faction,
      peril: 10,
      usure: 2,
      renomPromis: 8,
    ),
    expect: () => [
      isA<RoutesPret>()
          .having((s) => s.routes.length, 'nombre de routes', 2)
          .having((s) => s.routes.last.nature, 'nature', NaturePeril.faction)
          .having((s) => s.alerte, 'alerte', isNull),
    ],
  );

  blocTest<RoutesCubit, RoutesState>(
    'ouvrir un péril invalide affiche une alerte',
    build: construire,
    seed: () => const RoutesPret(routes: [existante]),
    act: (cubit) => cubit.ouvrir(
      nature: NaturePeril.faction,
      peril: 0,
      usure: 2,
      renomPromis: 8,
    ),
    expect: () => [
      isA<RoutesPret>()
          .having((s) => s.routes, 'routes', [existante])
          .having((s) => s.alerte, 'alerte', contains('péril')),
    ],
  );

  blocTest<RoutesCubit, RoutesState>(
    'ouvrir est refusé à un passeur : alerte, aucune route ajoutée',
    build: () => construire(role: Role.passeur),
    seed: () => const RoutesPret(routes: [existante]),
    act: (cubit) => cubit.ouvrir(
      nature: NaturePeril.faction,
      peril: 10,
      usure: 2,
      renomPromis: 8,
    ),
    expect: () => [
      isA<RoutesPret>()
          .having((s) => s.routes, 'routes', [existante])
          .having((s) => s.alerte, 'alerte', contains('Accès refusé')),
    ],
    verify: (_) => expect(repository.enregistrees, [existante]),
  );
}

// Tests du DemonstrationCubit avec blocTest : charger le jeu de démonstration.
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/demonstration/domain/entities/plan_de_demonstration.dart';
import 'package:projet_fil_rouge/features/demonstration/domain/usecases/charger_jeu_de_demonstration.dart';
import 'package:projet_fil_rouge/features/demonstration/presentation/demonstration_cubit.dart';
import 'package:projet_fil_rouge/features/demonstration/presentation/demonstration_state.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/nature_peril.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/route_brume.dart';

import '../../../helpers/fausses_pieces.dart';

void main() {
  final plan = PlanDeDemonstration(
    passeurs: const [
      PasseurDemo(pseudonyme: 'Corbeau-gris-01', voie: Voie.veneur),
    ],
    routes: const [
      RouteBrume(
        nature: NaturePeril.bete,
        peril: 17,
        usure: 3,
        renomPromis: 20,
      ),
    ],
    traversees: [
      TraverseeDemo(
        indexPasseur: 0,
        indexRoute: 0,
        eclat: 11,
        jugeLe: DateTime.utc(2026, 1, 2),
      ),
    ],
  );
  late FaussePasseursRepository passeurs;

  setUp(() => passeurs = FaussePasseursRepository());

  DemonstrationCubit construire(Role role) => DemonstrationCubit(
    chargerJeuDeDemonstration: ChargerJeuDeDemonstration(
      passeurs: passeurs,
      routes: FausseRoutesRepository(),
      traversees: FausseTraverseesRepository(passeurs),
      utilisateur: UtilisateurCourantSimule(role: role),
      source: FausseSourceDeDemonstration(plan),
    ),
  );

  blocTest<DemonstrationCubit, DemonstrationState>(
    'charger annonce le chargement, puis le résumé',
    build: () => construire(Role.greffier),
    act: (cubit) => cubit.charger(),
    expect: () => [
      const DemonstrationEnCours(),
      const DemonstrationChargee(
        ResumeDemonstration(passeurs: 1, routes: 1, traversees: 1),
      ),
    ],
  );

  blocTest<DemonstrationCubit, DemonstrationState>(
    'charger est refusé à un passeur',
    build: () => construire(Role.passeur),
    act: (cubit) => cubit.charger(),
    expect: () => [
      const DemonstrationEnCours(),
      isA<DemonstrationRefusee>().having(
        (s) => s.message,
        'message',
        contains('Accès refusé'),
      ),
    ],
    verify: (_) => expect(passeurs.enregistres, isEmpty),
  );

  blocTest<DemonstrationCubit, DemonstrationState>(
    'charger deux fois affiche un refus : le registre n’est plus vide',
    build: () => construire(Role.greffier),
    act: (cubit) async {
      await cubit.charger();
      await cubit.charger();
    },
    expect: () => [
      const DemonstrationEnCours(),
      const DemonstrationChargee(
        ResumeDemonstration(passeurs: 1, routes: 1, traversees: 1),
      ),
      const DemonstrationEnCours(),
      isA<DemonstrationRefusee>().having(
        (s) => s.message,
        'message',
        contains('vide'),
      ),
    ],
  );
}

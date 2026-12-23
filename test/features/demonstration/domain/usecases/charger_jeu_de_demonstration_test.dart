// Tests du cas d'usage ChargerJeuDeDemonstration : le plan est joué avec les vraies règles du jugement.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/erreur_metier.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/demonstration/domain/entities/plan_de_demonstration.dart';
import 'package:projet_fil_rouge/features/demonstration/domain/usecases/charger_jeu_de_demonstration.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/nature_peril.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/route_brume.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  final plan = PlanDeDemonstration(
    passeurs: const [
      PasseurDemo(
        pseudonyme: 'Corbeau-gris-01',
        voie: Voie.veneur,
        proprietaireId: 'pseudo-demo-1',
      ),
      PasseurDemo(pseudonyme: 'Lanterne-pale-02', voie: Voie.lanternier),
    ],
    routes: const [
      RouteBrume(
        nature: NaturePeril.bete,
        peril: 17,
        usure: 40,
        renomPromis: 20,
      ),
      RouteBrume(
        nature: NaturePeril.faction,
        peril: 10,
        usure: 2,
        renomPromis: 100,
      ),
    ],
    traversees: [
      TraverseeDemo(
        indexPasseur: 1,
        indexRoute: 0,
        eclat: 5,
        jugeLe: DateTime.utc(2026, 1, 2),
      ),
      TraverseeDemo(
        indexPasseur: 1,
        indexRoute: 1,
        eclat: 15,
        jugeLe: DateTime.utc(2026, 1, 3),
      ),
      TraverseeDemo(
        indexPasseur: 0,
        indexRoute: 1,
        eclat: 12,
        jugeLe: DateTime.utc(2026, 1, 4),
      ),
    ],
  );
  late FaussePasseursRepository passeurs;
  late FausseRoutesRepository routes;
  late FausseTraverseesRepository traversees;

  setUp(() {
    passeurs = FaussePasseursRepository();
    routes = FausseRoutesRepository();
    traversees = FausseTraverseesRepository(passeurs);
  });

  ChargerJeuDeDemonstration construire(Role role) => ChargerJeuDeDemonstration(
    passeurs: passeurs,
    routes: routes,
    traversees: traversees,
    utilisateur: UtilisateurCourantSimule(role: role),
    source: FausseSourceDeDemonstration(plan),
  );

  test('crée les passeurs, les routes et les traversées du plan', () async {
    final resume = await construire(Role.greffier)();

    expect(resume.passeurs, 2);
    expect(resume.routes, 2);
    expect(resume.traversees, 3);
    expect(passeurs.enregistres, hasLength(2));
    expect(routes.enregistrees, hasLength(2));
    expect(traversees.enregistrees.map((t) => t.jugeLe), [
      DateTime.utc(2026, 1, 2),
      DateTime.utc(2026, 1, 3),
      DateTime.utc(2026, 1, 4),
    ]);
  });

  test(
    'joue le plan avec les règles du jugement : usure, renom, rang',
    () async {
      await construire(Role.greffier)();

      final lanterne = (await passeurs.lireTous()).firstWhere(
        (p) => p.pseudonyme == 'Lanterne-pale-02',
      );
      final corbeau = (await passeurs.lireTous()).firstWhere(
        (p) => p.pseudonyme == 'Corbeau-gris-01',
      );
      // Lanternier : épuisé à la première traversée, repos accordé, puis rang 2 avec +6 de souffle.
      expect(
        (lanterne.rang, lanterne.renom, lanterne.souffleActuel),
        (2, 105, 22),
      );
      expect(
        (corbeau.rang, corbeau.renom, corbeau.souffleActuel),
        (2, 100, 40),
      );
      expect(corbeau.proprietaireId, 'pseudo-demo-1');
    },
  );

  test(
    'un passeur épuisé reçoit un repos avant d’être jugé de nouveau',
    () async {
      await construire(Role.greffier)();

      expect(traversees.enregistrees, hasLength(3));
      expect(traversees.enregistrees[1].soufflePerdu, 0);
    },
  );

  test('refuse de charger deux fois : le registre doit être vide', () async {
    final charger = construire(Role.greffier);
    await charger();

    await expectLater(
      charger(),
      throwsA(
        isA<ErreurMetier>().having((e) => e.code, 'code', 'registre_non_vide'),
      ),
    );
    expect(passeurs.enregistres, hasLength(2));
  });

  test('refuse un passeur et ne crée rien (test de refus)', () async {
    await expectLater(construire(Role.passeur)(), throwsA(isA<AccesRefuse>()));
    expect(passeurs.enregistres, isEmpty);
    expect(routes.enregistrees, isEmpty);
    expect(traversees.enregistrees, isEmpty);
  });
}

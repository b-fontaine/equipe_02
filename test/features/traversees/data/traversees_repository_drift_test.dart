// Tests du repository drift des traversées, sur une base SQLite en mémoire.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/features/passeurs/data/passeurs_repository_drift.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/routes_brume/data/routes_repository_drift.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/nature_peril.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/route_brume.dart';
import 'package:projet_fil_rouge/features/traversees/data/traversees_repository_drift.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/issue_traversee.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/traversee.dart';

void main() {
  late BaseDeDonnees base;
  late PasseursRepositoryDrift passeurs;
  late TraverseesRepositoryDrift repository;
  late Passeur passeur;
  late RouteBrume route;

  Traversee uneTraversee({int eclat = 11, DateTime? jugeLe}) => Traversee(
    passeurId: passeur.id!,
    routeId: route.id!,
    eclat: eclat,
    total: 17,
    issue: IssueTraversee.tenue,
    soufflePerdu: 0,
    renomGagne: 0,
    rangAvant: 1,
    rangApres: 1,
    jugeLe: jugeLe ?? DateTime.utc(2026, 12, 23, 9),
  );

  setUp(() async {
    base = BaseDeDonnees(NativeDatabase.memory());
    passeurs = PasseursRepositoryDrift(base);
    repository = TraverseesRepositoryDrift(base);
    passeur = await passeurs.ajouter(
      const Passeur(
        pseudonyme: 'Corbeau-gris',
        voie: Voie.veneur,
        rang: 1,
        renom: 0,
        souffleActuel: 30,
      ),
    );
    route = await RoutesRepositoryDrift(base).ajouter(
      const RouteBrume(
        nature: NaturePeril.bete,
        peril: 17,
        usure: 3,
        renomPromis: 20,
      ),
    );
  });
  tearDown(() => base.close());

  test(
    'enregistrerJugement renvoie la traversée avec son identifiant',
    () async {
      final creee = await repository.enregistrerJugement(
        uneTraversee(),
        passeur,
      );

      expect(creee.id, isNotNull);
      expect(creee, uneTraversee().copyWith(id: creee.id));
    },
  );

  test(
    'enregistrerJugement met à jour le passeur dans la même opération',
    () async {
      await repository.enregistrerJugement(
        uneTraversee(),
        passeur.copyWith(souffleActuel: 27, renom: 20),
      );

      final relu = await passeurs.lire(passeur.id!);
      expect(relu?.souffleActuel, 27);
      expect(relu?.renom, 20);
    },
  );

  test('lireToutes renvoie les plus récentes d’abord', () async {
    final ancienne = await repository.enregistrerJugement(
      uneTraversee(jugeLe: DateTime.utc(2026, 12, 1)),
      passeur,
    );
    final recente = await repository.enregistrerJugement(
      uneTraversee(jugeLe: DateTime.utc(2026, 12, 2)),
      passeur,
    );

    expect(await repository.lireToutes(), [recente, ancienne]);
  });

  test(
    'lire renvoie les issues des lunes franches telles qu’enregistrées',
    () async {
      for (final issue in [
        IssueTraversee.tenuePleineLune,
        IssueTraversee.rompueLuneNoire,
      ]) {
        await repository.enregistrerJugement(
          uneTraversee().copyWith(issue: issue),
          passeur,
        );
      }

      final issues = (await repository.lireToutes()).map((t) => t.issue);
      expect(
        issues,
        unorderedEquals([
          IssueTraversee.tenuePleineLune,
          IssueTraversee.rompueLuneNoire,
        ]),
      );
    },
  );

  test(
    'lireDuPasseur ne renvoie que ses traversées, les plus récentes d’abord',
    () async {
      final autre = await passeurs.ajouter(
        const Passeur(
          pseudonyme: 'Brume-07',
          voie: Voie.pisteur,
          rang: 1,
          renom: 0,
          souffleActuel: 22,
        ),
      );
      final ancienne = await repository.enregistrerJugement(
        uneTraversee(jugeLe: DateTime.utc(2026, 12, 1)),
        passeur,
      );
      final recente = await repository.enregistrerJugement(
        uneTraversee(jugeLe: DateTime.utc(2026, 12, 2)),
        passeur,
      );
      await repository.enregistrerJugement(
        uneTraversee().copyWith(passeurId: autre.id),
        autre,
      );

      expect(await repository.lireDuPasseur(passeur.id!), [recente, ancienne]);
    },
  );

  test('supprimer un passeur supprime ses traversées', () async {
    await repository.enregistrerJugement(uneTraversee(), passeur);

    await passeurs.supprimer(passeur.id!);

    expect(await repository.lireToutes(), isEmpty);
  });
}

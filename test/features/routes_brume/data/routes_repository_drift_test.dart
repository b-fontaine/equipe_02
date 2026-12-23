// Tests du repository drift des routes, sur une base SQLite en mémoire.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/features/routes_brume/data/routes_repository_drift.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/nature_peril.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/route_brume.dart';

void main() {
  late BaseDeDonnees base;
  late RoutesRepositoryDrift repository;

  const nouvelle = RouteBrume(
    nature: NaturePeril.bete,
    peril: 17,
    usure: 3,
    renomPromis: 20,
  );

  setUp(() {
    base = BaseDeDonnees(NativeDatabase.memory());
    repository = RoutesRepositoryDrift(base);
  });
  tearDown(() => base.close());

  test('ajouter renvoie la route avec son identifiant', () async {
    final creee = await repository.ajouter(nouvelle);

    expect(creee.id, isNotNull);
    expect(creee, nouvelle.copyWith(id: creee.id));
  });

  test('lireToutes renvoie les routes dans l’ordre d’ouverture', () async {
    final premiere = await repository.ajouter(nouvelle);
    final seconde = await repository.ajouter(
      nouvelle.copyWith(nature: NaturePeril.faction, peril: 10),
    );

    expect(await repository.lireToutes(), [premiere, seconde]);
  });

  test('lire renvoie la route, ou null si elle n’existe pas', () async {
    final creee = await repository.ajouter(nouvelle);

    expect(await repository.lire(creee.id!), creee);
    expect(await repository.lire(creee.id! + 1), isNull);
  });
}

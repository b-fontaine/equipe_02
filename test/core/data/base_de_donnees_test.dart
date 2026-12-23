// Test d'intégrité de la base sur une base SQLite en mémoire : schéma, clés étrangères, contraintes.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';

void main() {
  late BaseDeDonnees base;

  setUp(() => base = BaseDeDonnees(NativeDatabase.memory()));
  tearDown(() => base.close());

  test('chaque table déclarée existe dans la base créée', () async {
    final lignes = await base
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name NOT LIKE 'sqlite_%'",
        )
        .get();

    expect(
      lignes.map((l) => l.read<String>('name')),
      unorderedEquals(base.allTables.map((t) => t.actualTableName)),
    );
  });

  test('les clés étrangères sont activées', () async {
    final ligne = await base.customSelect('PRAGMA foreign_keys').getSingle();
    expect(ligne.read<int>('foreign_keys'), 1);
  });

  test('SQLite ne signale aucun défaut d’intégrité', () async {
    final integrite = await base
        .customSelect('PRAGMA integrity_check')
        .getSingle();
    final cles = await base.customSelect('PRAGMA foreign_key_check').get();

    expect(integrite.read<String>('integrity_check'), 'ok');
    expect(cles, isEmpty);
  });

  test('la table jets du squelette a disparu', () async {
    final lignes = await base
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'jets'",
        )
        .get();

    expect(lignes, isEmpty);
  });

  test(
    'la table routes a les colonnes attendues, en ASCII snake_case',
    () async {
      final colonnes = await base
          .customSelect('PRAGMA table_info(routes)')
          .get();

      expect(colonnes.map((c) => c.read<String>('name')), [
        'id',
        'nature',
        'peril',
        'usure',
        'renom_promis',
      ]);
    },
  );

  RoutesCompanion route({
    int peril = 17,
    int usure = 3,
    int renomPromis = 20,
  }) => RoutesCompanion.insert(
    nature: 'bete',
    peril: peril,
    usure: usure,
    renomPromis: renomPromis,
  );

  test('la base refuse un péril inférieur à 1', () async {
    await expectLater(
      base.into(base.routes).insert(route(peril: 0)),
      throwsA(isA<SqliteException>()),
    );
  });

  test('la base refuse une usure ou un renom promis négatif', () async {
    await expectLater(
      base.into(base.routes).insert(route(usure: -1)),
      throwsA(isA<SqliteException>()),
    );
    await expectLater(
      base.into(base.routes).insert(route(renomPromis: -1)),
      throwsA(isA<SqliteException>()),
    );
  });

  test(
    'la table passeurs a les colonnes attendues, en ASCII snake_case',
    () async {
      final colonnes = await base
          .customSelect('PRAGMA table_info(passeurs)')
          .get();

      expect(colonnes.map((c) => c.read<String>('name')), [
        'id',
        'pseudonyme',
        'voie',
        'rang',
        'renom',
        'souffle_actuel',
        'proprietaire_id',
      ]);
    },
  );

  test(
    'la table traversees a les colonnes attendues, en ASCII snake_case',
    () async {
      final colonnes = await base
          .customSelect('PRAGMA table_info(traversees)')
          .get();

      expect(colonnes.map((c) => c.read<String>('name')), [
        'id',
        'passeur_id',
        'route_id',
        'eclat',
        'total',
        'issue',
        'souffle_perdu',
        'renom_gagne',
        'rang_avant',
        'rang_apres',
        'juge_le',
      ]);
    },
  );

  Future<void> insererPasseurEtRoute() async {
    await base
        .into(base.passeurs)
        .insert(
          PasseursCompanion.insert(
            pseudonyme: 'Corbeau-gris',
            voie: 'veneur',
            rang: 1,
            renom: 0,
            souffleActuel: 30,
          ),
        );
    await base
        .into(base.routes)
        .insert(
          RoutesCompanion.insert(
            nature: 'bete',
            peril: 17,
            usure: 3,
            renomPromis: 20,
          ),
        );
  }

  TraverseesCompanion traversee({int passeurId = 1, int eclat = 11}) =>
      TraverseesCompanion.insert(
        passeurId: passeurId,
        routeId: 1,
        eclat: eclat,
        total: 17,
        issue: 'tenue',
        soufflePerdu: 0,
        renomGagne: 0,
        rangAvant: 1,
        rangApres: 1,
        jugeLe: DateTime.utc(2026, 12, 23),
      );

  test('la base refuse une traversée d’un passeur qui n’existe pas', () async {
    await insererPasseurEtRoute();

    await expectLater(
      base.into(base.traversees).insert(traversee(passeurId: 999)),
      throwsA(isA<SqliteException>()),
    );
  });

  test('la base refuse un éclat hors de 1 à 20', () async {
    await insererPasseurEtRoute();

    for (final eclat in [0, 21]) {
      await expectLater(
        base.into(base.traversees).insert(traversee(eclat: eclat)),
        throwsA(isA<SqliteException>()),
      );
    }
  });

  PasseursCompanion passeur({
    String pseudonyme = 'Corbeau-gris',
    int rang = 1,
  }) => PasseursCompanion.insert(
    pseudonyme: pseudonyme,
    voie: 'veneur',
    rang: rang,
    renom: 0,
    souffleActuel: 30,
  );

  test('la base refuse un rang hors de 1 à 5', () async {
    await expectLater(
      base.into(base.passeurs).insert(passeur(rang: 0)),
      throwsA(isA<SqliteException>()),
    );
    await expectLater(
      base.into(base.passeurs).insert(passeur(rang: 6)),
      throwsA(isA<SqliteException>()),
    );
  });

  test('la base refuse deux passeurs de même pseudonyme', () async {
    await base.into(base.passeurs).insert(passeur());

    await expectLater(
      base.into(base.passeurs).insert(passeur()),
      throwsA(isA<SqliteException>()),
    );
  });
}

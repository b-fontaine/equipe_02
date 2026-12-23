// Tests du repository drift des passeurs, sur une base SQLite en mémoire.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/features/passeurs/data/passeurs_repository_drift.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';

void main() {
  late BaseDeDonnees base;
  late PasseursRepositoryDrift repository;

  const nouveau = Passeur(
    pseudonyme: 'Corbeau-gris',
    voie: Voie.veneur,
    rang: 1,
    renom: 0,
    souffleActuel: 30,
    proprietaireId: 'pseudo-demo-1',
  );

  setUp(() {
    base = BaseDeDonnees(NativeDatabase.memory());
    repository = PasseursRepositoryDrift(base);
  });
  tearDown(() => base.close());

  test('ajouter renvoie le passeur avec son identifiant', () async {
    final cree = await repository.ajouter(nouveau);

    expect(cree.id, isNotNull);
    expect(cree, nouveau.copyWith(id: cree.id));
  });

  test('lireTous renvoie les passeurs dans l’ordre des pseudonymes', () async {
    await repository.ajouter(nouveau.copyWith(pseudonyme: 'Zéphyr-07'));
    await repository.ajouter(nouveau);

    final passeurs = await repository.lireTous();

    expect(passeurs.map((p) => p.pseudonyme), ['Corbeau-gris', 'Zéphyr-07']);
  });

  test(
    'conserve la voie, le propriétaire et l’absence de propriétaire',
    () async {
      await repository.ajouter(nouveau);
      await repository.ajouter(
        const Passeur(
          pseudonyme: 'Sans-fiche',
          voie: Voie.lanternier,
          rang: 1,
          renom: 0,
          souffleActuel: 16,
        ),
      );

      final passeurs = await repository.lireTous();

      expect(passeurs.map((p) => p.voie), [Voie.veneur, Voie.lanternier]);
      expect(passeurs.map((p) => p.proprietaireId), ['pseudo-demo-1', null]);
    },
  );

  test('existePseudonyme dit si le pseudonyme est déjà pris', () async {
    await repository.ajouter(nouveau);

    expect(await repository.existePseudonyme('Corbeau-gris'), isTrue);
    expect(await repository.existePseudonyme('Autre'), isFalse);
  });

  test('lire renvoie la fiche, ou null si elle n’existe pas', () async {
    final cree = await repository.ajouter(nouveau);

    expect(await repository.lire(cree.id!), cree);
    expect(await repository.lire(cree.id! + 1), isNull);
  });

  test('mettreAJour enregistre les nouvelles valeurs de la fiche', () async {
    final cree = await repository.ajouter(nouveau);

    await repository.mettreAJour(
      cree.copyWith(
        pseudonyme: 'Corbeau-blanc',
        rang: 2,
        renom: 120,
        souffleActuel: 12,
      ),
    );

    final relu = await repository.lire(cree.id!);
    expect(relu?.pseudonyme, 'Corbeau-blanc');
    expect(relu?.rang, 2);
    expect(relu?.renom, 120);
    expect(relu?.souffleActuel, 12);
    expect(relu?.proprietaireId, 'pseudo-demo-1');
  });

  test('supprimer retire la fiche et laisse les autres', () async {
    final cree = await repository.ajouter(nouveau);
    final autre = await repository.ajouter(
      nouveau.copyWith(pseudonyme: 'Brume-07'),
    );

    await repository.supprimer(cree.id!);

    expect(await repository.lireTous(), [autre]);
  });
}

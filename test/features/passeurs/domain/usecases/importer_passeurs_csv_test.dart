// Tests du cas d'usage ImporterPasseursCsv : lignes importées, lignes rejetées avec leur motif.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/erreur_metier.dart';
import 'package:projet_fil_rouge/core/domain/roles/require_role.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/importer_passeurs_csv.dart';

import '../../../../helpers/fausses_pieces.dart';

void main() {
  late FaussePasseursRepository repository;
  late FausseSelecteurDeFichierCsv selecteur;

  setUp(() {
    repository = FaussePasseursRepository();
    selecteur = FausseSelecteurDeFichierCsv();
  });

  ImporterPasseursCsv construire([Role role = Role.greffier]) =>
      ImporterPasseursCsv(
        repository,
        UtilisateurCourantSimule(role: role),
        selecteur,
      );

  Matcher refusAvecCode(String code) =>
      throwsA(isA<ErreurMetier>().having((e) => e.code, 'code', code));

  group('lignes valides', () {
    test('importe chaque ligne au rang 1 avec le souffle de sa voie', () async {
      final rapport = await construire().importerContenu(
        'pseudonyme,voie\nCorbeau-gris,veneur\nLanterne-pale,Lanternier\n',
      );

      expect(rapport.importes, 2);
      expect(rapport.rejetees, isEmpty);
      final passeurs = await repository.lireTous();
      expect(passeurs.map((p) => p.pseudonyme), [
        'Corbeau-gris',
        'Lanterne-pale',
      ]);
      expect(passeurs.map((p) => p.voie), [Voie.veneur, Voie.lanternier]);
      expect(passeurs.map((p) => (p.rang, p.renom)), [(1, 0), (1, 0)]);
      expect(passeurs.map((p) => p.souffleActuel), [30, 16]);
    });

    test(
      'accepte les colonnes dans un autre ordre et le point-virgule',
      () async {
        final rapport = await construire().importerContenu(
          'voie;pseudonyme\nheraut;Voix-claire',
        );

        expect(rapport.importes, 1);
        expect((await repository.lireTous()).single.voie, Voie.heraut);
      },
    );

    test('lit la colonne facultative proprietaire', () async {
      await construire().importerContenu(
        'pseudonyme,voie,proprietaire\nCorbeau-gris,veneur,pseudo-demo-1\nBrume-07,pisteur,',
      );

      final passeurs = await repository.lireTous();
      // Le repository trie par pseudonyme : Brume-07 (sans propriétaire) vient avant Corbeau-gris.
      expect(passeurs.map((p) => (p.pseudonyme, p.proprietaireId)), [
        ('Brume-07', null),
        ('Corbeau-gris', 'pseudo-demo-1'),
      ]);
    });
  });

  group('lignes rejetées, avec leur motif et leur numéro', () {
    Future<RapportImport> importer(String lignes) =>
        construire().importerContenu('pseudonyme,voie\n$lignes');

    test('une voie inconnue', () async {
      final rapport = await importer('Corbeau-gris,sorcier');

      expect(rapport.importes, 0);
      expect(rapport.rejetees, [
        const LigneRejetee(numero: 2, motif: 'voie inconnue « sorcier »'),
      ]);
    });

    test('un pseudonyme vide', () async {
      final rapport = await importer(',veneur');

      expect(rapport.rejetees.single.numero, 2);
      expect(rapport.rejetees.single.motif, contains('pseudonyme'));
    });

    test('un pseudonyme de plus de 40 caractères', () async {
      final rapport = await importer('${'x' * 41},veneur');

      expect(rapport.rejetees.single.motif, contains('40'));
    });

    test('un nombre de colonnes insuffisant', () async {
      final rapport = await importer('Corbeau-gris');

      expect(rapport.rejetees.single.motif, 'colonnes manquantes');
    });

    test('un pseudonyme déjà présent dans le registre', () async {
      await repository.ajouter(
        const Passeur(
          pseudonyme: 'Corbeau-gris',
          voie: Voie.veneur,
          rang: 1,
          renom: 0,
          souffleActuel: 30,
        ),
      );

      final rapport = await importer('Corbeau-gris,pisteur');

      expect(rapport.rejetees.single.motif, 'pseudonyme déjà pris');
      expect(await repository.lireTous(), hasLength(1));
    });

    test('un pseudonyme répété dans le fichier : seule la première ligne est gardée', () async {
      final rapport = await importer(
        'Corbeau-gris,veneur\nCorbeau-gris,pisteur',
      );

      expect(rapport.importes, 1);
      expect(rapport.rejetees, [
        const LigneRejetee(
          numero: 3,
          motif: 'pseudonyme répété dans le fichier',
        ),
      ]);
      expect((await repository.lireTous()).single.voie, Voie.veneur);
    });

    test('les lignes rejetées n’empêchent pas d’importer les autres', () async {
      final rapport = await importer(
        'Corbeau-gris,veneur\nBrume-07,sorcier\n\nZéphyr-03,heraut',
      );

      expect(rapport.importes, 2);
      expect(rapport.rejetees.map((l) => l.numero), [3]);
      expect(rapport.lignesLues, 3);
    });
  });

  group('fichier refusé en entier', () {
    test('un fichier vide', () async {
      await expectLater(
        construire().importerContenu('  \n'),
        refusAvecCode('fichier_vide'),
      );
    });

    test('un en-tête sans les colonnes pseudonyme et voie', () async {
      await expectLater(
        construire().importerContenu('nom,classe\nCorbeau-gris,veneur'),
        refusAvecCode('entete_invalide'),
      );
      expect(await repository.lireTous(), isEmpty);
    });

    test('un fichier plus gros que la taille maximale', () async {
      final gros = 'pseudonyme,voie\n${'Corbeau-gris,veneur\n' * 6000}';

      expect(gros.length, greaterThan(tailleMaximaleCsv));
      await expectLater(
        construire().importerContenu(gros),
        refusAvecCode('fichier_trop_gros'),
      );
      expect(await repository.lireTous(), isEmpty);
    });
  });

  group('droits et sélection du fichier', () {
    test('refuse un passeur et n’importe rien (test de refus)', () async {
      selecteur.contenu = 'pseudonyme,voie\nCorbeau-gris,veneur';

      await expectLater(
        construire(Role.passeur)(),
        throwsA(isA<AccesRefuse>()),
      );
      await expectLater(
        construire(Role.passeur).importerContenu('pseudonyme,voie\nA,veneur'),
        throwsA(isA<AccesRefuse>()),
      );
      expect(await repository.lireTous(), isEmpty);
    });

    test('call importe le fichier choisi', () async {
      selecteur.contenu = 'pseudonyme,voie\nCorbeau-gris,veneur';

      final rapport = await construire()();

      expect(rapport?.importes, 1);
    });

    test('call renvoie null quand le choix du fichier est annulé', () async {
      selecteur.contenu = null;

      expect(await construire()(), isNull);
      expect(await repository.lireTous(), isEmpty);
    });
  });
}

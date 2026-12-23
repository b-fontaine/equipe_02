// Tests de l'ImportCsvCubit avec blocTest : choisir un fichier, importer, lire le rapport.
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/usecases/importer_passeurs_csv.dart';
import 'package:projet_fil_rouge/features/passeurs/presentation/import_csv_cubit.dart';
import 'package:projet_fil_rouge/features/passeurs/presentation/import_csv_state.dart';

import '../../../helpers/fausses_pieces.dart';

void main() {
  late FaussePasseursRepository repository;
  late FausseSelecteurDeFichierCsv selecteur;

  setUp(() {
    repository = FaussePasseursRepository();
    selecteur = FausseSelecteurDeFichierCsv();
  });

  ImportCsvCubit construire([Role role = Role.greffier]) => ImportCsvCubit(
    importerPasseursCsv: ImporterPasseursCsv(
      repository,
      UtilisateurCourantSimule(role: role),
      selecteur,
    ),
  );

  blocTest<ImportCsvCubit, ImportCsvState>(
    'importer un fichier valide affiche le rapport',
    build: construire,
    setUp: () => selecteur.contenu =
        'pseudonyme,voie\nCorbeau-gris,veneur\nBrume-07,sorcier',
    act: (cubit) => cubit.importer(),
    expect: () => [
      const ImportEnCours(),
      const ImportTermine(
        RapportImport(
          importes: 1,
          rejetees: [
            LigneRejetee(numero: 3, motif: 'voie inconnue « sorcier »'),
          ],
        ),
      ),
    ],
  );

  blocTest<ImportCsvCubit, ImportCsvState>(
    'annuler le choix du fichier ne change rien',
    build: construire,
    act: (cubit) => cubit.importer(),
    expect: () => [const ImportEnCours(), const ImportAucun()],
    verify: (_) async => expect(await repository.lireTous(), isEmpty),
  );

  blocTest<ImportCsvCubit, ImportCsvState>(
    'importer un fichier sans en-tête valide affiche le refus',
    build: construire,
    setUp: () => selecteur.contenu = 'nom,classe\nA,veneur',
    act: (cubit) => cubit.importer(),
    expect: () => [
      const ImportEnCours(),
      isA<ImportRefuse>().having(
        (s) => s.message,
        'message',
        contains('pseudonyme'),
      ),
    ],
  );

  blocTest<ImportCsvCubit, ImportCsvState>(
    'importer est refusé à un passeur',
    build: () => construire(Role.passeur),
    setUp: () => selecteur.contenu = 'pseudonyme,voie\nCorbeau-gris,veneur',
    act: (cubit) => cubit.importer(),
    expect: () => [
      const ImportEnCours(),
      isA<ImportRefuse>().having(
        (s) => s.message,
        'message',
        contains('Accès refusé'),
      ),
    ],
    verify: (_) async => expect(await repository.lireTous(), isEmpty),
  );
}

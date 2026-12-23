// Étape « j'importe le fichier CSV » : appuie sur le bouton d'import du registre.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/gestes_ecran.dart';

/// Usage: j'importe le fichier CSV
Future<void> jimporteLeFichierCsv(WidgetTester tester) =>
    importerLeFichierCsvALEcran(tester);

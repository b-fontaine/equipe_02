// Étape « le fichier CSV contient {'…'} » : fixe le contenu du fichier que l'écran recevra (| sépare les lignes).
import 'package:flutter_test/flutter_test.dart';

import '../helpers/ouvrir_application.dart';

/// Usage: le fichier CSV contient {'pseudonyme,voie|Corbeau-gris,veneur'}
Future<void> leFichierCsvContient(WidgetTester tester, String lignes) async {
  choisirLeFichierCsv(lignes.replaceAll('|', '\n'));
}

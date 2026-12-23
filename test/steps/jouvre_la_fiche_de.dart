// Étape « j'ouvre la fiche de {'…'} » : ouvre la fiche depuis le registre.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/gestes_ecran.dart';

/// Usage: j'ouvre la fiche de {'Corbeau-gris'}
Future<void> jouvreLaFicheDe(WidgetTester tester, String pseudonyme) =>
    ouvrirLaFicheDe(tester, pseudonyme);

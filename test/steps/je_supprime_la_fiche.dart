// Étape « je supprime la fiche » : supprime la fiche ouverte, après confirmation.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/gestes_ecran.dart';

/// Usage: je supprime la fiche
Future<void> jeSupprimeLaFiche(WidgetTester tester) =>
    supprimerLaFicheALEcran(tester);

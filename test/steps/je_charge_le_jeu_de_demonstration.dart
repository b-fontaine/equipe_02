// Étape « je charge le jeu de démonstration » : appuie sur le bouton du registre vide.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/gestes_ecran.dart';

/// Usage: je charge le jeu de démonstration
Future<void> jeChargeLeJeuDeDemonstration(WidgetTester tester) =>
    chargerLeJeuDeDemonstrationALEcran(tester);

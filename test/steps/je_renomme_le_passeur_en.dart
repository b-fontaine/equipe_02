// Étape « je renomme le passeur en {'…'} » : modifie le pseudonyme depuis la fiche.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/gestes_ecran.dart';

/// Usage: je renomme le passeur en {'Corbeau-blanc'}
Future<void> jeRenommeLePasseurEn(WidgetTester tester, String pseudonyme) =>
    renommerLePasseurALEcran(tester, pseudonyme);

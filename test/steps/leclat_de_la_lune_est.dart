// Étape « l'éclat de la lune est {n} » : juge la traversée avec la règle pure.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/contexte_jugement.dart';

/// Usage: l'éclat de la lune est {11}
Future<void> leclatDeLaLuneEst(WidgetTester tester, num eclat) async {
  contexteJugement.juger(eclat.toInt());
}

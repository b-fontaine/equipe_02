// Étape « l'éclat de la lune est {n} » : juge la traversée via le cas d'usage.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/contexte_jugement.dart';

/// Usage: l'éclat de la lune est {11}
Future<void> leclatDeLaLuneEst(WidgetTester tester, num eclat) async {
  await contexteJugement.jugerAvecEclat(eclat.toInt());
}

// Étape « le total est {n} » : vérifie le total calculé.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/contexte_jugement.dart';

/// Usage: le total est {17}
Future<void> leTotalEst(WidgetTester tester, num totalAttendu) async {
  expect(contexteJugement.derniereTraversee?.total, totalAttendu.toInt());
}

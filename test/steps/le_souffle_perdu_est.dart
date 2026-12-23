// Étape « le souffle perdu est {n} ».
import 'package:flutter_test/flutter_test.dart';

import '../helpers/contexte_jugement.dart';

/// Usage: le souffle perdu est {3}
Future<void> leSoufflePerduEst(WidgetTester tester, num souffle) async {
  expect(contexteJugement.jugement.soufflePerdu, souffle);
}

// Étape « le souffle du passeur est {n} » : le souffle après la traversée.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/contexte_jugement.dart';

/// Usage: le souffle du passeur est {27}
Future<void> leSouffleDuPasseurEst(WidgetTester tester, num souffle) async {
  expect(contexteJugement.jugement.passeurApres.souffleActuel, souffle);
}

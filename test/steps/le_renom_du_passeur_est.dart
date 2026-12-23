// Étape « le renom du passeur est {n} » : le renom cumulé après la traversée.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/contexte_jugement.dart';

/// Usage: le renom du passeur est {70}
Future<void> leRenomDuPasseurEst(WidgetTester tester, num renom) async {
  expect(contexteJugement.jugement.passeurApres.renom, renom);
}

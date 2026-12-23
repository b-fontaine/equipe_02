// Étape « le rang du passeur est {n} » : le rang après la traversée.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/contexte_jugement.dart';

/// Usage: le rang du passeur est {2}
Future<void> leRangDuPasseurEst(WidgetTester tester, num rang) async {
  expect(contexteJugement.jugement.passeurApres.rang, rang);
}

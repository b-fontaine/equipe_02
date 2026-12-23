// Étape « le renom gagné est {n} ».
import 'package:flutter_test/flutter_test.dart';

import '../helpers/contexte_jugement.dart';

/// Usage: le renom gagné est {20}
Future<void> leRenomGagneEst(WidgetTester tester, num renom) async {
  expect(contexteJugement.jugement.renomGagne, renom);
}

// Étape « le total est {n} ».
import 'package:flutter_test/flutter_test.dart';

import '../helpers/contexte_jugement.dart';

/// Usage: le total est {17}
Future<void> leTotalEst(WidgetTester tester, num total) async {
  expect(contexteJugement.jugement.total, total);
}

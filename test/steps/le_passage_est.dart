// Étape « le passage est {'…'} » : compare le code de l'issue (tenue, rompue, tenue_pleine_lune, rompue_lune_noire).
import 'package:flutter_test/flutter_test.dart';

import '../helpers/contexte_jugement.dart';

/// Usage: le passage est {'tenue'}
Future<void> lePassageEst(WidgetTester tester, String issue) async {
  expect(contexteJugement.jugement.issue.code, issue);
}

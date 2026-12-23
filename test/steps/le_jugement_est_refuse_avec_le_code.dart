// Étape « le jugement est refusé avec le code {'…'} ».
import 'package:flutter_test/flutter_test.dart';

import '../helpers/contexte_jugement.dart';

/// Usage: le jugement est refusé avec le code {'passeur_epuise'}
Future<void> leJugementEstRefuseAvecLeCode(
  WidgetTester tester,
  String code,
) async {
  expect(contexteJugement.refus?.code, code);
}

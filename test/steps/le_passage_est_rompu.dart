// Étape « le passage est rompu » : vérifie que l'issue est rompue.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/issue_traversee.dart';

import '../helpers/contexte_jugement.dart';

/// Usage: le passage est rompu
Future<void> lePassageEstRompu(WidgetTester tester) async {
  expect(contexteJugement.derniereTraversee?.issue, IssueTraversee.rompue);
}

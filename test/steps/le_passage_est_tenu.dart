// Étape « le passage est tenu » : vérifie que l'issue est tenue.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/issue_traversee.dart';

import '../helpers/contexte_jugement.dart';

/// Usage: le passage est tenu
Future<void> lePassageEstTenu(WidgetTester tester) async {
  expect(contexteJugement.derniereTraversee?.issue, IssueTraversee.tenue);
}

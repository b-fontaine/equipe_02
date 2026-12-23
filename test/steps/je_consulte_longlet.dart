// Étape « je consulte l'onglet {'…'} » : choisit un onglet de la barre de navigation.
import 'package:flutter_test/flutter_test.dart';

/// Usage: je consulte l'onglet {'Routes'}
Future<void> jeConsulteLonglet(WidgetTester tester, String onglet) async {
  await tester.tap(find.text(onglet));
  await tester.pumpAndSettle();
}

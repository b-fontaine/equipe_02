// Étape « j'accorde un repos » : depuis la fiche d'un passeur épuisé, accorde le repos.
import 'package:flutter_test/flutter_test.dart';

/// Usage: j'accorde un repos
Future<void> jaccordeUnRepos(WidgetTester tester) async {
  await tester.tap(find.text('Accorder un repos'));
  await tester.pumpAndSettle();
}

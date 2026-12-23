// Tests des visuels de la fiche : jauges de souffle et de renom, statut du passeur.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/gestes_ecran.dart';
import '../../../helpers/ouvrir_application.dart';

void main() {
  Future<void> ouvrirLaFiche(WidgetTester tester, String voie) async {
    await ouvrirApplication(tester);
    await inscrirePasseurALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      libelleVoie: voie,
    );
    await ouvrirLaFicheDe(tester, 'Corbeau-gris');
  }

  testWidgets('la fiche montre la jauge de souffle et le statut prêt', (
    tester,
  ) async {
    await ouvrirLaFiche(tester, 'Veneur');

    expect(find.text('Souffle'), findsOneWidget);
    expect(find.text('30 / 30'), findsOneWidget);
    expect(find.text('Prêt à partir'), findsOneWidget);
  });

  testWidgets('la fiche montre la jauge de renom et le prochain rang', (
    tester,
  ) async {
    await ouvrirLaFiche(tester, 'Veneur');

    expect(find.text('Renom'), findsOneWidget);
    expect(find.text('Prochain rang à 100'), findsOneWidget);
  });

  testWidgets('la fiche porte la fiche du passeur en titre de section', (
    tester,
  ) async {
    await ouvrirLaFiche(tester, 'Héraut');

    expect(find.text('FICHE DU PASSEUR'), findsOneWidget);
    expect(find.byKey(const Key('medaillon_passeur')), findsOneWidget);
  });
}

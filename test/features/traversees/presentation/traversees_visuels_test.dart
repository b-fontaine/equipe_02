// Tests des visuels de l'écran des traversées : éclats rapides, verdict coloré, statistiques et filtres.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/gestes_ecran.dart';
import '../../../helpers/ouvrir_application.dart';

void main() {
  Future<void> preparer(WidgetTester tester) async {
    await ouvrirApplication(tester);
    await inscrirePasseurALEcran(
      tester,
      pseudonyme: 'Corbeau-gris',
      libelleVoie: 'Veneur',
    );
    await allerAuxRoutesALEcran(tester);
    await ouvrirUneRouteALEcran(
      tester,
      libelleNature: 'Bête',
      peril: 17,
      usure: 3,
      renomPromis: 20,
    );
    await allerAuxTraverseesALEcran(tester);
  }

  Future<void> juger(WidgetTester tester, int eclat) =>
      jugerUneTraverseeALEcran(
        tester,
        pseudonyme: 'Corbeau-gris',
        numeroRoute: 1,
        eclat: eclat,
      );

  testWidgets('un éclat rapide remplit le champ de saisie', (tester) async {
    await preparer(tester);

    await tester.tap(find.byKey(const Key('eclat_rapide_15')));
    await tester.pumpAndSettle();

    final champ = tester.widget<TextField>(
      find.byKey(const Key('champ_eclat')),
    );
    expect(champ.controller?.text, '15');
  });

  testWidgets('le verdict d’un passage tenu est teinté de sarcelle', (
    tester,
  ) async {
    await preparer(tester);

    await juger(tester, 11);

    expect(find.byKey(const Key('verdict_tenu')), findsOneWidget);
    expect(find.byKey(const Key('verdict_rompu')), findsNothing);
  });

  testWidgets('le verdict d’un passage rompu est teinté de cramoisi', (
    tester,
  ) async {
    await preparer(tester);

    await juger(tester, 10);

    expect(find.byKey(const Key('verdict_rompu')), findsOneWidget);
    expect(find.byKey(const Key('verdict_tenu')), findsNothing);
  });

  testWidgets('les statistiques comptent les jugements, les tenus et le taux', (
    tester,
  ) async {
    await preparer(tester);
    await juger(tester, 11);
    await juger(tester, 10);

    String valeur(String cle) =>
        tester.widget<Text>(find.byKey(Key(cle))).data!;
    expect(valeur('stat_jugements'), '2');
    expect(valeur('stat_tenus'), '1');
    expect(valeur('stat_reussite'), '50 %');
  });

  testWidgets('les filtres de l’historique gardent les tenus ou les rompus', (
    tester,
  ) async {
    await preparer(tester);
    await juger(tester, 11);
    await juger(tester, 10);
    final tenu = find.text('Éclat 11 · Total 17 · Passage tenu');
    final rompu = find.text('Éclat 10 · Total 16 · Passage rompu');
    expect(tenu, findsOneWidget);
    expect(rompu, findsOneWidget);

    await tester.tap(find.text('Rompus'));
    await tester.pumpAndSettle();
    expect(tenu, findsNothing);
    expect(rompu, findsOneWidget);

    await tester.tap(find.text('Tenus'));
    await tester.pumpAndSettle();
    expect(tenu, findsOneWidget);
    expect(rompu, findsNothing);

    await tester.tap(find.text('Tout'));
    await tester.pumpAndSettle();
    expect(tenu, findsOneWidget);
    expect(rompu, findsOneWidget);
  });
}

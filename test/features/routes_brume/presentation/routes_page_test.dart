// Tests de l'écran des routes : ouverture d'une route, refus au passeur et règles d'accessibilité.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';

import '../../../helpers/gestes_ecran.dart';
import '../../../helpers/ouvrir_application.dart';

void main() {
  testWidgets('aucune route n’est ouverte au départ', (tester) async {
    await ouvrirApplication(tester);

    await allerAuxRoutesALEcran(tester);

    expect(find.text('Aucune route ouverte.'), findsOneWidget);
  });

  testWidgets('une route ouverte apparaît avec ses caractéristiques', (
    tester,
  ) async {
    await ouvrirApplication(tester);
    await allerAuxRoutesALEcran(tester);

    await ouvrirUneRouteALEcran(
      tester,
      libelleNature: 'Bête',
      peril: 17,
      usure: 3,
      renomPromis: 20,
    );

    expect(
      find.text('Bête · Péril 17 · Usure 3 · Renom promis 20'),
      findsOneWidget,
    );
    expect(find.text('Aucune route ouverte.'), findsNothing);
  });

  testWidgets('un péril à 0 est refusé avec un message', (tester) async {
    await ouvrirApplication(tester);
    await allerAuxRoutesALEcran(tester);

    await ouvrirUneRouteALEcran(
      tester,
      libelleNature: 'Terrain',
      peril: 0,
      usure: 1,
      renomPromis: 5,
    );

    expect(find.textContaining('péril'), findsOneWidget);
    expect(find.text('Aucune route ouverte.'), findsOneWidget);
  });

  testWidgets('un passeur ne peut pas ouvrir de route', (tester) async {
    await ouvrirApplication(tester, role: Role.passeur);
    await allerAuxRoutesALEcran(tester);

    await ouvrirUneRouteALEcran(
      tester,
      libelleNature: 'Mirage',
      peril: 12,
      usure: 2,
      renomPromis: 6,
    );

    expect(
      find.text('Accès refusé : action réservée au rôle Greffier.'),
      findsOneWidget,
    );
    expect(find.text('Aucune route ouverte.'), findsOneWidget);
  });

  testWidgets('l’écran des routes respecte les règles d’accessibilité', (
    tester,
  ) async {
    await ouvrirApplication(tester);
    await allerAuxRoutesALEcran(tester);
    await ouvrirUneRouteALEcran(
      tester,
      libelleNature: 'Faction',
      peril: 10,
      usure: 2,
      renomPromis: 8,
    );

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  });
}

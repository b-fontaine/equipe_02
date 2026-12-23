import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/gestes_ecran.dart';
import '../../../helpers/ouvrir_application.dart';

void main() {
  testWidgets('les commandes restent utilisables sur un écran étroit', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await ouvrirApplication(tester);
    await allerAuxTraverseesALEcran(tester);

    await tester.ensureVisible(find.byKey(const Key('eclat_rapide_15')));
    await tester.tap(find.byKey(const Key('eclat_rapide_15')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('champ_eclat')))
          .controller
          ?.text,
      '15',
    );

    await tester.ensureVisible(find.text('Rompus'));
    await tester.tap(find.text('Rompus'));
    await tester.pumpAndSettle();
    expect(find.text('Aucune traversée jugée.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

// Étape « une route de nature {'…'} avec un péril de {n}, une usure de {n} et un renom promis de {n} ».
import 'package:flutter_test/flutter_test.dart';

import '../helpers/contexte_jugement.dart';

/// Usage: une route de nature {'bete'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
Future<void> uneRouteDeNatureAvecUnPerilDeUneUsureDeEtUnRenomPromisDe(
  WidgetTester tester,
  String nature,
  num peril,
  num usure,
  num renomPromis,
) async {
  contexteJugement.definirRoute(
    nature: nature,
    peril: peril.toInt(),
    usure: usure.toInt(),
    renomPromis: renomPromis.toInt(),
  );
}

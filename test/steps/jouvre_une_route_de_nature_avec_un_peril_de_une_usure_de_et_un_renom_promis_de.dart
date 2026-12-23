// Étape « j'ouvre une route de nature {'…'} avec un péril de {n}, une usure de {n} et un renom promis de {n} ».
import 'package:flutter_test/flutter_test.dart';

import '../helpers/gestes_ecran.dart';

/// Usage: j'ouvre une route de nature {'Bête'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
Future<void> jouvreUneRouteDeNatureAvecUnPerilDeUneUsureDeEtUnRenomPromisDe(
  WidgetTester tester,
  String nature,
  num peril,
  num usure,
  num renomPromis,
) => ouvrirUneRouteALEcran(
  tester,
  libelleNature: nature,
  peril: peril.toInt(),
  usure: usure.toInt(),
  renomPromis: renomPromis.toInt(),
);

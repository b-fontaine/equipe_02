// Étape « je juge le passeur {'…'} sur la route {n} avec un éclat de {n} » : juge depuis l'onglet des traversées.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/gestes_ecran.dart';

/// Usage: je juge le passeur {'Corbeau-gris'} sur la route {1} avec un éclat de {11}
Future<void> jeJugeLePasseurSurLaRouteAvecUnEclatDe(
  WidgetTester tester,
  String pseudonyme,
  num route,
  num eclat,
) => jugerUneTraverseeALEcran(
  tester,
  pseudonyme: pseudonyme,
  numeroRoute: route.toInt(),
  eclat: eclat.toInt(),
);

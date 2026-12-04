// Étape « une route de nature {'…'} avec un péril de {n} ».
import 'package:flutter_test/flutter_test.dart';

import '../helpers/contexte_jugement.dart';

/// Usage: une route de nature {'bete'} avec un péril de {17}
Future<void> uneRouteDeNatureAvecUnPerilDe(
  WidgetTester tester,
  String nature,
  num peril,
) async {
  contexteJugement.definirRoute(nature, peril.toInt());
}

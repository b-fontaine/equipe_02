// Étape « un passeur de la voie {'…'} au rang {n} avec {n} de souffle et {n} de renom ».
import 'package:flutter_test/flutter_test.dart';

import '../helpers/contexte_jugement.dart';

/// Usage: un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {0} de renom
Future<void> unPasseurDeLaVoieAuRangAvecDeSouffleEtDeRenom(
  WidgetTester tester,
  String voie,
  num rang,
  num souffle,
  num renom,
) async {
  contexteJugement.definirPasseur(
    voie: voie,
    rang: rang.toInt(),
    souffle: souffle.toInt(),
    renom: renom.toInt(),
  );
}

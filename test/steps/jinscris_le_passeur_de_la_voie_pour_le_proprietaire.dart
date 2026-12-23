// Étape « j'inscris le passeur {'…'} de la voie {'…'} pour le propriétaire {'…'} » : inscrit une fiche possédée.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/gestes_ecran.dart';

/// Usage: j'inscris le passeur {'Corbeau-gris'} de la voie {'Veneur'} pour le propriétaire {'pseudo-demo-1'}
Future<void> jinscrisLePasseurDeLaVoiePourLeProprietaire(
  WidgetTester tester,
  String pseudonyme,
  String voie,
  String proprietaire,
) => inscrirePasseurALEcran(
  tester,
  pseudonyme: pseudonyme,
  libelleVoie: voie,
  proprietaire: proprietaire,
);

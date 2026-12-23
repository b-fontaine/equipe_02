// Étape « j'inscris le passeur {'…'} de la voie {'…'} » : remplit et valide le formulaire.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/gestes_ecran.dart';

/// Usage: j'inscris le passeur {'Corbeau-gris'} de la voie {'Veneur'}
Future<void> jinscrisLePasseurDeLaVoie(
  WidgetTester tester,
  String pseudonyme,
  String voie,
) => inscrirePasseurALEcran(tester, pseudonyme: pseudonyme, libelleVoie: voie);

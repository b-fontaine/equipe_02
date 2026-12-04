// Étape « un veneur de rang {n} » : prépare un veneur fictif pour le scénario.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/voie.dart';

import '../helpers/contexte_jugement.dart';

/// Usage: un veneur de rang {1}
Future<void> unVeneurDeRang(WidgetTester tester, num rang) async {
  contexteJugement.definirPasseur(Voie.veneur, rang.toInt());
  addTearDown(contexteJugement.reinitialiser);
}

// Étape « un héraut de rang {n} » : prépare un héraut fictif pour le scénario.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/voie.dart';

import '../helpers/contexte_jugement.dart';

/// Usage: un héraut de rang {1}
Future<void> unHerautDeRang(WidgetTester tester, num rang) async {
  contexteJugement.definirPasseur(Voie.heraut, rang.toInt());
  addTearDown(contexteJugement.reinitialiser);
}

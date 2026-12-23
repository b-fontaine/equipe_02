// Étape « je suis connecté comme {'…'} » : choisit le rôle dans le sélecteur de la barre de titre.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/gestes_ecran.dart';

/// Usage: je suis connecté comme {'Passeur'}
Future<void> jeSuisConnecteComme(WidgetTester tester, String role) =>
    choisirLeRoleALEcran(tester, role);

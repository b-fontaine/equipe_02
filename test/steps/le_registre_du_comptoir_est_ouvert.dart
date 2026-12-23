// Étape « le registre du comptoir est ouvert » : affiche l'application sur une base vide.
import 'package:flutter_test/flutter_test.dart';

import '../helpers/ouvrir_application.dart';

/// Usage: le registre du comptoir est ouvert
Future<void> leRegistreDuComptoirEstOuvert(WidgetTester tester) =>
    ouvrirApplication(tester);

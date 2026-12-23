// Ouvre l'application complète sur une base en mémoire, pour les tests d'écran.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/app.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';

Future<void> ouvrirApplication(WidgetTester tester) async {
  await sl.reset();
  configurerDependances(base: BaseDeDonnees(NativeDatabase.memory()));
  addTearDown(sl.reset);
  await tester.pumpWidget(const App());
  await tester.pumpAndSettle();
}

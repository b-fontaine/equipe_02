// Ouvre l'application complète sur une base en mémoire, pour les tests d'écran.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/app.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/di/injection.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/services/selecteur_de_fichier_csv.dart';

import 'fausses_pieces.dart';

/// Le rôle de départ est `greffier` : c'est lui qui tient le registre.
/// Le fichier CSV « choisi » à l'écran est [contenuCsv] (null : le choix est annulé) ;
/// il peut être changé ensuite avec [choisirLeFichierCsv].
Future<void> ouvrirApplication(
  WidgetTester tester, {
  Role role = Role.greffier,
  String? contenuCsv,
}) async {
  await sl.reset();
  configurerDependances(
    base: BaseDeDonnees(NativeDatabase.memory()),
    selecteurCsv: FausseSelecteurDeFichierCsv(contenuCsv),
  );
  sl<UtilisateurCourantSimule>().role = role;
  addTearDown(sl.reset);
  await tester.pumpWidget(const App());
  await tester.pumpAndSettle();
}

/// Fixe le contenu du fichier CSV que l'écran recevra au prochain choix de fichier.
void choisirLeFichierCsv(String? contenu) {
  (sl<SelecteurDeFichierCsv>() as FausseSelecteurDeFichierCsv).contenu =
      contenu;
}

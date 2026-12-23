// Test d'intégration du jeu de démonstration : la graine fixe, jouée sur une vraie base en mémoire.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/core/data/base_de_donnees.dart';
import 'package:projet_fil_rouge/core/domain/roles/role.dart';
import 'package:projet_fil_rouge/core/domain/roles/utilisateur_courant.dart';
import 'package:projet_fil_rouge/features/demonstration/data/source_de_demonstration_graine.dart';
import 'package:projet_fil_rouge/features/demonstration/domain/usecases/charger_jeu_de_demonstration.dart';
import 'package:projet_fil_rouge/features/passeurs/data/passeurs_repository_drift.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/passeur.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/regles/rang.dart';
import 'package:projet_fil_rouge/features/routes_brume/data/routes_repository_drift.dart';
import 'package:projet_fil_rouge/features/traversees/data/traversees_repository_drift.dart';
import 'package:projet_fil_rouge/features/traversees/domain/entities/traversee.dart';

void main() {
  Future<(List<Passeur>, List<Traversee>)> charger() async {
    final base = BaseDeDonnees(NativeDatabase.memory());
    addTearDown(base.close);
    final passeurs = PasseursRepositoryDrift(base);
    final traversees = TraverseesRepositoryDrift(base);
    await ChargerJeuDeDemonstration(
      passeurs: passeurs,
      routes: RoutesRepositoryDrift(base),
      traversees: traversees,
      utilisateur: UtilisateurCourantSimule(role: Role.greffier),
      source: SourceDeDemonstrationGraine(),
    )();
    return (await passeurs.lireTous(), await traversees.lireToutes());
  }

  test(
    'charge 60 passeurs et 600 traversées cohérents avec les règles',
    () async {
      final (passeurs, traversees) = await charger();

      expect(passeurs, hasLength(60));
      expect(traversees, hasLength(600));
      for (final passeur in passeurs) {
        final siennes = traversees.where((t) => t.passeurId == passeur.id);
        expect(passeur.rang, rangPourRenom(passeur.renom));
        expect(passeur.renom, siennes.fold<int>(0, (s, t) => s + t.renomGagne));
        expect(
          passeur.souffleActuel,
          inInclusiveRange(0, passeur.voie.souffleMaximum(passeur.rang)),
        );
      }
    },
  );

  test('deux chargements donnent exactement les mêmes données', () async {
    final premier = await charger();
    final second = await charger();

    expect(second.$1, premier.$1);
    expect(second.$2, premier.$2);
  });

  test('la démonstration fait vivre le registre : des rangs variés et des épuisés possibles', () async {
    final (passeurs, _) = await charger();

    expect(passeurs.map((p) => p.rang).toSet().length, greaterThan(1));
  });
}

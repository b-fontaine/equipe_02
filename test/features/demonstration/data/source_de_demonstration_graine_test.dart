// Tests de la source de démonstration : 4 voies, 60 passeurs, 3 saisons, 30 routes, 600 traversées, graine fixe.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/demonstration/data/source_de_demonstration_graine.dart';
import 'package:projet_fil_rouge/features/demonstration/domain/entities/plan_de_demonstration.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/entities/voie.dart';

void main() {
  late PlanDeDemonstration plan;

  setUp(() => plan = SourceDeDemonstrationGraine().creer());

  test('crée 60 passeurs, 30 routes et 600 traversées', () {
    expect(plan.passeurs, hasLength(60));
    expect(plan.routes, hasLength(30));
    expect(plan.traversees, hasLength(600));
  });

  test('répartit les passeurs sur les quatre voies, 15 chacune', () {
    for (final voie in Voie.values) {
      expect(plan.passeurs.where((p) => p.voie == voie), hasLength(15));
    }
  });

  test(
    'donne des pseudonymes uniques, de 1 à 40 caractères, sans nom de personne',
    () {
      final pseudonymes = plan.passeurs.map((p) => p.pseudonyme).toList();

      expect(pseudonymes.toSet(), hasLength(60));
      for (final pseudonyme in pseudonymes) {
        expect(pseudonyme.length, inInclusiveRange(1, 40));
        expect(
          pseudonyme,
          matches(RegExp(r'^[A-Za-zÀ-ÿ]+-[A-Za-zÀ-ÿ]+-\d{2}$')),
        );
      }
    },
  );

  test(
    'un seul passeur appartient à l’utilisateur simulé de démonstration',
    () {
      final possedes = plan.passeurs.where((p) => p.proprietaireId != null);

      expect(possedes.map((p) => p.proprietaireId), ['pseudo-demo-1']);
    },
  );

  test('crée des routes valides pour les quatre natures', () {
    for (final route in plan.routes) {
      expect(route.peril, greaterThanOrEqualTo(1));
      expect(route.usure, greaterThanOrEqualTo(0));
      expect(route.renomPromis, greaterThanOrEqualTo(0));
    }
    expect(plan.routes.map((r) => r.nature).toSet(), hasLength(4));
  });

  test(
    'étale les traversées sur trois saisons de 200, dans l’ordre du temps',
    () {
      final dates = plan.traversees.map((t) => t.jugeLe).toList();

      expect([...dates]..sort(), dates);
      for (final (saison, debut) in [
        (1, DateTime.utc(2026, 1, 1)),
        (2, DateTime.utc(2026, 5, 1)),
        (3, DateTime.utc(2026, 9, 1)),
      ]) {
        final fin = DateTime.utc(debut.year, debut.month + 4, 1);
        final dansLaSaison = dates.where(
          (d) => !d.isBefore(debut) && d.isBefore(fin),
        );
        expect(dansLaSaison, hasLength(200), reason: 'saison $saison');
      }
      expect(dates.every((d) => d.isUtc), isTrue);
    },
  );

  test('chaque traversée désigne un passeur et une route du plan, avec un éclat de 1 à 20', () {
    for (final t in plan.traversees) {
      expect(t.indexPasseur, inInclusiveRange(0, 59));
      expect(t.indexRoute, inInclusiveRange(0, 29));
      expect(t.eclat, inInclusiveRange(1, 20));
    }
  });

  test('la même graine donne toujours le même plan', () {
    expect(SourceDeDemonstrationGraine().creer(), plan);
    expect(SourceDeDemonstrationGraine(graine: 7).creer(), isNot(plan));
  });
}

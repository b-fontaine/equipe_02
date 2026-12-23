// Tests de la règle 6 : le rang suit le renom cumulé, aux seuils 100, 300, 600 et 1000.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/passeurs/domain/regles/rang.dart';

void main() {
  group('rangPourRenom', () {
    for (final (renom, rang) in [
      (0, 1),
      (99, 1),
      (100, 2),
      (299, 2),
      (300, 3),
      (599, 3),
      (600, 4),
      (999, 4),
      (1000, 5),
      (5000, 5),
    ]) {
      test('un renom de $renom donne le rang $rang', () {
        expect(rangPourRenom(renom), rang);
      });
    }
  });

  group('renomAvantProchainRang', () {
    for (final (renom, reste) in [
      (0, 100),
      (99, 1),
      (100, 200),
      (299, 1),
      (999, 1),
      (1000, null),
      (1500, null),
    ]) {
      test('un renom de $renom : $reste avant le prochain rang', () {
        expect(renomAvantProchainRang(renom), reste);
      });
    }
  });

  group('progressionVersProchainRang', () {
    for (final (renom, progression) in [
      (0, 0.0),
      (50, 0.5),
      (100, 0.0),
      (200, 0.5),
      (450, 0.5),
      (1000, 1.0),
      (5000, 1.0),
    ]) {
      test('un renom de $renom : $progression', () {
        expect(progressionVersProchainRang(renom), progression);
      });
    }
  });

  group('vaChangerDeRang', () {
    for (final (renom, attendu) in [
      (0, false),
      (79, false),
      (80, true),
      (99, true),
      (100, false),
      (280, true),
      (979, false),
      (980, true),
      (1000, false),
    ]) {
      test('un renom de $renom : $attendu', () {
        expect(vaChangerDeRang(renom), attendu);
      });
    }
  });
}

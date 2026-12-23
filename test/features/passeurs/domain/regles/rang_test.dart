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
}

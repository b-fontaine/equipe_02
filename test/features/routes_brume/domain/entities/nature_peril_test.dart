// Tests des natures de péril : lecture d'un code.
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_fil_rouge/features/routes_brume/domain/entities/nature_peril.dart';

void main() {
  test('les quatre natures de péril existent', () {
    expect(NaturePeril.values.map((n) => n.name), [
      'bete',
      'terrain',
      'mirage',
      'faction',
    ]);
  });

  test('depuisCode retrouve la nature, sans tenir compte de la casse', () {
    expect(NaturePeril.depuisCode(' Faction '), NaturePeril.faction);
  });

  test('depuisCode renvoie null pour un code inconnu', () {
    expect(NaturePeril.depuisCode('dragon'), isNull);
  });
}

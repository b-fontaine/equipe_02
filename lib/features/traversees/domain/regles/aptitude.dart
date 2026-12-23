// Aptitude d'une voie face à une nature de péril : 5 dans sa spécialité, 0 ou 1 ailleurs.
import '../../../passeurs/domain/entities/voie.dart';
import '../../../routes_brume/domain/entities/nature_peril.dart';

int aptitudePour(Voie voie, NaturePeril nature) => switch ((voie, nature)) {
  (Voie.veneur, NaturePeril.bete) => 5,
  (Voie.veneur, NaturePeril.terrain) => 1,
  (Voie.veneur, _) => 0,
  (Voie.pisteur, NaturePeril.bete) => 1,
  (Voie.pisteur, NaturePeril.terrain) => 5,
  (Voie.pisteur, _) => 0,
  (Voie.lanternier, NaturePeril.mirage) => 5,
  (Voie.lanternier, NaturePeril.bete) => 0,
  (Voie.lanternier, _) => 1,
  (Voie.heraut, NaturePeril.faction) => 5,
  (Voie.heraut, NaturePeril.terrain) => 0,
  (Voie.heraut, _) => 1,
};

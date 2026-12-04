// Les quatre voies des passeurs, leurs aptitudes et leurs caractéristiques de souffle.
import 'nature_peril.dart';

enum Voie {
  veneur(
    souffleRang1: 30,
    gainSouffleParRang: 10,
    aptitudeBete: 5,
    aptitudeTerrain: 1,
    aptitudeMirage: 0,
    aptitudeFaction: 0,
  ),
  pisteur(
    souffleRang1: 22,
    gainSouffleParRang: 8,
    aptitudeBete: 1,
    aptitudeTerrain: 5,
    aptitudeMirage: 0,
    aptitudeFaction: 0,
  ),
  lanternier(
    souffleRang1: 16,
    gainSouffleParRang: 6,
    aptitudeBete: 0,
    aptitudeTerrain: 1,
    aptitudeMirage: 5,
    aptitudeFaction: 1,
  ),
  heraut(
    souffleRang1: 24,
    gainSouffleParRang: 8,
    aptitudeBete: 1,
    aptitudeTerrain: 0,
    aptitudeMirage: 1,
    aptitudeFaction: 5,
  );

  const Voie({
    required this.souffleRang1,
    required this.gainSouffleParRang,
    required this.aptitudeBete,
    required this.aptitudeTerrain,
    required this.aptitudeMirage,
    required this.aptitudeFaction,
  });

  final int souffleRang1;
  final int gainSouffleParRang;
  final int aptitudeBete;
  final int aptitudeTerrain;
  final int aptitudeMirage;
  final int aptitudeFaction;

  int aptitudePour(NaturePeril nature) => switch (nature) {
    NaturePeril.bete => aptitudeBete,
    NaturePeril.terrain => aptitudeTerrain,
    NaturePeril.mirage => aptitudeMirage,
    NaturePeril.faction => aptitudeFaction,
  };

  int souffleMaximum(int rang) =>
      souffleRang1 + (rang - 1) * gainSouffleParRang;
}

// Les quatre voies des passeurs : souffle de départ et souffle gagné à chaque rang.

enum Voie {
  veneur(souffleRang1: 30, gainSouffleParRang: 10),
  pisteur(souffleRang1: 22, gainSouffleParRang: 8),
  lanternier(souffleRang1: 16, gainSouffleParRang: 6),
  heraut(souffleRang1: 24, gainSouffleParRang: 8);

  const Voie({required this.souffleRang1, required this.gainSouffleParRang});

  /// Souffle d'un passeur de cette voie au rang 1.
  final int souffleRang1;

  /// Souffle maximum gagné à chaque nouveau rang.
  final int gainSouffleParRang;

  /// Souffle maximum d'un passeur de cette voie au [rang] donné.
  int souffleMaximum(int rang) =>
      souffleRang1 + (rang - 1) * gainSouffleParRang;

  /// La voie portant ce code (casse et espaces ignorés), ou null si le code est inconnu.
  static Voie? depuisCode(String code) {
    final propre = code.trim().toLowerCase();
    for (final voie in values) {
      if (voie.name == propre) return voie;
    }
    return null;
  }
}

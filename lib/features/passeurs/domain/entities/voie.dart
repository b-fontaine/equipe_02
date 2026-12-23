// Les quatre voies des passeurs, et le souffle de départ de chacune.

enum Voie {
  veneur(souffleRang1: 30),
  pisteur(souffleRang1: 22),
  lanternier(souffleRang1: 16),
  heraut(souffleRang1: 24);

  const Voie({required this.souffleRang1});

  /// Souffle d'un passeur de cette voie au rang 1.
  final int souffleRang1;

  /// La voie portant ce code (casse et espaces ignorés), ou null si le code est inconnu.
  static Voie? depuisCode(String code) {
    final propre = code.trim().toLowerCase();
    for (final voie in values) {
      if (voie.name == propre) return voie;
    }
    return null;
  }
}

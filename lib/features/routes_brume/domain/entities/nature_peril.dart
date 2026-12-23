// Les quatre natures de péril d'une route, qui décident de l'aptitude d'une voie.

enum NaturePeril {
  bete,
  terrain,
  mirage,
  faction;

  /// La nature portant ce code (casse et espaces ignorés), ou null si le code est inconnu.
  static NaturePeril? depuisCode(String code) {
    final propre = code.trim().toLowerCase();
    for (final nature in values) {
      if (nature.name == propre) return nature;
    }
    return null;
  }
}

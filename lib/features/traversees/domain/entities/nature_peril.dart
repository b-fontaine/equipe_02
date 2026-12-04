// Les quatre natures de péril d'une route de brume (codes fixés par l'énoncé).

enum NaturePeril {
  bete,
  terrain,
  mirage,
  faction;

  static NaturePeril depuisCode(String code) => switch (code) {
    'bete' => NaturePeril.bete,
    'terrain' => NaturePeril.terrain,
    'mirage' => NaturePeril.mirage,
    'faction' => NaturePeril.faction,
    _ => throw ArgumentError.value(code, 'code', 'Nature de péril inconnue'),
  };
}

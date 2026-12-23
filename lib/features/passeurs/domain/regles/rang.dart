// Règle 6 : le rang suit le renom cumulé, aux seuils 100, 300, 600 et 1000.

/// Renom à cumuler pour atteindre le rang 2, 3, 4 puis 5.
const seuilsDeRang = [100, 300, 600, 1000];

/// Un passeur qui manque de ce renom ou moins pour le prochain rang « va changer de rang ».
const renomProcheDuRang = 20;

/// Rang d'un passeur qui a cumulé [renom] points de renom.
int rangPourRenom(int renom) => switch (renom) {
  >= 1000 => 5,
  >= 600 => 4,
  >= 300 => 3,
  >= 100 => 2,
  _ => 1,
};

/// Renom qui manque pour le prochain rang, ou null au rang maximum.
int? renomAvantProchainRang(int renom) {
  for (final seuil in seuilsDeRang) {
    if (renom < seuil) return seuil - renom;
  }
  return null;
}

double progressionVersProchainRang(int renom) {
  var precedent = 0;
  for (final seuil in seuilsDeRang) {
    if (renom < seuil) {
      return ((renom - precedent) / (seuil - precedent)).clamp(0.0, 1.0);
    }
    precedent = seuil;
  }
  return 1;
}

/// Vrai si le passeur est à [renomProcheDuRang] points de renom ou moins du prochain rang.
bool vaChangerDeRang(int renom) {
  final reste = renomAvantProchainRang(renom);
  return reste != null && reste <= renomProcheDuRang;
}

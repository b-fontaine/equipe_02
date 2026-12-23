// Règle 6 : le rang suit le renom cumulé, aux seuils 100, 300, 600 et 1000.

/// Rang d'un passeur qui a cumulé [renom] points de renom.
int rangPourRenom(int renom) => switch (renom) {
  >= 1000 => 5,
  >= 600 => 4,
  >= 300 => 3,
  >= 100 => 2,
  _ => 1,
};

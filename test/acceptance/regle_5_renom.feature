# language: fr
# Cas d'acceptation relus et approuvés par l'équipe (23/12/2026).
# Si un cas échoue, on corrige le code, jamais le cas.
# Renom gagné : promis si tenu ; promis x 3 / 2 à la pleine lune ; promis / 4 si rompu ou lune noire. Arrondi à l'inférieur.
Fonctionnalité: Règle 5 : le renom gagné et cumulé

  Scénario: un passage tenu rapporte le renom promis
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {11}
    Alors le renom gagné est {20}
    Et le renom du passeur est {20}

  Scénario: une pleine lune rapporte une fois et demie le renom promis
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {20}
    Alors le renom gagné est {30}

  Scénario: la pleine lune arrondit à l'inférieur
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {17}, une usure de {3} et un renom promis de {25}
    Quand l'éclat de la lune est {20}
    Alors le renom gagné est {37}

  Scénario: un passage rompu rapporte le quart du renom promis
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {30}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {10}
    Alors le renom gagné est {5}

  Scénario: le quart arrondit à l'inférieur
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {30}, une usure de {3} et un renom promis de {7}
    Quand l'éclat de la lune est {10}
    Alors le renom gagné est {1}

  Scénario: une lune noire rapporte aussi le quart du renom promis
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {2}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {1}
    Alors le renom gagné est {5}

  Scénario: le renom gagné s'ajoute au renom déjà cumulé
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {50} de renom
    Et une route de nature {'bete'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {11}
    Alors le renom du passeur est {70}

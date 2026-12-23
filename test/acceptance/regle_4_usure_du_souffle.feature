# language: fr
# Cas d'acceptation relus et approuvés par l'équipe (23/12/2026).
# Si un cas échoue, on corrige le code, jamais le cas.
Fonctionnalité: Règle 4 : l'usure du souffle, avec un plancher à 0

  Scénario: un passage tenu ne coûte aucun souffle
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {11}
    Alors le souffle perdu est {0}
    Et le souffle du passeur est {30}

  Scénario: un passage rompu coûte l'usure de la route
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {30}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {10}
    Alors le souffle perdu est {3}
    Et le souffle du passeur est {27}

  Scénario: une lune noire coûte le double de l'usure
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {2}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {1}
    Alors le souffle perdu est {6}
    Et le souffle du passeur est {24}

  Scénario: le souffle ne descend pas sous 0
    Soit un passeur de la voie {'veneur'} au rang {1} avec {2} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {30}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {10}
    Alors le souffle perdu est {2}
    Et le souffle du passeur est {0}

  Scénario: une lune noire est elle aussi plafonnée au souffle restant
    Soit un passeur de la voie {'veneur'} au rang {1} avec {5} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {2}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {1}
    Alors le souffle perdu est {5}
    Et le souffle du passeur est {0}

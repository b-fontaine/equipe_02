# language: fr
# Cas d'acceptation relus et approuvés par l'équipe (23/12/2026).
# Si un cas échoue, on corrige le code, jamais le cas.
# Total = éclat + aptitude de la voie face à la nature du péril + rang. Tenu si total >= péril.
Fonctionnalité: Règle 3 : le total et le passage

  Scénario: un veneur de rang 1 tient une route de bête de péril 17 avec un éclat de 11
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {11}
    Alors le total est {17}
    Et le passage est {'tenue'}

  Scénario: le même veneur rompt le passage avec un éclat de 10
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {10}
    Alors le total est {16}
    Et le passage est {'rompue'}

  Scénario: un héraut de rang 1 tient une route de faction de péril 10
    Soit un passeur de la voie {'heraut'} au rang {1} avec {24} de souffle et {0} de renom
    Et une route de nature {'faction'} avec un péril de {10}, une usure de {2} et un renom promis de {8}
    Quand l'éclat de la lune est {10}
    Alors le total est {16}
    Et le passage est {'tenue'}

  Scénario: le rang s'ajoute au total
    Soit un passeur de la voie {'pisteur'} au rang {3} avec {38} de souffle et {300} de renom
    Et une route de nature {'terrain'} avec un péril de {30}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {12}
    Alors le total est {20}
    Et le passage est {'rompue'}

  Scénario: un total égal au péril tient le passage
    Soit un passeur de la voie {'lanternier'} au rang {1} avec {16} de souffle et {0} de renom
    Et une route de nature {'mirage'} avec un péril de {16}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {10}
    Alors le total est {16}
    Et le passage est {'tenue'}

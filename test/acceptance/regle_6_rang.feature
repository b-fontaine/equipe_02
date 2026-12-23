# language: fr
# Cas d'acceptation relus et approuvés par l'équipe (23/12/2026).
# Si un cas échoue, on corrige le code, jamais le cas.
# Seuils de rang : 100 (rang 2), 300 (rang 3), 600 (rang 4), 1000 (rang 5). Gain de souffle par rang gagné :
# veneur 10, pisteur 8, lanternier 6, héraut 8.
Fonctionnalité: Règle 6 : le rang change aux seuils de renom

  Scénario: atteindre exactement 100 de renom fait passer au rang 2
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {80} de renom
    Et une route de nature {'bete'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {11}
    Alors le renom du passeur est {100}
    Et le rang du passeur est {2}

  Scénario: 99 de renom laissent le passeur au rang 1
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {79} de renom
    Et une route de nature {'bete'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {11}
    Alors le renom du passeur est {99}
    Et le rang du passeur est {1}

  Scénario: un changement de rang ajoute le gain de souffle de la voie
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {90} de renom
    Et une route de nature {'bete'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {11}
    Alors le rang du passeur est {2}
    Et le souffle du passeur est {40}

  Scénario: plusieurs rangs d'un coup ajoutent plusieurs gains de souffle
    Soit un passeur de la voie {'veneur'} au rang {2} avec {40} de souffle et {290} de renom
    Et une route de nature {'bete'} avec un péril de {17}, une usure de {3} et un renom promis de {400}
    Quand l'éclat de la lune est {11}
    Alors le renom du passeur est {690}
    Et le rang du passeur est {4}
    Et le souffle du passeur est {60}

  Scénario: le rang est plafonné à 5
    Soit un passeur de la voie {'veneur'} au rang {4} avec {60} de souffle et {990} de renom
    Et une route de nature {'bete'} avec un péril de {17}, une usure de {3} et un renom promis de {5000}
    Quand l'éclat de la lune est {11}
    Alors le rang du passeur est {5}

  Scénario: un passeur resté épuisé après l'usure ne gagne pas de souffle en changeant de rang
    Soit un passeur de la voie {'veneur'} au rang {1} avec {2} de souffle et {90} de renom
    Et une route de nature {'bete'} avec un péril de {30}, une usure de {3} et un renom promis de {80}
    Quand l'éclat de la lune est {10}
    Alors le rang du passeur est {2}
    Et le souffle du passeur est {0}

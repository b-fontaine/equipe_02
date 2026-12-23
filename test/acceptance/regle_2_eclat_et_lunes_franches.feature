# language: fr
# Cas d'acceptation relus et approuvés par l'équipe (23/12/2026).
# Si un cas échoue, on corrige le code, jamais le cas.
Fonctionnalité: Règle 2 : l'éclat est un entier de 1 à 20 et les lunes franches décident

  Scénario: un éclat de 0 est refusé
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {0}
    Alors le jugement est refusé avec le code {'eclat_invalide'}

  Scénario: un éclat de 21 est refusé
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {21}
    Alors le jugement est refusé avec le code {'eclat_invalide'}

  Scénario: un éclat de 20 donne toujours un passage tenu, même sous le péril
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {99}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {20}
    Alors le total est {26}
    Et le passage est {'tenue_pleine_lune'}

  Scénario: un éclat de 1 donne toujours un passage rompu, même au-dessus du péril
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {3}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {1}
    Alors le total est {7}
    Et le passage est {'rompue_lune_noire'}

  Scénario: un éclat de 19 suit la règle du total
    Soit un passeur de la voie {'veneur'} au rang {1} avec {30} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {50}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {19}
    Alors le passage est {'rompue'}

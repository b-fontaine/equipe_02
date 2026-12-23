# language: fr
# BROUILLON À RELIRE : les valeurs ci-dessous viennent des règles de référence des branches
# des coéquipiers, pas de l'énoncé. Un humain doit les recalculer à la main avec l'énoncé,
# corriger ce qui diffère, puis copier ce fichier dans test/acceptance/ (dossier interdit à l'agent).
Fonctionnalité: Règle 1 : un passeur épuisé ne peut pas être jugé

  Scénario: un passeur à 0 de souffle est refusé
    Soit un passeur de la voie {'veneur'} au rang {1} avec {0} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {11}
    Alors le jugement est refusé avec le code {'passeur_epuise'}

  Scénario: le refus pour épuisement passe avant le contrôle de l'éclat
    Soit un passeur de la voie {'veneur'} au rang {1} avec {0} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {25}
    Alors le jugement est refusé avec le code {'passeur_epuise'}

  Scénario: un passeur à 1 de souffle peut encore être jugé
    Soit un passeur de la voie {'veneur'} au rang {1} avec {1} de souffle et {0} de renom
    Et une route de nature {'bete'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Quand l'éclat de la lune est {11}
    Alors le passage est {'tenue'}

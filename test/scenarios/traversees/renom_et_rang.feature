# language: fr
Fonctionnalité: Le renom se cumule et le rang suit le renom

  Contexte:
    Soit le registre du comptoir est ouvert
    Et j'inscris le passeur {'Corbeau-gris'} de la voie {'Veneur'}
    Et je consulte l'onglet {'Routes'}

  Scénario: un passage tenu rapporte le renom promis, et il se cumule
    Soit j'ouvre une route de nature {'Bête'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Et je consulte l'onglet {'Traversées'}
    Et je juge le passeur {'Corbeau-gris'} sur la route {1} avec un éclat de {11}
    Et je juge le passeur {'Corbeau-gris'} sur la route {1} avec un éclat de {12}
    Quand je consulte l'onglet {'Passeurs'}
    Et j'ouvre la fiche de {'Corbeau-gris'}
    Alors je vois le texte {'Renom : 40'}

  Scénario: une pleine lune rapporte une fois et demie le renom promis
    Soit j'ouvre une route de nature {'Bête'} avec un péril de {50}, une usure de {3} et un renom promis de {20}
    Et je consulte l'onglet {'Traversées'}
    Et je juge le passeur {'Corbeau-gris'} sur la route {1} avec un éclat de {20}
    Quand je consulte l'onglet {'Passeurs'}
    Et j'ouvre la fiche de {'Corbeau-gris'}
    Alors je vois le texte {'Renom : 30'}

  Scénario: un passage rompu rapporte le quart du renom promis
    Soit j'ouvre une route de nature {'Bête'} avec un péril de {30}, une usure de {3} et un renom promis de {20}
    Et je consulte l'onglet {'Traversées'}
    Et je juge le passeur {'Corbeau-gris'} sur la route {1} avec un éclat de {10}
    Quand je consulte l'onglet {'Passeurs'}
    Et j'ouvre la fiche de {'Corbeau-gris'}
    Alors je vois le texte {'Renom : 5'}

  Scénario: atteindre 100 de renom fait passer au rang 2 avec plus de souffle
    Soit j'ouvre une route de nature {'Bête'} avec un péril de {17}, une usure de {3} et un renom promis de {100}
    Et je consulte l'onglet {'Traversées'}
    Et je juge le passeur {'Corbeau-gris'} sur la route {1} avec un éclat de {11}
    Quand je consulte l'onglet {'Passeurs'}
    Et j'ouvre la fiche de {'Corbeau-gris'}
    Alors je vois le texte {'Rang : 2 · Guetteur'}
    Et je vois le texte {'Souffle : 40'}

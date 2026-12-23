# language: fr
Fonctionnalité: La fiche d'un passeur et les passeurs à surveiller

  Contexte:
    Soit le registre du comptoir est ouvert
    Et j'inscris le passeur {'Corbeau-gris'} de la voie {'Veneur'}

  Scénario: la fiche d'un passeur montre l'historique de ses traversées
    Soit je consulte l'onglet {'Routes'}
    Et j'ouvre une route de nature {'Bête'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Et je consulte l'onglet {'Traversées'}
    Et je juge le passeur {'Corbeau-gris'} sur la route {1} avec un éclat de {11}
    Et je consulte l'onglet {'Passeurs'}
    Quand j'ouvre la fiche de {'Corbeau-gris'}
    Alors je vois le texte {'Éclat 11 · Total 17 · Souffle perdu 0 · Renom gagné 20'}

  Scénario: un passeur épuisé figure parmi les passeurs à surveiller
    Soit je consulte l'onglet {'Routes'}
    Et j'ouvre une route de nature {'Faction'} avec un péril de {30}, une usure de {40} et un renom promis de {20}
    Et je consulte l'onglet {'Traversées'}
    Et je juge le passeur {'Corbeau-gris'} sur la route {1} avec un éclat de {5}
    Quand je consulte l'onglet {'Passeurs'}
    Alors je vois le texte {'Épuisés : Corbeau-gris'}

  Scénario: un passeur proche d'un nouveau rang figure parmi les passeurs à surveiller
    Soit je consulte l'onglet {'Routes'}
    Et j'ouvre une route de nature {'Bête'} avec un péril de {17}, une usure de {3} et un renom promis de {85}
    Et je consulte l'onglet {'Traversées'}
    Et je juge le passeur {'Corbeau-gris'} sur la route {1} avec un éclat de {11}
    Quand je consulte l'onglet {'Passeurs'}
    Alors je vois le texte {'Proches d’un nouveau rang : Corbeau-gris (encore 15)'}

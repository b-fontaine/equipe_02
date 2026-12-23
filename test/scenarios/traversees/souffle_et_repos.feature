# language: fr
Fonctionnalité: Le souffle s'use et se regagne par le repos

  Contexte:
    Soit le registre du comptoir est ouvert

  Scénario: un passage rompu use le souffle du passeur
    Soit j'inscris le passeur {'Corbeau-gris'} de la voie {'Veneur'}
    Et je consulte l'onglet {'Routes'}
    Et j'ouvre une route de nature {'Bête'} avec un péril de {30}, une usure de {3} et un renom promis de {20}
    Et je consulte l'onglet {'Traversées'}
    Et je juge le passeur {'Corbeau-gris'} sur la route {1} avec un éclat de {10}
    Quand je consulte l'onglet {'Passeurs'}
    Alors je vois le texte {'Veneur · Rang 1 · Souffle 27'}

  Scénario: un passeur épuisé ne peut pas être jugé
    Soit j'inscris le passeur {'Corbeau-gris'} de la voie {'Lanternier'}
    Et je consulte l'onglet {'Routes'}
    Et j'ouvre une route de nature {'Bête'} avec un péril de {17}, une usure de {40} et un renom promis de {20}
    Et je consulte l'onglet {'Traversées'}
    Et je juge le passeur {'Corbeau-gris'} sur la route {1} avec un éclat de {5}
    Quand je juge le passeur {'Corbeau-gris'} sur la route {1} avec un éclat de {15}
    Alors je vois le texte {'Le passeur est épuisé (0 souffle) et doit se reposer.'}

  Scénario: un repos rend au passeur épuisé le souffle de son rang
    Soit j'inscris le passeur {'Corbeau-gris'} de la voie {'Lanternier'}
    Et je consulte l'onglet {'Routes'}
    Et j'ouvre une route de nature {'Bête'} avec un péril de {17}, une usure de {40} et un renom promis de {20}
    Et je consulte l'onglet {'Traversées'}
    Et je juge le passeur {'Corbeau-gris'} sur la route {1} avec un éclat de {5}
    Et je consulte l'onglet {'Passeurs'}
    Et j'ouvre la fiche de {'Corbeau-gris'}
    Quand j'accorde un repos
    Alors je vois le texte {'Souffle : 16'}

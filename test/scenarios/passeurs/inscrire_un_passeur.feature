# language: fr
Fonctionnalité: Inscrire un passeur

  Scénario: un veneur inscrit reçoit le souffle du rang 1 de sa voie
    Soit le registre du comptoir est ouvert
    Quand j'inscris le passeur {'Corbeau-gris'} de la voie {'Veneur'}
    Alors je vois le texte {'Corbeau-gris'}
    Et je vois le texte {'Veneur · Rang 1 · Souffle 30'}

  Scénario: une lanternière inscrite reçoit le souffle du rang 1 de sa voie
    Soit le registre du comptoir est ouvert
    Quand j'inscris le passeur {'Lanterne-pâle'} de la voie {'Lanternier'}
    Alors je vois le texte {'Lanterne-pâle'}
    Et je vois le texte {'Lanternier · Rang 1 · Souffle 16'}

# language: fr
Fonctionnalité: Tenir le registre des passeurs

  Scénario: consulter la fiche d'un passeur
    Soit le registre du comptoir est ouvert
    Et j'inscris le passeur {'Corbeau-gris'} de la voie {'Veneur'}
    Quand j'ouvre la fiche de {'Corbeau-gris'}
    Alors je vois le texte {'Voie : Veneur'}
    Et je vois le texte {'Souffle : 30'}

  Scénario: modifier le pseudonyme d'un passeur
    Soit le registre du comptoir est ouvert
    Et j'inscris le passeur {'Corbeau-gris'} de la voie {'Veneur'}
    Et j'ouvre la fiche de {'Corbeau-gris'}
    Quand je renomme le passeur en {'Corbeau-blanc'}
    Alors je vois le texte {'Corbeau-blanc'}

  Scénario: supprimer la fiche d'un passeur
    Soit le registre du comptoir est ouvert
    Et j'inscris le passeur {'Corbeau-gris'} de la voie {'Veneur'}
    Et j'ouvre la fiche de {'Corbeau-gris'}
    Quand je supprime la fiche
    Alors je vois le texte {'Aucun passeur inscrit.'}

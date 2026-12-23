# language: fr
Fonctionnalité: Jeu de démonstration

  Scénario: le greffier charge le jeu de démonstration
    Soit le registre du comptoir est ouvert
    Quand je charge le jeu de démonstration
    Alors je vois le texte {'Jeu de démonstration chargé : 60 passeurs, 30 routes, 600 traversées.'}

  Scénario: un passeur ne peut pas charger le jeu de démonstration
    Soit le registre du comptoir est ouvert
    Et je suis connecté comme {'Passeur'}
    Quand je charge le jeu de démonstration
    Alors je vois le texte {'Accès refusé : action réservée au rôle Greffier.'}

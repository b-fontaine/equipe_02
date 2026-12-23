# language: fr
Fonctionnalité: Droits selon le rôle

  Scénario: un passeur ne peut pas inscrire un passeur
    Soit le registre du comptoir est ouvert
    Et je suis connecté comme {'Passeur'}
    Quand j'inscris le passeur {'Corbeau-gris'} de la voie {'Veneur'}
    Alors je vois le texte {'Accès refusé : action réservée au rôle Greffier.'}

  Scénario: un passeur modifie la fiche dont il est propriétaire
    Soit le registre du comptoir est ouvert
    Et j'inscris le passeur {'Corbeau-gris'} de la voie {'Veneur'} pour le propriétaire {'pseudo-demo-1'}
    Et je suis connecté comme {'Passeur'}
    Et j'ouvre la fiche de {'Corbeau-gris'}
    Quand je renomme le passeur en {'Corbeau-blanc'}
    Alors je vois le texte {'Corbeau-blanc'}

  Scénario: un passeur ne modifie pas la fiche d'un autre
    Soit le registre du comptoir est ouvert
    Et j'inscris le passeur {'Corbeau-gris'} de la voie {'Veneur'} pour le propriétaire {'pseudo-demo-2'}
    Et je suis connecté comme {'Passeur'}
    Et j'ouvre la fiche de {'Corbeau-gris'}
    Quand je renomme le passeur en {'Corbeau-blanc'}
    Alors je vois le texte {'Accès refusé : action réservée au rôle Greffier ou au propriétaire de la fiche.'}

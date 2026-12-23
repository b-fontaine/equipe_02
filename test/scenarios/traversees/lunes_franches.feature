# language: fr
Fonctionnalité: Les lunes franches décident de l'issue

  Contexte:
    Soit le registre du comptoir est ouvert
    Et j'inscris le passeur {'Corbeau-gris'} de la voie {'Veneur'}
    Et je consulte l'onglet {'Routes'}

  Scénario: un éclat de 20 donne toujours un passage tenu
    Soit j'ouvre une route de nature {'Bête'} avec un péril de {50}, une usure de {3} et un renom promis de {20}
    Et je consulte l'onglet {'Traversées'}
    Quand je juge le passeur {'Corbeau-gris'} sur la route {1} avec un éclat de {20}
    Alors je vois le texte {'Total : 26 · Passage tenu (pleine cendrelune)'}

  Scénario: un éclat de 1 donne toujours un passage rompu
    Soit j'ouvre une route de nature {'Bête'} avec un péril de {3}, une usure de {3} et un renom promis de {20}
    Et je consulte l'onglet {'Traversées'}
    Quand je juge le passeur {'Corbeau-gris'} sur la route {1} avec un éclat de {1}
    Alors je vois le texte {'Total : 7 · Passage rompu (lune noire)'}

  Scénario: un éclat hors de 1 à 20 est refusé
    Soit j'ouvre une route de nature {'Bête'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Et je consulte l'onglet {'Traversées'}
    Quand je juge le passeur {'Corbeau-gris'} sur la route {1} avec un éclat de {21}
    Alors je vois le texte {'L’éclat de la lune doit être un entier de 1 à 20.'}

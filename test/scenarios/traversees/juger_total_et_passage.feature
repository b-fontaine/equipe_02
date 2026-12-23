# language: fr
Fonctionnalité: Juger une traversée : le total et le passage

  Contexte:
    Soit le registre du comptoir est ouvert

  Scénario: un veneur de rang 1 tient une route de bête avec un éclat de 11
    Soit j'inscris le passeur {'Corbeau-gris'} de la voie {'Veneur'}
    Et je consulte l'onglet {'Routes'}
    Et j'ouvre une route de nature {'Bête'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Et je consulte l'onglet {'Traversées'}
    Quand je juge le passeur {'Corbeau-gris'} sur la route {1} avec un éclat de {11}
    Alors je vois le texte {'Total : 17 · Passage tenu'}

  Scénario: le même veneur rompt le passage avec un éclat de 10
    Soit j'inscris le passeur {'Corbeau-gris'} de la voie {'Veneur'}
    Et je consulte l'onglet {'Routes'}
    Et j'ouvre une route de nature {'Bête'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Et je consulte l'onglet {'Traversées'}
    Quand je juge le passeur {'Corbeau-gris'} sur la route {1} avec un éclat de {10}
    Alors je vois le texte {'Total : 16 · Passage rompu'}

  Scénario: un héraut de rang 1 tient une route de faction de péril 10
    Soit j'inscris le passeur {'Voix-claire'} de la voie {'Héraut'}
    Et je consulte l'onglet {'Routes'}
    Et j'ouvre une route de nature {'Faction'} avec un péril de {10}, une usure de {2} et un renom promis de {8}
    Et je consulte l'onglet {'Traversées'}
    Quand je juge le passeur {'Voix-claire'} sur la route {1} avec un éclat de {10}
    Alors je vois le texte {'Total : 16 · Passage tenu'}

# language: fr
Fonctionnalité: Ouvrir une route

  Scénario: le greffier ouvre une route de nature bête
    Soit le registre du comptoir est ouvert
    Et je consulte l'onglet {'Routes'}
    Quand j'ouvre une route de nature {'Bête'} avec un péril de {17}, une usure de {3} et un renom promis de {20}
    Alors je vois le texte {'Bête · Péril 17 · Usure 3 · Renom promis 20'}

  Scénario: le greffier ouvre une route de nature faction
    Soit le registre du comptoir est ouvert
    Et je consulte l'onglet {'Routes'}
    Quand j'ouvre une route de nature {'Faction'} avec un péril de {10}, une usure de {2} et un renom promis de {8}
    Alors je vois le texte {'Faction · Péril 10 · Usure 2 · Renom promis 8'}

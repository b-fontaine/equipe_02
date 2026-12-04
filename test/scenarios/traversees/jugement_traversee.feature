# language: fr
Fonctionnalité: Jugement d'une traversée

  Scénario: total d'une traversée pour un veneur de rang 1
    Soit un veneur de rang {1}
    Et une route de nature {'bete'} avec un péril de {17}
    Quand l'éclat de la lune est {11}
    Alors le total est {17}
    Et le passage est tenu

  Scénario: passage rompu quand le total est inférieur au péril
    Soit un veneur de rang {1}
    Et une route de nature {'bete'} avec un péril de {17}
    Quand l'éclat de la lune est {10}
    Alors le total est {16}
    Et le passage est rompu

  Scénario: total d'une traversée pour un héraut de rang 1 face à une faction
    Soit un héraut de rang {1}
    Et une route de nature {'faction'} avec un péril de {10}
    Quand l'éclat de la lune est {10}
    Alors le total est {16}
    Et le passage est tenu

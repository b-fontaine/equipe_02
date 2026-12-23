# language: fr
Fonctionnalité: Importer des passeurs depuis un fichier CSV

  Scénario: les lignes valides sont importées et le rapport est lu
    Soit le registre du comptoir est ouvert
    Et le fichier CSV contient {'pseudonyme,voie|Corbeau-gris,veneur|Voix-claire,heraut'}
    Quand j'importe le fichier CSV
    Alors je vois le texte {'2 passeurs importés, 0 ligne rejetée'}

  Scénario: une ligne rejetée est expliquée avec son motif
    Soit le registre du comptoir est ouvert
    Et le fichier CSV contient {'pseudonyme,voie|Corbeau-gris,veneur|Brume-07,sorcier'}
    Quand j'importe le fichier CSV
    Alors je vois le texte {'1 passeur importé, 1 ligne rejetée'}
    Et je vois le texte {'Ligne 3 : voie inconnue « sorcier »'}

  Scénario: un passeur ne peut pas importer
    Soit le registre du comptoir est ouvert
    Et je suis connecté comme {'Passeur'}
    Et le fichier CSV contient {'pseudonyme,voie|Corbeau-gris,veneur'}
    Quand j'importe le fichier CSV
    Alors je vois le texte {'Accès refusé : action réservée au rôle Greffier.'}

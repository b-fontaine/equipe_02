# Import CSV des passeurs

Le greffier importe des passeurs depuis **un seul fichier CSV** (bouton « Importer des passeurs (CSV) » du registre). Les données sont fictives : aucun nom de personne, aucune donnée réelle.

## Format du fichier

- Encodage UTF-8 (un BOM est toléré), séparateur virgule ou point-virgule (reconnu sur la première ligne), guillemets doubles pour un champ qui contient le séparateur.
- **Première ligne obligatoire** : les noms des colonnes, dans l'ordre que l'on veut.
  - `pseudonyme` : de 1 à 40 caractères.
  - `voie` : `veneur`, `pisteur`, `lanternier` ou `heraut` (majuscules et espaces ignorés).
  - `proprietaire` (facultative) : l'identifiant de l'utilisateur propriétaire de la fiche.
- Chaque passeur importé naît au rang 1, avec 0 de renom et le souffle de départ de sa voie.

```csv
pseudonyme,voie
Corbeau-gris,veneur
Lanterne-pale,lanternier
```

## Contrôles et rejets

| Contrôle | Effet |
|---|---|
| Fichier de plus de 100 Ko (100 000 caractères) | Fichier refusé en entier (`fichier_trop_gros`) |
| Fichier vide | Refusé (`fichier_vide`) |
| En-tête sans les colonnes `pseudonyme` et `voie` | Refusé (`entete_invalide`) |
| Fichier qui n'est pas en UTF-8 | Refusé (`encodage_invalide`) |
| Rôle autre que `greffier` | Refusé (`AccesRefuse`), rien n'est importé |
| Colonnes manquantes, pseudonyme invalide, voie inconnue, pseudonyme déjà pris ou répété dans le fichier | **La ligne seule** est rejetée, avec son motif et son numéro de ligne |

Les lignes rejetées n'empêchent pas d'importer les autres. Le rapport affiché à la fin donne le nombre de passeurs importés, le nombre de lignes rejetées et le motif de chacune (« Ligne 3 : voie inconnue « sorcier » »).

## Limite connue

Le choix du fichier passe par `file_picker` (`lib/features/passeurs/data/selecteur_de_fichier_picker.dart`) : cette pièce dépend de la plateforme et n'est pas couverte par les tests automatiques, qui la remplacent par un faux sélecteur. Elle est à essayer à la main dans Chrome (`flutter run -d chrome`).

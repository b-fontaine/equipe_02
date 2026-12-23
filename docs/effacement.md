# Droit à l'effacement (art. 17 du RGPD) : cas d'usage documenté

Toutes les données du registre sont fictives et pseudonymisées. Le droit à l'effacement s'applique tout de même, de la même façon, pour que la démonstration soit fidèle à un usage réel.

## Qui peut demander, qui exécute

- Un passeur demande l'effacement de sa fiche au greffe (mention d'information affichée sur l'écran du registre).
- Le greffier ouvre la fiche, puis choisit « Supprimer la fiche » et confirme (cas d'usage `SupprimerPasseur`).

## Ce qui est effacé

- La fiche du passeur : pseudonyme, voie, rang, renom, souffle, identifiant de propriétaire.
- Ses traversées (une fois la table des traversées créée, la clé étrangère les supprime avec la fiche : `ON DELETE CASCADE`).

## Ce qui n'est pas effacé

- Les routes, qui ne portent aucune donnée personnelle.
- Rien ne subsiste dans un journal technique : le journal ne contient que des identifiants numériques, jamais de pseudonyme.

## À la clôture de la saison

Les pseudonymes sont supprimés ou anonymisés, le registre est exporté en CSV, puis le dépôt est archivé en lecture seule.

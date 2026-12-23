# Journal de l'équipe

Ce fichier garde la mémoire du projet : où l'on en est, ce que l'on a décidé et ce que l'on a appris. Il est écrit pour quelqu'un qui aurait tout oublié : vous dans quelques semaines, ou un coéquipier absent. Le gardien du harnais le tient à jour. Aucun nom complet, aucune adresse, aucune donnée réelle : le dépôt est public.

## État courant (à compléter : date et séance)
- Où on en est : équipe n° X, thème à compléter ; état du dépôt et des postes ; PR fusionnées.
- Prochaine étape : à compléter.
- Commandes clés : flutter pub get · dart run build_runner build --delete-conflicting-outputs · flutter test · flutter run -d chrome.
- Décisions : à compléter.
- Reste à faire : à compléter.

## Décisions et apprentissages

Une entrée par décision ou par apprentissage : date, ce qui a été décidé ou appris, pourquoi.

- 23/12/2026 — **Une branche par user story, développée en TDD** (test rouge commité avant le code) : `feat/us1-inscrire-passeur`, `feat/s1-crud-passeurs`, `feat/s2-roles-garde`, `feat/us2-ouvrir-route`, `feat/us3-juger-total-passage`, `feat/us4-eclat-lunes-franches`, `feat/us5-souffle-usure-repos`, `feat/us6-renom-rang`, `feat/us7-fiche-historique`, `feat/s4-jeu-de-demonstration`, `feat/s5-import-csv`. Chaque branche part de la précédente (elles dépendent les unes des autres, notamment par les versions du schéma) : les PR se fusionnent dans cet ordre.
- 23/12/2026 — **US1, schéma v2** : l'exemple `jets` est retiré (procédure de `docs/ARCHITECTURE.md`, section 7) et la table `passeurs` est créée (colonne `proprietaire_id` incluse pour la story S2). Le pseudonyme est unique (1 à 40 caractères). Le souffle de départ par voie vient des règles de référence des branches `feat/s3-journal-et-regle-total` et `feat/fiche-hecate` : veneur 30, pisteur 22, lanternier 16, héraut 24.
- 23/12/2026 — **S1, CRUD des passeurs** : on ne modifie que le pseudonyme d'une fiche ; la voie, le rang, le renom et le souffle ne changent que par les règles de jugement et le repos. La suppression suit `docs/effacement.md` (droit à l'effacement).
- 23/12/2026 — **S2, rôles et garde `RequireRole`** : les rôles `greffier` et `passeur` remplacent ceux du squelette (le domaine ne connaît que les codes, les libellés sont dans `lexique.dart`). Le greffier inscrit, supprime et (plus loin) ouvre les routes, juge et accorde un repos ; le passeur lit tout et ne modifie que sa propre fiche (`verifierOuProprietaire`). Chaque action protégée a son test de refus. La story ne définit pas de « correction » d'un jugement : elle n'est pas développée. Dans les tests d'écran, le rôle de départ est `greffier` (`ouvrirApplication(role: …)`).
- 23/12/2026 — **US2, schéma v3** : table `routes` (nature, péril ≥ 1, usure ≥ 0, renom promis ≥ 0). La feature s'appelle `routes_brume` (`RouteBrume`) pour ne pas heurter la `Route` de Flutter. L'accueil devient une barre de navigation à onglets (`lib/accueil_page.dart`).
- 23/12/2026 — **US3, schéma v4** : table `traversees` (clé étrangère vers `passeurs` avec `ON DELETE CASCADE`, vers `routes`). La traversée garde dès maintenant éclat, total, issue, souffle perdu, renom gagné, rangs avant/après et date, pour ne pas multiplier les versions du schéma ; les règles 1, 2, 4, 5 et 6 les remplissent dans les stories suivantes. Aptitudes (5 dans la spécialité de la voie, 0 ou 1 ailleurs) reprises des règles de référence ; `rangApres` = rang du passeur tant que la règle 6 n'est pas livrée. Le jugement et la mise à jour du passeur s'enregistrent dans une seule transaction (`enregistrerJugement`).
- 23/12/2026 — **US4, lunes franches** : l'éclat doit être un entier de 1 à 20 (`eclat_invalide`) ; 20 donne `tenue_pleine_lune` et 1 donne `rompue_lune_noire`, quel que soit le total (le total reste calculé et affiché). Aucun changement de schéma : le code de l'issue est un texte.
- 23/12/2026 — **US5, souffle et repos** : règle 1 (souffle à 0 : `passeur_epuise`, contrôlé avant l'éclat) et règle 4 (usure : 0 si tenu, l'usure de la route si rompu, le double si lune noire, perte plafonnée au souffle restant). Le repos (greffier seulement, passeur épuisé seulement) remet le souffle au maximum du rang : `souffleRang1 + (rang − 1) × gain par rang` (gains par voie : veneur 10, pisteur 8, lanternier 6, héraut 8 ; valeurs de référence, à confirmer avec l'énoncé). Le registre se recharge quand on revient sur l'onglet des passeurs.
- 23/12/2026 — **US6, renom et rang** : règle 5 (renom gagné : promis si tenu, promis × 3 ÷ 2 arrondi à l'inférieur à la pleine lune, promis ÷ 4 arrondi à l'inférieur si rompu ou lune noire) et règle 6 (seuils de rang 100, 300, 600, 1000 ; le rang ne baisse jamais ; chaque rang gagné ajoute le gain de souffle de la voie, sauf à un passeur resté épuisé après l'usure, qui doit d'abord se reposer). Valeurs de référence, à confirmer avec l'énoncé. Le clou niveau 1 (règles 1 à 6) est complet.


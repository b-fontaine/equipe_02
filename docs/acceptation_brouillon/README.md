# Cas d'acceptation : brouillon à faire relire par un humain

Ces fichiers préparent les cas d'acceptation de la story S3 (les six règles du clou niveau 1). Ils ne sont **pas** les cas d'acceptation : ceux-ci vivent dans `test/acceptance/`, un dossier modifié par des humains uniquement.

## Pourquoi un brouillon

Les valeurs chiffrées viennent des règles de référence des branches `feat/s3-journal-et-regle-total` et `feat/fiche-hecate`, pas de l'énoncé du monde. Les faire passer au vert ne prouve donc rien tant qu'un humain ne les a pas recalculées à la main. Un cas d'acceptation vaut parce qu'une personne l'a écrit avant le code et de façon indépendante de lui.

## Marche à suivre

1. Relire chaque `.feature` avec l'énoncé et **recalculer chaque résultat à la main**.
2. Corriger les valeurs qui diffèrent, ajouter les cas limites manquants.
3. Copier les fichiers dans `test/acceptance/`, dans une PR relue par un autre membre de l'équipe.
4. Lancer `dart run build_runner build` puis `flutter test`.
5. Si un cas échoue, **corriger le code, jamais le cas** (règle de `AGENTS.md`). Un échec signale souvent une valeur de référence fausse dans `lib/features/traversees/domain/regles/` ou `lib/features/passeurs/domain/`.

## Étapes déjà écrites

Les étapes de ces scénarios sont dans `test/steps/` (`un_passeur_de_la_voie_au_rang_avec_de_souffle_et_de_renom.dart`, `leclat_de_la_lune_est.dart`, `le_total_est.dart`, etc.) et s'appuient sur `test/helpers/contexte_jugement.dart`, qui applique directement la règle pure `jugerTraversee`. Les 31 scénarios du brouillon passent avec le code actuel, ce qui confirme seulement que le brouillon est cohérent avec le code, pas avec l'énoncé.

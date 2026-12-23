# Cas d'acceptation de la story S3 (règles 1 à 6 du jugement)

Ces fichiers `.feature` ont été relus et approuvés par l'équipe. Ils sont prêts à être copiés dans `test/acceptance/`.

## Pourquoi ils sont ici et pas dans `test/acceptance/`

`test/acceptance/` est modifié par des humains uniquement : l'agent n'y écrit pas (`AGENTS.md`, `.claude/settings.json`, `.agents/hooks.json`). Un membre de l'équipe copie donc ces fichiers dans ce dossier, dans une PR relue par un autre membre. Une fois la copie faite, ce dossier `docs/acceptation/` peut être supprimé, pour qu'une seule version fasse foi.

## Mise en route

1. Copier les six fichiers `regle_*.feature` dans `test/acceptance/`.
2. `dart run build_runner build` génère les tests (non versionnés, ils sont dans `.gitignore`).
3. `flutter test test/acceptance` : les 31 scénarios doivent passer.

Les étapes sont dans `test/steps/` et s'appuient sur `test/helpers/contexte_jugement.dart`, qui applique directement la règle pure `jugerTraversee`.

## Si un cas échoue un jour

On corrige le code, jamais le cas. Un cas ne change que par une décision humaine, relue en PR, quand l'énoncé change.

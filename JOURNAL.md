# Journal de l'équipe

Ce fichier garde la mémoire du projet : où l'on en est, ce que l'on a décidé et ce que l'on a appris. Il est écrit pour quelqu'un qui aurait tout oublié : vous dans quelques semaines, ou un coéquipier absent. Le gardien du harnais le tient à jour. Aucun nom complet, aucune adresse, aucune donnée réelle : le dépôt est public.

## État courant (04/12/2026 — séance 3)
- Où on en est : équipe n° 02, thème A « Les Marches de Cendrelune : le registre du comptoir des Passeurs » ; squelette Flutter cloné, Flutter/Dart mis à niveau (3.50+ / 3.14+), dépendances alignées sur `pubspec.lock` ; branche `feat/s3-journal-et-regle-total` ouverte pour la première user story (sous-règle 3 en TDD/BDD) ; aucune PR encore fusionnée sur `main`.
- Prochaine étape : faire relire et fusionner la première PR, compléter le nom du comptoir et les rôles dans `PROJET.md`, ajouter les tables drift du thème A (migration v2) et rédiger les rubriques 1 à 5 de `docs/fiche_conformite.md`.
- Commandes clés : `flutter pub get --enforce-lockfile` · `dart run build_runner build --delete-conflicting-outputs` · `dart format .` · `flutter analyze` · `flutter test` · `flutter run -d chrome`.
- Décisions : démarrage par la Story 3 (sous-règle isolée n° 3 : aptitude de la voie, total et passage tenu/rompu) en TDD et BDD avec un repository en mémoire.
- Reste à faire : protéger `main` (si pas encore fait sur GitHub), nommer le comptoir et répartir les 5 rôles dans `PROJET.md`, créer les tables drift + migration v2, entamer `docs/fiche_conformite.md`, puis implémenter les autres sous-règles du clou (règles 1, 2, 4, 5, 6), `docs/monde.md` et `lib/core/presentation/lexique.dart`.

## Décisions et apprentissages

- **04/12/2026 (séance 3) — Garde-fou Antigravity (`.agents/hooks.json`)** : vérifié en séance (point signalé comme non vérifié dans `README.md`). Antigravity exécute la commande du hook avec `.agents/` comme dossier courant, et non la racine du dépôt ; `dart run tool/garde_fou_agent.dart` échoue donc sur « Could not find file ». Un contournement strictement local (`dart run ../tool/garde_fou_agent.dart`, exclu via `git update-index --skip-worktree .agents/hooks.json`) débloque l'agent en attendant une correction validée avec l'enseignant (et la mise à jour de `test/tool/garde_fou_agent_test.dart`).
- **04/12/2026 (séance 3) — Verrouillage des dépendances** : après mise à niveau de Flutter, restauration de `pubspec.lock` et vérification avec `flutter pub get --enforce-lockfile` pour rester compatible avec la CI.
- **04/12/2026 (séance 3) — Première user story (règle 3 isolée)** : démarrage par la règle pure `jugerTraversee` limitée au calcul du total (`éclat + aptitude + rang`) et à l'issue (`tenue` / `rompue`), en TDD et BDD (`.feature` en français), sans usure, renom ni changement de rang, et avec un repository en mémoire (fake).


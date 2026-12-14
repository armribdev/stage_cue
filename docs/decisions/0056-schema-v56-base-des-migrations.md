# 0056 — La v56 est la base des migrations : plus d'étapes en dessous

**Statut :** acceptée
**Date :** 2026-12-14

## Contexte

`database_migrations.dart` portait 55 étapes `if (from < N)` (~700 lignes) et
`migration_test.dart` 1471 lignes de tests de palier, pour protéger des bases
d'utilisateurs. L'app n'est pas sortie : la seule base existante est celle de
travail du développeur, déjà en v56, et aucune autre installation n'a été faite.
Ces étapes n'avaient donc aucune base à migrer, mais restaient à maintenir
(gardes `_columnExists`, recréations de `sounds`, conversions `board_sounds` →
pads…).

## Décision

- La **v56 est la version de base** (`kBaselineSchemaVersion`). `onCreate` est le
  seul chemin pour y arriver ; `_upgrade` **refuse** (`StateError`) toute base
  plus ancienne au lieu de la migrer à moitié.
- Supprimés : les étapes v2 → v56, leurs aides (`_soundsRecreation`,
  `_migrateToPads`, `_backfillLibraryFolders`…), les nettoyages d'historique du
  seed de tags qu'elles seules appelaient, le filet `beforeOpen` pour v < 9, et
  `migration_test.dart`. `schema_test.dart` garde ce qui n'est pas de la
  migration : l'alignement du catalogue à chaque ouverture (0046) et le schéma
  d'une base neuve.
- **Inchangé** : `beforeOpen` (WAL, déclencheurs de cascade, index d'identité,
  `reconcileTagCatalog`) et la règle « jamais de changement de schéma sans
  incrémenter `schemaVersion` + étape `onUpgrade` ». Elle s'applique dès le
  premier changement après la v56, avec son test de palier dans `schema_test.dart`.
- **Hors périmètre** : la tolérance de la synchro Drive aux snapshots d'appareils
  plus anciens (`_snapColumnExists`, snapshots v45, `BoardView.legacyViews`) ne
  dépend pas de cette décision et n'est pas touchée.

## Conséquences

- Une base antérieure à la v56 doit être supprimée (aucune n'existe à ce jour).
- Si un build avait été distribué avant cette décision, ses bases seraient
  refusées : ce n'est pas le cas.
- Les ADR et règles qui citent une migration passée (v23, v40, v48…) restent
  l'historique du « pourquoi » ; le code qui les portait n'existe plus.

## Alternatives écartées

- **Garder les étapes « au cas où »** : du code mort et un test de 1471 lignes à
  tenir à chaque changement de schéma, pour zéro base concernée.
- **Repartir à `schemaVersion = 1`** : forcerait ta base de travail à être
  recréée, sans gain.

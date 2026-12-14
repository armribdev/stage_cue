# Drift ORM

## Règle absolue — migrations

Toute modification de schéma (ajout de colonne, nouvelle table, renommage) exige :

1. Incrémenter `schemaVersion` dans `lib/core/database/database.dart`
2. Ajouter le cas correspondant dans `MigrationStrategy.onUpgrade`
3. Relancer le codegen : `flutter pub run build_runner build --delete-conflicting-outputs`

La v56 est la base (`kBaselineSchemaVersion`, [0056](../../docs/decisions/0056-schema-v56-base-des-migrations.md)) : `onCreate` crée directement ce schéma, l'étape va dans `database_migrations.dart` (`if (from < N)`, N ≥ 57) avec son test de palier dans `test/core/database/schema_test.dart`. Ne jamais sauter d'étape. La DB des utilisateurs existants sera corrompue sinon.

## Codegen

- Les fichiers `*.g.dart` sont générés — ne pas les éditer manuellement
- Après toute modification de table ou de requête `.drift`, relancer build_runner
- En cas de conflit : `--delete-conflicting-outputs` résout la plupart des cas

## Patterns

- Requêtes custom → `LocalSoundDataSource`, pas directement dans le repository
- Opérations multi-étapes → `database.transaction()`
- Les overrides d'un pad vivent dans `pads` (nom, couleur, mode de lecture) — le niveau d'un son est `sounds.gain`, un facteur linéaire réglé dans la fiche de la bibliothèque : ne pas réintroduire `sounds.volume`, `sounds.loudness_gain` ni `pad_sounds.volume` (supprimés en v50 ; [0045](../../docs/decisions/0045-gain-unique-par-son-sans-volume.md)) — ne pas réintroduire `board_sound_settings`/`board_sounds` (supprimées en v10)
- `sounds.display_name` est `NOT NULL` sans défaut depuis v40 : `SoundsCompanion.insert` exige `displayName`, passer `displayName: title` à la création (le compilateur refuse l'oubli — ne pas lui donner de défaut pour le faire taire). Un nom vide retombe sur `title` (garde dans `updateSoundSettings`), l'entité `Sound.displayName` est non nulle (repli sur `title` à la construction), et l'import de snapshot passe par `_displayNameOf` car un appareil pas à jour peut publier un nom null/vide
- `sounds` a un index d'unicité posé à la main (`idx_sounds_drive_file_id`, via `_createGlobalIdentityIndexes`) : toute migration qui recrée la table (`m.alterTable`) l'emporte avec elle — rappeler `_createGlobalIdentityIndexes()` juste après. Les clés étrangères ne sont pas activées (aucun `PRAGMA foreign_keys`) : les `onDelete: cascade` déclarés ne s'exécutent pas, ils sont émulés par les déclencheurs de `_createCascadeTriggers` ([0032](../../docs/decisions/0032-cascades-emulees-par-declencheurs.md)) — pour une nouvelle relation parent → enfant, ajouter une ligne à cette liste, pas une suppression dans un datasource. retirer une bibliothèque détache ses scènes (`library_id` à null) au lieu de les supprimer
- Les multipads enregistrés (`saved_multipads`, `saved_multipad_sounds`, v52 ; `library_id` et `saved_multipad_tombstones`, v53 ; `last_played_at`, v54 : annotation locale écrite en silence par `markPlayed`, sans toucher `updated_at`, hors snapshot) sont des **modèles copiés** à la pose, jamais liés aux pads : ne pas ajouter de `pads.group_id` ni résoudre les sons d'un pad depuis un modèle ([0051](../../docs/decisions/0051-multipads-enregistres-dans-la-bibliotheque-par-copie.md)). Toute écriture passe par `SamplerNotifier` (elle invalide l'index de recherche) ; une nouvelle relation vers `sounds` s'ajoute aux déclencheurs de cascade
- Les **vues d'une scène** (`sound_boards.layouts`, clés de `BoardView` séparées par des virgules, v55) et la **touche d'un pad** (`pads.hotkey`, sa place dans la vue clavier) sont des données du board : elles voyagent dans le snapshot racine, `_mergeBoards` / `_importBoardPads` les lisent derrière `_snapColumnExists` (un snapshot d'avant la v55 se lit « grille et clavier, aucune touche »). Ne pas remettre les touches dans `AppPreferences` (seule survit la reprise `legacyPadHotkeys` du fichier d'avant la v55) ; une scène n'a que les vues qu'on lui a données, jamais « toutes » par défaut — c'est `LocalSoundBoardDataSource.createBoard(views:)` / `addView` qui les écrivent ([0054](../../docs/decisions/0054-vues-d-une-scene-donnee-du-board-et-touches-en-base.md))
- La **vue « Libre »** d'une scène (`BoardView.free`, v56) : la taille de sa grille est `sound_boards.free_cols` / `free_rows` (1–12, 6 × 4 par défaut), la cellule d'un pad `pads.free_col` / `free_row` (nullables, **toujours ensemble**, `null` = dans la réserve). Un pad occupe une cellule (1 × 1). Écriture : `SamplerNotifier.setPadFreePlaces` (une écriture, échange compris) et `setFreeGridSize`, qui **refuse** de réduire sous un pad posé (`FreeGridResizeRefused`) plutôt que de les déplacer. Une collision ou un pad hors taille (synchro) se lit en réserve (`placePadsOnCells`), jamais corrigée en base. Les colonnes voyagent dans le snapshot racine derrière `_snapColumnExists` ; un snapshot sans `layouts` se lit `BoardView.legacyViews` (grille et clavier), **jamais** `BoardView.values` ([0055](../../docs/decisions/0055-vue-libre-grille-a-cellules-et-reserve.md))
- La table `tag_aliases` permet la recherche normalisée (accents supprimés)
- Ouvrir la base via `NativeDatabase(file)` (isolate principal), **jamais** `createInBackground` : ce dernier bloque la 1re requête au cold start Windows et laisse les boards jamais chargés jusqu'à un hot restart ([0013](../../docs/decisions/0013-ouverture-db-isolate-principal.md))
- Ne pas retirer les `PRAGMA journal_mode = WAL` / `synchronous = NORMAL` du `beforeOpen` : sans eux la base retombe silencieusement aux défauts SQLite (rollback journal + double fsync par transaction), ce que `test/core/database/journal_mode_test.dart` détecte — il doit tourner sur une base **fichier**, une base mémoire ignore WAL sans erreur ([0018](../../docs/decisions/0018-journalisation-wal-et-synchronous-normal.md))
- `ensureFolder`, `ensureMembership` et `syncLibrarySoundFromDriveIndex` ne sont plus que des **façades à une entrée** sur leurs variantes en masse (`ensureFolders`, `ensureMemberships`, `syncLibrarySoundsFromDriveIndex`), qui préchargent l'existant. Les appeler en boucle sur un scan est quadratique — pour traiter un lot, passer par la variante en masse. Ne pas réintroduire d'implémentation unitaire séparée : deux jeux de règles de rapprochement finiraient par diverger

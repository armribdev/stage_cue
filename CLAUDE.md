# Stage Cue

Soundboard Flutter pour déclenchement audio en live (théâtre, streaming, JDR). Architecture Clean, SQLite via Drift, audio via flutter_soloud.

## Stack

- **Flutter** — multi-plateforme (iOS, Android, Windows, macOS, Linux), sans plateforme prioritaire déclarée
- **Audio** — flutter_soloud (low-latency, preloading mémoire) ; media_kit en complément Windows-only pour le routage cue vers un device de sortie séparé (`lib/core/audio/cue_audio_service.dart`)
- **DB** — Drift ORM sur SQLite, schéma v56 = base des migrations (étapes en dessous supprimées, [0056](docs/decisions/0056-schema-v56-base-des-migrations.md)) ; migrations incrémentales à partir de la v57
- **State** — ChangeNotifier custom (`SamplerNotifier` + `SamplerState.copyWith()`) ; quelques drapeaux/compteurs de session (Mode Spectacle) vivent en champs privés mutables directs sur `SamplerNotifier`, hors `copyWith` (ex. `_isLiveSessionActive`, `_sessionPlayCounts`)
- **Codegen** — drift_dev + build_runner (requis après tout changement de schéma)

## Architecture

```
lib/
  core/           # Audio engine, DB, theme, utils — infrastructure partagée
  features/
    sampler/
      domain/     # Entités + use cases — Dart pur, zéro Flutter
      data/       # Modèles Drift, datasources, repository
      presentation/ # Screens, widgets, ChangeNotifier providers
```

## Workflows clés

**Après un changement de schéma Drift :**
```sh
flutter pub run build_runner build --delete-conflicting-outputs
```
Voir `.claude/commands/add-migration.md` pour la checklist complète.

**Tests :**
```sh
flutter test
```

**Analyse statique :**
```sh
dart analyze
```

**Formatage** (avant de commit, vérifié et bloquant en CI) :
```sh
dart format .
```

**Débuguer l'indexation / le cache / la synchro Drive :**

Quatre canaux `developer.log`, filtrables dans la vue Logging de DevTools :
`StageCue.Sync` (indexation, pull, téléchargements, éviction, auth Drive),
`StageCue.Audio` (lecture, préchargement, voies, panique), `StageCue.Update`
et `StageCue.App` (cycle de vie, Mode Spectacle, migrations DB, erreurs non
gérées).

**Journal fichier persistant** (build release comprise, sans DevTools) : les
quatre canaux sont aussi écrits dans `<dossier de support de l'app>/logs/`
(à côté de `db.sqlite` ; sous Windows `%APPDATA%\io.github.armribdev\Stage Cue\logs\`),
fichier courant `stage-cue.log` + 2 archives `.1.log`/`.2.log` (~1 Mo chacun,
rotation au démarrage et au dépassement). Pour le récupérer : en **release**,
**Paramètres → Assistance** → « Copier les logs » (les 500 dernières lignes, à
envoyer au développeur en cas de bug) ; en **build debug**, **Paramètres →
Maintenance** **→ Diagnostic** → « Exporter les
logs » (un `.txt` daté, en-tête de session en tête), « Copier les 500 dernières
lignes » ou « Ouvrir le dossier des logs ». Les traces `STAGE_CUE_SYNC_TRACE` / `STAGE_CUE_AUDIO_TRACE`
y sont écrites aussi quand elles sont actives. Voir
[0025](docs/decisions/0025-journal-fichier-persistant.md).

Par défaut, une ligne par décision : chemin choisi (delta appliqué **avec ses
compteurs**, ou scan complet **avec sa raison**), bilan d'indexation, bilan de
pull dont le nombre de manifests sautés par jeton de sonde. Pour le détail
fichier par fichier :
```sh
flutter run --dart-define=STAGE_CUE_SYNC_TRACE=true   # + STAGE_CUE_AUDIO_TRACE
```

L'état qui décide du prochain lancement est en base, donc inspectable à froid :
`libraries.drive_change_token` / `last_full_scan_at` (scan complet ou delta) et
`library_folders.manifest_probe_token` (sonde de pull). Les deux premiers à
`null` ⇒ scan complet garanti.

## Conventions

- Noms de fichiers : `snake_case.dart` — classes : `PascalCase`
- Commentaires en français, identifiants de code en anglais
- `const` partout où possible dans les widgets
- Les overrides de pad (nom, couleur) vivent dans la table `pads`, le niveau d'un son est son **gain** (`sounds.gain`), réglé dans la fiche de la bibliothèque, sans volume par son ni par pad (0045) — `board_sound_settings` et `board_sounds` n'existent plus depuis v10
- Les use cases sont intentionnellement minces — la logique reste dans le repository ou le domain

## Ce qu'il ne faut pas faire

- Ne pas introduire Riverpod, Bloc ou un autre gestionnaire d'état
- Ne pas modifier les fichiers `*.g.dart` générés — relancer build_runner
- Ne pas jouer un son sans le preloader au préalable (`LoadMode.memory`)
- Ne pas bypasser les migrations Drift — toujours incrémenter `schemaVersion`
- Ne pas ajouter de dépendances sans vérifier `pubspec.yaml` d'abord

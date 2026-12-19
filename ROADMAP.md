# Roadmap — Stage Cue

Ordre recommandé : de haut en bas dans « Prochaines étapes ». Les items cochés `[x]` sont livrés ;
une réserve (« pas testé sur appareil »…) reste écrite tant qu'elle n'est pas levée.

Origine : revue du projet du 2026-12-14 (analyse statique propre, domaine en Dart pur, aucune
dépendance présentation → data, aucun `Icons.*` / `showDialog` direct restant).

## Prochaines étapes

### Qualité & CI

- [x] **Aligner la CI sur `just check`.** `ci.yml` lance désormais `flutter analyze`, comme `just check` (analyse à
  0 issue en local). Vu passer au vert sur GitHub Actions le 2026-12-18.
- [x] **Traiter le `catch (_) {}` métier de `sampler_pad_editing.dart:216`.** Journalisé via `AppLog.warn`, toujours
  non bloquant. `main.dart:149` (repli sur le dossier de support) l'est aussi désormais. `log_sink.dart:311` (test seul)
  et `log_session.dart:37` (suppression du marqueur de sortie) restent muets : ils touchent à la journalisation elle-même.
- [x] **Durcir `analysis_options.yaml`.** `unawaited_futures` (8 sorties corrigées), puis `unnecessary_await_in_return`,
  `unnecessary_lambdas`, `prefer_final_locals`, `prefer_final_in_for_each`, `avoid_dynamic_calls` (66 corrections
  `dart fix` + 3 à la main ; analyse à 0 issue, suite de tests verte). Mesurées et écartées : `prefer_expression_function_bodies`
  (259, style), `avoid_catches_without_on_clauses` (167, catch best-effort voulus), `avoid_redundant_argument_values` (155),
  `avoid_slow_async_io` (105, app desktop), `directives_ordering` (92), `discarded_futures` (80, bruit), `prefer_foreach`,
  `only_throw_errors`. `use_build_context_synchronously`, `avoid_print`, `prefer_const_constructors` sont déjà dans
  `flutter_lints` ; `cancel_subscriptions` écarté (faux positif sur un champ annulé dans un `part`).
- [x] **Tests d'architecture pour les règles aujourd'hui seulement écrites** (`test/architecture_test.dart`) :
  `Icons.*`, `showDialog` / `ScaffoldMessenger` / `showSnackBar` directs, `debugPrint` / `print` hors journaux,
  imports Flutter dans `domain/`, et « `presentation/` n'importe aucune datasource » (liste d'exceptions désormais vide :
  l'éditeur de catalogue et le recalcul de maintenance passent par `TagCatalogEditorRepository` et
  `AutoTagMaintenanceRepository`). Les imports de `data/repositories/` (~30 fichiers) ne sont pas visés : règle non
  tenable en l'état.

- [x] **Migrer de `package:flutter/material.dart` vers `material_ui`** (déprécié depuis Flutter 3.50). Fait le 2026-12-18 :
  100 imports remplacés par `dart fix --code=migrate_design_widgets`, `material_ui` 1.14, `deprecated_member_use` de nouveau
  actif, règle « domaine en Dart pur » étendue à `material_ui` / `cupertino_ui`. Pas de `MaterialUiCompatibilityBridge` :
  aucun widget Material d'un paquet tiers n'est affiché. Analyse à 0 issue, tests verts. *Reste à valider par toi : rendu à
  l'écran.* CI et release sont en Flutter 3.50.3 : CI et `release.yml` (lancé sans tag) verts le 2026-12-18.
- [x] **Essayer le build de release Windows** après les montées de dépendances. Fait le 2026-12-18 :
  `flutter build windows --release` passe en local. Corrigé au passage : `tool/fetch_onnxruntime.sh` attendait ONNX Runtime
  1.28.3 alors que `flutter_onnxruntime` 1.10 demande 1.28.0, ce qui aurait arrêté les jobs Windows et Linux de
  `release.yml` (script relancé avec succès pour les deux). `release.yml` vert le même jour sur GitHub Actions, sans tag : cinq plateformes
  et installeur Inno Setup construits. *Pas essayé : lancement de l'exe et de l'installeur.*

### Tests

- [x] **Établir une vraie mesure de couverture** : `just coverage` (`flutter test --coverage` + `tool/coverage_summary.mjs`).
  Mesure du 2026-12-14 : **59,0 %** des lignes (262 fichiers de `lib/`, hors générés) — `core` 68 %, `sampler/data` 66 %,
  `domain` 74 %, `presentation` 54 %. Limite : seuls les fichiers chargés par un test sont comptés.
  Comblé depuis : `sampler_pad_downloads` (`sampler_pad_downloads_test.dart`, chemins hors ligne / Mode Spectacle / formats
  non supportés ; le téléchargement réussi, qui passe par l'audio natif, n'est pas couvert), puis les voies musique et
  ambiance avec de faux lecteurs (`test/support/voice_harness.dart` ; `music_controller` 78 %, `music_fades` 92 %,
  `ambiance_controller` 72 %, mesurés le 2026-12-19 sur les tests de `presentation/`). Corrigé au passage : un
  lancement par fondu comptait pour zéro lecture, et l'entrée en fondu laissait le pad remplacé « en pause » (*pas
  essayé à l'oreille*). `audio_player_service` 86 % (141/163 lignes, 2026-12-19, `audio_player_service_test.dart`,
  vrai moteur et fichiers muets ; sauté sans périphérique audio, donc sans doute en CI). Réglages et détail d'un pad couverts le 2026-12-19
  (`settings_screen_test.dart`, `pad_details_screen_test.dart`) : `pad_details_screen` 83 %, écran Réglages 45 % (ces
  deux fichiers seuls) ; non couverts : ajout et indexation d'un dossier (sélecteurs natifs, Drive), section d'analyse
  automatique. Comblé le 2026-12-19 (suite complète, 68,8 % au total contre 66,8 % avant) : `google_drive_client`
  77 → 97 %, `google_drive_desktop_auth` 19 → 84 %, `start_offset_editor` 47 → 88 % (lecteur factice via
  `CueAudioService.debugPreviewFactory`, donc joués sans carte son). Corrigé au passage : un téléchargement Drive
  interrompu laissait son `.part` sur le disque. Plus gros trous restants : `drive_folder_picker` (1 %),
  `core/database/sounds.dart` (0 %), `sound_picker_actions` (19 %), écrans de maintenance et dialogue de préparation
  d'une scène (0 %).
- [x] **Migrations Drift** : app pas sortie, donc étapes v2→v55 et `migration_test.dart` supprimés, la v56 est la base
  ([0056](docs/decisions/0056-schema-v56-base-des-migrations.md)). `schema_test.dart` couvre base neuve, index et
  catalogue de tags. *Dès la première sortie : chaque changement de schéma ajoute étape + test de palier.*
- [x] **`GoogleDriveClient`** : classification `_guardRetry` (idempotent) / `_guard` (sans réessai) de chaque appel —
  couverte par `google_drive_client_guard_test.dart` (503 puis 200 : 14 appels rejoués, 4 jamais). Fait le
  2026-12-18 : `getFile`, `getFolderOwnerEmail` et les recherches de dossier par nom, jusque-là sans enveloppe, passent par
  `_guardRetry` ; un 403 de quota n'est plus lu comme « pas d'accès au propriétaire ». L'écran « Ajouter un son » n'attend
  plus Drive pour afficher ses sons (propriétaires rafraîchis ensuite). Tests verts ; *pas essayé sur un compte réel.*
- [x] **`LogRedactor`** : jetons et e-mails jamais écrits dans le journal fichier — couvert par `log_sink_test.dart` (message, erreur, stack trace).
- [x] **Pack d'auto-tag** (`auto_tag_pack*.dart`) : contrôle SHA-256, `.part` puis renommage, échec sans perte du pack installé — couvert par `auto_tag_pack_installer_test.dart`.

### Structure du code

- [x] **Supprimer les 23 `ignore_for_file: invalid_use_of_protected_member`.** Ils portaient sur les extensions `part`
  de `_SamplerScreenState`, `_SettingsScreenState` et `_SoundPickerOverlayState` (appels à `setState`), pas sur
  `SamplerNotifier`. Chaque `State` expose désormais `_rebuild`, relais de `setState` ; les 23 `ignore` sont retirés.
  Aucune nouvelle issue d'analyse (restent 100 `deprecated_member_use` de `material.dart`, venus du passage à Flutter 3.50),
  tests de `presentation/` et d'architecture verts ; pas revu à l'écran.
- [ ] **Découper les plus gros fichiers**, par ordre de rentabilité — partiel. Fait : `library_snapshot_store.dart`
  (~1060 → 4 fichiers `part`), `start_offset_editor.dart` (1110 → 828 + `start_offset_editor_paint.dart`, peintre et
  petits widgets ; analyse et tests verts, pas revu à l'écran), `google_drive_client.dart` (928 → 752 + `google_drive_authenticator.dart`, les
  authentificateurs ; analyse et tests de `core/sync` verts), `settings_indexed_folders_section.dart` (898 → 298 +
  `settings_indexed_folders_rows.dart`, lignes de la liste en `extension` ; analyse et test du widget verts, pas revu à l'écran).
  Reste : rien de prioritaire. `database_tag_seed.dart` (~970) est de la donnée : non prioritaire.

### Dépendances

- [x] **Passer en revue les paquets directs en retard** (47 verrous anciens, 23 contraintes plus anciennes qu'une version
  résoluble — `flutter pub outdated`) : `flutter_soloud`, `flutter_onnxruntime`, `media_kit`,
  `google_sign_in_all_platforms`. *Chaque montée audio demande un essai à l'oreille — reste à valider par toi.*
  Les transitifs peuvent suivre un `flutter pub upgrade` simple.
  Fait le 2026-12-15 : montées sans risque (crypto, drift/drift_dev 2.34, http, path_provider, shared_preferences,
  unorm_dart, uuid) ; `database.g.dart` régénéré, analyse à 0 issue, tests verts. Reste : audio (`flutter_soloud` 4.0→4.1.7
  dans la contrainte, `flutter_onnxruntime` 1.10, `media_kit`) et les sauts majeurs (`google_sign_in*`, `file_picker`,
  `flutter_secure_storage`, `googleapis`).
  Fait le 2026-12-15 : `permission_handler` 13 (*pas essayé sur Android*) et la chaîne `package_info_plus` 10 /
  `win32` 6 / `file_picker` 13 (montent ensemble). Code adapté : `win32` typé (`HWND`, `PCWSTR`, `Win32Result`) dans
  `app.dart`, `disk_space.dart`, `native_libs.dart` ; `FilePicker` statique, `saveFile` rend une `Uri`, extensions via
  `*Options.saveExtensions`. Analyse à 0 issue, tests verts. *Reste à valider par toi, sous Windows : plein écran
  (Mode Spectacle : barre des tâches masquée puis rétablie), export des logs (enregistrer sous), choix d'un dossier
  local ; le test d'espace disque n'est pas couvert.* `getDirectoryPath` est déprécié mais gardé (renvoie un chemin,
  `pickDirectory` une `Uri` `content://` sur Android).
  Fait le 2026-12-15 : `flutter_secure_storage` 11 (options par défaut seules, aucun paramètre retiré utilisé ;
  *pas essayé sur appareil : relire les jetons Drive après mise à jour*), `flutter_onnxruntime` 1.10, drift 2.36 et
  `flutter pub upgrade` (`database.g.dart` régénéré). Analyse à 0 issue, tests verts. *Reste à valider par toi : analyse
  auto des tags à l'oreille/à l'écran.* Fait le 2026-12-15 : `google_sign_in` 7, `google_sign_in_all_platforms` 2, `googleapis` 14, `googleapis_auth` 2, `extension_google_sign_in_as_googleapis_auth` 3. `_MobileGoogleDriveAuthenticator` réécrit pour l'API 7 (singleton `initialize`, `authenticate` + `authorizationClient`, `clearAuthorizationToken` à la reconnexion silencieuse) ; côté Windows/Linux, `signInOffline` (déprécié) remplacé par `lightweightSignIn`. Analyse à 0 issue, tests verts, build Windows non lancé. *Reste à valider par toi : connexion et reconnexion silencieuse Drive sous Windows, puis sur Android/iOS. Android : `google_sign_in_android` 7 exige un `serverClientId` (client OAuth « Web ») quand il n'y a pas de `google-services.json`, ce qui est le cas : `_MobileGoogleDriveAuthenticator` le lit désormais dans `--dart-define=GOOGLE_SERVER_CLIENT_ID` (Android seulement, tests `core/sync` verts) ; reste à créer ce client et le SHA de signature dans la console Google Cloud, puis à essayer sur appareil. `googleapis` 14 → 19 essayé et impossible : `google_sign_in_all_platforms` 2.0.3 impose `googleapis ^14`, à retenter quand il sortira une version suivante.* `media_kit` est à jour.
  Fait le 2026-12-18 : `flutter_soloud` 4.1.7 → 5.6. Adaptés : vumètre (flux `audioVisualizationEvents`, même échelle),
  décodeur de `pcm_decoder.dart` lié en `@Native` au binaire du paquet, échec de démarrage de la sortie audio signalé
  (log et toast : `play()` ne le lève plus). Les codecs Xiph sont désormais téléchargés au build, tag `v1.1.1` figé dans
  `pubspec.yaml` (le hook ne contrôle pas leur empreinte). Mesuré contre la 4.1.7 : échantillons décodés identiques au bit
  près, waveforms et niveau de sortie inchangés, donc aucune réanalyse. Les tests du décodeur natif ne sont plus sautés en CI.
  Analyse à 0 issue, tests verts, build Windows release OK. *Reste à valider par toi : essai à l'oreille (bruitages superposés, boucle
  d'ambiance, fondus, pause et reprise, pré-écoute au casque), vumètre à l'écran, débrancher la sortie audio en cours de
  jeu ; aucun essai sur Android, iOS, macOS ni Linux.* CI et `release.yml` (cinq plateformes, sans tag) verts le 2026-12-18. Possible ensuite, non fait : lecture des M4A/AAC (décodeur du système).
  Arrêt, pause et reprise sans clic faits le 2026-12-19 (fondus de 20 ms dans la salle ; la pré-écoute au casque choisi,
  via media_kit, est inchangée). *Reste à valider par toi, à l'oreille : « Tout arrêter », pause et reprise d'un aperçu,
  redéclenchement d'une musique, changement de scène.*
  Fait le 2026-12-18 : `sqlite3_flutter_libs` retiré (fin de vie ; `sqlite3` 3.x embarque lui-même SQLite, toujours 3.53.4
  dans le build Windows) et `window_manager` 0.5 → 0.7, réécrit sur un autre socle natif, embarqué sous Windows seulement.
  Le plein écran maison est remplacé par celui du paquet ([0057](docs/decisions/0057-plein-ecran-windows-natif.md)) : il
  s'ouvre désormais sur l'écran où se trouve la fenêtre. Analyse à 0 issue, tests verts, build Windows release OK ; bascules
  vérifiées dans une app de test (un écran, échelle 100 %). *Reste à valider par toi, dans Stage Cue : F11 et retour,
  relance en plein écran, Alt-Tab, « Quitter » depuis le menu, deuxième écran ou échelle autre que 100 %, et ouverture de
  ta base.* Seul retard restant : `googleapis`, bloqué par `google_sign_in_all_platforms` (voir plus haut).

- [x] **Réparer le build Android**, refusé par Flutter 3.50.3 (versions trop anciennes). Fait le 2026-12-18 : Gradle 9.1 → 9.5,
  AGP 8.11 → 9.3.1, Kotlin 2.2 → 2.4.20 (celles du modèle Flutter), `kotlinOptions` → `compilerOptions`, et `compileSdk = 37`
  exigé par `permission_handler_android` (`targetSdk` inchangé). APK et AAB release construits en local et sur GitHub Actions ;
  *pas essayé sur appareil*. À surveiller : `flutter_onnxruntime` et `google_sign_in_all_platforms_mobile`
  appliquent encore l'ancien plugin Kotlin, qu'un futur Flutter refusera. APK et AAB ne contiennent plus que `arm64-v8a`
  (2026-12-19) : le plugin Gradle de Flutter écrasait `abiFilters`, désactivé par `disable-abi-filtering=true` dans
  `android/gradle.properties`. APK 111 → 54 Mo, builds release locaux ; *pas vu en CI, pas essayé sur appareil.*

- [x] **Vérifier si `google_sign_in` ET `google_sign_in_all_platforms` sont encore tous deux utilisés.** Oui, aucun
  n'est à retirer : `google_sign_in` sert l'authentificateur mobile/macOS (`google_drive_client.dart`),
  `google_sign_in_all_platforms` celui de Windows/Linux (`google_drive_desktop_auth.dart`).

### Hygiène du dépôt

- [x] **Supprimer `$buildDir/`** (reste d'un build CMake de juillet, déjà gitignoré).
- [x] **Déplacer ou supprimer `tasks.json`** à la racine : tâche `adb connect` avec IP en dur, jamais lue par VS Code
  (attendu : `.vscode/tasks.json`, format `{ "version", "tasks": [] }`). *Fait : déplacé en `.vscode/tasks.json` (non versionné, IP en dur).*

## En cours de validation

- [ ] **Multipads enregistrés** (ADR 0051) : version locale (v52) et synchro Drive (v53) livrées et
  poussées. *Reste à valider par toi : comportement à l'écran, synchro entre deux appareils.*
- [ ] **Analyse automatique des tags** (ADR 0029–0031) : pipeline implémenté (2026-11-04). *Reste à faire de ton côté :
  voir `autotag-initiative` dans la mémoire du projet.*

## Livré (récent)

- [x] Vue « Libre » d'une scène : grille à cellules, réserve de pads non placés, pad déplacé qui se transforme
  (ADR 0055, v56).
- [x] Sons au format audio non décodable : signalés et masqués.

## Hors périmètre / non planifié

- Aucun item pour l'instant. Rien de ce qui précède n'est une décision d'architecture : un changement de
  convention (ex. découpage du notifier) passe par `docs/decisions/` avant d'être fait.

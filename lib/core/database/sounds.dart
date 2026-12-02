import 'package:drift/drift.dart';

enum SoundType { soundEffect, music, ambiance }

enum PadPlayMode { random, sequential }

/// Bibliothèque portable : un dossier (potentiellement synchronisé via Drive)
/// qui regroupe des fichiers audio + leurs métadonnées. Sert de racine pour
/// résoudre les chemins relatifs des sons sur n'importe quel appareil.
class Libraries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  // Racine locale (cache) où les fichiers de la bibliothèque sont matérialisés.
  TextColumn get localRootPath => text()();
  // Identifiant du dossier distant (Google Drive) — null tant que non connecté.
  TextColumn get driveFolderId => text().nullable()();

  /// Chemin relatif dans Drive (sans e-mail propriétaire).
  TextColumn get drivePath => text().nullable()();

  /// E-mail du propriétaire du dossier Drive lié.
  TextColumn get ownerEmail => text().nullable()();

  /// Drive d'équipe parent, si le dossier est dans un drive partagé.
  TextColumn get sharedDriveId => text().nullable()();
  // Dernière révision de snapshot DB connue localement (cf. sync).
  IntColumn get lastSyncedRevision =>
      integer().withDefault(const Constant(0))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Si true, les nouveaux fichiers indexés sont téléchargés automatiquement.
  BoolColumn get autoDownload => boolean().withDefault(const Constant(false))();

  /// Jeton de reprise du parcours des changements Drive (`changes.list`).
  /// `null` = jamais scanné, ou jeton invalidé → prochain lancement en scan
  /// complet. Opaque : à ne comparer ni ordonner, seulement transmettre.
  TextColumn get driveChangeToken => text().nullable()();

  /// Date du dernier scan COMPLET de l'arborescence Drive.
  ///
  /// Le parcours incrémental n'élague jamais par différence d'ensembles : il ne
  /// retire que ce que Drive lui signale explicitement. Il peut donc accumuler
  /// une dérive (changement manqué, delta partiellement applicable). Ce champ
  /// borne cette dérive en forçant un scan complet périodique. Horloge LOCALE
  /// des deux côtés de la comparaison — jamais opposée à une horloge serveur.
  DateTimeColumn get lastFullScanAt => dateTime().nullable()();
}

/// Nœud « dossier » d'une bibliothèque Drive : chaque dossier contenant de
/// l'audio possède ses fichiers DIRECTS et, à terme, sa propre BDD snapshot
/// co-localisée (`.stagecue/library.db` dans CE dossier). Identité = le couple
/// (bibliothèque racine, [driveFolderId]) : lier un parent puis un enfant pointe
/// vers le même nœud au lieu de dupliquer les fichiers partagés.
class LibraryFolders extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get libraryId =>
      integer().references(Libraries, #id, onDelete: KeyAction.cascade)();

  /// Identifiant du dossier Drive (immuable) — ancre de l'emplacement de la BDD.
  TextColumn get driveFolderId => text()();

  /// Chemin du dossier relatif à la racine de la bibliothèque ('' = racine).
  TextColumn get relativePath => text().withDefault(const Constant(''))();

  /// Révision de snapshot connue pour CE dossier (bookkeeping par-dossier).
  IntColumn get lastSyncedRevision =>
      integer().withDefault(const Constant(0))();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  /// Jeton de sonde du manifest au dernier pull CONCLUANT de ce nœud (fusionné
  /// ou constaté à jour) : le `modifiedTime` Drive sérialisé en ISO-8601 UTC.
  /// Le pull s'en sert pour ne pas retélécharger un manifest inchangé — le
  /// listing groupé ramène déjà ce champ gratuitement.
  ///
  /// **Texte et non `dateTime()` à dessein.** C'est une clé de cache opaque, que
  /// l'on ne compare que par égalité, jamais par ordre. Une colonne `dateTime()`
  /// serait un piège : Drift la stocke en secondes epoch (la précision
  /// milliseconde de Drive serait perdue) et la relit en heure LOCALE, alors que
  /// Drive émet de l'UTC — `==` sur `DateTime` distinguant les deux fuseaux, la
  /// comparaison échouerait toujours et le cache ne servirait jamais, sans que
  /// rien ne le signale. `null` = jamais sondé → on télécharge.
  TextColumn get manifestProbeToken => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {libraryId, driveFolderId},
  ];
}

/// Jonction bibliothèque ↔ nœud dossier (VUE PARTAGÉE). Un nœud [LibraryFolders]
/// a un unique propriétaire (`libraryId` = home, qui synchronise son `.stagecue`
/// et sert de base aux chemins). Mais plusieurs bibliothèques peuvent VOIR le
/// même dossier quand leurs liens se recouvrent (parent lié comme A, sous-dossier
/// lié comme B) : chaque bibliothèque dont l'indexation atteint un dossier y est
/// rattachée ici, sans dupliquer ni les fichiers ni le nœud. La visibilité des
/// sons dans le picker et le recâblage des boards passent par cette table.
class FolderMemberships extends Table {
  IntColumn get libraryId =>
      integer().references(Libraries, #id, onDelete: KeyAction.cascade)();
  IntColumn get folderId =>
      integer().references(LibraryFolders, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {libraryId, folderId};
}

class Sounds extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()(); // Nom de fichier sans extension
  // Nom affiché sur le pad. Jamais vide : vaut `title` tant que l'utilisateur ne
  // l'a pas personnalisé. NOT NULL sans défaut (v40) → tout insert doit le fournir.
  TextColumn get displayName => text()();
  TextColumn get filePath => text()(); // Chemin local (legacy ou cache dérivé)
  IntColumn get type => intEnum<SoundType>().nullable()();
  IntColumn get color => integer().nullable()(); // Couleur personnalisée (ARGB)

  /// Gain du son (décision 0045) : facteur linéaire (≥ 0, peut dépasser 1.0),
  /// le **seul** niveau propre à un son, appliqué **une fois** à la lecture.
  /// 1.0 = le fichier tel quel. Réglé dans la fiche de la bibliothèque (en dB,
  /// −24 à +12) ou par « Auto » (sonie mesurée, décisions 0036 et 0044) ; aucun
  /// autre écran ne le change. Propriété de contenu : voyage dans le snapshot de
  /// dossier. Remplace `volume` (0–1) et `loudness_gain` d'avant la v50.
  RealColumn get gain => real().withDefault(const Constant(1.0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  // ── Portabilité (bibliothèques synchronisables) ──────────────────────────
  // Bibliothèque d'appartenance ; null = son purement local (legacy).
  IntColumn get libraryId => integer().nullable().references(
    Libraries,
    #id,
    onDelete: KeyAction.setNull,
  )();
  // Chemin relatif à la racine de la bibliothèque ; null pour les sons locaux.
  TextColumn get relativePath => text().nullable()();
  // Empreinte de contenu (FNV-1a) pour réidentifier un fichier déplacé/renommé.
  TextColumn get contentHash => text().nullable()();
  // Identifiant Drive stable du fichier : immuable au renommage/déplacement,
  // c'est la source de vérité de l'identité d'un son de bibliothèque Drive.
  // null pour un son local ou pas encore réconcilié avec l'index Drive.
  TextColumn get driveFileId => text().nullable()();
  // Marque de révision DISTANTE du fichier Drive (`md5Checksum`). Change quand le
  // contenu est écrasé « en place » sur Drive à ID constant : sert à détecter une
  // édition (le cache local, la waveform et le contentHash deviennent périmés et
  // doivent être invalidés). Le `type`, lui, ne change jamais ici (cf. audio.md).
  // null = son local, legacy, ou pas encore réconcilié avec l'index Drive.
  TextColumn get driveMd5 => text().nullable()();
  // Dossier propriétaire (ses fichiers directs) : unité d'appartenance et de
  // snapshot par-dossier. null = son local ou antérieur au modèle par-dossier.
  IntColumn get folderId => integer().nullable().references(
    LibraryFolders,
    #id,
    onDelete: KeyAction.setNull,
  )();
  // ── Accès rapide live (refonte UX P3) ────────────────────────────────────
  /// Marqué favori par l'opérateur : accès 1-tap aux sons du spectacle.
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  /// Dernière lecture (pré-écoute ou déclenchement) — tri par récence.
  DateTimeColumn get lastPlayedAt => dateTime().nullable()();

  /// Enveloppe RMS pré-calculée (1 octet 0–255 par barre) pour dessiner la
  /// waveform en régie musique — clé implicite = contenu (immuable). null tant
  /// que non calculée (son non-musique, fichier absent, ou probe échoué) ;
  /// remplie paresseusement au premier chargement du son musique.
  BlobColumn get waveform => blob().nullable()();

  /// Génération de l'extraction (`kWaveformProbeGeneration`) en vigueur lors de
  /// la DERNIÈRE tentative aboutie, succès (enveloppe) comme échec « format ».
  /// `null` = jamais tenté, ou enveloppe antérieure au marquage des succès : à
  /// (re)tenter. Permet de ne PAS re-sonder en boucle un fichier que le backend
  /// de sampling refuse, tout en re-tentant AUTOMATIQUEMENT après une
  /// amélioration de l'extraction (ex. upgrade flutter_soloud, nouvel
  /// algorithme) — échecs comme enveloppes obsolètes.
  IntColumn get waveformProbeGeneration => integer().nullable()();

  /// Point d'entrée de lecture, en millisecondes depuis le début du fichier :
  /// tout déclenchement (bruitage ou régie musique) démarre ici au lieu du
  /// sample 0. 0 = début du fichier. Propriété de contenu comme [waveform].
  IntColumn get startOffsetMs => integer().withDefault(const Constant(0))();

  /// Son « traité » : passe à true au premier « Enregistrer »/« Valider »
  /// depuis la fiche de la bibliothèque (y compris sans modification), ou par
  /// validation en masse de la file « À traiter » ; ne revient jamais à
  /// false. Annotation locale comme
  /// [isFavorite] : absente de l'export du snapshot dossier.
  BoolColumn get isProcessed => boolean().withDefault(const Constant(false))();

  /// Date de la dernière analyse automatique du son (tags posés par le modèle
  /// embarqué, cf. décision 0029). `null` = jamais analysé : candidat à
  /// l'analyse. Renseignée même si l'analyse n'a posé aucun tag, pour ne pas
  /// ré-analyser en boucle. Annotation locale comme [isProcessed] : absente de
  /// l'export du snapshot dossier.
  DateTimeColumn get autoTaggedAt => dateTime().nullable()();

  /// Empreinte audio calculée par le modèle d'analyse (MuQ-MuLan, décision
  /// 0029) : 512 flottants 32 bits petit-boutiste, moyenne des latents des
  /// clips, non renormalisée. `null` = jamais analysé, ou non analysable (alors
  /// [autoTaggedAt] est renseignée). Conservée pour que le recentrage par
  /// ambiance sur la bibliothèque (et un vocabulaire d'ambiances élargi) se
  /// recalcule sans ré-analyser le son. Annotation locale comme [autoTaggedAt] :
  /// absente de l'export du snapshot dossier.
  BlobColumn get autoEmbedding => blob().nullable()();

  /// Génération de la mesure « auto » (`kGainMeasureGeneration`, décisions 0036
  /// et 0044) dont [gain] est issu : écrite avec chaque gain mesuré par l'app
  /// (création, premier fichier, « Auto » de la fiche, recalcul en masse).
  /// `null` = jamais mesuré : gain par défaut, réglé à la main, ou hérité d'avant
  /// la v51. Un gain à 1.0 **et** `null` est un son que l'app n'a jamais mesuré,
  /// ce qu'un 1.0 seul ne dit pas (0 dB voulu ou son intact). Annotation locale
  /// comme [autoTaggedAt] : absente de l'export du snapshot dossier ; un appareil
  /// qui importe un gain ≠ 1.0 n'en a pas besoin, et un 1.0 reçu se remesure au
  /// pire une fois.
  IntColumn get gainMeasureGeneration => integer().nullable()();
}

class SoundBoards extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get color => integer().nullable()(); // Couleur ARGB personnalisée
  IntColumn get icon =>
      integer().nullable()(); // IconData.codePoint ; null = carré
  /// Bibliothèque Drive propriétaire ; null = scène locale non synchronisée.
  /// Retirer la bibliothèque rend la scène locale (elle n'est pas supprimée).
  IntColumn get libraryId => integer().nullable().references(
    Libraries,
    #id,
    onDelete: KeyAction.setNull,
  )();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Identité stable et PORTABLE du board (UUID). Permet de reconnaître le même
  /// board d'un appareil à l'autre lors de la fusion, indépendamment de l'`id`
  /// local (qui diffère entre appareils). null pour les boards antérieurs à v27
  /// pas encore réconciliés ; un backfill leur en attribue un.
  TextColumn get boardKey => text().nullable()();

  /// Dernière modification locale du board OU de ses pads. Arbitre la fusion
  /// « dernier écrivain gagne » PAR BOARD : deux régisseurs qui éditent deux
  /// scènes différentes ne s'écrasent plus (fusion), et sur une même scène la
  /// version la plus récente l'emporte.
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  /// Vues de la scène (décision 0054) : clés de `BoardView` séparées par des
  /// virgules, dans l'ordre canonique de l'enum (`BoardView.encodeSet`). Une
  /// scène n'a que celles qu'on lui a données ; jamais vide. Voyage avec le
  /// board dans le snapshot racine.
  TextColumn get layouts => text().withDefault(const Constant('grid'))();

  /// Taille de la grille de la vue « Libre » (décision 0055), en cellules.
  /// Bornée à 1–12 par l'application, jamais par le schéma.
  IntColumn get freeCols => integer().withDefault(const Constant(6))();
  IntColumn get freeRows => integer().withDefault(const Constant(4))();
}

class WatchedPaths extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get path => text()(); // Chemin du dossier local surveillé
  BoolColumn get isDirectory => boolean().withDefault(const Constant(true))();

  /// E-mail du propriétaire Drive (dossiers SAF cloud), si résolu.
  TextColumn get accountEmail => text().nullable()();

  /// Identifiant fichier Drive extrait de l'URI SAF, pour résolution API.
  TextColumn get driveFileId => text().nullable()();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();
}

class Pads extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get boardId =>
      integer().references(SoundBoards, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().nullable()();
  IntColumn get color => integer().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get rowIndex => integer().withDefault(const Constant(0))();
  IntColumn get playMode =>
      intEnum<PadPlayMode>().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Touche qui déclenche le pad (`LogicalKeyboardKey.keyId`), sa place dans la
  /// vue clavier de la scène (décision 0054) ; null = aucune. Appartient au pad
  /// donc à son board : elle voyage avec lui dans le snapshot racine.
  IntColumn get hotkey => integer().nullable()();

  /// Cellule du pad dans la vue « Libre » de la scène (décision 0055) : colonne
  /// et rangée, 0-based, toujours ensemble ; null = pas posé (dans la réserve).
  IntColumn get freeCol => integer().nullable()();
  IntColumn get freeRow => integer().nullable()();
}

class PadSounds extends Table {
  IntColumn get padId =>
      integer().references(Pads, #id, onDelete: KeyAction.cascade)();
  IntColumn get soundId =>
      integer().references(Sounds, #id, onDelete: KeyAction.cascade)();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {padId, soundId};
}

/// Multipad enregistré dans la bibliothèque : un modèle (nom, couleur, mode de
/// lecture, liste ordonnée de sons) qu'on repose sur un plateau en pad
/// ordinaire. C'est une COPIE : le pad posé et le modèle ne se suivent pas
/// (décision 0051). Les sons ne sont pas dupliqués — seuls leurs ids sont
/// référencés, donc gain et waveform restent ceux de la bibliothèque.
class SavedMultipads extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Identité stable et PORTABLE (UUID), pour reconnaître le même modèle d'un
  /// appareil à l'autre quand ils seront synchronisés. Unique.
  TextColumn get multipadKey => text()();
  TextColumn get name => text()();
  IntColumn get color => integer().nullable()();
  IntColumn get playMode =>
      intEnum<PadPlayMode>().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Dernière modification : arbitre la fusion « dernier écrivain gagne ».
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  /// Bibliothèque Drive propriétaire (v53), celle du plateau d'où le modèle a
  /// été enregistré ; null = modèle local, jamais synchronisé. Retirer la
  /// bibliothèque le rend local (il n'est pas supprimé), comme une scène.
  IntColumn get libraryId => integer().nullable().references(
    Libraries,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Dernière lecture depuis la recherche-éclair (v54), pour le parcours des
  /// récents. Annotation locale, comme `sounds.last_played_at` : absente du
  /// snapshot, et écrite sans toucher `updated_at` (sinon chaque lecture
  /// gagnerait la fusion « dernier écrivain gagne » sur les autres appareils).
  DateTimeColumn get lastPlayedAt => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {multipadKey},
  ];
}

/// Trace de la suppression d'un multipad enregistré synchronisé (v53). Sans
/// elle, un modèle supprimé sur un appareil reviendrait à la prochaine fusion du
/// snapshot d'un autre (la fusion est une union). Publiée dans le snapshot
/// racine ; un modèle plus récent que la trace la remplace (il a été modifié
/// après la suppression).
class SavedMultipadTombstones extends Table {
  TextColumn get multipadKey => text()();
  IntColumn get libraryId =>
      integer().references(Libraries, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get deletedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {multipadKey};
}

class SavedMultipadSounds extends Table {
  IntColumn get multipadId =>
      integer().references(SavedMultipads, #id, onDelete: KeyAction.cascade)();
  IntColumn get soundId =>
      integer().references(Sounds, #id, onDelete: KeyAction.cascade)();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {multipadId, soundId};
}

class TagCategories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get color => integer()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get description => text().nullable()();
}

class TagItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId =>
      integer().references(TagCategories, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get normalizedName => text()();
  TextColumn get description => text().nullable()();

  @override
  String get tableName => 'tags';

  @override
  List<Set<Column>> get uniqueKeys => [
    {categoryId, normalizedName},
  ];
}

class SoundTags extends Table {
  IntColumn get soundId =>
      integer().references(Sounds, #id, onDelete: KeyAction.cascade)();
  IntColumn get tagId =>
      integer().references(TagItems, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {soundId, tagId};
}

/// Suggestions de tags de l'analyse automatique (décisions 0030 et 0031) : une
/// couche à part de [SoundTags], qui ne contient que les tags de l'utilisateur.
///
/// Une suggestion n'est **pas un tag** : elle s'affiche toujours dans le
/// formulaire du son, avec son [score], et n'entre dans les tags (`sound_tags`)
/// que si l'utilisateur l'accepte. Une ligne est écrite une fois par l'analyse et
/// ne change plus ; elle se synchronise entre appareils (union).
class SoundAutoTags extends Table {
  IntColumn get soundId =>
      integer().references(Sounds, #id, onDelete: KeyAction.cascade)();
  IntColumn get tagId =>
      integer().references(TagItems, #id, onDelete: KeyAction.cascade)();

  /// Confiance relative du modèle, entre 0 et 1 (`MoodTagRule` : part de
  /// l'ambiance dans la répartition du son). Pas une probabilité calibrée.
  RealColumn get score => real()();

  /// Date de la pose — arbitre la fusion de synchro (dernière écriture gagnante).
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {soundId, tagId};
}

class TagAliases extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get tagId =>
      integer().references(TagItems, #id, onDelete: KeyAction.cascade)();
  TextColumn get alias => text()();
  TextColumn get normalizedAlias => text()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {normalizedAlias},
  ];
}

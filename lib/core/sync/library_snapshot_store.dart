import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../features/sampler/domain/entities/board_view.dart';
import '../../features/sampler/domain/entities/free_grid.dart';
import '../database/database.dart' as db;
import '../database/sounds.dart' show PadPlayMode, SoundType;
import 'library_sound_paths.dart';
import 'sync_log.dart';

part 'library_snapshot_boards.dart';
part 'library_snapshot_multipads.dart';
part 'library_snapshot_folder_import.dart';

/// Export et fusion de snapshots SQLite limités à une bibliothèque Drive
/// (sons, scènes, pads, tags associés).
class LibrarySnapshotStore {
  final db.AppDatabase _database;
  final Map<int, int> _soundIdMap = {};
  final Map<int, int> _boardIdMap = {};
  final Map<int, int> _padIdMap = {};
  final Map<int, int> _tagIdMap = {};

  LibrarySnapshotStore(this._database);

  /// Exporte le snapshot RACINE d'une bibliothèque : ses boards + pads, et ses
  /// multipads enregistrés (avec les traces de leur suppression). Les pads et
  /// les multipads enregistrés
  /// référencent leurs sons par `driveFileId` (identité forte, portable) avec
  /// repli sur `relativePath` (portable lui aussi) quand l'ID Drive manque — les
  /// sons eux-mêmes vivent dans les snapshots PAR DOSSIER, pas ici.
  Future<int> exportLibrarySnapshot(int libraryId, String targetPath) async {
    final target = File(targetPath);
    if (await target.exists()) {
      await target.delete();
    }

    final escaped = _escapePath(targetPath);
    await _database.customStatement("ATTACH DATABASE '$escaped' AS snap");
    try {
      await _database.customStatement('''
        CREATE TABLE snap.sound_boards AS
        SELECT * FROM sound_boards WHERE library_id = $libraryId
      ''');
      await _database.customStatement('''
        CREATE TABLE snap.pads AS
        SELECT p.* FROM pads p
        INNER JOIN sound_boards b ON b.id = p.board_id
        WHERE b.library_id = $libraryId
      ''');
      // pad_sounds portent le driveFileId ET le relativePath du son (pas son id
      // local) : la résolution au merge se fait par identité forte (driveFileId)
      // puis par chemin portable (relativePath) en repli, une fois les snapshots
      // dossier fusionnés. On ne garde QUE les pads dont le son a au moins l'une
      // des deux clés portables ; un son purement local (les deux NULL) ne peut
      // pas voyager (le picker interdit d'en placer dans un board Drive).
      await _database.customStatement('''
        CREATE TABLE snap.pad_sounds AS
        SELECT ps.pad_id, ps.sort_order, ps.added_at,
               s.drive_file_id, s.relative_path
        FROM pad_sounds ps
        INNER JOIN pads p ON p.id = ps.pad_id
        INNER JOIN sound_boards b ON b.id = p.board_id
        INNER JOIN sounds s ON s.id = ps.sound_id
        WHERE b.library_id = $libraryId
          AND (s.drive_file_id IS NOT NULL OR s.relative_path IS NOT NULL)
      ''');
      // Multipads enregistrés (décision 0051), même convention que les pads :
      // sons par driveFileId et relativePath. Les modèles locaux
      // (`library_id` null) ne voyagent pas. Les traces de suppression
      // accompagnent les modèles : sans elles, un autre appareil les ramènerait.
      await _database.customStatement('''
        CREATE TABLE snap.saved_multipads AS
        SELECT id, multipad_key, name, color, play_mode, created_at, updated_at
        FROM saved_multipads WHERE library_id = $libraryId
      ''');
      await _database.customStatement('''
        CREATE TABLE snap.saved_multipad_sounds AS
        SELECT m.multipad_id, m.sort_order, s.drive_file_id, s.relative_path
        FROM saved_multipad_sounds m
        INNER JOIN saved_multipads sm ON sm.id = m.multipad_id
        INNER JOIN sounds s ON s.id = m.sound_id
        WHERE sm.library_id = $libraryId
          AND (s.drive_file_id IS NOT NULL OR s.relative_path IS NOT NULL)
      ''');
      await _database.customStatement('''
        CREATE TABLE snap.saved_multipad_tombstones AS
        SELECT multipad_key, deleted_at FROM saved_multipad_tombstones
        WHERE library_id = $libraryId
      ''');
    } finally {
      await _detachSnapshot();
    }

    return target.length();
  }

  /// Fusionne le snapshot RACINE de façon INTELLIGENTE (fusion board-par-board,
  /// pas d'écrasement global) et recâble les pads sur les sons locaux via leur
  /// `driveFileId`. Les sons ne sont PAS touchés ici (gérés par
  /// [mergeFolderSnapshot]) — appeler les merges de dossiers AVANT celui-ci pour
  /// que les sons référencés existent.
  Future<void> mergeLibrarySnapshot(
    int libraryId,
    String sourcePath, {
    String? driveFolderId,
  }) async {
    if (!await File(sourcePath).exists()) return;

    final escaped = _escapePath(sourcePath);
    await _database.customStatement("ATTACH DATABASE '$escaped' AS snap");
    try {
      // ATTACH/DETACH doivent rester hors de la transaction Drift : un DETACH
      // avant COMMIT provoque « database snap is locked » sous SQLite.
      await _database.transaction(() async {
        if (await _snapHasTable('sound_boards')) await _mergeBoards(libraryId);
        // Absent d'un snapshot publié par un appareil antérieur à la v53 : les
        // modèles locaux restent alors intacts (la fusion est une union).
        if (await _snapHasTable('saved_multipads')) {
          await _mergeSavedMultipads(libraryId);
        }
      });
    } finally {
      await _detachSnapshot();
    }
  }

  // ── Snapshot PAR DOSSIER (modèle BDD-par-dossier) ─────────────────────────
  //
  // Un nœud dossier possède ses fichiers DIRECTS. Le snapshot est donc écrit en
  // chemins « folder-relative » (= basename), portables : n'importe quel appareil
  // le fusionne dans SON nœud (qui a son propre relativePath racine) sans
  // dépendre de l'arborescence de l'appareil source. Les boards/pads ne sont pas
  // ici (ils vivent au niveau bibliothèque/racine).

  /// Exporte les sons (et leurs tags) du dossier [folderId] en chemins
  /// folder-relative vers un fichier SQLite autonome.
  Future<int> exportFolderSnapshot(int folderId, String targetPath) async {
    final target = File(targetPath);
    if (await target.exists()) {
      await target.delete();
    }

    final escaped = _escapePath(targetPath);
    await _database.customStatement("ATTACH DATABASE '$escaped' AS snap");
    try {
      // Colonnes explicites : `is_favorite` et `last_played_at` sont des
      // annotations locales qui ne voyagent pas (et `markPlayed` s'écrit sans
      // déclencher de push en conséquence). Pas de `SELECT *` ici.
      //
      // `volume` et `loudness_gain` n'existent plus (décision 0045) mais restent
      // publiés pour les appareils en v49 ou avant : leur import lit `volume` sans
      // garde et ferait échouer le pull du dossier. Un appareil en v49 joue
      // `volume × loudness_gain`, donc `1.0` et le gain donnent exactement le
      // niveau d'ici. À retirer quand plus aucun appareil n'est en v49.
      await _database.customStatement('''
        CREATE TABLE snap.sounds AS
        SELECT id, title, display_name, file_path, type, color, gain,
               1.0 AS volume, gain AS loudness_gain, created_at, library_id,
               relative_path, content_hash, drive_file_id
        FROM sounds WHERE folder_id = $folderId
      ''');

      // Re-base relative_path en folder-relative (basename) : le nœud possède
      // des fichiers directs. SQLite n'a pas de fonction basename → fait en Dart.
      final rows = await _database
          .customSelect('SELECT id, relative_path FROM snap.sounds')
          .get();
      for (final row in rows) {
        final raw = row.read<String?>('relative_path');
        if (raw == null || raw.isEmpty) continue;
        final name = p.posix.basename(raw);
        if (name == raw) continue;
        await _database.customStatement(
          'UPDATE snap.sounds SET relative_path = ? WHERE id = ?',
          [name, row.read<int>('id')],
        );
      }

      await _database.customStatement('''
        CREATE TABLE snap.tag_items AS
        SELECT DISTINCT ti.* FROM tags ti
        INNER JOIN sound_tags st ON st.tag_id = ti.id
        INNER JOIN sounds s ON s.id = st.sound_id
        WHERE s.folder_id = $folderId
        UNION
        SELECT DISTINCT ti.* FROM tags ti
        INNER JOIN sound_auto_tags sa ON sa.tag_id = ti.id
        INNER JOIN sounds s ON s.id = sa.sound_id
        WHERE s.folder_id = $folderId
      ''');
      await _database.customStatement('''
        CREATE TABLE snap.tag_categories AS
        SELECT DISTINCT tc.* FROM tag_categories tc
        INNER JOIN snap.tag_items ti ON ti.category_id = tc.id
      ''');
      await _database.customStatement('''
        CREATE TABLE snap.sound_tags AS
        SELECT st.* FROM sound_tags st
        INNER JOIN sounds s ON s.id = st.sound_id
        WHERE s.folder_id = $folderId
      ''');
      // Suggestions de l'IA avec leur score (décision 0031). `hidden` n'existe
      // plus ici, mais un appareil en v45 le lit encore à la fusion : on le publie
      // à 0 (jamais masqué) plutôt que de lui faire échouer le pull.
      await _database.customStatement('''
        CREATE TABLE snap.sound_auto_tags AS
        SELECT sa.sound_id, sa.tag_id, 0 AS hidden, sa.score, sa.updated_at
        FROM sound_auto_tags sa
        INNER JOIN sounds s ON s.id = sa.sound_id
        WHERE s.folder_id = $folderId
      ''');
      await _database.customStatement('''
        CREATE TABLE snap.tag_aliases AS
        SELECT DISTINCT ta.* FROM tag_aliases ta
        INNER JOIN snap.tag_items ti ON ti.id = ta.tag_id
      ''');
    } finally {
      await _detachSnapshot();
    }

    return target.length();
  }

  /// Fusionne le snapshot d'un dossier dans le nœud [folderId] local.
  ///
  /// Stratégie **upsert par driveFileId** (pas purge-replace) : les sons
  /// survivants gardent leur ligne — donc leurs liens pad→son et leurs
  /// annotations locales (favori, récence) restent intacts. Les sons absents du
  /// snapshot (retirés côté distant) sont supprimés.
  Future<void> mergeFolderSnapshot(int folderId, String sourcePath) async {
    if (!await File(sourcePath).exists()) return;

    final escaped = _escapePath(sourcePath);
    await _database.customStatement("ATTACH DATABASE '$escaped' AS snap");
    try {
      await _database.transaction(() async {
        final folder = await (_database.select(
          _database.libraryFolders,
        )..where((f) => f.id.equals(folderId))).getSingleOrNull();
        if (folder == null) return;
        if (!await _snapHasTable('sounds')) return;

        final library = await (_database.select(
          _database.libraries,
        )..where((l) => l.id.equals(folder.libraryId))).getSingleOrNull();

        await _importFolderSounds(
          folderId: folderId,
          libraryId: folder.libraryId,
          folderRelativePath: folder.relativePath,
          localRoot: library?.localRootPath,
        );

        if (await _snapHasTable('tag_items')) {
          await _importTags();
        }
        if (await _snapHasTable('sound_tags')) {
          // Remplace les tags du dossier (le distant fait foi) avant réimport.
          await _database.customStatement(
            'DELETE FROM sound_tags WHERE sound_id IN '
            '(SELECT id FROM sounds WHERE folder_id = ?)',
            [folderId],
          );
          await _importSoundTags();
        }
        if (await _snapHasTable('sound_auto_tags')) {
          if (await _snapColumnExists('sound_auto_tags', 'score')) {
            await _mergeSoundAutoTags();
          } else {
            // Appareil en v45 : ses tags de l'IA n'ont pas de score et étaient
            // des tags à part entière, pas des suggestions (décision 0031).
            SyncLog.info(
              'Snapshot : tags de l\'IA d\'un appareil plus ancien (sans '
              'score) ignorés.',
            );
          }
        }
        // Après tous les imports de tags : un snapshot d'un appareil en retard
        // peut avoir recréé un tag que le catalogue a retiré depuis (0043).
        await _database.reconcileTagCatalog();
      });
    } finally {
      await _detachSnapshot();
    }
  }

  Future<bool> _snapHasTable(String table) async {
    final rows = await _database
        .customSelect(
          "SELECT name FROM snap.sqlite_master WHERE type = 'table' AND name = ?",
          variables: [Variable<String>(table)],
        )
        .get();
    return rows.isNotEmpty;
  }

  /// Vrai si la colonne existe dans la table du snapshot attaché. Robustesse
  /// face à un ancien snapshot dépourvu de `board_key`/`updated_at`.
  Future<bool> _snapColumnExists(String table, String column) async {
    final rows = await _database
        .customSelect('PRAGMA snap.table_info($table)')
        .get();
    return rows.any((r) => r.read<String>('name') == column);
  }

  Future<void> _detachSnapshot() async {
    await _database.customStatement('DETACH DATABASE snap');
  }

  String _escapePath(String path) =>
      p.normalize(path).replaceAll('\\', '/').replaceAll("'", "''");
}

part of 'library_snapshot_store.dart';

/// Fusion des boards et pads du snapshot racine (voir `LibrarySnapshotStore`).
extension _BoardsSnapshotMerge on LibrarySnapshotStore {
  /// Fusion INTELLIGENTE des boards, SANS purge globale :
  /// - chaque board est identifié par sa clé portable `board_key` ;
  /// - un board présent des deux côtés → « dernier écrivain gagne » via
  ///   `updated_at` : on n'écrase le local que si le distant est plus récent ;
  /// - un board présent SEULEMENT en local (autre scène éditée en parallèle) est
  ///   CONSERVÉ — c'est tout l'intérêt : deux régisseurs sur deux scènes ne
  ///   s'écrasent plus ;
  /// - un board présent seulement dans le snapshot est inséré.
  ///
  /// Les pads d'un board (ré)importé sont remplacés puis recâblés sur les sons
  /// locaux. Un board conservé (local plus récent) garde ses pads intacts.
  Future<void> _mergeBoards(int libraryId) async {
    _boardIdMap.clear();
    _padIdMap.clear();

    final hasKey = await _snapColumnExists('sound_boards', 'board_key');
    final hasUpdatedAt = await _snapColumnExists('sound_boards', 'updated_at');
    // Un snapshot d'avant la v55 n'a pas de vues : toute scène offrait alors la
    // grille et le clavier (décision 0054), c'est ce qu'on lui rend.
    final hasLayouts = await _snapColumnExists('sound_boards', 'layouts');
    // Avant la v56, pas de taille de grille libre : la taille par défaut.
    final hasFreeSize = await _snapColumnExists('sound_boards', 'free_cols');

    final boardRows = await _database
        .customSelect('SELECT * FROM snap.sound_boards ORDER BY id')
        .get();
    for (final row in boardRows) {
      final snapBoardId = row.read<int>('id');
      final createdAt = row.read<DateTime>('created_at');
      final snapKey = hasKey ? row.read<String?>('board_key') : null;
      final snapUpdatedAt = hasUpdatedAt
          ? (row.read<DateTime?>('updated_at') ?? createdAt)
          : createdAt;
      final effectiveKey = snapKey ?? const Uuid().v4();
      final snapLayouts = hasLayouts
          ? BoardView.encodeSet(
              BoardView.decodeSet(row.read<String?>('layouts')),
            )
          : BoardView.encodeSet(BoardView.legacyViews);

      final snapFreeCols = hasFreeSize
          ? clampFreeGridSide(
              row.read<int?>('free_cols') ?? kFreeGridDefaultCols,
            )
          : kFreeGridDefaultCols;
      final snapFreeRows = hasFreeSize
          ? clampFreeGridSide(
              row.read<int?>('free_rows') ?? kFreeGridDefaultRows,
            )
          : kFreeGridDefaultRows;

      // Recherche GLOBALE, comme l'index d'unicité `board_key` : le scoper à la
      // bibliothèque tirée laissait passer un board de même clé possédé
      // ailleurs (deux liens Drive recouvrant la même racine) ou resté local
      // (`library_id` null). La fusion prenait alors le chemin « inconnu »,
      // tentait un INSERT et faisait échouer l'ajout du dossier Drive entier
      // sur `UNIQUE constraint failed: sound_boards.board_key`.
      final local = snapKey == null
          ? null
          : await (_database.select(
              _database.soundBoards,
            )..where((b) => b.boardKey.equals(snapKey))).getSingleOrNull();

      // Board possédé par une AUTRE bibliothèque : on ne le duplique pas et on
      // ne le confisque pas. Même arbitrage que pour les sons partagés entre
      // liens imbriqués (cf. `syncLibrarySoundsFromDriveIndex`) : la vue de
      // l'autre bibliothèque reste intacte, et surtout rien n'est détruit.
      if (local != null &&
          local.libraryId != null &&
          local.libraryId != libraryId) {
        SyncLog.trace(
          'board ${row.read<String>('name')} possédé par la bibliothèque '
          '${local.libraryId} : fusion ignorée pour $libraryId',
        );
        continue;
      }

      // Rattachement, décidé INDÉPENDAMMENT de la fraîcheur du contenu : un
      // board sans propriétaire dont la clé est publiée par cette bibliothèque
      // lui appartient, qu'il gagne ou perde l'arbitrage `updated_at`. Le
      // laisser orphelin quand c'est le LOCAL qui gagne serait le pire cas :
      // `exportLibrarySnapshot` filtre sur `library_id`, donc sa version plus
      // récente ne serait jamais repoussée — perdue en silence.
      if (local != null && local.libraryId == null) {
        await (_database.update(_database.soundBoards)
              ..where((b) => b.id.equals(local.id)))
            .write(db.SoundBoardsCompanion(libraryId: Value(libraryId)));
      }

      if (local == null) {
        // Board inconnu localement → insertion.
        final newBoardId = await _database
            .into(_database.soundBoards)
            .insert(
              db.SoundBoardsCompanion.insert(
                name: row.read<String>('name'),
                color: Value(row.read<int?>('color')),
                icon: Value(row.read<int?>('icon')),
                libraryId: Value(libraryId),
                createdAt: Value(createdAt),
                boardKey: Value(effectiveKey),
                updatedAt: Value(snapUpdatedAt),
                layouts: Value(snapLayouts),
                freeCols: Value(snapFreeCols),
                freeRows: Value(snapFreeRows),
              ),
            );
        _boardIdMap[snapBoardId] = newBoardId;
      } else if (snapUpdatedAt.isAfter(local.updatedAt)) {
        // Le distant est plus récent → on remplace le contenu de CE board.
        await (_database.update(
          _database.soundBoards,
        )..where((b) => b.id.equals(local.id))).write(
          db.SoundBoardsCompanion(
            name: Value(row.read<String>('name')),
            color: Value(row.read<int?>('color')),
            icon: Value(row.read<int?>('icon')),
            updatedAt: Value(snapUpdatedAt),
            layouts: Value(snapLayouts),
            freeCols: Value(snapFreeCols),
            freeRows: Value(snapFreeRows),
          ),
        );
        // Ses pads seront réimportés : on efface les anciens (leurs pad_sounds suivent, cf.
        // `_createCascadeTriggers`).
        await (_database.delete(
          _database.pads,
        )..where((p) => p.boardId.equals(local.id))).go();
        _boardIdMap[snapBoardId] = local.id;
      }
      // else : le local est plus récent (édité en parallèle) → conservé tel quel.
      // Board absent de _boardIdMap → ses pads du snapshot sont ignorés.
    }

    await _importBoardPads(libraryId);
  }

  /// (Ré)importe les pads des boards insérés/écrasés (présents dans
  /// [_boardIdMap]) et recâble chaque pad_sound sur le son local.
  Future<void> _importBoardPads(int libraryId) async {
    if (!await _snapHasTable('pads')) return;

    // Pas de colonne `hotkey` avant la v55 : aucune touche.
    final hasHotkey = await _snapColumnExists('pads', 'hotkey');
    // Pas de colonnes de cellule avant la v56 : aucun pad posé en vue Libre.
    final hasFreeCell = await _snapColumnExists('pads', 'free_col');
    final padRows = await _database
        .customSelect('SELECT * FROM snap.pads ORDER BY id')
        .get();
    for (final row in padRows) {
      final localBoardId = _boardIdMap[row.read<int>('board_id')];
      if (localBoardId == null) continue;
      final newPadId = await _database
          .into(_database.pads)
          .insert(
            db.PadsCompanion.insert(
              boardId: localBoardId,
              name: Value(row.read<String?>('name')),
              color: Value(row.read<int?>('color')),
              sortOrder: Value(row.read<int>('sort_order')),
              rowIndex: Value(row.read<int>('row_index')),
              playMode: Value(PadPlayMode.values[row.read<int>('play_mode')]),
              createdAt: Value(row.read<DateTime>('created_at')),
              hotkey: Value(hasHotkey ? row.read<int?>('hotkey') : null),
              freeCol: Value(hasFreeCell ? row.read<int?>('free_col') : null),
              freeRow: Value(hasFreeCell ? row.read<int?>('free_row') : null),
            ),
          );
      _padIdMap[row.read<int>('id')] = newPadId;
    }

    if (!await _snapHasTable('pad_sounds')) return;

    // Un snapshot antérieur à v50 porte encore un volume par son (`volume`) :
    // il n'existe plus (décision 0045), la colonne est ignorée.
    final padSoundRows = await _database
        .customSelect('SELECT * FROM snap.pad_sounds')
        .get();
    for (final row in padSoundRows) {
      final localPadId = _padIdMap[row.read<int>('pad_id')];
      if (localPadId == null) continue;
      final driveFileId = row.read<String?>('drive_file_id');
      final relativePath = row.read<String?>('relative_path');

      final sound = await _resolveSnapshotSound(
        libraryId: libraryId,
        driveFileId: driveFileId,
        relativePath: relativePath,
      );
      if (sound == null) continue;

      await _database
          .into(_database.padSounds)
          .insert(
            db.PadSoundsCompanion.insert(
              padId: localPadId,
              soundId: sound.id,
              sortOrder: Value(row.read<int>('sort_order')),
              addedAt: Value(row.read<DateTime>('added_at')),
            ),
          );
    }
  }

  /// Résout un son référencé par un snapshot racine (pad, multipad enregistré)
  /// vers le son local : par identité forte (driveFileId), importé via les
  /// snapshots dossier ; à défaut par chemin portable (relativePath) — ainsi une
  /// référence n'est jamais perdue si l'ID Drive du son manque encore. `null`
  /// si le son n'existe pas (encore) localement.
  Future<db.Sound?> _resolveSnapshotSound({
    required int libraryId,
    required String? driveFileId,
    required String? relativePath,
  }) async {
    db.Sound? sound;
    if (driveFileId != null) {
      // Identité forte GLOBALE : `drive_file_id` est unique en base, toutes
      // bibliothèques confondues. On ne scope PAS à `libraryId` — sinon un
      // board d'une bibliothèque « invitée » ne pourrait pas se recâbler sur un
      // son PARTAGÉ possédé par une autre bibliothèque (VUE PARTAGÉE).
      sound = await (_database.select(
        _database.sounds,
      )..where((s) => s.driveFileId.equals(driveFileId))).getSingleOrNull();
    }
    if (sound == null && relativePath != null) {
      final normalized = LibrarySoundPaths.normalizeRelativePath(relativePath);
      sound =
          await (_database.select(_database.sounds)..where(
                (s) =>
                    s.libraryId.equals(libraryId) &
                    s.relativePath.equals(normalized),
              ))
              .getSingleOrNull();
    }
    return sound;
  }
}

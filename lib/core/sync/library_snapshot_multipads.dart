part of 'library_snapshot_store.dart';

/// Fusion des multipads enregistrés du snapshot racine (décision 0051).
extension _MultipadsSnapshotMerge on LibrarySnapshotStore {
  // ── Multipads enregistrés (décision 0051) ─────────────────────────────────
  //
  // Publiés avec le snapshot racine, comme les boards : leurs sons sont portés
  // par `driveFileId` puis `relativePath` (jamais l'id local), donc résolus
  // après les snapshots dossier. Fusion par clé portable `multipad_key`,
  // dernier écrivain gagnant, sans purge : un modèle présent seulement en local
  // reste. Seule exception, la suppression, qui voyage en pierre tombale — sans
  // elle l'union ramènerait un modèle supprimé depuis un autre appareil.

  Future<void> _mergeSavedMultipads(int libraryId) async {
    if (await _snapHasTable('saved_multipad_tombstones')) {
      await _applySnapshotTombstones(libraryId);
    }

    final members = <int, List<QueryRow>>{};
    if (await _snapHasTable('saved_multipad_sounds')) {
      final memberRows = await _database
          .customSelect(
            'SELECT * FROM snap.saved_multipad_sounds ORDER BY sort_order',
          )
          .get();
      for (final row in memberRows) {
        (members[row.read<int>('multipad_id')] ??= []).add(row);
      }
    }

    final rows = await _database
        .customSelect('SELECT * FROM snap.saved_multipads ORDER BY id')
        .get();
    for (final row in rows) {
      final key = row.read<String?>('multipad_key');
      if (key == null || key.isEmpty) continue;
      final snapUpdatedAt = row.read<DateTime>('updated_at');

      // Supprimé ici depuis (ou en même temps que) cette version : on ne le
      // ressuscite pas. Modifié APRÈS la suppression, il revient et la trace tombe.
      final tombstone = await (_database.select(
        _database.savedMultipadTombstones,
      )..where((t) => t.multipadKey.equals(key))).getSingleOrNull();
      if (tombstone != null && !tombstone.deletedAt.isBefore(snapUpdatedAt)) {
        continue;
      }

      final local = await (_database.select(
        _database.savedMultipads,
      )..where((m) => m.multipadKey.equals(key))).getSingleOrNull();
      // Possédé par une AUTRE bibliothèque : on ne le duplique ni ne le
      // confisque (même arbitrage que pour les boards).
      if (local != null &&
          local.libraryId != null &&
          local.libraryId != libraryId) {
        SyncLog.trace(
          'multipad ${row.read<String>('name')} possédé par la bibliothèque '
          '${local.libraryId} : fusion ignorée pour $libraryId',
        );
        continue;
      }

      final soundIds = await _resolveMultipadSounds(
        libraryId,
        members[row.read<int>('id')] ?? const [],
      );

      if (local == null) {
        // Aucun son résolu (pas encore indexés) : un modèle sans son ne se pose
        // nulle part. Rien n'est écrit, le prochain pull réessaie.
        if (soundIds.isEmpty) {
          SyncLog.trace(
            'multipad ${row.read<String>('name')} : aucun son résolu, ignoré',
          );
          continue;
        }
        final id = await _database
            .into(_database.savedMultipads)
            .insert(
              db.SavedMultipadsCompanion.insert(
                multipadKey: key,
                name: row.read<String>('name'),
                color: Value(row.read<int?>('color')),
                playMode: Value(PadPlayMode.values[row.read<int>('play_mode')]),
                createdAt: Value(row.read<DateTime>('created_at')),
                updatedAt: Value(snapUpdatedAt),
                libraryId: Value(libraryId),
              ),
            );
        await _replaceMultipadSounds(id, soundIds);
        if (tombstone != null) {
          await (_database.delete(
            _database.savedMultipadTombstones,
          )..where((t) => t.multipadKey.equals(key))).go();
        }
        continue;
      }

      // Rattachement indépendant de la fraîcheur, comme pour les boards : un
      // modèle local sans propriétaire dont la clé est publiée ici lui appartient,
      // sinon sa version plus récente ne serait jamais repoussée.
      if (local.libraryId == null) {
        await (_database.update(_database.savedMultipads)
              ..where((m) => m.id.equals(local.id)))
            .write(db.SavedMultipadsCompanion(libraryId: Value(libraryId)));
      }
      // Le distant gagne s'il est plus récent. Sans aucun son résolu on garde le
      // local plutôt que de vider le modèle ; le prochain pull réessaie.
      if (snapUpdatedAt.isAfter(local.updatedAt) && soundIds.isNotEmpty) {
        await (_database.update(
          _database.savedMultipads,
        )..where((m) => m.id.equals(local.id))).write(
          db.SavedMultipadsCompanion(
            name: Value(row.read<String>('name')),
            color: Value(row.read<int?>('color')),
            playMode: Value(PadPlayMode.values[row.read<int>('play_mode')]),
            updatedAt: Value(snapUpdatedAt),
          ),
        );
        await _replaceMultipadSounds(local.id, soundIds);
      }
    }
  }

  /// Applique les suppressions publiées : la trace est conservée localement (pour
  /// la republier à un troisième appareil) et supprime le modèle local qu'elle
  /// vise, sauf s'il a été modifié après la suppression.
  Future<void> _applySnapshotTombstones(int libraryId) async {
    final rows = await _database
        .customSelect('SELECT * FROM snap.saved_multipad_tombstones')
        .get();
    for (final row in rows) {
      final key = row.read<String>('multipad_key');
      final deletedAt = row.read<DateTime>('deleted_at');

      final known = await (_database.select(
        _database.savedMultipadTombstones,
      )..where((t) => t.multipadKey.equals(key))).getSingleOrNull();
      if (known == null || deletedAt.isAfter(known.deletedAt)) {
        await _database
            .into(_database.savedMultipadTombstones)
            .insert(
              db.SavedMultipadTombstonesCompanion.insert(
                multipadKey: key,
                libraryId: libraryId,
                deletedAt: Value(deletedAt),
              ),
              mode: InsertMode.insertOrReplace,
            );
      }

      final local = await (_database.select(
        _database.savedMultipads,
      )..where((m) => m.multipadKey.equals(key))).getSingleOrNull();
      if (local == null) continue;
      // Possédé par une autre bibliothèque : cette trace ne le concerne pas.
      if (local.libraryId != null && local.libraryId != libraryId) continue;
      if (deletedAt.isBefore(local.updatedAt)) continue;
      await (_database.delete(
        _database.savedMultipads,
      )..where((m) => m.id.equals(local.id))).go();
    }
  }

  /// Ids locaux des sons d'un multipad du snapshot, dans l'ordre, sans doublon ;
  /// ceux qui n'existent pas localement sont ignorés.
  Future<List<int>> _resolveMultipadSounds(
    int libraryId,
    List<QueryRow> memberRows,
  ) async {
    final ids = <int>[];
    for (final row in memberRows) {
      final sound = await _resolveSnapshotSound(
        libraryId: libraryId,
        driveFileId: row.read<String?>('drive_file_id'),
        relativePath: row.read<String?>('relative_path'),
      );
      if (sound != null && !ids.contains(sound.id)) ids.add(sound.id);
    }
    return ids;
  }

  Future<void> _replaceMultipadSounds(
    int multipadId,
    List<int> soundIds,
  ) async {
    await (_database.delete(
      _database.savedMultipadSounds,
    )..where((s) => s.multipadId.equals(multipadId))).go();
    for (var i = 0; i < soundIds.length; i++) {
      await _database
          .into(_database.savedMultipadSounds)
          .insert(
            db.SavedMultipadSoundsCompanion.insert(
              multipadId: multipadId,
              soundId: soundIds[i],
              sortOrder: Value(i),
            ),
          );
    }
  }
}

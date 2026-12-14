part of 'library_snapshot_store.dart';

/// Import du snapshot par dossier : sons, tags, tags de sons, suggestions.
extension _FolderSnapshotImport on LibrarySnapshotStore {
  /// Nom affiché d'une ligne de snapshot, jamais vide : un snapshot publié par
  /// un appareil antérieur à v39 peut porter `display_name` à null/vide, et
  /// l'écraser tel quel ferait revenir un son sans nom affiché.
  String _displayNameOf(QueryRow row) {
    final raw = row.read<String?>('display_name')?.trim();
    return (raw == null || raw.isEmpty) ? row.read<String>('title') : raw;
  }

  Future<void> _importFolderSounds({
    required int folderId,
    required int libraryId,
    required String folderRelativePath,
    required String? localRoot,
  }) async {
    _soundIdMap.clear();

    // Gain (décision 0045) : absent des snapshots publiés par un appareil
    // antérieur à v50, où le niveau d'un son est `volume` × `loudness_gain`
    // (cette dernière absente avant v49) — sans erreur ni log : un appareil en
    // retard est normal.
    final hasGain = await _snapColumnExists('sounds', 'gain');
    final hasLoudnessGain = await _snapColumnExists('sounds', 'loudness_gain');
    final snapRows = await _database
        .customSelect('SELECT * FROM snap.sounds ORDER BY id')
        .get();
    final seenDriveIds = <String>{};

    for (final row in snapRows) {
      final snapId = row.read<int>('id');
      final folderRelative = row.read<String?>('relative_path');
      final rootRelative = (folderRelative == null || folderRelative.isEmpty)
          ? folderRelative
          : (folderRelativePath.isEmpty
                ? folderRelative
                : '$folderRelativePath/$folderRelative');
      final normalized = rootRelative != null
          ? LibrarySoundPaths.normalizeRelativePath(rootRelative)
          : null;
      final filePath = normalized != null && localRoot != null
          ? LibrarySoundPaths.localPathFor(localRoot, normalized)
          : row.read<String>('file_path');
      final driveFileId = row.read<String?>('drive_file_id');
      final contentHash = row.read<String?>('content_hash');
      final rawType = row.read<int?>('type');
      final gain = hasGain
          ? row.read<double>('gain')
          : row.read<double>('volume') *
                (hasLoudnessGain
                    ? row.read<double?>('loudness_gain') ?? 1.0
                    : 1.0);
      if (driveFileId != null) seenDriveIds.add(driveFileId);

      db.Sound? existing;
      if (driveFileId != null) {
        // Identité forte GLOBALE : `drive_file_id` est unique en base. On le
        // résout sans le scoper au dossier — sinon un fichier déplacé vers CE
        // dossier depuis un autre nœud violerait l'index d'unicité à l'insert.
        existing = await (_database.select(
          _database.sounds,
        )..where((s) => s.driveFileId.equals(driveFileId))).getSingleOrNull();
      }
      if (existing == null && normalized != null) {
        existing =
            await (_database.select(_database.sounds)..where(
                  (s) =>
                      s.folderId.equals(folderId) &
                      s.relativePath.equals(normalized),
                ))
                .getSingleOrNull();
      }

      if (existing != null) {
        await (_database.update(
          _database.sounds,
        )..where((s) => s.id.equals(existing!.id))).write(
          db.SoundsCompanion(
            title: Value(row.read<String>('title')),
            displayName: Value(_displayNameOf(row)),
            filePath: Value(filePath),
            type: Value(rawType != null ? SoundType.values[rawType] : null),
            color: Value(row.read<int?>('color')),
            gain: Value(gain),
            relativePath: Value(normalized),
            contentHash: Value(contentHash),
            driveFileId: Value(driveFileId),
            // Réassigne au nœud courant si le fichier vient d'un autre dossier
            // (résolution par identité forte globale).
            folderId: Value(folderId),
            libraryId: Value(libraryId),
          ),
        );
        _soundIdMap[snapId] = existing.id;
      } else {
        final newId = await _database
            .into(_database.sounds)
            .insert(
              db.SoundsCompanion.insert(
                title: row.read<String>('title'),
                filePath: filePath,
                type: Value(rawType != null ? SoundType.values[rawType] : null),
                displayName: _displayNameOf(row),
                color: Value(row.read<int?>('color')),
                gain: Value(gain),
                createdAt: Value(row.read<DateTime>('created_at')),
                libraryId: Value(libraryId),
                relativePath: Value(normalized),
                contentHash: Value(contentHash),
                driveFileId: Value(driveFileId),
                folderId: Value(folderId),
              ),
            );
        _soundIdMap[snapId] = newId;
      }
    }

    // Supprime les sons du dossier retirés côté distant (identité forte connue
    // mais absente du snapshot). On épargne les sons sans driveFileId (legacy /
    // pas encore réconciliés) pour ne pas perdre de données par erreur.
    final localSounds = await (_database.select(
      _database.sounds,
    )..where((s) => s.folderId.equals(folderId))).get();
    for (final sound in localSounds) {
      final fid = sound.driveFileId;
      if (fid != null && !seenDriveIds.contains(fid)) {
        await (_database.delete(
          _database.sounds,
        )..where((s) => s.id.equals(sound.id))).go();
      }
    }
  }

  Future<void> _importTags() async {
    _tagIdMap.clear();

    if (await _snapHasTable('tag_categories')) {
      final categoryRows = await _database
          .customSelect('SELECT * FROM snap.tag_categories ORDER BY id')
          .get();

      for (final row in categoryRows) {
        final snapCategoryId = row.read<int>('id');
        // Importé tel que publié : un tag ou une catégorie que le catalogue a
        // retirés depuis sont résorbés par `reconcileTagCatalog`, appelé à la
        // fin de la fusion (0043), pas ici.
        final name = row.read<String>('name');

        final existing = await (_database.select(
          _database.tagCategories,
        )..where((c) => c.name.equals(name))).getSingleOrNull();

        final localCategoryId =
            existing?.id ??
            await _database
                .into(_database.tagCategories)
                .insert(
                  db.TagCategoriesCompanion.insert(
                    name: name,
                    color: row.read<int>('color'),
                    sortOrder: Value(row.read<int>('sort_order')),
                    description: Value(row.read<String?>('description')),
                  ),
                );

        await _importTagItemsForCategory(snapCategoryId, localCategoryId);
      }
    } else {
      final tagRows = await _database
          .customSelect('SELECT * FROM snap.tag_items ORDER BY id')
          .get();
      for (final row in tagRows) {
        await _upsertTagItem(row);
      }
    }

    if (await _snapHasTable('tag_aliases')) {
      final aliasRows = await _database
          .customSelect('SELECT * FROM snap.tag_aliases')
          .get();
      for (final row in aliasRows) {
        final localTagId = _tagIdMap[row.read<int>('tag_id')];
        if (localTagId == null) continue;

        final normalizedAlias = row.read<String>('normalized_alias');
        final existing =
            await (_database.select(_database.tagAliases)
                  ..where((a) => a.normalizedAlias.equals(normalizedAlias)))
                .getSingleOrNull();
        if (existing != null) continue;

        await _database
            .into(_database.tagAliases)
            .insert(
              db.TagAliasesCompanion.insert(
                tagId: localTagId,
                alias: row.read<String>('alias'),
                normalizedAlias: normalizedAlias,
              ),
            );
      }
    }
  }

  Future<void> _importTagItemsForCategory(
    int snapCategoryId,
    int localCategoryId,
  ) async {
    final tagRows = await _database
        .customSelect(
          'SELECT * FROM snap.tag_items WHERE category_id = ? ORDER BY id',
          variables: [Variable<int>(snapCategoryId)],
        )
        .get();

    for (final row in tagRows) {
      await _upsertTagItem(row, localCategoryId: localCategoryId);
    }
  }

  Future<void> _upsertTagItem(QueryRow row, {int? localCategoryId}) async {
    final snapTagId = row.read<int>('id');
    final categoryId = localCategoryId ?? row.read<int>('category_id');
    final normalizedName = row.read<String>('normalized_name');

    final existing =
        await (_database.select(_database.tagItems)..where(
              (t) =>
                  t.categoryId.equals(categoryId) &
                  t.normalizedName.equals(normalizedName),
            ))
            .getSingleOrNull();

    final localTagId =
        existing?.id ??
        await _database
            .into(_database.tagItems)
            .insert(
              db.TagItemsCompanion.insert(
                categoryId: categoryId,
                name: row.read<String>('name'),
                normalizedName: normalizedName,
                description: Value(row.read<String?>('description')),
              ),
            );

    _tagIdMap[snapTagId] = localTagId;
  }

  Future<void> _importSoundTags() async {
    final rows = await _database
        .customSelect('SELECT * FROM snap.sound_tags')
        .get();

    for (final row in rows) {
      final localSoundId = _soundIdMap[row.read<int>('sound_id')];
      final localTagId = _tagIdMap[row.read<int>('tag_id')];
      if (localSoundId == null || localTagId == null) continue;

      await _database
          .into(_database.soundTags)
          .insert(
            db.SoundTagsCompanion.insert(
              soundId: localSoundId,
              tagId: localTagId,
              addedAt: Value(row.read<DateTime>('added_at')),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
  }

  /// Fusionne les suggestions de l'IA du snapshot (décisions 0030 et 0031) :
  /// **union**, jamais de suppression, et pour une paire (son, tag) connue des
  /// deux côtés la dernière modification gagne (`updated_at`). Un snapshot sans
  /// cette table laisse les suggestions locales intactes.
  Future<void> _mergeSoundAutoTags() async {
    final rows = await _database
        .customSelect('SELECT * FROM snap.sound_auto_tags')
        .get();
    for (final row in rows) {
      final soundId = _soundIdMap[row.read<int>('sound_id')];
      final tagId = _tagIdMap[row.read<int>('tag_id')];
      if (soundId == null || tagId == null) continue;
      final score = row.read<double>('score');
      final updatedAt = row.read<DateTime>('updated_at');

      final existing =
          await (_database.select(_database.soundAutoTags)..where(
                (t) => t.soundId.equals(soundId) & t.tagId.equals(tagId),
              ))
              .getSingleOrNull();
      if (existing == null) {
        await _database
            .into(_database.soundAutoTags)
            .insert(
              db.SoundAutoTagsCompanion.insert(
                soundId: soundId,
                tagId: tagId,
                score: score,
                updatedAt: Value(updatedAt),
              ),
            );
      } else if (updatedAt.isAfter(existing.updatedAt)) {
        await (_database.update(_database.soundAutoTags)
              ..where((t) => t.soundId.equals(soundId) & t.tagId.equals(tagId)))
            .write(
              db.SoundAutoTagsCompanion(
                score: Value(score),
                updatedAt: Value(updatedAt),
              ),
            );
      }
    }
  }
}

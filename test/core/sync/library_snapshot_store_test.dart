import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:stage_cue/core/database/database.dart' as db;
import 'package:stage_cue/core/sync/library_snapshot_store.dart';
import 'package:stage_cue/core/utils/string_utils.dart';

void main() {
  late Directory tempDir;
  late db.AppDatabase database;
  late LibrarySnapshotStore store;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('stage_cue_snap_test_');
    database = db.AppDatabase.forTesting(NativeDatabase.memory());
    store = LibrarySnapshotStore(database);
  });

  tearDown(() async {
    await database.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('snapshot racine : boards recâblés sur les sons par driveFileId', () async {
    // Device A : bibliothèque + son (driveFileId DF1) + board/pad le référençant.
    final lib = await database
        .into(database.libraries)
        .insert(db.LibrariesCompanion.insert(name: 'A', localRootPath: '/A'));
    final folder = await database
        .into(database.libraryFolders)
        .insert(
          db.LibraryFoldersCompanion.insert(
            libraryId: lib,
            driveFolderId: 'F',
            relativePath: const Value(''),
          ),
        );
    final soundId = await database
        .into(database.sounds)
        .insert(
          db.SoundsCompanion.insert(
            title: 'knock',
            displayName: 'knock',
            filePath: '/A/knock.mp3',
            libraryId: Value(lib),
            relativePath: const Value('knock.mp3'),
            driveFileId: const Value('DF1'),
            folderId: Value(folder),
          ),
        );
    final boardId = await database
        .into(database.soundBoards)
        .insert(
          db.SoundBoardsCompanion.insert(name: 'Scène', libraryId: Value(lib)),
        );
    final padId = await database
        .into(database.pads)
        .insert(
          db.PadsCompanion.insert(boardId: boardId, name: const Value('Pad 1')),
        );
    await database
        .into(database.padSounds)
        .insert(db.PadSoundsCompanion.insert(padId: padId, soundId: soundId));

    final snapshotPath = p.join(tempDir.path, 'root.db');
    await store.exportLibrarySnapshot(lib, snapshotPath);

    // Device B : mêmes son/biblio mais ids locaux DÉCALÉS (son bidon d'abord).
    final dbB = db.AppDatabase.forTesting(NativeDatabase.memory());
    final libB = await dbB
        .into(dbB.libraries)
        .insert(db.LibrariesCompanion.insert(name: 'A', localRootPath: '/B'));
    final folderB = await dbB
        .into(dbB.libraryFolders)
        .insert(
          db.LibraryFoldersCompanion.insert(
            libraryId: libB,
            driveFolderId: 'F',
            relativePath: const Value(''),
          ),
        );
    await dbB
        .into(dbB.sounds)
        .insert(
          db.SoundsCompanion.insert(
            title: 'bidon',
            displayName: 'bidon',
            filePath: '/B/x.mp3',
          ),
        );
    final soundBId = await dbB
        .into(dbB.sounds)
        .insert(
          db.SoundsCompanion.insert(
            title: 'knock',
            displayName: 'knock',
            filePath: '/B/knock.mp3',
            libraryId: Value(libB),
            relativePath: const Value('knock.mp3'),
            driveFileId: const Value('DF1'),
            folderId: Value(folderB),
          ),
        );
    expect(
      soundBId,
      isNot(soundId),
      reason: 'ids locaux différents entre appareils',
    );

    await LibrarySnapshotStore(dbB).mergeLibrarySnapshot(libB, snapshotPath);

    final boards = await (dbB.select(
      dbB.soundBoards,
    )..where((b) => b.libraryId.equals(libB))).get();
    expect(boards, hasLength(1));
    expect(boards.first.name, 'Scène');

    final padSounds = await dbB.select(dbB.padSounds).get();
    expect(padSounds, hasLength(1));
    expect(
      padSounds.first.soundId,
      soundBId,
      reason: 'le pad est recâblé sur le son local via driveFileId',
    );
    await dbB.close();
  });

  test(
    'snapshot racine : pad recâblé par relativePath quand driveFileId manque',
    () async {
      // Device A : son SANS driveFileId (ex. non encore réconcilié avec l'index
      // Drive) mais avec un relativePath portable, référencé par un pad.
      final lib = await database
          .into(database.libraries)
          .insert(db.LibrariesCompanion.insert(name: 'A', localRootPath: '/A'));
      final soundId = await database
          .into(database.sounds)
          .insert(
            db.SoundsCompanion.insert(
              title: 'knock',
              displayName: 'knock',
              filePath: '/A/knock.mp3',
              libraryId: Value(lib),
              relativePath: const Value('knock.mp3'),
            ),
          );
      final boardId = await database
          .into(database.soundBoards)
          .insert(
            db.SoundBoardsCompanion.insert(
              name: 'Scène',
              libraryId: Value(lib),
            ),
          );
      final padId = await database
          .into(database.pads)
          .insert(
            db.PadsCompanion.insert(
              boardId: boardId,
              name: const Value('Pad 1'),
            ),
          );
      await database
          .into(database.padSounds)
          .insert(db.PadSoundsCompanion.insert(padId: padId, soundId: soundId));

      final snapshotPath = p.join(tempDir.path, 'root.db');
      await store.exportLibrarySnapshot(lib, snapshotPath);

      // Device B : même son (par relativePath), id local décalé, driveFileId null.
      final dbB = db.AppDatabase.forTesting(NativeDatabase.memory());
      final libB = await dbB
          .into(dbB.libraries)
          .insert(db.LibrariesCompanion.insert(name: 'A', localRootPath: '/B'));
      await dbB
          .into(dbB.sounds)
          .insert(
            db.SoundsCompanion.insert(
              title: 'bidon',
              displayName: 'bidon',
              filePath: '/B/x.mp3',
            ),
          );
      final soundBId = await dbB
          .into(dbB.sounds)
          .insert(
            db.SoundsCompanion.insert(
              title: 'knock',
              displayName: 'knock',
              filePath: '/B/knock.mp3',
              libraryId: Value(libB),
              relativePath: const Value('knock.mp3'),
            ),
          );

      await LibrarySnapshotStore(dbB).mergeLibrarySnapshot(libB, snapshotPath);

      final padSounds = await dbB.select(dbB.padSounds).get();
      expect(padSounds, hasLength(1), reason: 'le pad n\'est pas perdu');
      expect(
        padSounds.first.soundId,
        soundBId,
        reason: 'recâblé sur le son local via relativePath (repli)',
      );
      await dbB.close();
    },
  );

  group('snapshot par-dossier', () {
    test(
      'round-trip : chemins folder-relative reconstruits dans le nœud cible',
      () async {
        // Device A : racine liée à xx/, nœud dossier yy (relativePath 'yy').
        final libA = await database
            .into(database.libraries)
            .insert(
              db.LibrariesCompanion.insert(
                name: 'A',
                localRootPath: '/A/cache',
              ),
            );
        final folderA = await database
            .into(database.libraryFolders)
            .insert(
              db.LibraryFoldersCompanion.insert(
                libraryId: libA,
                driveFolderId: 'FOLDER_YY',
                relativePath: const Value('yy'),
              ),
            );
        await database
            .into(database.sounds)
            .insert(
              db.SoundsCompanion.insert(
                title: 'knock',
                displayName: 'knock',
                filePath: '/A/cache/yy/knock.mp3',
                libraryId: Value(libA),
                relativePath: const Value('yy/knock.mp3'),
                driveFileId: const Value('F1'),
                folderId: Value(folderA),
              ),
            );

        final snapshotPath = p.join(tempDir.path, 'folder.db');
        await store.exportFolderSnapshot(folderA, snapshotPath);

        // Device B : a lié yy/ directement → nœud avec relativePath '' et autre cache.
        final dbB = db.AppDatabase.forTesting(NativeDatabase.memory());
        final libB = await dbB
            .into(dbB.libraries)
            .insert(
              db.LibrariesCompanion.insert(
                name: 'B',
                localRootPath: '/B/cache',
              ),
            );
        final folderB = await dbB
            .into(dbB.libraryFolders)
            .insert(
              db.LibraryFoldersCompanion.insert(
                libraryId: libB,
                driveFolderId: 'FOLDER_YY',
                relativePath: const Value(''),
              ),
            );
        await LibrarySnapshotStore(
          dbB,
        ).mergeFolderSnapshot(folderB, snapshotPath);

        final sounds = await (dbB.select(
          dbB.sounds,
        )..where((s) => s.folderId.equals(folderB))).get();
        expect(sounds, hasLength(1));
        expect(sounds.first.relativePath, 'knock.mp3');
        expect(sounds.first.filePath, p.join('/B/cache', 'knock.mp3'));
        expect(sounds.first.driveFileId, 'F1');
        await dbB.close();
      },
    );

    group('gain (décisions 0044 et 0045)', () {
      late int folderA;
      late int folderB;
      late db.AppDatabase dbB;

      /// Son `gain.mp3` du nœud A (appareil source) avec le gain donné.
      Future<void> insertSourceSound(double gain) => database
          .into(database.sounds)
          .insert(
            db.SoundsCompanion.insert(
              title: 'gain',
              displayName: 'gain',
              filePath: '/A/cache/gain.mp3',
              relativePath: const Value('gain.mp3'),
              driveFileId: const Value('FG'),
              folderId: Value(folderA),
              gain: Value(gain),
            ),
          );

      Future<double> targetGain() async => (await (dbB.select(
        dbB.sounds,
      )..where((s) => s.folderId.equals(folderB))).getSingle()).gain;

      /// Importe le snapshot de [path] dans l'appareil B.
      Future<void> importOnB(String path) =>
          LibrarySnapshotStore(dbB).mergeFolderSnapshot(folderB, path);

      /// Ouvre le snapshot de [path] pour le bricoler, comme le ferait un autre
      /// appareil : [change] reçoit sa base, qui se referme ensuite.
      Future<void> tamperSnapshot(
        String path,
        Future<void> Function(QueryExecutor snap) change,
      ) async {
        final snap = NativeDatabase(File(path));
        await snap.ensureOpen(_NoopUser());
        await change(snap);
        await snap.close();
      }

      setUp(() async {
        final libA = await database
            .into(database.libraries)
            .insert(
              db.LibrariesCompanion.insert(
                name: 'A',
                localRootPath: '/A/cache',
              ),
            );
        folderA = await database
            .into(database.libraryFolders)
            .insert(
              db.LibraryFoldersCompanion.insert(
                libraryId: libA,
                driveFolderId: 'FOLDER_G',
                relativePath: const Value(''),
              ),
            );
        dbB = db.AppDatabase.forTesting(NativeDatabase.memory());
        final libB = await dbB
            .into(dbB.libraries)
            .insert(
              db.LibrariesCompanion.insert(
                name: 'B',
                localRootPath: '/B/cache',
              ),
            );
        folderB = await dbB
            .into(dbB.libraryFolders)
            .insert(
              db.LibraryFoldersCompanion.insert(
                libraryId: libB,
                driveFolderId: 'FOLDER_G',
                relativePath: const Value(''),
              ),
            );
      });

      tearDown(() => dbB.close());

      test('un gain (relevé ou atténué) fait l\'aller-retour, à l\'insertion '
          'comme à la mise à jour', () async {
        await insertSourceSound(2.5);
        final path = p.join(tempDir.path, 'gain.db');
        await store.exportFolderSnapshot(folderA, path);
        await LibrarySnapshotStore(dbB).mergeFolderSnapshot(folderB, path);
        expect(await targetGain(), 2.5);

        await (database.update(
          database.sounds,
        )).write(const db.SoundsCompanion(gain: Value(0.4)));
        await store.exportFolderSnapshot(folderA, path);
        await LibrarySnapshotStore(dbB).mergeFolderSnapshot(folderB, path);
        expect(await targetGain(), 0.4);
      });

      test('un son au gain par défaut reste à 1.0', () async {
        await insertSourceSound(1.0);
        final path = p.join(tempDir.path, 'gain.db');
        await store.exportFolderSnapshot(folderA, path);
        await importOnB(path);
        expect(await targetGain(), 1.0);
      });

      test(
        'le snapshot publie encore volume et loudness_gain, que lit un '
        'appareil en v49 : 1.0 et le gain, soit exactement ce niveau',
        () async {
          await insertSourceSound(2.5);
          final path = p.join(tempDir.path, 'gain.db');
          await store.exportFolderSnapshot(folderA, path);

          late List<Map<String, Object?>> rows;
          await tamperSnapshot(path, (snap) async {
            rows = await snap.runSelect(
              'SELECT gain, volume, loudness_gain FROM sounds',
              const [],
            );
          });
          expect(rows.single['gain'], 2.5);
          expect(rows.single['volume'], 1.0);
          expect(rows.single['loudness_gain'], 2.5);
        },
      );

      test('un snapshot d\'un appareil en v49 (volume × loudness_gain) donne '
          'le même niveau en gain', () async {
        await insertSourceSound(9.9);
        final path = p.join(tempDir.path, 'gain.db');
        await store.exportFolderSnapshot(folderA, path);
        await tamperSnapshot(path, (snap) async {
          await snap.runCustom('ALTER TABLE sounds DROP COLUMN gain');
          await snap.runUpdate(
            'UPDATE sounds SET volume = 0.5, loudness_gain = 3.0',
            const [],
          );
        });

        await importOnB(path);

        expect(await targetGain(), 1.5);
      });

      test('un snapshot d\'un appareil en v48 (volume seul) donne le volume '
          'pour gain, sans erreur', () async {
        await insertSourceSound(9.9);
        final path = p.join(tempDir.path, 'gain.db');
        await store.exportFolderSnapshot(folderA, path);
        await tamperSnapshot(path, (snap) async {
          await snap.runCustom('ALTER TABLE sounds DROP COLUMN gain');
          await snap.runCustom('ALTER TABLE sounds DROP COLUMN loudness_gain');
          await snap.runUpdate('UPDATE sounds SET volume = 0.4', const []);
        });

        await importOnB(path);

        expect(await targetGain(), 0.4);
      });
    });

    group('suggestions de l’IA (décisions 0030 et 0031)', () {
      late int lib;
      late int folder;
      late int soundId;
      late int tagA;
      late int tagB;

      setUp(() async {
        lib = await database
            .into(database.libraries)
            .insert(
              db.LibrariesCompanion.insert(name: 'A', localRootPath: '/cache'),
            );
        folder = await database
            .into(database.libraryFolders)
            .insert(
              db.LibraryFoldersCompanion.insert(
                libraryId: lib,
                driveFolderId: 'F',
                relativePath: const Value(''),
              ),
            );
        soundId = await database
            .into(database.sounds)
            .insert(
              db.SoundsCompanion.insert(
                title: 'a',
                displayName: 'a',
                filePath: '/cache/a.mp3',
                libraryId: Value(lib),
                relativePath: const Value('a.mp3'),
                driveFileId: const Value('id-a'),
                folderId: Value(folder),
              ),
            );
        final tags = await database.select(database.tagItems).get();
        tagA = tags[0].id;
        tagB = tags[1].id;
      });

      Future<void> setAuto(
        int tag, {
        double score = 0.4,
        required DateTime at,
      }) => database
          .into(database.soundAutoTags)
          .insertOnConflictUpdate(
            db.SoundAutoTagsCompanion.insert(
              soundId: soundId,
              tagId: tag,
              score: score,
              updatedAt: Value(at),
            ),
          );

      Future<Map<int, double>> autoScores() async => {
        for (final r in await database.select(database.soundAutoTags).get())
          r.tagId: r.score,
      };

      /// Exporte l'état courant puis le rejoue sur la base, après que [mutate]
      /// a changé le local : le snapshot joue le rôle du distant.
      Future<void> pullRemoteThen(Future<void> Function() mutate) async {
        final path = p.join(tempDir.path, 'auto.db');
        await store.exportFolderSnapshot(folder, path);
        await mutate();
        await store.mergeFolderSnapshot(folder, path);
      }

      test(
        'les suggestions voyagent avec leur score dans le snapshot',
        () async {
          final t0 = DateTime.utc(2026, 11, 4, 10);
          await setAuto(tagA, score: 0.62, at: t0);
          await setAuto(tagB, score: 0.18, at: t0);
          final path = p.join(tempDir.path, 'auto.db');
          await store.exportFolderSnapshot(folder, path);

          // Autre appareil : même son, aucune suggestion.
          await database.delete(database.soundAutoTags).go();
          await store.mergeFolderSnapshot(folder, path);

          final auto = await autoScores();
          expect(auto[tagA], closeTo(0.62, 1e-9));
          expect(auto[tagB], closeTo(0.18, 1e-9));
        },
      );

      test(
        'un pull ne supprime jamais une suggestion présente seulement en local',
        () async {
          final t0 = DateTime.utc(2026, 11, 4, 10);
          await pullRemoteThen(() => setAuto(tagA, at: t0));
          expect((await autoScores()).keys, contains(tagA));
        },
      );

      test(
        'dernière écriture gagnante : la suggestion locale récente résiste',
        () async {
          final old = DateTime.utc(2026, 11, 4, 10);
          final recent = DateTime.utc(2026, 11, 4, 12);
          await setAuto(tagA, score: 0.2, at: old);
          await pullRemoteThen(() => setAuto(tagA, score: 0.7, at: recent));
          expect((await autoScores())[tagA], closeTo(0.7, 1e-9));
        },
      );

      test(
        'dernière écriture gagnante : un score distant plus récent passe',
        () async {
          final old = DateTime.utc(2026, 11, 4, 10);
          final recent = DateTime.utc(2026, 11, 4, 12);
          await setAuto(tagA, score: 0.7, at: recent);
          final path = p.join(tempDir.path, 'auto.db');
          await store.exportFolderSnapshot(folder, path);
          await setAuto(tagA, score: 0.2, at: old);

          await store.mergeFolderSnapshot(folder, path);

          expect((await autoScores())[tagA], closeTo(0.7, 1e-9));
        },
      );

      test(
        'le snapshot garde une colonne hidden à 0 pour un appareil en v45',
        () async {
          await setAuto(tagA, at: DateTime.utc(2026, 11, 4, 10));
          final path = p.join(tempDir.path, 'auto.db');
          await store.exportFolderSnapshot(folder, path);

          final snap = NativeDatabase(File(path));
          await snap.ensureOpen(_NoopUser());
          final rows = await snap.runSelect(
            'SELECT hidden FROM sound_auto_tags',
            const [],
          );
          await snap.close();
          expect(rows.map((r) => r['hidden']), [0]);
        },
      );

      test('un snapshot sans score (appareil en v45) est ignoré', () async {
        final path = p.join(tempDir.path, 'auto.db');
        await store.exportFolderSnapshot(folder, path);
        // Rejoue la forme v45 : `hidden` mais pas de `score`.
        final snap = NativeDatabase(File(path));
        await snap.ensureOpen(_NoopUser());
        await snap.runCustom(
          'INSERT INTO sound_auto_tags (sound_id, tag_id, hidden, updated_at) '
          'VALUES ($soundId, $tagA, 0, 0)',
        );
        await snap.runCustom('ALTER TABLE sound_auto_tags DROP COLUMN score');
        await snap.close();

        await store.mergeFolderSnapshot(folder, path);

        expect(await autoScores(), isEmpty);
      });

      test(
        'les tags de l’utilisateur ne sont pas touchés par ceux de l’IA',
        () async {
          await database
              .into(database.soundTags)
              .insert(
                db.SoundTagsCompanion.insert(soundId: soundId, tagId: tagA),
              );
          await setAuto(tagB, at: DateTime.utc(2026, 11, 4, 10));
          final path = p.join(tempDir.path, 'auto.db');
          await store.exportFolderSnapshot(folder, path);
          await store.mergeFolderSnapshot(folder, path);

          final user = await database.select(database.soundTags).get();
          expect(user.map((r) => r.tagId), [tagA]);
          expect((await autoScores()).keys, [tagB]);
        },
      );
    });

    test(
      'un snapshot d\'un appareil en v47 ne recrée pas MUSIQUE (0040)',
      () async {
        final lib = await database
            .into(database.libraries)
            .insert(
              db.LibrariesCompanion.insert(name: 'A', localRootPath: '/cache'),
            );
        final folder = await database
            .into(database.libraryFolders)
            .insert(
              db.LibraryFoldersCompanion.insert(
                libraryId: lib,
                driveFolderId: 'F',
                relativePath: const Value(''),
              ),
            );
        final soundId = await database
            .into(database.sounds)
            .insert(
              db.SoundsCompanion.insert(
                title: 'a',
                displayName: 'a',
                filePath: '/cache/a.mp3',
                libraryId: Value(lib),
                relativePath: const Value('a.mp3'),
                driveFileId: const Value('id-a'),
                folderId: Value(folder),
              ),
            );
        final chant = await (database.select(
          database.tagItems,
        )..where((t) => t.normalizedName.equals('chant'))).getSingle();
        await database
            .into(database.soundTags)
            .insert(
              db.SoundTagsCompanion.insert(soundId: soundId, tagId: chant.id),
            );

        final path = p.join(tempDir.path, 'v47.db');
        await store.exportFolderSnapshot(folder, path);
        // Rejoue ce qu'un appareil en v47 publie : « Chant » rangé dans MUSIQUE.
        final snap = NativeDatabase(File(path));
        await snap.ensureOpen(_NoopUser());
        await snap.runCustom(
          "INSERT INTO tag_categories (id, name, color, sort_order) "
          "VALUES (900, 'MUSIQUE', 0, 6)",
        );
        await snap.runCustom('UPDATE tag_items SET category_id = 900');
        await snap.close();

        await store.mergeFolderSnapshot(folder, path);

        final categories = await database.select(database.tagCategories).get();
        expect(categories.map((c) => c.name), isNot(contains('MUSIQUE')));
        final chants = await (database.select(
          database.tagItems,
        )..where((t) => t.normalizedName.equals('chant'))).get();
        expect(chants.map((t) => t.id), [chant.id], reason: 'pas de doublon');
        expect(
          (await database.select(database.soundTags).get()).map((r) => r.tagId),
          [chant.id],
        );
      },
    );

    test('un snapshot d\'un appareil en retard ne recrée aucun tag retiré du '
        'catalogue (0043)', () async {
      final lib = await database
          .into(database.libraries)
          .insert(
            db.LibrariesCompanion.insert(name: 'A', localRootPath: '/cache'),
          );
      final folder = await database
          .into(database.libraryFolders)
          .insert(
            db.LibraryFoldersCompanion.insert(
              libraryId: lib,
              driveFolderId: 'F',
              relativePath: const Value(''),
            ),
          );
      await database
          .into(database.sounds)
          .insert(
            db.SoundsCompanion.insert(
              title: 'a',
              displayName: 'a',
              filePath: '/cache/a.mp3',
              libraryId: Value(lib),
              relativePath: const Value('a.mp3'),
              driveFileId: const Value('id-a'),
              folderId: Value(folder),
            ),
          );

      final path = p.join(tempDir.path, 'late-device.db');
      await store.exportFolderSnapshot(folder, path);
      // Rejoue un appareil qui n'a pas la dernière version du catalogue : il
      // publie chaque tag retiré, posé ET suggéré sur le son. Piloté par les
      // listes du catalogue, donc couvre toute entrée ajoutée plus tard.
      final snap = NativeDatabase(File(path));
      await snap.ensureOpen(_NoopUser());
      // L'export ne publie que les tags utilisés : catégories et tags sont donc
      // à créer dans le snapshot, comme les aurait publiés l'appareil en retard.
      final retired = [
        for (final (category, tag, _, _) in db.mergedTags) (category, tag),
        ...db.prunedTags,
      ];
      final categories = {for (final (category, _) in retired) category};
      var snapId = 9000;
      final categoryIds = {for (final name in categories) name: ++snapId};
      for (final entry in categoryIds.entries) {
        await snap.runCustom(
          'INSERT INTO tag_categories (id, name, color, sort_order) '
          'VALUES (?, ?, 0, 0)',
          [entry.value, entry.key],
        );
      }
      for (final (category, tag) in retired) {
        final id = ++snapId;
        await snap.runCustom(
          'INSERT INTO tag_items (id, category_id, name, normalized_name) '
          'VALUES (?, ?, ?, ?)',
          [id, categoryIds[category], tag, normalizeForSearch(tag)],
        );
        await snap.runCustom(
          'INSERT INTO sound_tags (sound_id, tag_id, added_at) '
          'SELECT id, ?, 0 FROM sounds LIMIT 1',
          [id],
        );
        await snap.runCustom(
          'INSERT INTO sound_auto_tags (sound_id, tag_id, score, updated_at) '
          'SELECT id, ?, 0.5, 0 FROM sounds LIMIT 1',
          [id],
        );
      }
      await snap.close();

      await store.mergeFolderSnapshot(folder, path);

      final names = {
        for (final row
            in await database
                .customSelect(
                  'SELECT t.id AS id, t.name AS name, c.name AS category '
                  'FROM tags t JOIN tag_categories c ON c.id = t.category_id',
                )
                .get())
          row.read<int>('id'): (
            row.read<String>('category'),
            row.read<String>('name'),
          ),
      };
      for (final (category, tag, hostCategory, host) in db.mergedTags) {
        expect(
          names.values,
          isNot(contains((category, tag))),
          reason: '« $tag » fusionné dans « $host », pas recréé',
        );
        expect(names.values, contains((hostCategory, host)));
      }
      // Usages et suggestions ont suivi vers un tag qui existe encore.
      for (final row in await database.select(database.soundTags).get()) {
        expect(names, contains(row.tagId));
      }
      for (final row in await database.select(database.soundAutoTags).get()) {
        expect(names, contains(row.tagId));
      }
      // Un tag élagué disparaît, même posé et suggéré sur un son (0046).
      for (final (category, tag) in db.prunedTags) {
        expect(
          names.values,
          isNot(contains((category, tag))),
          reason: '« $tag » n’est plus au catalogue : pas recréé',
        );
      }
    });

    test('upsert préserve l\'id du son (liens pad intacts)', () async {
      final lib = await database
          .into(database.libraries)
          .insert(
            db.LibrariesCompanion.insert(name: 'A', localRootPath: '/cache'),
          );
      final folder = await database
          .into(database.libraryFolders)
          .insert(
            db.LibraryFoldersCompanion.insert(
              libraryId: lib,
              driveFolderId: 'F',
              relativePath: const Value(''),
            ),
          );
      final soundId = await database
          .into(database.sounds)
          .insert(
            db.SoundsCompanion.insert(
              title: 'knock',
              displayName: 'knock',
              filePath: '/cache/knock.mp3',
              libraryId: Value(lib),
              relativePath: const Value('knock.mp3'),
              driveFileId: const Value('F1'),
              folderId: Value(folder),
            ),
          );

      final boardId = await database
          .into(database.soundBoards)
          .insert(
            db.SoundBoardsCompanion.insert(
              name: 'Board',
              libraryId: Value(lib),
            ),
          );
      final padId = await database
          .into(database.pads)
          .insert(db.PadsCompanion.insert(boardId: boardId));
      await database
          .into(database.padSounds)
          .insert(db.PadSoundsCompanion.insert(padId: padId, soundId: soundId));

      final snapshotPath = p.join(tempDir.path, 'folder.db');
      await store.exportFolderSnapshot(folder, snapshotPath);
      await store.mergeFolderSnapshot(folder, snapshotPath);

      final sounds = await (database.select(
        database.sounds,
      )..where((s) => s.folderId.equals(folder))).get();
      expect(sounds, hasLength(1));
      expect(sounds.first.id, soundId, reason: 'upsert conserve la ligne');

      final padSounds = await database.select(database.padSounds).get();
      expect(padSounds, hasLength(1));
      expect(padSounds.first.soundId, soundId);
    });

    test(
      'supprime les sons absents du snapshot (retirés côté distant)',
      () async {
        final lib = await database
            .into(database.libraries)
            .insert(
              db.LibrariesCompanion.insert(name: 'A', localRootPath: '/cache'),
            );
        final folder = await database
            .into(database.libraryFolders)
            .insert(
              db.LibraryFoldersCompanion.insert(
                libraryId: lib,
                driveFolderId: 'F',
                relativePath: const Value(''),
              ),
            );
        await database
            .into(database.sounds)
            .insert(
              db.SoundsCompanion.insert(
                title: 'a',
                displayName: 'a',
                filePath: '/cache/a.mp3',
                libraryId: Value(lib),
                relativePath: const Value('a.mp3'),
                driveFileId: const Value('F1'),
                folderId: Value(folder),
              ),
            );

        final snapshotPath = p.join(tempDir.path, 'folder.db');
        await store.exportFolderSnapshot(folder, snapshotPath);

        // Ajout local APRÈS l'export : absent du snapshot distant.
        await database
            .into(database.sounds)
            .insert(
              db.SoundsCompanion.insert(
                title: 'b',
                displayName: 'b',
                filePath: '/cache/b.mp3',
                libraryId: Value(lib),
                relativePath: const Value('b.mp3'),
                driveFileId: const Value('F2'),
                folderId: Value(folder),
              ),
            );

        await store.mergeFolderSnapshot(folder, snapshotPath);

        final sounds = await (database.select(
          database.sounds,
        )..where((s) => s.folderId.equals(folder))).get();
        expect(sounds, hasLength(1));
        expect(sounds.first.driveFileId, 'F1');
      },
    );
  });

  group('fusion intelligente des boards', () {
    // Crée un son de bibliothèque référençable par un pad (identité DF1).
    Future<int> seedSound(db.AppDatabase d, int lib) {
      return d
          .into(d.sounds)
          .insert(
            db.SoundsCompanion.insert(
              title: 'knock',
              displayName: 'knock',
              filePath: '/knock.mp3',
              libraryId: Value(lib),
              relativePath: const Value('knock.mp3'),
              driveFileId: const Value('DF1'),
            ),
          );
    }

    Future<int> seedBoard(
      db.AppDatabase d,
      int lib, {
      required String name,
      required String key,
      required DateTime updatedAt,
      required int soundId,
      String? padName,
    }) async {
      final boardId = await d
          .into(d.soundBoards)
          .insert(
            db.SoundBoardsCompanion.insert(
              name: name,
              libraryId: Value(lib),
              boardKey: Value(key),
              updatedAt: Value(updatedAt),
            ),
          );
      final padId = await d
          .into(d.pads)
          .insert(
            db.PadsCompanion.insert(
              boardId: boardId,
              name: Value(padName ?? name),
            ),
          );
      await d
          .into(d.padSounds)
          .insert(db.PadSoundsCompanion.insert(padId: padId, soundId: soundId));
      return boardId;
    }

    test('préserve une scène éditée en parallèle (deux régisseurs)', () async {
      // Device A : bibliothèque avec la scène « Forêt ».
      final libA = await database
          .into(database.libraries)
          .insert(db.LibrariesCompanion.insert(name: 'A', localRootPath: '/A'));
      final soundA = await seedSound(database, libA);
      await seedBoard(
        database,
        libA,
        name: 'Forêt',
        key: 'KF',
        updatedAt: DateTime(2026, 1, 1),
        soundId: soundA,
      );

      final snapshotPath = p.join(tempDir.path, 'root.db');
      await store.exportLibrarySnapshot(libA, snapshotPath);

      // Device B : MÊME bibliothèque mais l'opérateur y a créé « Ville »
      // (absente du snapshot de A).
      final dbB = db.AppDatabase.forTesting(NativeDatabase.memory());
      final libB = await dbB
          .into(dbB.libraries)
          .insert(db.LibrariesCompanion.insert(name: 'A', localRootPath: '/B'));
      final soundB = await seedSound(dbB, libB);
      await seedBoard(
        dbB,
        libB,
        name: 'Ville',
        key: 'KV',
        updatedAt: DateTime(2026, 1, 2),
        soundId: soundB,
      );

      await LibrarySnapshotStore(dbB).mergeLibrarySnapshot(libB, snapshotPath);

      final boards = await (dbB.select(
        dbB.soundBoards,
      )..where((b) => b.libraryId.equals(libB))).get();
      final names = boards.map((b) => b.name).toSet();
      expect(
        names,
        {'Forêt', 'Ville'},
        reason: 'la scène locale « Ville » n\'est pas écrasée par la fusion',
      );
      await dbB.close();
    });

    test('même scène : la version distante plus récente gagne', () async {
      final libA = await database
          .into(database.libraries)
          .insert(db.LibrariesCompanion.insert(name: 'A', localRootPath: '/A'));
      final soundA = await seedSound(database, libA);
      await seedBoard(
        database,
        libA,
        name: 'Scène (A)',
        key: 'KS',
        updatedAt: DateTime(2026, 1, 3),
        soundId: soundA,
        padName: 'PadA',
      );

      final snapshotPath = p.join(tempDir.path, 'root.db');
      await store.exportLibrarySnapshot(libA, snapshotPath);

      final dbB = db.AppDatabase.forTesting(NativeDatabase.memory());
      final libB = await dbB
          .into(dbB.libraries)
          .insert(db.LibrariesCompanion.insert(name: 'A', localRootPath: '/B'));
      final soundB = await seedSound(dbB, libB);
      await seedBoard(
        dbB,
        libB,
        name: 'Scène (B)',
        key: 'KS',
        updatedAt: DateTime(2026, 1, 1),
        soundId: soundB,
        padName: 'PadB',
      );

      await LibrarySnapshotStore(dbB).mergeLibrarySnapshot(libB, snapshotPath);

      final boards = await (dbB.select(
        dbB.soundBoards,
      )..where((b) => b.libraryId.equals(libB))).get();
      expect(boards, hasLength(1), reason: 'pas de doublon : même board_key');
      expect(boards.first.name, 'Scène (A)');
      final pads = await (dbB.select(
        dbB.pads,
      )..where((pd) => pd.boardId.equals(boards.first.id))).get();
      expect(
        pads.single.name,
        'PadA',
        reason: 'contenu remplacé par le distant',
      );
      await dbB.close();
    });

    test('même scène : le local plus récent n\'est pas écrasé', () async {
      final libA = await database
          .into(database.libraries)
          .insert(db.LibrariesCompanion.insert(name: 'A', localRootPath: '/A'));
      final soundA = await seedSound(database, libA);
      await seedBoard(
        database,
        libA,
        name: 'Scène (A)',
        key: 'KS',
        updatedAt: DateTime(2026, 1, 1),
        soundId: soundA,
        padName: 'PadA',
      );

      final snapshotPath = p.join(tempDir.path, 'root.db');
      await store.exportLibrarySnapshot(libA, snapshotPath);

      final dbB = db.AppDatabase.forTesting(NativeDatabase.memory());
      final libB = await dbB
          .into(dbB.libraries)
          .insert(db.LibrariesCompanion.insert(name: 'A', localRootPath: '/B'));
      final soundB = await seedSound(dbB, libB);
      await seedBoard(
        dbB,
        libB,
        name: 'Scène (B)',
        key: 'KS',
        updatedAt: DateTime(2026, 1, 5),
        soundId: soundB,
        padName: 'PadB',
      );

      await LibrarySnapshotStore(dbB).mergeLibrarySnapshot(libB, snapshotPath);

      final boards = await (dbB.select(
        dbB.soundBoards,
      )..where((b) => b.libraryId.equals(libB))).get();
      expect(boards, hasLength(1));
      expect(
        boards.first.name,
        'Scène (B)',
        reason: 'local plus récent conservé',
      );
      final pads = await (dbB.select(
        dbB.pads,
      )..where((pd) => pd.boardId.equals(boards.first.id))).get();
      expect(pads.single.name, 'PadB');
      await dbB.close();
    });
  });

  group('vues d\'une scène et touches des pads (décision 0054)', () {
    // Scène d'une bibliothèque, avec un pad (et son son) qui porte [hotkey].
    Future<int> seedBoardWithPad(
      db.AppDatabase d,
      int lib, {
      required String layouts,
      required DateTime updatedAt,
      int? hotkey,
      int freeCols = 6,
      int freeRows = 4,
      int? freeCol,
      int? freeRow,
    }) async {
      final soundId = await d
          .into(d.sounds)
          .insert(
            db.SoundsCompanion.insert(
              title: 'knock',
              displayName: 'knock',
              filePath: '/knock.mp3',
              libraryId: Value(lib),
              relativePath: const Value('knock.mp3'),
              driveFileId: const Value('DF1'),
            ),
          );
      final boardId = await d
          .into(d.soundBoards)
          .insert(
            db.SoundBoardsCompanion.insert(
              name: 'Scène',
              libraryId: Value(lib),
              boardKey: const Value('KS'),
              updatedAt: Value(updatedAt),
              layouts: Value(layouts),
              freeCols: Value(freeCols),
              freeRows: Value(freeRows),
            ),
          );
      final padId = await d
          .into(d.pads)
          .insert(
            db.PadsCompanion.insert(
              boardId: boardId,
              hotkey: Value(hotkey),
              freeCol: Value(freeCol),
              freeRow: Value(freeRow),
            ),
          );
      await d
          .into(d.padSounds)
          .insert(db.PadSoundsCompanion.insert(padId: padId, soundId: soundId));
      return boardId;
    }

    Future<int> newLibrary(db.AppDatabase d, String root) => d
        .into(d.libraries)
        .insert(db.LibrariesCompanion.insert(name: 'A', localRootPath: root));

    test(
      'une scène « clavier seul » et la touche de son pad voyagent',
      () async {
        final libA = await newLibrary(database, '/A');
        await seedBoardWithPad(
          database,
          libA,
          layouts: 'keyboard',
          updatedAt: DateTime(2026, 1, 1),
          hotkey: 97,
        );
        final snapshotPath = p.join(tempDir.path, 'root.db');
        await store.exportLibrarySnapshot(libA, snapshotPath);

        final dbB = db.AppDatabase.forTesting(NativeDatabase.memory());
        final libB = await newLibrary(dbB, '/B');
        // Le son doit exister côté B pour que le pad soit recâblé.
        await dbB
            .into(dbB.sounds)
            .insert(
              db.SoundsCompanion.insert(
                title: 'knock',
                displayName: 'knock',
                filePath: '/knock.mp3',
                libraryId: Value(libB),
                relativePath: const Value('knock.mp3'),
                driveFileId: const Value('DF1'),
              ),
            );
        await LibrarySnapshotStore(
          dbB,
        ).mergeLibrarySnapshot(libB, snapshotPath);

        final board = await dbB.select(dbB.soundBoards).getSingle();
        expect(board.layouts, 'keyboard');
        final pad = await dbB.select(dbB.pads).getSingle();
        expect(pad.hotkey, 97);
        await dbB.close();
      },
    );

    test('même scène : les vues et la touche du distant plus récent '
        'remplacent celles du local', () async {
      final libA = await newLibrary(database, '/A');
      await seedBoardWithPad(
        database,
        libA,
        layouts: 'grid,keyboard',
        updatedAt: DateTime(2026, 1, 3),
        hotkey: 98,
      );
      final snapshotPath = p.join(tempDir.path, 'root.db');
      await store.exportLibrarySnapshot(libA, snapshotPath);

      final dbB = db.AppDatabase.forTesting(NativeDatabase.memory());
      final libB = await newLibrary(dbB, '/B');
      await seedBoardWithPad(
        dbB,
        libB,
        layouts: 'grid',
        updatedAt: DateTime(2026, 1, 1),
      );
      await LibrarySnapshotStore(dbB).mergeLibrarySnapshot(libB, snapshotPath);

      final board = await dbB.select(dbB.soundBoards).getSingle();
      expect(board.layouts, 'grid,keyboard');
      final pad = await dbB.select(dbB.pads).getSingle();
      expect(pad.hotkey, 98);
      await dbB.close();
    });

    test(
      'même scène : le local plus récent garde ses vues et ses touches',
      () async {
        final libA = await newLibrary(database, '/A');
        await seedBoardWithPad(
          database,
          libA,
          layouts: 'grid',
          updatedAt: DateTime(2026, 1, 1),
        );
        final snapshotPath = p.join(tempDir.path, 'root.db');
        await store.exportLibrarySnapshot(libA, snapshotPath);

        final dbB = db.AppDatabase.forTesting(NativeDatabase.memory());
        final libB = await newLibrary(dbB, '/B');
        await seedBoardWithPad(
          dbB,
          libB,
          layouts: 'keyboard',
          updatedAt: DateTime(2026, 1, 3),
          hotkey: 99,
        );
        await LibrarySnapshotStore(
          dbB,
        ).mergeLibrarySnapshot(libB, snapshotPath);

        final board = await dbB.select(dbB.soundBoards).getSingle();
        expect(board.layouts, 'keyboard');
        final pad = await dbB.select(dbB.pads).getSingle();
        expect(pad.hotkey, 99);
        await dbB.close();
      },
    );

    test('un snapshot d\'avant la v55 donne la grille et le clavier, sans '
        'touche', () async {
      final libA = await newLibrary(database, '/A');
      await seedBoardWithPad(
        database,
        libA,
        layouts: 'grid',
        updatedAt: DateTime(2026, 1, 1),
        hotkey: 97,
      );
      final snapshotPath = p.join(tempDir.path, 'root.db');
      await store.exportLibrarySnapshot(libA, snapshotPath);
      // Rétrograde le snapshot : un appareil en v54 n'a ni `layouts` ni `hotkey`.
      final escaped = snapshotPath.replaceAll('\\', '/');
      await database.customStatement("ATTACH DATABASE '$escaped' AS old");
      try {
        await database.customStatement(
          'ALTER TABLE old.sound_boards DROP COLUMN layouts',
        );
        await database.customStatement(
          'ALTER TABLE old.pads DROP COLUMN hotkey',
        );
      } finally {
        await database.customStatement('DETACH DATABASE old');
      }

      final dbB = db.AppDatabase.forTesting(NativeDatabase.memory());
      final libB = await newLibrary(dbB, '/B');
      await dbB
          .into(dbB.sounds)
          .insert(
            db.SoundsCompanion.insert(
              title: 'knock',
              displayName: 'knock',
              filePath: '/knock.mp3',
              libraryId: Value(libB),
              relativePath: const Value('knock.mp3'),
              driveFileId: const Value('DF1'),
            ),
          );
      await LibrarySnapshotStore(dbB).mergeLibrarySnapshot(libB, snapshotPath);

      final board = await dbB.select(dbB.soundBoards).getSingle();
      expect(board.layouts, 'grid,keyboard');
      final pad = await dbB.select(dbB.pads).getSingle();
      expect(pad.hotkey, isNull);
      await dbB.close();
    });

    test('la taille de la grille libre et la cellule du pad voyagent '
        '(décision 0055)', () async {
      final libA = await newLibrary(database, '/A');
      await seedBoardWithPad(
        database,
        libA,
        layouts: 'free',
        updatedAt: DateTime(2026, 1, 1),
        freeCols: 8,
        freeRows: 3,
        freeCol: 7,
        freeRow: 2,
      );
      final snapshotPath = p.join(tempDir.path, 'root.db');
      await store.exportLibrarySnapshot(libA, snapshotPath);

      final dbB = db.AppDatabase.forTesting(NativeDatabase.memory());
      final libB = await newLibrary(dbB, '/B');
      await dbB
          .into(dbB.sounds)
          .insert(
            db.SoundsCompanion.insert(
              title: 'knock',
              displayName: 'knock',
              filePath: '/knock.mp3',
              libraryId: Value(libB),
              relativePath: const Value('knock.mp3'),
              driveFileId: const Value('DF1'),
            ),
          );
      await LibrarySnapshotStore(dbB).mergeLibrarySnapshot(libB, snapshotPath);

      final board = await dbB.select(dbB.soundBoards).getSingle();
      expect(board.layouts, 'free');
      expect((board.freeCols, board.freeRows), (8, 3));
      final pad = await dbB.select(dbB.pads).getSingle();
      expect((pad.freeCol, pad.freeRow), (7, 2));
      await dbB.close();
    });

    test('un snapshot d\'avant la v56 donne la grille libre 6 × 4, aucun pad '
        'posé', () async {
      final libA = await newLibrary(database, '/A');
      await seedBoardWithPad(
        database,
        libA,
        layouts: 'grid',
        updatedAt: DateTime(2026, 1, 1),
        freeCols: 9,
        freeRows: 9,
        freeCol: 1,
        freeRow: 1,
      );
      final snapshotPath = p.join(tempDir.path, 'root.db');
      await store.exportLibrarySnapshot(libA, snapshotPath);
      // Rétrograde le snapshot : un appareil en v55 n'a aucune de ces colonnes.
      final escaped = snapshotPath.replaceAll('\\', '/');
      await database.customStatement("ATTACH DATABASE '$escaped' AS old");
      try {
        for (final statement in [
          'ALTER TABLE old.sound_boards DROP COLUMN free_cols',
          'ALTER TABLE old.sound_boards DROP COLUMN free_rows',
          'ALTER TABLE old.pads DROP COLUMN free_col',
          'ALTER TABLE old.pads DROP COLUMN free_row',
        ]) {
          await database.customStatement(statement);
        }
      } finally {
        await database.customStatement('DETACH DATABASE old');
      }

      final dbB = db.AppDatabase.forTesting(NativeDatabase.memory());
      final libB = await newLibrary(dbB, '/B');
      await dbB
          .into(dbB.sounds)
          .insert(
            db.SoundsCompanion.insert(
              title: 'knock',
              displayName: 'knock',
              filePath: '/knock.mp3',
              libraryId: Value(libB),
              relativePath: const Value('knock.mp3'),
              driveFileId: const Value('DF1'),
            ),
          );
      await LibrarySnapshotStore(dbB).mergeLibrarySnapshot(libB, snapshotPath);

      final board = await dbB.select(dbB.soundBoards).getSingle();
      expect((board.freeCols, board.freeRows), (6, 4));
      final pad = await dbB.select(dbB.pads).getSingle();
      expect((pad.freeCol, pad.freeRow), (null, null));
      await dbB.close();
    });
  });

  group('vue partagée', () {
    test(
      'un board recâble un son partagé possédé par une AUTRE bibliothèque',
      () async {
        // Device A : deux bibliothèques. Le son « rain » (driveFileId DFX) est
        // possédé par libA (home), mais un board de libB le référence — cas d'un
        // dossier recouvert vu par les deux.
        final libA = await database
            .into(database.libraries)
            .insert(
              db.LibrariesCompanion.insert(name: 'A', localRootPath: '/A'),
            );
        final libB = await database
            .into(database.libraries)
            .insert(
              db.LibrariesCompanion.insert(name: 'B', localRootPath: '/B'),
            );
        final sharedSound = await database
            .into(database.sounds)
            .insert(
              db.SoundsCompanion.insert(
                title: 'rain',
                displayName: 'rain',
                filePath: '/A/rain.mp3',
                libraryId: Value(libA),
                relativePath: const Value('rain.mp3'),
                driveFileId: const Value('DFX'),
              ),
            );
        final boardId = await database
            .into(database.soundBoards)
            .insert(
              db.SoundBoardsCompanion.insert(
                name: 'Ville',
                libraryId: Value(libB),
                boardKey: const Value('KV'),
              ),
            );
        final padId = await database
            .into(database.pads)
            .insert(db.PadsCompanion.insert(boardId: boardId));
        await database
            .into(database.padSounds)
            .insert(
              db.PadSoundsCompanion.insert(padId: padId, soundId: sharedSound),
            );

        final snapshotPath = p.join(tempDir.path, 'root.db');
        await store.exportLibrarySnapshot(libB, snapshotPath);

        // Device 2 : le son partagé appartient encore à A (ids décalés), libB tire
        // son board racine. Le recâblage doit résoudre par driveFileId GLOBAL.
        final dbB = db.AppDatabase.forTesting(NativeDatabase.memory());
        final a2 = await dbB
            .into(dbB.libraries)
            .insert(
              db.LibrariesCompanion.insert(name: 'A', localRootPath: '/A2'),
            );
        final b2 = await dbB
            .into(dbB.libraries)
            .insert(
              db.LibrariesCompanion.insert(name: 'B', localRootPath: '/B2'),
            );
        await dbB
            .into(dbB.sounds)
            .insert(
              db.SoundsCompanion.insert(
                title: 'bidon',
                displayName: 'bidon',
                filePath: '/x.mp3',
              ),
            );
        final shared2 = await dbB
            .into(dbB.sounds)
            .insert(
              db.SoundsCompanion.insert(
                title: 'rain',
                displayName: 'rain',
                filePath: '/A2/rain.mp3',
                libraryId: Value(a2),
                relativePath: const Value('rain.mp3'),
                driveFileId: const Value('DFX'),
              ),
            );

        await LibrarySnapshotStore(dbB).mergeLibrarySnapshot(b2, snapshotPath);

        final padSounds = await dbB.select(dbB.padSounds).get();
        expect(padSounds, hasLength(1), reason: 'le pad n\'est pas perdu');
        expect(
          padSounds.first.soundId,
          shared2,
          reason:
              'board de B recâblé sur le son partagé possédé par A '
              '(driveFileId global, pas de scope libraryId)',
        );
        await dbB.close();
      },
    );
  });

  group('board_key : identité GLOBALE', () {
    /// Exporte un snapshot racine contenant un board de clé [boardKey].
    Future<String> exportBoardSnapshot(String boardKey, String name) async {
      final lib = await database
          .into(database.libraries)
          .insert(
            db.LibrariesCompanion.insert(name: 'src', localRootPath: '/src'),
          );
      await database
          .into(database.soundBoards)
          .insert(
            db.SoundBoardsCompanion.insert(
              name: name,
              libraryId: Value(lib),
              boardKey: Value(boardKey),
              updatedAt: Value(DateTime(2026, 3)),
            ),
          );
      final path = p.join(tempDir.path, 'root_$boardKey.db');
      await store.exportLibrarySnapshot(lib, path);
      return path;
    }

    test('un board de MÊME clé dans une AUTRE bibliothèque ne fait pas planter '
        'la fusion', () async {
      const key = '3c27f4c7-d331-4b51-930d-db87c437fec0';
      final snapshotPath = await exportBoardSnapshot(key, 'Armand');

      // Appareil cible : le board existe déjà sous une PREMIÈRE bibliothèque
      // (deux liens Drive qui recouvrent la même racine, cf. décision 0003).
      final dbB = db.AppDatabase.forTesting(NativeDatabase.memory());
      final libA = await dbB
          .into(dbB.libraries)
          .insert(db.LibrariesCompanion.insert(name: 'A', localRootPath: '/A'));
      await dbB
          .into(dbB.soundBoards)
          .insert(
            db.SoundBoardsCompanion.insert(
              name: 'Armand',
              libraryId: Value(libA),
              boardKey: const Value(key),
              updatedAt: Value(DateTime(2026)),
            ),
          );
      // Puis on lie une SECONDE bibliothèque et on y fusionne le même snapshot.
      final libB = await dbB
          .into(dbB.libraries)
          .insert(db.LibrariesCompanion.insert(name: 'B', localRootPath: '/B'));

      // Sans correctif : UNIQUE constraint failed sur sound_boards.board_key,
      // l'ajout du dossier Drive échoue entièrement.
      await LibrarySnapshotStore(dbB).mergeLibrarySnapshot(libB, snapshotPath);

      final boards = await dbB.select(dbB.soundBoards).get();
      expect(
        boards,
        hasLength(1),
        reason: 'la clé étant globale, le board ne doit pas être dupliqué',
      );
      expect(
        boards.single.libraryId,
        libA,
        reason: 'un board possédé ailleurs n\'est pas confisqué',
      );
      await dbB.close();
    });

    test('un board LOCAL (sans bibliothèque) de même clé est adopté, pas '
        'dupliqué', () async {
      const key = '9f14b0a2-0000-4000-8000-000000000001';
      final snapshotPath = await exportBoardSnapshot(key, 'Scène distante');

      final dbB = db.AppDatabase.forTesting(NativeDatabase.memory());
      // `library_id = null` = scène locale non synchronisée (cf. SoundBoards).
      await dbB
          .into(dbB.soundBoards)
          .insert(
            db.SoundBoardsCompanion.insert(
              name: 'Scène locale',
              boardKey: const Value(key),
              updatedAt: Value(DateTime(2026)),
            ),
          );
      final libB = await dbB
          .into(dbB.libraries)
          .insert(db.LibrariesCompanion.insert(name: 'B', localRootPath: '/B'));

      await LibrarySnapshotStore(dbB).mergeLibrarySnapshot(libB, snapshotPath);

      final boards = await dbB.select(dbB.soundBoards).get();
      expect(boards, hasLength(1));
      expect(
        boards.single.libraryId,
        libB,
        reason: 'un board sans propriétaire rejoint la bibliothèque tirée',
      );
      expect(
        boards.single.name,
        'Scène distante',
        reason: 'le distant est plus récent : il gagne',
      );
      await dbB.close();
    });

    test('un board local PLUS RÉCENT est rattaché quand même, sinon sa version '
        'ne serait jamais repoussée', () async {
      const key = '9f14b0a2-0000-4000-8000-000000000002';
      final snapshotPath = await exportBoardSnapshot(key, 'Ancienne version');

      final dbB = db.AppDatabase.forTesting(NativeDatabase.memory());
      await dbB
          .into(dbB.soundBoards)
          .insert(
            db.SoundBoardsCompanion.insert(
              name: 'Version locale récente',
              boardKey: const Value(key),
              // Postérieur au snapshot (exporté à 2026-03) : le local gagne.
              updatedAt: Value(DateTime(2026, 6)),
            ),
          );
      final libB = await dbB
          .into(dbB.libraries)
          .insert(db.LibrariesCompanion.insert(name: 'B', localRootPath: '/B'));

      await LibrarySnapshotStore(dbB).mergeLibrarySnapshot(libB, snapshotPath);

      final board = (await dbB.select(dbB.soundBoards).get()).single;
      expect(
        board.name,
        'Version locale récente',
        reason: 'le contenu local, plus récent, est conservé',
      );
      // Le rattachement est INDÉPENDANT de l'arbitrage de contenu :
      // `exportLibrarySnapshot` filtre sur `library_id`, donc un board resté
      // orphelin ne serait jamais republié — sa version gagnante serait perdue.
      expect(board.libraryId, libB);
      await dbB.close();
    });
  });
}

class _NoopUser extends QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}

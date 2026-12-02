import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stage_cue/core/database/database.dart' as db;
import 'package:stage_cue/features/sampler/data/datasources/local_pad_datasource.dart';

void main() {
  late db.AppDatabase database;
  late LocalPadDataSource dataSource;

  setUp(() {
    database = db.AppDatabase.forTesting(NativeDatabase.memory());
    dataSource = LocalPadDataSource(database);
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'deletePad purge les pad_sounds du pad et laisse ceux des autres',
    () async {
      final boardId = await database
          .into(database.soundBoards)
          .insert(db.SoundBoardsCompanion.insert(name: 'Scène'));
      final soundId = await database
          .into(database.sounds)
          .insert(
            db.SoundsCompanion.insert(
              title: 'a',
              displayName: 'a',
              filePath: '/x/a.mp3',
            ),
          );
      final removed = await dataSource.createPad(boardId, soundId);
      final kept = await dataSource.createPad(boardId, soundId);

      await dataSource.deletePad(removed);

      final rows = await database.select(database.padSounds).get();
      expect(rows.map((r) => r.padId), [kept]);
      final pads = await database.select(database.pads).get();
      expect(pads.map((p) => p.id), [kept]);
    },
  );

  group('un pad sans son ne peut pas exister', () {
    test('createPadWithSettings refuse une liste de sons vide', () async {
      final boardId = await database
          .into(database.soundBoards)
          .insert(db.SoundBoardsCompanion.insert(name: 'Scène'));

      await expectLater(
        dataSource.createPadWithSettings(boardId: boardId, soundIds: const []),
        throwsArgumentError,
      );
      expect(await database.select(database.pads).get(), isEmpty);
    });

    test('getBoardPads ignore un pad resté vide en base', () async {
      final boardId = await database
          .into(database.soundBoards)
          .insert(db.SoundBoardsCompanion.insert(name: 'Scène'));
      final soundId = await database
          .into(database.sounds)
          .insert(
            db.SoundsCompanion.insert(
              title: 'a',
              displayName: 'a',
              filePath: '/x/a.mp3',
            ),
          );
      final kept = await dataSource.createPad(boardId, soundId);
      await database
          .into(database.pads)
          .insert(db.PadsCompanion.insert(boardId: boardId));

      final pads = await dataSource.getBoardPads(boardId);

      expect(pads.map((p) => p.id), [kept]);
    });
  });

  test(
    'reorderPadSounds réécrit l’ordre des sons et relit dans cet ordre',
    () async {
      final boardId = await database
          .into(database.soundBoards)
          .insert(db.SoundBoardsCompanion.insert(name: 'Scène'));
      Future<int> sound(String name) => database
          .into(database.sounds)
          .insert(
            db.SoundsCompanion.insert(
              title: name,
              displayName: name,
              filePath: '/x/$name.mp3',
            ),
          );
      final a = await sound('a');
      final b = await sound('b');
      final c = await sound('c');
      final padId = await dataSource.createPad(boardId, a);
      await dataSource.addSoundToPad(padId, b);
      await dataSource.addSoundToPad(padId, c);

      await dataSource.reorderPadSounds(padId, [c, a, b]);

      final pads = await dataSource.getBoardPads(boardId);
      expect(pads.single.sounds.map((s) => s.id), [c, a, b]);
    },
  );

  group('touche d\'un pad (décision 0054)', () {
    late int boardId;
    late int soundId;

    setUp(() async {
      boardId = await database
          .into(database.soundBoards)
          .insert(
            db.SoundBoardsCompanion.insert(
              name: 'Scène',
              updatedAt: Value(DateTime.utc(2026, 1, 1)),
            ),
          );
      soundId = await database
          .into(database.sounds)
          .insert(
            db.SoundsCompanion.insert(
              title: 'a',
              displayName: 'a',
              filePath: '/x/a.mp3',
            ),
          );
    });

    Future<DateTime> boardUpdatedAt() async => (await (database.select(
      database.soundBoards,
    )..where((b) => b.id.equals(boardId))).getSingle()).updatedAt;

    test('setPadHotkeys échange deux touches en une écriture et horodate le '
        'board', () async {
      final a = await dataSource.createPad(boardId, soundId);
      final b = await dataSource.createPad(boardId, soundId);
      await dataSource.setPadHotkeys({a: 97, b: 98});
      await (database.update(
        database.soundBoards,
      )..where((x) => x.id.equals(boardId))).write(
        db.SoundBoardsCompanion(updatedAt: Value(DateTime.utc(2026, 1, 1))),
      );

      await dataSource.setPadHotkeys({a: 98, b: 97});

      final pads = {
        for (final p in await dataSource.getBoardPads(boardId)) p.id: p,
      };
      expect(pads[a]!.hotkey, 98);
      expect(pads[b]!.hotkey, 97);
      expect(
        (await boardUpdatedAt()).isAfter(DateTime.utc(2026, 1, 1)),
        isTrue,
        reason: 'la touche est une édition de la scène : la synchro la pousse',
      );
    });

    test('setPadHotkeys retire une touche avec null', () async {
      final a = await dataSource.createPad(boardId, soundId);
      await dataSource.setPadHotkeys({a: 97});
      await dataSource.setPadHotkeys({a: null});

      expect((await dataSource.getBoardPads(boardId)).single.hotkey, isNull);
    });

    test('importLegacyHotkeys reprend les touches sans écraser celles de la '
        'base ni horodater le board', () async {
      final a = await dataSource.createPad(boardId, soundId);
      final b = await dataSource.createPad(boardId, soundId);
      await dataSource.setPadHotkeys({b: 200});
      await (database.update(
        database.soundBoards,
      )..where((x) => x.id.equals(boardId))).write(
        db.SoundBoardsCompanion(updatedAt: Value(DateTime.utc(2026, 1, 1))),
      );

      await dataSource.importLegacyHotkeys({a: 97, b: 98, 9999: 99});

      final pads = {
        for (final p in await dataSource.getBoardPads(boardId)) p.id: p,
      };
      expect(pads[a]!.hotkey, 97);
      expect(pads[b]!.hotkey, 200, reason: 'une touche en base prime');
      expect((await boardUpdatedAt()).toUtc(), DateTime.utc(2026, 1, 1));
    });

    test('setPadFreePlaces échange deux cellules en une écriture, en retire '
        'une avec null et horodate le board (décision 0055)', () async {
      final a = await dataSource.createPad(boardId, soundId);
      final b = await dataSource.createPad(boardId, soundId);
      await dataSource.setPadFreePlaces({
        a: (col: 0, row: 0),
        b: (col: 3, row: 1),
      });
      await (database.update(
        database.soundBoards,
      )..where((x) => x.id.equals(boardId))).write(
        db.SoundBoardsCompanion(updatedAt: Value(DateTime.utc(2026, 1, 1))),
      );

      await dataSource.setPadFreePlaces({
        a: (col: 3, row: 1),
        b: (col: 0, row: 0),
      });

      var pads = {
        for (final p in await dataSource.getBoardPads(boardId)) p.id: p,
      };
      expect(pads[a]!.freeCell, (col: 3, row: 1));
      expect(pads[b]!.freeCell, (col: 0, row: 0));
      expect(
        (await boardUpdatedAt()).isAfter(DateTime.utc(2026, 1, 1)),
        isTrue,
        reason: 'la cellule est une édition de la scène : la synchro la pousse',
      );

      await dataSource.setPadFreePlaces({a: null});
      pads = {for (final p in await dataSource.getBoardPads(boardId)) p.id: p};
      expect(pads[a]!.freeCell, isNull);
      expect(pads[b]!.freeCell, (col: 0, row: 0));
    });

    test('duplicatePads recopie la cellule libre du pad', () async {
      final a = await dataSource.createPad(boardId, soundId);
      await dataSource.setPadFreePlaces({a: (col: 2, row: 1)});
      final copyId = await database
          .into(database.soundBoards)
          .insert(db.SoundBoardsCompanion.insert(name: 'Copie'));

      await dataSource.duplicatePads(boardId, copyId);

      expect((await dataSource.getBoardPads(copyId)).single.freeCell, (
        col: 2,
        row: 1,
      ));
    });

    test('duplicatePads recopie la touche du pad', () async {
      final a = await dataSource.createPad(boardId, soundId);
      await dataSource.setPadHotkeys({a: 97});
      final copyId = await database
          .into(database.soundBoards)
          .insert(db.SoundBoardsCompanion.insert(name: 'Copie'));

      await dataSource.duplicatePads(boardId, copyId);

      expect((await dataSource.getBoardPads(copyId)).single.hotkey, 97);
    });
  });
}

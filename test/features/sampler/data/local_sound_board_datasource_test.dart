import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stage_cue/core/database/database.dart' as db;
import 'package:stage_cue/features/sampler/data/datasources/local_sound_board_datasource.dart';
import 'package:stage_cue/features/sampler/domain/entities/board_view.dart';

void main() {
  late db.AppDatabase database;
  late LocalSoundBoardDataSource dataSource;

  setUp(() {
    database = db.AppDatabase.forTesting(NativeDatabase.memory());
    dataSource = LocalSoundBoardDataSource(database);
  });

  tearDown(() async {
    await database.close();
  });

  group('vues d\'une scène (décision 0054)', () {
    test('une scène créée sans précision n\'a que la grille', () async {
      await dataSource.createBoard('Scène');

      final board = (await dataSource.getAllBoards()).single;
      expect(board.views, [BoardView.grid]);
    });

    test('createBoard ne crée que la vue choisie', () async {
      await dataSource.createBoard('Clavier', views: [BoardView.keyboard]);

      final board = (await dataSource.getAllBoards()).single;
      expect(board.views, [BoardView.keyboard]);
      expect(board.hasView(BoardView.grid), isFalse);
    });

    test('addView ajoute une vue, dans l\'ordre canonique, et horodate la '
        'scène', () async {
      final id = await dataSource.createBoard(
        'Clavier',
        views: [BoardView.keyboard],
      );
      await (database.update(
        database.soundBoards,
      )..where((b) => b.id.equals(id))).write(
        db.SoundBoardsCompanion(updatedAt: Value(DateTime.utc(2026, 1, 1))),
      );

      final views = await dataSource.addView(id, BoardView.grid);

      expect(views, [BoardView.grid, BoardView.keyboard]);
      final row = await (database.select(
        database.soundBoards,
      )..where((b) => b.id.equals(id))).getSingle();
      expect(row.layouts, 'grid,keyboard');
      expect(row.updatedAt.isAfter(DateTime.utc(2026, 1, 1)), isTrue);
    });

    test('addView d\'une vue déjà présente ne change rien, pas même '
        'l\'horodatage', () async {
      final id = await dataSource.createBoard('Scène');
      await (database.update(
        database.soundBoards,
      )..where((b) => b.id.equals(id))).write(
        db.SoundBoardsCompanion(updatedAt: Value(DateTime.utc(2026, 1, 1))),
      );

      final views = await dataSource.addView(id, BoardView.grid);

      expect(views, [BoardView.grid]);
      final row = await (database.select(
        database.soundBoards,
      )..where((b) => b.id.equals(id))).getSingle();
      expect(row.updatedAt.toUtc(), DateTime.utc(2026, 1, 1));
    });
  });
}

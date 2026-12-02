import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/database.dart' as db;
import '../models/sound_board_model.dart';
import '../../domain/entities/board_view.dart';
import '../../domain/entities/free_grid.dart';
import '../../domain/entities/sound_board.dart' as domain;

class LocalSoundBoardDataSource {
  final db.AppDatabase _database;

  LocalSoundBoardDataSource(this._database);

  Future<List<domain.SoundBoard>> getAllBoards() async {
    final boards = await (_database.select(
      _database.soundBoards,
    )..orderBy([(b) => OrderingTerm(expression: b.createdAt)])).get();
    return boards.map((b) => SoundBoardModel.toEntity(b)).toList();
  }

  /// Crée une soundboard. Génère une identité portable ([boardKey]) et un
  /// horodatage : indispensables à la fusion intelligente entre appareils.
  Future<int> createBoard(
    String name, {
    int? color,
    int? libraryId,
    List<BoardView> views = const [BoardView.grid],
    int freeCols = kFreeGridDefaultCols,
    int freeRows = kFreeGridDefaultRows,
  }) async {
    final now = DateTime.now();
    return await _database
        .into(_database.soundBoards)
        .insert(
          db.SoundBoardsCompanion.insert(
            name: name,
            color: Value(color),
            libraryId: Value(libraryId),
            createdAt: Value(now),
            boardKey: Value(const Uuid().v4()),
            updatedAt: Value(now),
            layouts: Value(BoardView.encodeSet(views)),
            freeCols: Value(clampFreeGridSide(freeCols)),
            freeRows: Value(clampFreeGridSide(freeRows)),
          ),
        );
  }

  /// Fixe la taille de la grille de la vue « Libre » (décision 0055), bornée à
  /// `kFreeGridMin`–`kFreeGridMax`. Lève [FreeGridResizeRefused] si un pad posé
  /// sortirait de la nouvelle taille : rien n'est écrit, rien n'est déplacé.
  /// C'est une édition de la scène : le board est horodaté.
  Future<void> setFreeGridSize(int boardId, int cols, int rows) async {
    final nextCols = clampFreeGridSide(cols);
    final nextRows = clampFreeGridSide(rows);
    await _database.transaction(() async {
      final pads = await (_database.select(
        _database.pads,
      )..where((p) => p.boardId.equals(boardId))).get();
      final outside = [
        for (final pad in pads)
          if (pad.freeCol != null &&
              pad.freeRow != null &&
              !freeCellFits(
                (col: pad.freeCol!, row: pad.freeRow!),
                nextCols,
                nextRows,
              ))
            pad.id,
      ];
      if (outside.isNotEmpty) throw FreeGridResizeRefused(outside);
      await (_database.update(
        _database.soundBoards,
      )..where((b) => b.id.equals(boardId))).write(
        db.SoundBoardsCompanion(
          freeCols: Value(nextCols),
          freeRows: Value(nextRows),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  /// Donne une vue de plus à la scène (décision 0054) et retourne ses vues
  /// après ajout. Idempotent. C'est une édition de la scène : le board est
  /// horodaté pour que la synchro la pousse.
  Future<List<BoardView>> addView(int boardId, BoardView view) async {
    final row = await (_database.select(
      _database.soundBoards,
    )..where((b) => b.id.equals(boardId))).getSingle();
    final views = BoardView.decodeSet(row.layouts);
    if (views.contains(view)) return views;
    final next = BoardView.decodeSet(BoardView.encodeSet([...views, view]));
    await (_database.update(
      _database.soundBoards,
    )..where((b) => b.id.equals(boardId))).write(
      db.SoundBoardsCompanion(
        layouts: Value(BoardView.encodeSet(next)),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return next;
  }

  /// Renomme une soundboard (met à jour l'horodatage de fusion).
  Future<void> renameBoard(int boardId, String name) async {
    await (_database.update(
      _database.soundBoards,
    )..where((b) => b.id.equals(boardId))).write(
      db.SoundBoardsCompanion(
        name: Value(name),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteBoard(int boardId) async {
    await (_database.delete(
      _database.soundBoards,
    )..where((b) => b.id.equals(boardId))).go();
  }
}

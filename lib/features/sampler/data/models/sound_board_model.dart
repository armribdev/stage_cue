import '../../domain/entities/board_view.dart';
import '../../domain/entities/sound_board.dart' as domain;
import '../../../../core/database/database.dart' as db;

/// Modèle de données pour SoundBoard (mapping entre Drift et entité domain)
class SoundBoardModel {
  static domain.SoundBoard toEntity(db.SoundBoard board) {
    return domain.SoundBoard(
      id: board.id,
      name: board.name,
      color: board.color,
      icon: board.icon,
      libraryId: board.libraryId,
      createdAt: board.createdAt,
      views: BoardView.decodeSet(board.layouts),
      freeCols: board.freeCols,
      freeRows: board.freeRows,
    );
  }
}

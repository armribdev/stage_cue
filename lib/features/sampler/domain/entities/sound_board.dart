import 'board_view.dart';
import 'free_grid.dart';

class SoundBoard {
  final int id;
  final String name;
  final int? color;
  final int? icon;
  final int? libraryId;
  final DateTime createdAt;

  /// Vues de la scène, dans l'ordre canonique (décision 0054). Jamais vide.
  final List<BoardView> views;

  /// Taille de la grille de la vue « Libre », en cellules (décision 0055).
  final int freeCols;
  final int freeRows;

  SoundBoard({
    required this.id,
    required this.name,
    this.color,
    this.icon,
    this.libraryId,
    required this.createdAt,
    this.views = const [BoardView.grid],
    this.freeCols = kFreeGridDefaultCols,
    this.freeRows = kFreeGridDefaultRows,
  });

  bool hasView(BoardView view) => views.contains(view);

  SoundBoard copyWith({
    int? id,
    String? name,
    Object? color = _sentinel,
    Object? icon = _sentinel,
    Object? libraryId = _sentinel,
    DateTime? createdAt,
    List<BoardView>? views,
    int? freeCols,
    int? freeRows,
  }) {
    return SoundBoard(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color == _sentinel ? this.color : color as int?,
      icon: icon == _sentinel ? this.icon : icon as int?,
      libraryId: libraryId == _sentinel ? this.libraryId : libraryId as int?,
      createdAt: createdAt ?? this.createdAt,
      views: views ?? this.views,
      freeCols: freeCols ?? this.freeCols,
      freeRows: freeRows ?? this.freeRows,
    );
  }
}

const _sentinel = Object();

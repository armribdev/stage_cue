import 'package:flutter_test/flutter_test.dart';
import 'package:stage_cue/features/sampler/domain/entities/free_grid.dart';
import 'package:stage_cue/features/sampler/domain/entities/pad.dart';
import 'package:stage_cue/features/sampler/presentation/models/free_layout.dart';
import 'package:stage_cue/features/sampler/presentation/providers/sampler_provider.dart';

PadItem _pad(int id, {FreeCell? cell}) => PadItem(
  pad: Pad(
    id: id,
    boardId: 1,
    name: 'P$id',
    sortOrder: id,
    createdAt: DateTime(2026, 1, 1),
    freeCol: cell?.col,
    freeRow: cell?.row,
  ),
);

FreeCell _c(int col, int row) => (col: col, row: row);

void main() {
  group('placePadsOnCells', () {
    test('pose chaque pad sur sa cellule, le reste va en réserve', () {
      final a = _pad(1, cell: _c(0, 0));
      final b = _pad(2, cell: _c(2, 1));
      final unplaced = _pad(3);

      final placement = placePadsOnCells([a, b, unplaced], 3, 2);

      expect(placement.onCells, {_c(0, 0): a, _c(2, 1): b});
      expect(placement.loose, [unplaced]);
    });

    test('collision : le premier pad garde la cellule, l\'autre va en '
        'réserve', () {
      final first = _pad(1, cell: _c(1, 1));
      final second = _pad(2, cell: _c(1, 1));

      final placement = placePadsOnCells([first, second], 3, 3);

      expect(placement.onCells, {_c(1, 1): first});
      expect(placement.loose, [second]);
    });

    test('un pad hors de la taille courante va en réserve', () {
      final far = _pad(1, cell: _c(5, 0));

      final placement = placePadsOnCells([far], 3, 3);

      expect(placement.onCells, isEmpty);
      expect(placement.loose, [far]);
    });
  });

  group('planFreeDrop', () {
    Map<int, FreeCell?> plan(
      PadItem dragged,
      FreeCell? target,
      List<PadItem> pads, {
      int cols = 4,
      int rows = 4,
    }) => planFreeDrop(
      dragged: dragged,
      target: target,
      placement: placePadsOnCells(pads, cols, rows),
    );

    test('cellule vide : le pad s\'y place', () {
      final placed = _pad(1, cell: _c(0, 0));
      final loose = _pad(2);

      expect(plan(loose, _c(3, 3), [placed, loose]), {2: _c(3, 3)});
      expect(plan(placed, _c(3, 3), [placed, loose]), {1: _c(3, 3)});
    });

    test('cellule occupée : les deux pads échangent leurs cellules', () {
      final a = _pad(1, cell: _c(0, 0));
      final b = _pad(2, cell: _c(1, 0));

      expect(plan(a, _c(1, 0), [a, b]), {1: _c(1, 0), 2: _c(0, 0)});
    });

    test('cellule occupée, pad déposé venu de la réserve : le pad délogé y '
        'retourne', () {
      final holder = _pad(1, cell: _c(1, 1));
      final loose = _pad(2);

      expect(plan(loose, _c(1, 1), [holder, loose]), {2: _c(1, 1), 1: null});
    });

    test('pad déposé en collision (non posé de fait) : le pad délogé retourne '
        'à la réserve, jamais sur la cellule contestée', () {
      final holder = _pad(1, cell: _c(1, 1));
      final collided = _pad(2, cell: _c(1, 1));
      final target = _pad(3, cell: _c(2, 2));

      expect(plan(collided, _c(2, 2), [holder, collided, target]), {
        2: _c(2, 2),
        3: null,
      });
    });

    test('déposé sur sa propre cellule : rien à faire', () {
      final a = _pad(1, cell: _c(0, 0));

      expect(plan(a, _c(0, 0), [a]), isEmpty);
    });

    test('lâché hors d\'une cellule : retour à la réserve, sinon rien à '
        'faire', () {
      final placed = _pad(1, cell: _c(0, 0));
      final loose = _pad(2);

      expect(plan(placed, null, [placed, loose]), {1: null});
      expect(plan(loose, null, [placed, loose]), isEmpty);
    });
  });
}

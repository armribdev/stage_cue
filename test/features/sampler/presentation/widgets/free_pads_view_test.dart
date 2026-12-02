import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stage_cue/features/sampler/domain/entities/board_view.dart';
import 'package:stage_cue/features/sampler/domain/entities/free_grid.dart';
import 'package:stage_cue/features/sampler/domain/entities/pad.dart';
import 'package:stage_cue/features/sampler/presentation/providers/sampler_provider.dart';
import 'package:stage_cue/features/sampler/presentation/widgets/free_pads_view.dart';

PadItem _pad(int id, String name, {FreeCell? cell}) => PadItem(
  pad: Pad(
    id: id,
    boardId: 1,
    name: name,
    sortOrder: id,
    createdAt: DateTime(2026, 1, 1),
    freeCol: cell?.col,
    freeRow: cell?.row,
  ),
);

void main() {
  test('BoardView.free : clé stable, ordre canonique, jamais dans les vues '
      "d'avant la v55", () {
    expect(BoardView.fromStorageKey('free'), BoardView.free);
    expect(BoardView.decodeSet('free,grid'), [BoardView.grid, BoardView.free]);
    expect(BoardView.encodeSet([BoardView.free, BoardView.grid]), 'grid,free');
    expect(BoardView.legacyViews, isNot(contains(BoardView.free)));
  });

  group('FreePadsView', () {
    Widget host({
      required List<PadItem> pads,
      required void Function(PadItem) onTap,
      Future<void> Function(Map<int, FreeCell?>)? onPlace,
      Future<void> Function(int, int)? onResize,
      void Function(FreeCell)? onCreate,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 1000,
            height: 700,
            child: FreePadsView(
              pads: pads,
              cols: 3,
              rows: 2,
              onTap: onTap,
              onPlace: onPlace,
              onResize: onResize,
              onCreate: onCreate,
            ),
          ),
        ),
      );
    }

    const emptyCell = 'Poser un pad ici';

    testWidgets('montre les pads posés, pas les autres, et un clic déclenche', (
      tester,
    ) async {
      final placed = _pad(1, 'Tonnerre', cell: (col: 0, row: 0));
      PadItem? tapped;

      await tester.pumpWidget(
        host(
          pads: [placed, _pad(2, 'Réserve')],
          onTap: (item) => tapped = item,
          onPlace: (_) async {},
        ),
      );

      expect(find.text('Tonnerre'), findsOneWidget);
      expect(find.text('Réserve'), findsNothing);
      // 3 × 2 cellules, une occupée.
      expect(find.byTooltip(emptyCell), findsNWidgets(5));

      await tester.tap(find.text('Tonnerre'));
      expect(tapped, placed);
    });

    testWidgets("glisser un pad sur une cellule vide l'y pose", (tester) async {
      final placed = _pad(1, 'Tonnerre', cell: (col: 0, row: 0));
      Map<int, FreeCell?>? changes;

      await tester.pumpWidget(
        host(pads: [placed], onTap: (_) {}, onPlace: (c) async => changes = c),
      );

      // La dernière cellule vide, dans l'ordre rangée par rangée : (2, 1).
      final target = tester.getCenter(find.byTooltip(emptyCell).last);
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Tonnerre')),
      );
      await gesture.moveBy(const Offset(40, 0));
      await tester.pump();
      await gesture.moveTo(target);
      await tester.pump();
      await gesture.up();
      await tester.pump();

      expect(changes, {1: (col: 2, row: 1)});
    });

    testWidgets("lâcher un pad hors d'une cellule le renvoie à la réserve", (
      tester,
    ) async {
      final placed = _pad(1, 'Tonnerre', cell: (col: 0, row: 0));
      Map<int, FreeCell?>? changes;

      await tester.pumpWidget(
        host(pads: [placed], onTap: (_) {}, onPlace: (c) async => changes = c),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Tonnerre')),
      );
      await gesture.moveBy(const Offset(40, 0));
      await tester.pump();
      // Bas de l'écran de test (800×600), sous la grille : aucune cellule.
      await gesture.moveTo(const Offset(400, 570));
      await tester.pump();
      expect(find.textContaining('Lâchez hors'), findsOneWidget);
      await gesture.up();
      await tester.pump();

      expect(changes, {1: null});
    });

    testWidgets('le menu d\'une cellule vide propose les pads de la réserve '
        'et « Nouveau pad… »', (tester) async {
      FreeCell? created;
      Map<int, FreeCell?>? changes;

      await tester.pumpWidget(
        host(
          pads: [
            _pad(1, 'Tonnerre', cell: (col: 0, row: 0)),
            _pad(2, 'Pluie'),
          ],
          onTap: (_) {},
          onPlace: (c) async => changes = c,
          onCreate: (cell) => created = cell,
        ),
      );

      // Première cellule vide, rangée par rangée : (1, 0).
      await tester.tap(find.byTooltip(emptyCell).first);
      await tester.pumpAndSettle();
      expect(find.text('Pluie'), findsOneWidget);
      expect(find.text('Nouveau pad…'), findsOneWidget);

      await tester.tap(find.text('Pluie'));
      await tester.pumpAndSettle();
      expect(changes, {2: (col: 1, row: 0)});

      await tester.tap(find.byTooltip(emptyCell).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nouveau pad…'));
      await tester.pumpAndSettle();
      expect(created, (col: 1, row: 0));
    });

    testWidgets('les pas de taille appellent onResize avec la nouvelle '
        'taille', (tester) async {
      final sizes = <(int, int)>[];

      await tester.pumpWidget(
        host(
          pads: const [],
          onTap: (_) {},
          onPlace: (_) async {},
          onResize: (cols, rows) async => sizes.add((cols, rows)),
        ),
      );

      await tester.tap(find.byTooltip('Colonnes +1'));
      await tester.tap(find.byTooltip('Rangées −1'));

      expect(sizes, [(4, 2), (3, 1)]);
    });

    testWidgets('verrouillée (Mode Spectacle) : ni cellule à poser ni taille', (
      tester,
    ) async {
      PadItem? tapped;
      final placed = _pad(1, 'Tonnerre', cell: (col: 0, row: 0));

      await tester.pumpWidget(
        host(pads: [placed], onTap: (item) => tapped = item),
      );

      expect(find.byTooltip(emptyCell), findsNothing);
      expect(find.byTooltip('Colonnes +1'), findsNothing);
      await tester.tap(find.text('Tonnerre'));
      expect(tapped, placed);
    });
  });
}

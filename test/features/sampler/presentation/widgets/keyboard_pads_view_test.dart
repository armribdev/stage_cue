import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stage_cue/features/sampler/domain/entities/board_view.dart';
import 'package:stage_cue/features/sampler/domain/entities/pad.dart';
import 'package:stage_cue/features/sampler/presentation/models/keyboard_layout.dart';
import 'package:stage_cue/features/sampler/presentation/providers/sampler_provider.dart';
import 'package:stage_cue/features/sampler/presentation/widgets/hover_tint.dart';
import 'package:stage_cue/features/sampler/presentation/widgets/keyboard_pads_view.dart';
import 'package:stage_cue/features/sampler/presentation/widgets/pad_button.dart';
import 'package:stage_cue/features/sampler/presentation/widgets/pad_placement_parts.dart';

PadItem _pad(int id, String name) => PadItem(
  pad: Pad(
    id: id,
    boardId: 1,
    name: name,
    sortOrder: id,
    createdAt: DateTime(2026, 1, 1),
    sounds: const [],
  ),
);

int _key(String char) => char.runes.first;

/// Carte factice du panneau : remplit sa cellule, pour mesurer sa position.
class _CardProbe extends StatelessWidget {
  final String label;

  const _CardProbe(this.label);

  @override
  Widget build(BuildContext context) => Center(child: Text(label));
}

void main() {
  group('assignPadsToKeys', () {
    test('pose chaque pad sur sa touche, le reste dans loose', () {
      final a = _pad(1, 'A');
      final b = _pad(2, 'B');
      final none = _pad(3, 'Sans touche');
      final arrow = _pad(4, 'Flèche');
      final keys = {
        1: _key('a'),
        2: _key('é'),
        4: LogicalKeyboardKey.arrowUp.keyId,
      };

      final result = assignPadsToKeys([a, b, none, arrow], (id) => keys[id]);

      expect(result.onKeys, {_key('a'): a, _key('é'): b});
      // Une touche non dessinée (flèche) n'est pas perdue : elle est listée.
      expect(result.loose, [none, arrow]);
    });

    test('collision : le premier pad garde la touche, comme le raccourci', () {
      final first = _pad(1, 'Premier');
      final second = _pad(2, 'Second');

      final result = assignPadsToKeys([first, second], (_) => _key('z'));

      expect(result.onKeys, {_key('z'): first});
      expect(result.loose, [second]);
    });

    test('aucune touche n\'apparaît deux fois dans la disposition', () {
      final ids = [
        for (final row in kAzertyRows)
          for (final key in row.keys) key.keyId,
      ];
      expect(ids.toSet().length, ids.length);
    });
  });

  group('planPadDrop', () {
    final a = _pad(1, 'A');
    final b = _pad(2, 'B');
    final loose = _pad(3, 'Libre');

    Map<int, int?> plan(
      PadItem dragged,
      int? target,
      Map<int, int> hotkeys,
      List<PadItem> pads,
    ) {
      int? hotkeyFor(int id) => hotkeys[id];
      return planPadDrop(
        dragged: dragged,
        targetKeyId: target,
        assignment: assignPadsToKeys(pads, hotkeyFor),
        hotkeyForPad: hotkeyFor,
      );
    }

    test("touche vide : le pad s'y place", () {
      expect(plan(loose, _key('e'), {1: _key('a')}, [a, loose]), {
        3: _key('e'),
      });
    });

    test('touche occupée : les deux pads échangent leurs touches', () {
      final hotkeys = {1: _key('a'), 2: _key('z')};
      expect(plan(a, _key('z'), hotkeys, [a, b]), {1: _key('z'), 2: _key('a')});
    });

    test(
      'touche occupée, pad déposé sans touche dessinée : le pad délogé la perd',
      () {
        expect(plan(loose, _key('a'), {1: _key('a')}, [a, loose]), {
          3: _key('a'),
          1: null,
        });
      },
    );

    test("lâché hors d'une touche : retire la touche, sinon rien à faire", () {
      expect(plan(a, null, {1: _key('a')}, [a]), {1: null});
      expect(plan(loose, null, {}, [loose]), isEmpty);
    });

    test('déposer un pad sur sa propre touche ne change rien', () {
      expect(plan(a, _key('a'), {1: _key('a')}, [a]), isEmpty);
    });
  });

  group('BoardView', () {
    test('une valeur absente ou inconnue retombe sur la grille', () {
      expect(BoardView.fromStorageKey(null), BoardView.grid);
      expect(BoardView.fromStorageKey('hologramme'), BoardView.grid);
      expect(BoardView.fromStorageKey('keyboard'), BoardView.keyboard);
    });

    test("un ensemble stocké se lit dans l'ordre canonique, sans doublon", () {
      expect(BoardView.decodeSet('keyboard,grid,keyboard'), [
        BoardView.grid,
        BoardView.keyboard,
      ]);
      expect(BoardView.decodeSet(' keyboard '), [BoardView.keyboard]);
    });

    test('un ensemble vide, absent ou inconnu retombe sur la grille', () {
      expect(BoardView.decodeSet(null), [BoardView.grid]);
      expect(BoardView.decodeSet(''), [BoardView.grid]);
      expect(BoardView.decodeSet('hologramme'), [BoardView.grid]);
    });

    test('une clé inconnue est ignorée sans perdre les autres', () {
      // Une version plus récente peut écrire une vue que celle-ci ne connaît pas.
      expect(BoardView.decodeSet('hologramme,keyboard'), [BoardView.keyboard]);
    });

    test("encodeSet écrit l'ordre canonique, quel que soit l'ordre reçu", () {
      expect(
        BoardView.encodeSet([BoardView.keyboard, BoardView.grid]),
        'grid,keyboard',
      );
      expect(BoardView.encodeSet([BoardView.keyboard]), 'keyboard');
    });
  });

  group('KeyboardPadsView', () {
    Widget host({
      required List<PadItem> pads,
      required Map<int, int> hotkeys,
      required void Function(PadItem) onTap,
      void Function(PadItem)? onEdit,
      Future<void> Function(Map<int, int?>)? onAssign,
      VoidCallback? Function(PadItem)? cueActionFor,
      double width = 1200,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: width,
            height: 700,
            child: KeyboardPadsView(
              pads: pads,
              hotkeyForPad: (id) => hotkeys[id],
              onTap: onTap,
              onAssign: onAssign,
              onEdit: onEdit,
              cueActionFor: cueActionFor,
            ),
          ),
        ),
      );
    }

    testWidgets("une touche porte l'écoute au casque et les réglages, sans "
        'déclencher le pad', (tester) async {
      PadItem? tapped;
      PadItem? edited;
      var cued = 0;
      // Fenêtre assez large pour des touches de 72 px (la surface de test fait
      // 800 px par défaut).
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          pads: [_pad(1, 'Tonnerre')],
          hotkeys: {1: _key('a')},
          onTap: (item) => tapped = item,
          onEdit: (item) => edited = item,
          cueActionFor: (_) =>
              () => cued++,
        ),
      );

      final icons = find.descendant(
        of: find.byType(PadActionIcons),
        matching: find.byType(HoverTint),
      );
      // Deux icônes, dans l'ordre de la carte de la grille : écoute, réglages.
      expect(icons, findsNWidgets(2));
      await tester.tap(icons.at(0));
      await tester.tap(icons.at(1));
      await tester.pump();

      expect(cued, 1);
      expect(edited?.pad.id, 1);
      expect(tapped, isNull);
    });

    testWidgets('une touche trop petite ne garde que le nom du pad', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          pads: [_pad(1, 'Tonnerre')],
          hotkeys: {1: _key('a')},
          onTap: (_) {},
          onEdit: (_) {},
          cueActionFor: (_) => () {},
          width: 500,
        ),
      );

      expect(find.byType(PadActionIcons), findsNothing);
      expect(find.text('Tonnerre'), findsOneWidget);
    });

    testWidgets('affiche le pad sur sa touche et déclenche au clic', (
      tester,
    ) async {
      final pad = _pad(1, 'Tonnerre');
      PadItem? tapped;

      await tester.pumpWidget(
        host(
          pads: [pad],
          hotkeys: {1: _key('a')},
          onTap: (item) => tapped = item,
        ),
      );

      expect(find.text('Tonnerre'), findsOneWidget);

      await tester.tap(find.text('Tonnerre'));
      expect(tapped, pad);
    });

    testWidgets("un pad sans touche n'est pas affiché dans la vue", (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          pads: [_pad(1, 'Sur touche'), _pad(2, 'Orphelin')],
          hotkeys: {1: _key('q')},
          onTap: (_) {},
        ),
      );

      expect(find.text('Sur touche'), findsOneWidget);
      expect(find.text('Orphelin'), findsNothing);
    });

    testWidgets("lâcher un pad hors d'une touche lui retire sa touche", (
      tester,
    ) async {
      final pad = _pad(1, 'Tonnerre');
      Map<int, int?>? changes;

      await tester.pumpWidget(
        host(
          pads: [pad],
          hotkeys: {1: _key('a')},
          onTap: (_) {},
          onAssign: (c) async => changes = c,
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Tonnerre')),
      );
      await gesture.moveBy(const Offset(0, 40));
      await tester.pump();
      // Bas de l'écran de test (800×600), sous le clavier : aucune touche.
      await gesture.moveTo(const Offset(400, 560));
      await tester.pump();
      expect(find.textContaining('Lâchez hors'), findsOneWidget);
      await gesture.up();
      await tester.pump();

      expect(changes, {1: null});
    });

    testWidgets('appui long ouvre les réglages, sauf édition verrouillée', (
      tester,
    ) async {
      final pad = _pad(1, 'Tonnerre');
      PadItem? edited;

      await tester.pumpWidget(
        host(
          pads: [pad],
          hotkeys: {1: _key('a')},
          onTap: (_) {},
          onEdit: (item) => edited = item,
        ),
      );
      await tester.longPress(find.text('Tonnerre'));
      expect(edited, pad);

      edited = null;
      await tester.pumpWidget(
        host(pads: [pad], hotkeys: {1: _key('a')}, onTap: (_) {}),
      );
      await tester.longPress(find.text('Tonnerre'));
      expect(edited, isNull);
    });

    testWidgets("glisser un pad sur une touche vide l'y assigne", (
      tester,
    ) async {
      final pad = _pad(1, 'Tonnerre');
      Map<int, int?>? changes;

      await tester.pumpWidget(
        host(
          pads: [pad],
          // Sur « Q » : la touche « A » est vide.
          hotkeys: {1: _key('q')},
          onTap: (_) {},
          onAssign: (c) async => changes = c,
        ),
      );

      final target = tester.getCenter(find.text('A'));
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Tonnerre')),
      );
      await gesture.moveBy(const Offset(0, -40));
      await tester.pump();
      await gesture.moveTo(target);
      await tester.pump();
      await gesture.up();
      await tester.pump();

      expect(changes, {1: _key('a')});
    });

    testWidgets('cliquer une touche vide propose les pads sans touche', (
      tester,
    ) async {
      final onKey = _pad(1, 'Sur touche');
      final loose = _pad(2, 'Orphelin');
      Map<int, int?>? changes;

      await tester.pumpWidget(
        host(
          pads: [onKey, loose],
          hotkeys: {1: _key('q')},
          onTap: (_) {},
          onAssign: (c) async => changes = c,
        ),
      );

      await tester.tap(find.text('Z'));
      await tester.pumpAndSettle();
      expect(find.text('ASSIGNER À Z'), findsOneWidget);
      // Le pad déjà sur une touche n'est pas proposé dans le menu.
      expect(find.text('Sur touche'), findsOneWidget);

      await tester.tap(find.text('Orphelin').last);
      await tester.pumpAndSettle();
      expect(changes, {2: _key('z')});
    });

    group('panneau de pads', () {
      Widget hostWithTray({
        required List<PadItem> pads,
        required Map<int, int> hotkeys,
        Future<void> Function(Map<int, int?>)? onAssign,
      }) {
        return MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 1200,
              height: 700,
              child: KeyboardPadsView(
                pads: pads,
                hotkeyForPad: (id) => hotkeys[id],
                onTap: (_) {},
                onAssign: onAssign,
                trayCardBuilder: (context, item) =>
                    _CardProbe('carte ${item.displayName}'),
              ),
            ),
          ),
        );
      }

      testWidgets("ne liste que les pads sans touche, empilés dans l'ordre", (
        tester,
      ) async {
        await tester.pumpWidget(
          hostWithTray(
            pads: [_pad(1, 'Placé'), _pad(2, 'Libre B'), _pad(3, 'Libre A')],
            hotkeys: {1: _key('q')},
            onAssign: (_) async {},
          ),
        );

        expect(find.text('carte Placé'), findsNothing);
        final b = tester.getTopLeft(find.text('carte Libre B'));
        final a = tester.getTopLeft(find.text('carte Libre A'));
        // Même colonne, dans l'ordre du board (B avant A), à droite de la vue.
        expect(a.dx, b.dx);
        expect(a.dy, greaterThan(b.dy));
        expect(b.dx, greaterThan(600));
      });

      testWidgets('glisser une carte du panneau sur une touche vide', (
        tester,
      ) async {
        Map<int, int?>? changes;
        await tester.pumpWidget(
          hostWithTray(
            pads: [_pad(1, 'Libre')],
            hotkeys: const {},
            onAssign: (c) async => changes = c,
          ),
        );

        final gesture = await tester.startGesture(
          tester.getCenter(find.text('carte Libre')),
        );
        await gesture.moveBy(const Offset(0, -40));
        await tester.pump();
        await gesture.moveTo(tester.getCenter(find.text('A')));
        await tester.pump();
        await gesture.up();
        await tester.pump();

        expect(changes, {1: _key('a')});
      });

      testWidgets(
        'le pad glissé garde sa carte, puis prend la forme de la touche '
        'survolée',
        (tester) async {
          await tester.pumpWidget(
            hostWithTray(
              pads: [_pad(1, 'Libre')],
              hotkeys: const {},
              onAssign: (_) async {},
            ),
          );

          final gesture = await tester.startGesture(
            tester.getCenter(find.text('carte Libre')),
          );
          await gesture.moveBy(const Offset(0, -40));
          await tester.pump();
          // La carte de la colonne + celle que suit le pointeur.
          expect(find.text('carte Libre'), findsNWidgets(2));
          final cardSize = tester.getSize(find.byType(_CardProbe).last);

          await gesture.moveTo(tester.getCenter(find.text('A')));
          await tester.pump();
          // Le pad suivi a pris l'allure d'une touche : son cadre a la taille
          // de la touche voisine, et affiche le nom du pad.
          expect(find.text('carte Libre'), findsOneWidget);
          final tile = find.ancestor(
            of: find.text('Libre'),
            matching: find.byType(PadTileFrame),
          );
          expect(tile, findsOneWidget);
          final keyZone = find.ancestor(
            of: find.text('A'),
            matching: find.byType(PadDropZone),
          );
          expect(tester.getSize(tile), tester.getSize(keyZone));
          expect(tester.getSize(tile).width, lessThan(cardSize.width));

          // Hors de toute touche, il redevient une carte.
          await gesture.moveTo(const Offset(1100, 600));
          await tester.pump();
          expect(find.text('carte Libre'), findsNWidgets(2));
          await gesture.up();
        },
      );

      testWidgets('absent quand l’assignation est verrouillée', (tester) async {
        await tester.pumpWidget(
          hostWithTray(pads: [_pad(1, 'Libre')], hotkeys: const {}),
        );

        expect(find.text('carte Libre'), findsNothing);
      });
    });

    testWidgets('assignation verrouillée : clic sur touche vide sans effet', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(pads: [_pad(1, 'Orphelin')], hotkeys: const {}, onTap: (_) {}),
      );

      await tester.tap(find.text('Z'));
      await tester.pumpAndSettle();
      expect(find.text('ASSIGNER À Z'), findsNothing);
    });

    testWidgets('le clavier est centré verticalement dans la vue', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          pads: [_pad(1, 'Tonnerre')],
          hotkeys: {1: _key('a')},
          onTap: (_) {},
        ),
      );

      // Cellules de la 1re rangée (« & ») et de la barre d'espace (« ␣ »).
      Rect cell(String label) => tester.getRect(
        find
            .ancestor(of: find.text(label), matching: find.byType(SizedBox))
            .first,
      );
      final view = tester.getRect(find.byType(KeyboardPadsView));
      final topMargin = cell('&').top - view.top;
      final bottomMargin = view.bottom - cell('␣').bottom;

      expect(topMargin, greaterThan(40));
      expect(topMargin, closeTo(bottomMargin, 1));
    });
  });
}

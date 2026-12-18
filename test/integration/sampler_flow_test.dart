import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:stage_cue/core/app/app_services.dart';
import 'package:stage_cue/core/database/database.dart' as db;
import 'package:stage_cue/core/database/sounds.dart' show SoundType;
// `PadPlayMode` existe en DEUX exemplaires distincts : celui de la base
// (`core/database/sounds.dart`) et celui du domaine
// (`features/sampler/domain/entities/pad.dart`). Une ligne Drift porte le
// premier, l'API des repositories parle le second — les comparer sans préfixe
// donne un échec illisible où les deux valeurs s'affichent à l'identique.
import 'package:stage_cue/core/database/sounds.dart' as dbe show PadPlayMode;
import 'package:stage_cue/core/settings/app_preferences.dart'
    show ConnectivityMode;
import 'package:stage_cue/core/theme/app_icons.dart';
import 'package:stage_cue/core/theme/app_theme.dart';
import 'package:stage_cue/features/sampler/domain/entities/board_view.dart';
import 'package:stage_cue/features/sampler/domain/entities/pad.dart'
    show Pad, PadPlayMode;
import 'package:stage_cue/features/sampler/presentation/widgets/free_pads_view.dart'
    show FreePadsView;
import 'package:stage_cue/features/sampler/presentation/widgets/keyboard_pads_view.dart'
    show KeyboardPadsView;
import 'package:stage_cue/features/sampler/presentation/screens/sampler_screen.dart';
import '../support/find_stroke_icon.dart';
import 'package:stage_cue/features/sampler/presentation/widgets/pad_item.dart'
    show PadCard;
import 'package:stage_cue/features/sampler/presentation/widgets/sampler_screen_chrome.dart'
    show BoardSceneSelector;
import 'package:stage_cue/features/sampler/presentation/widgets/threshold_draggable.dart'
    show kPadDragSlop;

/// Tests d'intégration UI : montent le VRAI `SamplerScreen` sur la vraie stack
/// (base Drift en mémoire, repositories et `SamplerNotifier` réels) et vérifient
/// des scénarios bout-en-bout. Les tests unitaires et de widget existants
/// remplacent justement ces couches par des mocks — ce fichier couvre ce que
/// cette substitution laisse échapper : leur câblage.
///
/// Trois contraintes d'environnement, à connaître avant d'ajouter un scénario :
///
/// 1. **Aucun son n'est joué.** flutter_soloud est un moteur natif, absent de la
///    VM de test : tout préchargement échoue et marque le chemin illisible
///    (`markPathUnloadable`). Un scénario « je tape le pad, j'entends le son »
///    est hors de portée ici et reste un test manuel sur machine.
/// 2. **Le mode est forcé sur [ConnectivityMode.offline]** (sans réseau, rien
///    n'est tiré de Drive). Le Mode Spectacle masque les pads dont aucun son
///    n'est disponible localement — or le point 1 rend *tous* les sons
///    indisponibles sous test. Un scénario qui entre en Mode Spectacle verrait
///    donc toujours une grille vide, et une assertion « le pad est masqué »
///    passerait pour la mauvaise raison.
/// 3. **`pumpAndSettle` est proscrit** : l'écran porte des animations
///    perpétuelles (régie musique) qui ne se stabilisent jamais. On pompe un
///    nombre borné de frames, en alternant avec [WidgetTester.runAsync] — sans
///    quoi les I/O disque réelles (sonde de disponibilité des pads) ne se
///    termineraient jamais sous l'horloge simulée de `testWidgets`.
void main() {
  late db.AppDatabase database;
  late AppServices services;
  late Directory fixturesDir;

  setUp(() {
    database = db.AppDatabase.forTesting(NativeDatabase.memory());
    services = AppServices.forTesting(database);
    services.appPreferences.debugSetConnectivityMode(ConnectivityMode.offline);
    fixturesDir = Directory.systemTemp.createTempSync('stage_cue_it_');
  });

  tearDown(() async {
    await database.close();
    if (fixturesDir.existsSync()) {
      fixturesDir.deleteSync(recursive: true);
    }
  });

  /// Laisse les I/O disque réelles se terminer, puis rend une frame.
  ///
  /// `testWidgets` exécute le corps du test sous une horloge simulée où les
  /// futures adossées à l'event loop de l'OS ne se complètent pas ; `runAsync`
  /// rebascule le temps de ces attentes sur l'event loop réel.
  /// [rounds] est empirique : le chargement d'un plateau enchaîne plusieurs
  /// allers-retours base ↔ disque (boards, pads, puis sonde de disponibilité par
  /// son), et chacun ne progresse que d'un cran par cycle. Trop peu de cycles et
  /// la grille est encore vide au moment des assertions.
  Future<void> flushIo(WidgetTester tester, {int rounds = 20}) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Monte l'écran sur une fenêtre large (layout desktop, sidebar visible).
  ///
  /// Chaque appel force un `State` neuf via une clé unique. Sans elle, Flutter
  /// réutilise l'état existant et `initState` — donc `loadBoards` — ne rejoue
  /// pas : un second appel n'observerait jamais les données écrites entre-temps.
  /// Avec la clé, remonter l'écran relit réellement la base, ce qui est
  /// exactement le scénario « je relance l'app » que l'on veut couvrir.
  Future<void> pumpSampler(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: SamplerScreen(key: UniqueKey(), services: services),
      ),
    );
    await flushIo(tester);
  }

  /// Fichier audio factice mais *plausible* : en-tête RIFF/WAVE et taille
  /// au-dessus de `kMinimumValidAudioFileBytes`. Aucun décodage réel n'a lieu.
  File writeFakeWav(String name) {
    final file = File(p.join(fixturesDir.path, '$name.wav'));
    final bytes = BytesBuilder()
      ..add('RIFF'.codeUnits)
      ..add(Uint8List(4))
      ..add('WAVEfmt '.codeUnits)
      ..add(Uint8List(1024));
    file.writeAsBytesSync(bytes.takeBytes());
    return file;
  }

  Future<int> insertSound(String title) {
    return database
        .into(database.sounds)
        .insert(
          db.SoundsCompanion.insert(
            title: title,
            displayName: title,
            filePath: writeFakeWav(title).path,
            type: const Value(SoundType.soundEffect),
          ),
        );
  }

  /// Noms des pads en base, dans leur ordre d'affichage (`sortOrder`).
  Future<List<String?>> padNamesInOrder() async {
    final pads = await database.select(database.pads).get()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return pads.map((pad) => pad.name).toList();
  }

  /// Identifiant du plateau créé d'office au premier lancement.
  Future<int> firstBoardId() async {
    final boards = await database.select(database.soundBoards).get();
    return boards.first.id;
  }

  Future<void> addPad(
    int boardId, {
    required String name,
    required String soundTitle,
    int sortOrder = 0,
    int? colorValue,
    PadPlayMode playMode = PadPlayMode.random,
  }) async {
    await services.soundRepository.createPadWithSettings(
      boardId: boardId,
      soundIds: [await insertSound(soundTitle)],
      name: name,
      colorValue: colorValue,
      playMode: playMode,
      sortOrder: sortOrder,
    );
  }

  /// Pad portant [padName]. Pas de `find.text` : le titre d'un pad est coupé
  /// en deux `Text` (1re ligne à côté des icônes, suite pleine largeur).
  Finder padNamed(String padName) => find.byWidgetPredicate(
    (widget) => widget is PadCard && widget.padItem.displayName == padName,
  );

  /// Croix de suppression du pad portant [padName].
  Finder removeCrossOf(String padName) => find.descendant(
    of: padNamed(padName),
    matching: findStrokeIcon(AppIcons.padRemove),
  );

  /// Glisse le pad [from] sur la position du pad [to].
  ///
  /// Le drop n'est pas résolu par un `DragTarget` mais géométriquement, à
  /// partir de la position globale du pointeur — d'où le `moveTo` sur le centre
  /// de la cible plutôt qu'un simple `drag` par delta.
  Future<void> dragPadOnto(WidgetTester tester, String from, String to) async {
    final start = tester.getCenter(padNamed(from));
    final end = tester.getCenter(padNamed(to));

    final gesture = await tester.startGesture(start);
    // `ThresholdDraggable` n'accroche le geste qu'au-delà de [kPadDragSlop] ;
    // un premier mouvement franchit ce seuil et déclenche `onDragStarted`.
    await gesture.moveBy(const Offset(kPadDragSlop + 8, 0));
    await tester.pump();
    // `_editDragUiReady` est posé dans un post-frame : sans cette 2e frame, la
    // grille de drop n'est pas encore montée.
    await tester.pump();

    await gesture.moveTo(end);
    await tester.pump();
    await gesture.up();
    await flushIo(tester);
  }

  /// Bascule sur la scène [boardName].
  ///
  /// En layout desktop les plateaux ne sont pas listés à l'écran : ils vivent
  /// dans le menu porté par le titre de la scène courante. Il faut donc ouvrir
  /// ce menu avant de pouvoir choisir. On vise le chevron : le sélecteur lui-même
  /// est un `Align` pleine largeur dont le centre n'est pas cliquable.
  Future<void> selectBoard(WidgetTester tester, String boardName) async {
    await tester.tap(
      find.descendant(
        of: find.byType(BoardSceneSelector),
        matching: findStrokeIcon(AppIcons.chevronDown),
      ),
    );
    await flushIo(tester);
    // `.last` : le nom apparaît aussi dans le titre si c'est la scène courante.
    await tester.tap(find.text(boardName).last);
    await flushIo(tester);
  }

  /// Envoie `Ctrl` + [key] à l'écran focalisé.
  Future<void> pressCtrl(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(key);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await flushIo(tester);
    // Plusieurs actions (annulation, validation d'une recherche-éclair) mettent
    // le pad concerné en surbrillance via un timer différé de
    // `_padEmphasisDuration` (2,2 s). `flutter_test` refuse de terminer un test
    // sur un timer en vol : on laisse le temps simulé s'écouler au-delà.
    await tester.pump(const Duration(milliseconds: 2500));
  }

  Future<void> pressCtrlZ(WidgetTester tester) =>
      pressCtrl(tester, LogicalKeyboardKey.keyZ);

  group('Lancement', () {
    testDesktopWidgets(
      'base vide → une scène par défaut est créée, affichée et persistée',
      (tester) async {
        expect(await database.select(database.soundBoards).get(), isEmpty);

        await pumpSampler(tester);

        expect(find.text('Scène 1'), findsWidgets);
        final boards = await database.select(database.soundBoards).get();
        expect(boards, hasLength(1));
        expect(boards.first.name, 'Scène 1');
      },
    );

    testDesktopWidgets(
      'les pads du plateau sont relus depuis la base au montage',
      (tester) async {
        await pumpSampler(tester);
        final boardId = await firstBoardId();
        await addPad(boardId, name: 'Porte qui claque', soundTitle: 'porte');
        await addPad(
          boardId,
          name: 'Tonnerre',
          soundTitle: 'tonnerre',
          sortOrder: 1,
        );

        await pumpSampler(tester);

        expect(padNamed('Porte qui claque'), findsOneWidget);
        expect(padNamed('Tonnerre'), findsOneWidget);
      },
    );
  });

  group('Suppression et annulation', () {
    testDesktopWidgets(
      'retirer un pad le fait disparaître de l UI et de la base',
      (tester) async {
        await pumpSampler(tester);
        final boardId = await firstBoardId();
        await addPad(boardId, name: 'Porte qui claque', soundTitle: 'porte');
        await pumpSampler(tester);
        expect(padNamed('Porte qui claque'), findsOneWidget);

        await tester.tap(removeCrossOf('Porte qui claque'));
        await flushIo(tester);

        expect(padNamed('Porte qui claque'), findsNothing);
        expect(await database.select(database.pads).get(), isEmpty);
      },
    );

    testDesktopWidgets(
      'Ctrl+Z restaure le pad supprimé avec sa position et ses réglages',
      (tester) async {
        await pumpSampler(tester);
        final boardId = await firstBoardId();
        for (final (index, name) in ['Un', 'Deux', 'Trois'].indexed) {
          await addPad(
            boardId,
            name: name,
            soundTitle: 'son$index',
            sortOrder: index,
            colorValue: 0xFF00FF00,
            playMode: PadPlayMode.sequential,
          );
        }
        await pumpSampler(tester);

        // Le pad du milieu : la restauration a une vraie position à retrouver,
        // et pas simplement « à la fin ».
        await tester.tap(removeCrossOf('Deux'));
        await flushIo(tester);
        expect(padNamed('Deux'), findsNothing);

        await pressCtrlZ(tester);

        expect(padNamed('Deux'), findsOneWidget);

        // Les réglages du pad restauré sont relus en base, pas dans l'UI.
        final pads = await database.select(database.pads).get();
        final restored = pads.firstWhere((pad) => pad.name == 'Deux');
        expect(restored.sortOrder, 1, reason: 'position d origine');
        expect(restored.color, 0xFF00FF00);
        expect(restored.playMode, dbe.PadPlayMode.sequential);
      },
    );

    testDesktopWidgets('un second Ctrl+Z ne duplique pas le pad restauré', (
      tester,
    ) async {
      await pumpSampler(tester);
      final boardId = await firstBoardId();
      await addPad(boardId, name: 'Porte qui claque', soundTitle: 'porte');
      await pumpSampler(tester);

      await tester.tap(removeCrossOf('Porte qui claque'));
      await flushIo(tester);

      await pressCtrlZ(tester);
      await pressCtrlZ(tester);

      // Le snapshot est consommé par la première annulation : la seconde ne
      // doit rien recréer, sous peine de doublons à chaque frappe répétée.
      expect(padNamed('Porte qui claque'), findsOneWidget);
      final pads = await database.select(database.pads).get();
      expect(pads.where((pad) => pad.name == 'Porte qui claque'), hasLength(1));
    });
  });

  group('Réorganisation', () {
    testDesktopWidgets(
      'glisser un pad en fin de rangée persiste le nouvel ordre',
      (tester) async {
        await pumpSampler(tester);
        final boardId = await firstBoardId();
        for (final (index, name) in ['Un', 'Deux', 'Trois'].indexed) {
          await addPad(
            boardId,
            name: name,
            soundTitle: 'son$index',
            sortOrder: index,
          );
        }
        await pumpSampler(tester);
        expect(await padNamesInOrder(), ['Un', 'Deux', 'Trois']);

        await dragPadOnto(tester, 'Un', 'Trois');

        expect(await padNamesInOrder(), ['Deux', 'Trois', 'Un']);

        // L'ordre doit être persisté, pas seulement réarrangé à l'écran :
        // on remonte l'écran, ce qui le relit depuis la base.
        await pumpSampler(tester);
        expect(await padNamesInOrder(), ['Deux', 'Trois', 'Un']);
      },
    );
  });

  group('Recherche-éclair', () {
    testDesktopWidgets(
      'Ctrl+F puis Ctrl+Entrée pose le son trouvé sur le plateau',
      (tester) async {
        await pumpSampler(tester);
        // Son présent en bibliothèque mais absent du plateau.
        await insertSound('tonnerre');
        await pumpSampler(tester);
        expect(await database.select(database.pads).get(), isEmpty);

        await pressCtrl(tester, LogicalKeyboardKey.keyF);
        expect(
          find.byType(TextField),
          findsOneWidget,
          reason: 'Ctrl+F doit ouvrir la recherche-éclair',
        );

        await tester.enterText(find.byType(TextField), 'tonnerre');
        await flushIo(tester);

        // Le tap sur un résultat ne fait que pré-écouter ; c'est Ctrl+Entrée
        // qui valide et pose le son sur le plateau.
        await pressCtrl(tester, LogicalKeyboardKey.enter);

        final pads = await database.select(database.pads).get();
        expect(pads, hasLength(1));
        final padSounds = await database.select(database.padSounds).get();
        expect(padSounds, hasLength(1));
      },
    );

    testDesktopWidgets(
      'un multipad enregistré se trouve par son nom et se pose en copie, '
      'sans lien avec le modèle (décision 0051)',
      (tester) async {
        await pumpSampler(tester);
        final soundIds = [
          await insertSound('grincement A'),
          await insertSound('grincement B'),
          await insertSound('grincement C'),
        ];
        // Un son isolé qui ne doit pas masquer le modèle ni le polluer.
        await insertSound('tonnerre');
        final savedId = await services.soundRepository.saveMultipad(
          Pad(
            id: -1,
            boardId: -1,
            sortOrder: 0,
            createdAt: DateTime(2026),
            colorValue: 0xFF336699,
            playMode: PadPlayMode.sequential,
            sounds: [
              for (final id in soundIds.reversed)
                (await services.soundRepository.getSoundById(id))!,
            ],
          ),
          name: 'Porte qui grince',
        );
        await pumpSampler(tester);

        await pressCtrl(tester, LogicalKeyboardKey.keyF);
        await tester.enterText(find.byType(TextField), 'porte');
        await flushIo(tester);
        expect(
          find.text('Multipad · 3 sons'),
          findsOneWidget,
          reason: 'le modèle est proposé, nommé « porte » dans la recherche',
        );

        await pressCtrl(tester, LogicalKeyboardKey.enter);
        await flushIo(tester);

        final pads = await database.select(database.pads).get();
        expect(pads, hasLength(1));
        final pad = pads.single;
        expect(pad.name, 'Porte qui grince');
        expect(pad.color, 0xFF336699);
        expect(pad.playMode, dbe.PadPlayMode.sequential);
        final padSounds = await (database.select(
          database.padSounds,
        )..orderBy([(s) => OrderingTerm(expression: s.sortOrder)])).get();
        expect(
          padSounds.map((s) => s.soundId),
          soundIds.reversed.toList(),
          reason: 'sons et ordre du modèle',
        );

        // Copie : retirer un son du pad ne touche pas au modèle.
        await services.soundRepository.removeSoundFromPad(
          pad.id,
          soundIds.first,
        );
        final saved = (await services.soundRepository.getSavedMultipads())
            .singleWhere((m) => m.id == savedId);
        expect(saved.sounds, hasLength(3));
      },
    );
  });

  group('Plateaux multiples', () {
    testDesktopWidgets('changer de scène recharge les pads correspondants', (
      tester,
    ) async {
      await pumpSampler(tester);
      final boardA = await firstBoardId();
      final boardB = await services.soundRepository.createSoundBoard('Scène 2');
      await addPad(boardA, name: 'Pad de A', soundTitle: 'a');
      await addPad(boardB, name: 'Pad de B', soundTitle: 'b');

      await pumpSampler(tester);
      expect(padNamed('Pad de A'), findsOneWidget);
      expect(padNamed('Pad de B'), findsNothing);

      await selectBoard(tester, 'Scène 2');

      expect(padNamed('Pad de B'), findsOneWidget);
      expect(padNamed('Pad de A'), findsNothing);
    });
  });

  group("Vues d'une scène (décision 0054)", () {
    // Les vues se choisissent et s'ajoutent dans le menu du sélecteur de scène.
    Future<void> openSceneMenu(WidgetTester tester) async {
      await tester.tap(
        find.descendant(
          of: find.byType(BoardSceneSelector),
          matching: findStrokeIcon(AppIcons.chevronDown),
        ),
      );
      await flushIo(tester);
    }

    Finder addView(String label) => find.text('Ajouter la vue $label');

    setUp(() {
      // Choisir une vue écrit une préférence, donc passe par `path_provider`,
      // absent de la VM de test : on lui donne un dossier.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => fixturesDir.path,
          );
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            null,
          );
    });

    testDesktopWidgets(
      "une scène à vue unique ne propose que d'ajouter une vue : le menu lui "
      "ajoute le clavier, qui s'affiche",
      (tester) async {
        await pumpSampler(tester);
        expect(find.byType(KeyboardPadsView), findsNothing);

        await openSceneMenu(tester);
        // Une seule vue : rien à choisir, seulement l'ajout.
        expect(find.text('Grille'), findsNothing);
        await tester.tap(addView('clavier'));
        await flushIo(tester);

        final board =
            (await database.select(database.soundBoards).get()).single;
        expect(board.layouts, 'grid,keyboard');
        expect(find.byType(KeyboardPadsView), findsOneWidget);

        // Plus rien à ajouter : seul le choix entre les deux vues reste.
        await openSceneMenu(tester);
        expect(addView('clavier'), findsNothing);
        expect(find.text('Grille'), findsOneWidget);
        expect(find.text('Clavier'), findsOneWidget);
      },
    );

    testDesktopWidgets(
      "une scène « clavier seul » s'ouvre sur le clavier et propose la grille "
      "à l'ajout",
      (tester) async {
        await services.soundRepository.createSoundBoard(
          'Clavier seul',
          views: [BoardView.keyboard],
        );

        await pumpSampler(tester);

        expect(find.byType(KeyboardPadsView), findsOneWidget);

        await openSceneMenu(tester);
        expect(addView('grille'), findsOneWidget);
        expect(find.text('Clavier'), findsNothing);
      },
    );

    testDesktopWidgets(
      "une scène à deux vues les propose dans le menu, et on passe de l'une à "
      "l'autre",
      (tester) async {
        await services.soundRepository.createSoundBoard(
          'Les deux',
          views: BoardView.values,
        );

        await pumpSampler(tester);
        expect(find.byType(KeyboardPadsView), findsNothing);

        await openSceneMenu(tester);
        expect(addView('clavier'), findsNothing);
        await tester.tap(find.text('Clavier'));
        await flushIo(tester);
        expect(find.byType(KeyboardPadsView), findsOneWidget);

        await openSceneMenu(tester);
        await tester.tap(find.text('Grille'));
        await flushIo(tester);
        expect(find.byType(KeyboardPadsView), findsNothing);
      },
    );

    testDesktopWidgets(
      'créer une scène en choisissant « Clavier » ne lui donne que cette vue',
      (tester) async {
        await pumpSampler(tester);

        await tester.tap(
          find.descendant(
            of: find.byType(BoardSceneSelector),
            matching: findStrokeIcon(AppIcons.chevronDown),
          ),
        );
        await flushIo(tester);
        await tester.tap(find.text('Nouvelle scène').last);
        await flushIo(tester);
        await tester.tap(find.widgetWithText(ChoiceChip, 'Clavier'));
        await tester.pump();
        await tester.tap(find.text('Créer'));
        await flushIo(tester);

        final boards = await database.select(database.soundBoards).get()
          ..sort((a, b) => a.id.compareTo(b.id));
        expect(boards.map((b) => b.layouts), ['grid', 'keyboard']);
        expect(find.byType(KeyboardPadsView), findsOneWidget);
      },
    );

    testDesktopWidgets(
      "la touche d'un pad vit en base : elle survit à un remontage de l'écran",
      (tester) async {
        await pumpSampler(tester);
        final boardId = await firstBoardId();
        await services.soundRepository.addBoardView(
          boardId,
          BoardView.keyboard,
        );
        await addPad(boardId, name: 'Porte', soundTitle: 'porte');
        final padId = (await database.select(database.pads).getSingle()).id;

        await services.soundRepository.setPadHotkeys({
          padId: LogicalKeyboardKey.keyA.keyId,
        });

        await pumpSampler(tester);
        final pads = await services.soundRepository.getBoardPads(boardId);
        expect(pads.single.hotkey, LogicalKeyboardKey.keyA.keyId);
      },
    );

    testDesktopWidgets(
      'créer une scène en choisissant « Libre » ne lui donne que cette vue '
      "(décision 0055)",
      (tester) async {
        await pumpSampler(tester);

        await tester.tap(
          find.descendant(
            of: find.byType(BoardSceneSelector),
            matching: findStrokeIcon(AppIcons.chevronDown),
          ),
        );
        await flushIo(tester);
        await tester.tap(find.text('Nouvelle scène').last);
        await flushIo(tester);
        await tester.tap(find.widgetWithText(ChoiceChip, 'Libre'));
        await tester.pump();
        await tester.tap(find.text('Créer'));
        await flushIo(tester);

        final boards = await database.select(database.soundBoards).get()
          ..sort((a, b) => a.id.compareTo(b.id));
        expect(boards.map((b) => b.layouts), ['grid', 'free']);
        expect((boards.last.freeCols, boards.last.freeRows), (6, 4));
        expect(find.byType(FreePadsView), findsOneWidget);
      },
    );

    testDesktopWidgets(
      "poser un pad de la réserve sur une cellule vide l'écrit en base, et la "
      "cellule survit à un remontage de l'écran",
      (tester) async {
        final boardId = await services.soundRepository.createSoundBoard(
          'Libre seule',
          views: [BoardView.free],
        );
        await addPad(boardId, name: 'Porte', soundTitle: 'porte');

        await pumpSampler(tester);
        expect(find.byType(FreePadsView), findsOneWidget);
        final padBefore = await database.select(database.pads).getSingle();
        expect((padBefore.freeCol, padBefore.freeRow), (null, null));

        // Première cellule vide, rangée par rangée : (0, 0).
        await tester.tap(find.byTooltip('Poser un pad ici').first);
        await flushIo(tester);
        await tester.tap(
          find.descendant(
            of: find.byType(PopupMenuItem<int>),
            matching: find.text('Porte'),
          ),
        );
        await flushIo(tester);

        final pad = await database.select(database.pads).getSingle();
        expect((pad.freeCol, pad.freeRow), (0, 0));

        await pumpSampler(tester);
        final pads = await services.soundRepository.getBoardPads(boardId);
        expect(pads.single.freeCell, (col: 0, row: 0));
      },
    );
  });
}

/// `testWidgets` présentant la plateforme comme un poste desktop natif.
///
/// Les chemins desktop de `SamplerScreen` (raccourcis clavier, sidebar) sont
/// gardés par `isNativeDesktopPlatform()` ; sans override, `flutter_test` se
/// présente comme Android et ces branches resteraient mortes.
///
/// L'override est remis à zéro **dans le corps du test** et non dans un
/// `tearDown` : `flutter_test` vérifie qu'aucune variable de debug ne survit au
/// corps du test, contrôle qui s'exécute avant les `tearDown`.
void testDesktopWidgets(
  String description,
  Future<void> Function(WidgetTester tester) body,
) {
  testWidgets(description, (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    // Sous test, aucun son n'est chargeable (pas de moteur natif) : chaque pad
    // affiche donc en permanence son libellé d'indisponibilité, plus long que
    // ce que la tuile réserve — d'où un débordement de layout qui n'a rien à
    // voir avec le scénario joué. On ne masque QUE ce cas ; toute autre erreur
    // de rendu continue de faire échouer le test.
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exceptionAsString().contains('A RenderFlex overflowed')) {
        return;
      }
      previousOnError?.call(details);
    };
    try {
      await body(tester);
    } finally {
      FlutterError.onError = previousOnError;
      debugDefaultTargetPlatformOverride = null;
    }
  }, timeout: const Timeout(Duration(seconds: 90)));
}

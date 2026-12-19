import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stage_cue/features/sampler/domain/entities/sound.dart';
import 'package:stage_cue/core/theme/app_icons.dart';
import 'package:stage_cue/core/theme/app_theme.dart';
import 'package:stage_cue/core/utils/app_snackbar.dart';
import 'package:stage_cue/core/utils/app_toast_host.dart';
import 'package:stage_cue/features/sampler/domain/entities/pad.dart';
import 'package:stage_cue/features/sampler/presentation/screens/pad_details_screen.dart';
import 'package:stage_cue/features/sampler/presentation/widgets/color_swatch_picker.dart';

import '../../../../support/find_stroke_icon.dart';
import '../../../../support/voice_harness.dart';

/// Détails d'un pad : chaque réglage s'enregistre à la volée, et les actions de
/// multipad n'existent qu'à partir de deux sons.
void main() {
  setUpAll(() {
    registerFallbackValue(PadPlayMode.random);
    registerFallbackValue(voicePad(0, const []));
  });

  Future<VoiceBoard> pumpScreen(
    WidgetTester tester, {
    int soundCount = 2,
  }) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Le chargement du plateau passe par de vraies E/S (fichiers absents).
    final board = (await tester.runAsync(
      () => VoiceBoard.load([
        voicePad(1, [
          for (var i = 1; i <= soundCount; i++)
            voiceSound(i, SoundType.soundEffect),
        ]),
      ]),
    ))!;
    final repository = board.repository;
    when(repository.getTagCatalog).thenAnswer((_) async => []);
    when(() => repository.getTagsForSound(any())).thenAnswer((_) async => []);
    when(
      () => repository.updatePadSettings(
        padId: any(named: 'padId'),
        name: any(named: 'name'),
        updateName: any(named: 'updateName'),
        colorValue: any(named: 'colorValue'),
        updateColor: any(named: 'updateColor'),
        playMode: any(named: 'playMode'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => repository.removeSoundFromPad(any(), any()),
    ).thenAnswer((_) async {});

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        builder: (context, child) => AppToastHost(child: child!),
        home: PadDetailsScreen(padItem: board.pad(1), notifier: board.notifier),
      ),
    );
    await tester.pumpAndSettle();
    return board;
  }

  testWidgets('un seul son : ni mode de lecture, ni retrait, ni modèle', (
    tester,
  ) async {
    await pumpScreen(tester, soundCount: 1);

    expect(find.text('Son 1'), findsWidgets);
    expect(find.text('Mode de lecture'), findsNothing);
    expect(find.text('Enregistrer dans la bibliothèque'), findsNothing);
    expect(findStrokeIcon(AppIcons.close), findsNothing);
  });

  testWidgets('changer le mode de lecture l\'écrit sur le pad', (tester) async {
    final board = await pumpScreen(tester);

    await tester.tap(find.text('Séquentiel'));
    await tester.pumpAndSettle();

    expect(board.pad(1).pad.playMode, PadPlayMode.sequential);
    verify(
      () => board.repository.updatePadSettings(
        padId: 1,
        name: null,
        updateName: false,
        colorValue: null,
        updateColor: false,
        playMode: PadPlayMode.sequential,
      ),
    ).called(1);
  });

  testWidgets('le nom est enregistré après une pause, puis effaçable', (
    tester,
  ) async {
    final board = await pumpScreen(tester);
    VerificationResult verifyName(String? name) => verify(
      () => board.repository.updatePadSettings(
        padId: 1,
        name: name,
        updateName: true,
        colorValue: null,
        updateColor: false,
        playMode: null,
      ),
    );

    await tester.enterText(find.byType(TextField), '  Porte  ');
    await tester.pump(const Duration(milliseconds: 200));
    expect(board.pad(1).pad.name, isNull, reason: 'encore en attente');
    await tester.pump(const Duration(milliseconds: 300));
    expect(board.pad(1).pad.name, 'Porte');
    verifyName('Porte').called(1);

    // La croix du champ est la première : les suivantes retirent des sons.
    await tester.tap(findStrokeIcon(AppIcons.close).first);
    await tester.pumpAndSettle();
    expect(board.pad(1).pad.name, isNull);
    verifyName(null).called(1);
  });

  testWidgets('choisir une couleur puis revenir au défaut', (tester) async {
    final board = await pumpScreen(tester);
    final swatches = find.descendant(
      of: find.byType(ColorSwatchPicker),
      matching: find.byType(InkWell),
    );

    await tester.tap(swatches.at(1));
    await tester.pumpAndSettle();
    expect(board.pad(1).pad.colorValue, Colors.blue.toARGB32());

    await tester.tap(swatches.first);
    await tester.pumpAndSettle();
    expect(board.pad(1).pad.colorValue, isNull);
  });

  testWidgets('retirer un son le retire du pad et de l\'écran', (tester) async {
    final board = await pumpScreen(tester, soundCount: 3);

    await tester.tap(findStrokeIcon(AppIcons.close).first);
    await tester.pumpAndSettle();

    verify(() => board.repository.removeSoundFromPad(1, 1)).called(1);
    expect(board.pad(1).pad.sounds.map((s) => s.id), [2, 3]);
    expect(find.text('Son 1'), findsNothing);
  });

  testWidgets('enregistrer dans la bibliothèque demande un nom', (
    tester,
  ) async {
    final board = await pumpScreen(tester);
    when(
      () => board.repository.saveMultipad(any(), name: any(named: 'name')),
    ).thenAnswer((_) async => 1);

    await tester.tap(find.text('Enregistrer dans la bibliothèque'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, ' Portes ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    verify(
      () => board.repository.saveMultipad(any(), name: 'Portes'),
    ).called(1);
    expect(
      find.textContaining('« Portes » enregistré dans la bibliothèque'),
      findsOneWidget,
    );
    // Le minuteur du toast doit tomber avant la fin du test.
    AppSnackBar.controller.dismissCurrent();
  });

  testWidgets('un enregistrement en échec est affiché', (tester) async {
    final board = await pumpScreen(tester);
    when(
      () => board.repository.saveMultipad(any(), name: any(named: 'name')),
    ).thenThrow(StateError('disque plein'));

    await tester.tap(find.text('Enregistrer dans la bibliothèque'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Portes');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.textContaining('Enregistrement impossible'), findsOneWidget);
    AppSnackBar.controller.dismissCurrent();
  });
}

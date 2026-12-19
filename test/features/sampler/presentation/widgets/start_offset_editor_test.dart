import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;
import 'package:stage_cue/core/audio/cue_audio_service.dart';
import 'package:stage_cue/core/audio/preview_playback.dart';
import 'package:stage_cue/core/theme/app_theme.dart';
import 'package:stage_cue/core/utils/app_snackbar.dart';
import 'package:stage_cue/features/sampler/data/repositories/sound_repository.dart';
import 'package:stage_cue/features/sampler/domain/entities/sound.dart';
import 'package:stage_cue/features/sampler/domain/usecases/load_sounds_usecase.dart';
import 'package:stage_cue/features/sampler/presentation/providers/sampler_provider.dart';
import 'package:stage_cue/features/sampler/presentation/widgets/start_offset_editor.dart';

import '../../../../core/autotag/audio_stream_info_test.dart' show wavBytes;

// ignore: subtype_of_sealed_class
class _MockSoundRepository extends Mock implements SoundRepository {}

class _MockLoadSoundsUseCase extends Mock implements LoadSoundsUseCase {}

/// Lecteur d'aperçu sans moteur : note les départs et les gains.
class _FakePreview implements PreviewPlayback {
  final _states = StreamController<bool>.broadcast();

  @override
  Duration duration = const Duration(seconds: 10);

  @override
  Duration position = Duration.zero;

  @override
  bool isPlaying = false;

  @override
  bool isPaused = false;

  final List<Duration> starts = [];
  double? gain;
  bool disposed = false;

  @override
  Stream<bool> get onPlayerStateChanged => _states.stream;

  /// Fin de piste : l'arrêt ne vient pas de l'app.
  void finish() {
    isPlaying = false;
    _states.add(false);
  }

  @override
  Future<bool> playFromPosition(Duration from, {double volume = 1}) async {
    starts.add(from);
    position = from;
    isPlaying = true;
    isPaused = false;
    return true;
  }

  @override
  void setGain(double value) => gain = value;

  @override
  void setVolume(double volume) {}

  @override
  Future<void> pause() async {
    isPlaying = false;
    isPaused = true;
  }

  @override
  Future<void> resume() async {
    isPlaying = true;
    isPaused = false;
  }

  @override
  Future<void> stop() async => isPlaying = false;

  @override
  void dispose() {
    disposed = true;
    isPlaying = false;
  }
}

void main() {
  late Directory tmp;
  late String soundPath;
  late _MockSoundRepository repository;
  late SamplerNotifier notifier;
  late _FakePreview player;
  final changes = <int>[];

  setUpAll(() {
    tmp = Directory.systemTemp.createTempSync('start_offset_editor_');
    soundPath = p.join(tmp.path, 'son.wav');
    File(
      soundPath,
    ).writeAsBytesSync(wavBytes(sampleRate: 8000, left: List.filled(8000, 0)));
  });

  tearDownAll(() => tmp.deleteSync(recursive: true));

  setUp(() {
    changes.clear();
    player = _FakePreview();
    CueAudioService.debugOverrideSupported = false;
    CueAudioService.debugPreviewFactory = (_) async => player;
    repository = _MockSoundRepository();
    when(() => repository.getSoundById(1)).thenAnswer(
      (_) async => Sound(
        id: 1,
        title: 'Son',
        filePath: soundPath,
        createdAt: DateTime(2026),
      ),
    );
    when(() => repository.markSoundPlayed(any())).thenAnswer((_) async {});
    notifier = SamplerNotifier(repository, _MockLoadSoundsUseCase());
  });

  tearDown(() {
    notifier.dispose();
    CueAudioService.debugPreviewFactory = null;
    CueAudioService.debugOverrideSupported = null;
  });

  /// Laisse aboutir les lectures de fichier (E/S réelles) puis rafraîchit.
  Future<void> settleIo(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> pumpEditor(
    WidgetTester tester, {
    int initialOffsetMs = 2000,
    bool autoPlay = false,
    SamplerNotifier? source,
    bool withNotifier = true,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 414,
              child: StartOffsetEditor(
                soundId: 1,
                notifier: withNotifier ? (source ?? notifier) : null,
                waveform: null,
                initialOffsetMs: initialOffsetMs,
                gain: 0.5,
                displayGainDb: const AlwaysStoppedAnimation(0),
                onChanged: changes.add,
                autoPlay: autoPlay,
              ),
            ),
          ),
        ),
      ),
    );
    await settleIo(tester);
  }

  /// Démonte l'éditeur avant le notifier, et arrête le Ticker d'aperçu.
  Future<void> unmount(WidgetTester tester) async {
    notifier.stopLibraryPreview();
    await tester.pumpWidget(const SizedBox());
  }

  final track = find.byWidgetPredicate(
    (w) =>
        w is CustomPaint &&
        '${w.painter.runtimeType}' == '_OffsetWaveformPainter',
  );

  /// Point de la waveform à la fraction [f] de la piste (marge de 7 px).
  Offset at(WidgetTester tester, double f, {double dy = 10}) {
    final box = tester.getRect(track);
    return Offset(box.left + 7 + (box.width - 14) * f, box.top + dy);
  }

  testWidgets('sans lecteur, l\'éditeur dit de télécharger le son', (
    tester,
  ) async {
    await pumpEditor(tester, withNotifier: false);

    expect(find.textContaining('Téléchargez le son'), findsOneWidget);
    expect(find.text('Placer ici'), findsNothing);
  });

  testWidgets('un son introuvable affiche le même message', (tester) async {
    when(() => repository.getSoundById(1)).thenAnswer((_) async => null);

    await pumpEditor(tester);

    expect(find.textContaining('Téléchargez le son'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('les boutons ±0,1 s déplacent le point d\'entrée', (
    tester,
  ) async {
    await pumpEditor(tester);

    await tester.tap(find.byTooltip('+0,1 s'));
    await tester.tap(find.byTooltip('-0,1 s'));
    await tester.tap(find.byTooltip('-0,1 s'));
    await tester.pump(const Duration(milliseconds: 250));

    expect(changes, [2100, 2000, 1900]);
    expect(player.starts, isEmpty, reason: 'régler n\'écoute pas');
    await unmount(tester);
  });

  testWidgets('le point d\'entrée est borné à la durée', (tester) async {
    await pumpEditor(tester, initialOffsetMs: 99999);

    await tester.tap(find.byTooltip('+0,1 s'), warnIfMissed: false);
    await tester.tap(find.byTooltip('-0,1 s'));

    expect(changes, [9900]);
    await unmount(tester);
  });

  testWidgets('cliquer la waveform place le point, glisser le suit', (
    tester,
  ) async {
    await pumpEditor(tester);

    final gesture = await tester.startGesture(at(tester, 0.5));
    await gesture.moveTo(at(tester, 0.8));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 250));

    expect(changes.first, closeTo(5000, 30));
    expect(changes.last, closeTo(8000, 30));
    await unmount(tester);
  });

  testWidgets('au clavier : flèches, Maj et Espace', (tester) async {
    await pumpEditor(tester);
    // Un clic sur la poignée donne le focus sans la déplacer de façon notable.
    await tester.tapAt(at(tester, 0.2));
    await tester.pump();
    changes.clear();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await settleIo(tester);

    expect(changes, hasLength(2));
    expect(changes[0] - changes[1], 1000);
    expect(player.starts, hasLength(1));
    expect(find.byTooltip('Pause'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('▶ écoute depuis le point, au gain du formulaire, puis ⏸', (
    tester,
  ) async {
    await pumpEditor(tester);

    await tester.tap(find.byTooltip('Aperçu depuis le point'));
    await settleIo(tester);
    expect(player.starts, [const Duration(seconds: 2)]);
    expect(player.gain, 0.5);

    await tester.tap(find.byTooltip('Pause'));
    await settleIo(tester);
    expect(player.isPaused, isTrue);
    expect(find.byTooltip('Aperçu depuis le point'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('en écoute, « Placer ici » prend la position de lecture', (
    tester,
  ) async {
    await pumpEditor(tester, autoPlay: true);
    expect(player.starts, hasLength(1));

    player.position = const Duration(seconds: 6);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Placer ici'));
    await tester.pump(const Duration(milliseconds: 50));

    expect(changes, [6000]);
    await unmount(tester);
  });

  testWidgets('en écoute, un clic ailleurs déplace la tête, pas le point', (
    tester,
  ) async {
    await pumpEditor(tester, autoPlay: true);

    await tester.tapAt(at(tester, 0.8));
    await tester.pump(const Duration(milliseconds: 50));

    expect(changes, isEmpty);
    expect(player.starts, hasLength(2));
    expect(player.starts.last.inMilliseconds, closeTo(8000, 30));
    await unmount(tester);
  });

  testWidgets('la fin de piste remet le bouton ▶', (tester) async {
    await pumpEditor(tester, autoPlay: true);

    player.finish();
    await settleIo(tester);

    expect(find.byTooltip('Aperçu depuis le point'), findsOneWidget);
    expect(player.disposed, isTrue);
    await unmount(tester);
  });

  testWidgets('un refus de pré-écoute est affiché', (tester) async {
    await pumpEditor(tester);
    notifier.stopLibraryPreview();
    CueAudioService.debugPreviewFactory = (_) async =>
        throw const CueUnavailableException('Casque absent.');

    await tester.tap(find.byTooltip('Aperçu depuis le point'));
    await settleIo(tester);

    expect(AppSnackBar.controller.current?.message, 'Casque absent.');
    // Avant la fin du test : le toast porte un minuteur.
    AppSnackBar.controller.dismissCurrent();
    await unmount(tester);
  });
}

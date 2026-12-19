import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:stage_cue/core/audio/audio_file_validation.dart';
import 'package:stage_cue/core/audio/audio_player_service.dart';
import 'package:stage_cue/core/audio/soloud_engine.dart';

import '../autotag/audio_stream_info_test.dart' show wavBytes;

/// Tests sur le **vrai moteur** SoLoud, avec des fichiers muets (rien ne
/// s'entend). Il lui faut un périphérique de sortie : sans lui (machine de CI
/// sans carte son), les tests du groupe « moteur » sont marqués sautés.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const rate = 8000;
  // Au-delà des fondus de 20 ms du lecteur.
  const afterFade = Duration(milliseconds: 150);

  late Directory tmp;
  Object? engineError;

  String silentWav(String name, {double seconds = 5}) {
    final file = File(p.join(tmp.path, name))
      ..writeAsBytesSync(
        wavBytes(
          sampleRate: rate,
          left: List.filled((rate * seconds).round(), 0),
        ),
      );
    return file.path;
  }

  setUpAll(() async {
    tmp = Directory.systemTemp.createTempSync('audio_player_service_');
    // SoLoud demande un dossier temporaire à path_provider, absent sous test.
    TestWidgetsFlutterBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => tmp.path,
        );
    try {
      await initSoLoudEngine();
    } catch (e) {
      engineError = e;
    }
  });

  tearDownAll(() {
    if (engineError == null) SoLoud.instance.deinit();
    try {
      tmp.deleteSync(recursive: true);
    } catch (_) {}
  });

  group('création', () {
    test('format non décodable : exception dédiée, non enveloppée', () {
      final file = File(p.join(tmp.path, 'son.m4a'))
        ..writeAsBytesSync(List.filled(4096, 0));
      expect(
        AudioPlayerService.create(file.path),
        throwsA(isA<UnsupportedAudioFormatException>()),
      );
      expect(
        AudioPlayerService.createEphemeral(file.path),
        throwsA(isA<UnsupportedAudioFormatException>()),
      );
    });

    test('fichier absent : StateError qui nomme le chemin', () {
      final path = p.join(tmp.path, 'absent.wav');
      final error = throwsA(
        isA<StateError>().having((e) => e.message, 'message', contains(path)),
      );
      expect(AudioPlayerService.create(path), error);
      expect(AudioPlayerService.createEphemeral(path), error);
    });
  });

  group('moteur', () {
    final players = <AudioPlayerService>[];
    var files = 0;

    /// Ignore le test (et le dit) quand le moteur n'a pas pu démarrer.
    void engineTest(String name, Future<void> Function() body) {
      test(name, () async {
        if (engineError != null) {
          markTestSkipped('Moteur audio indisponible : $engineError');
          return;
        }
        await body();
      });
    }

    Future<AudioPlayerService> newPlayer({double seconds = 5}) async {
      final player = await AudioPlayerService.create(
        silentWav('voix_${files++}.wav', seconds: seconds),
      );
      players.add(player);
      return player;
    }

    /// États publiés par [player], dans l'ordre.
    List<bool> statesOf(AudioPlayerService player) {
      final states = <bool>[];
      player.onPlayerStateChanged.listen(states.add);
      return states;
    }

    List<SoundHandle> voices() => [
      for (final source in SoLoud.instance.activeSounds)
        for (final handle in source.handles)
          if (SoLoud.instance.getIsValidVoiceHandle(handle)) handle,
    ];

    List<double> volumes() => [
      for (final v in voices()) SoLoud.instance.getVolume(v),
    ];

    tearDown(() async {
      for (final player in players) {
        player.dispose();
      }
      players.clear();
      await Future<void>.delayed(afterFade);
    });

    engineTest('au repos : durée connue, rien en cours', () async {
      final player = await newPlayer();
      expect(player.duration.inMilliseconds, closeTo(5000, 20));
      expect(player.position, Duration.zero);
      expect(player.isPlaying, isFalse);
      expect(player.isPaused, isFalse);
    });

    engineTest('lecture : démarre au point demandé et publie true', () async {
      final player = await newPlayer();
      final states = statesOf(player);

      expect(await player.playFromPosition(const Duration(seconds: 2)), isTrue);
      await Future<void>.delayed(afterFade);

      expect(player.isPlaying, isTrue);
      expect(player.position, greaterThanOrEqualTo(const Duration(seconds: 2)));
      expect(player.lastStartFailure, isNull);
      expect(states, [true]);
    });

    engineTest('le gain multiplie le volume borné, sans plafond', () async {
      final player = await newPlayer();
      player.setGain(2);

      await player.playFromPosition(Duration.zero, volume: 5);
      expect(volumes().single, closeTo(2, 1e-3));

      player.setVolume(0.25);
      expect(volumes().single, closeTo(0.5, 1e-3));

      player.setGain(-1);
      player.setVolume(1);
      expect(volumes().single, 0);
    });

    engineTest('mono-voix : un redéclenchement remplace la voix', () async {
      final player = await newPlayer();
      await player.play();
      final first = voices().single;

      // Sans attendre la fin du fondu d'arrêt.
      await player.play();
      await Future<void>.delayed(afterFade);

      expect(voices(), hasLength(1));
      expect(voices().single, isNot(first));
      expect(player.isPlaying, isTrue);
    });

    engineTest('polyphonie : les voix s\'empilent, un seul true', () async {
      final player = await newPlayer();
      final states = statesOf(player);

      expect(await player.playOverlapping(volume: 0.5), isTrue);
      expect(await player.playOverlapping(volume: 0.5), isTrue);
      expect(voices(), hasLength(2));

      player.setVolume(0.1);
      expect(volumes(), everyElement(closeTo(0.1, 1e-3)));

      await player.stop();
      await Future<void>.delayed(afterFade);

      expect(voices(), isEmpty);
      expect(player.isPlaying, isFalse);
      expect(states, [true, false]);
    });

    engineTest('pause puis reprise', () async {
      final player = await newPlayer();
      final states = statesOf(player);
      await player.play();

      await player.pause();
      await Future<void>.delayed(afterFade);
      expect(player.isPaused, isTrue);
      expect(player.isPlaying, isFalse);
      expect(SoLoud.instance.getPause(voices().single), isTrue);

      await player.resume();
      await Future<void>.delayed(afterFade);
      expect(player.isPaused, isFalse);
      expect(player.isPlaying, isTrue);
      expect(SoLoud.instance.getPause(voices().single), isFalse);
      expect(states, [true, false, true]);
    });

    engineTest('reprise pendant le fondu de pause : la voix joue', () async {
      final player = await newPlayer();
      await player.play();
      await Future<void>.delayed(afterFade);

      await player.pause();
      await player.resume();
      await Future<void>.delayed(afterFade);

      expect(SoLoud.instance.getPause(voices().single), isFalse);
      expect(player.isPlaying, isTrue);
    });

    engineTest('pause et reprise sans voix : sans effet', () async {
      final player = await newPlayer();
      final states = statesOf(player);

      await player.pause();
      await player.resume();
      await Future<void>.delayed(afterFade);

      expect(states, isEmpty);
      expect(player.isPaused, isFalse);
    });

    engineTest('fin naturelle : publie false une fois', () async {
      final player = await newPlayer(seconds: 0.2);
      final states = statesOf(player);

      await player.playOverlapping();
      await player.playOverlapping();
      await Future<void>.delayed(const Duration(milliseconds: 600));

      expect(player.isPlaying, isFalse);
      expect(states, [true, false]);
    });

    engineTest('boucle : la voix dépasse la durée du fichier', () async {
      final player = await newPlayer(seconds: 0.2);
      await player.playFromPosition(Duration.zero, looping: true);
      await Future<void>.delayed(const Duration(milliseconds: 600));

      expect(player.isPlaying, isTrue);
      expect(voices(), hasLength(1));
    });

    engineTest('enveloppe : finit au niveau visé, gain compris', () async {
      final player = await newPlayer();
      player.setGain(2);
      await player.playAtVolume(0);

      for (final curve in FadeCurve.values) {
        const duration = Duration(milliseconds: 80);
        await player.fadeEnvelope(0.5, duration, fadeIn: true, curve: curve);
        expect(volumes().single, closeTo(1, 1e-3));
        await player.fadeEnvelope(0.5, duration, fadeIn: false, curve: curve);
        expect(volumes().single, closeTo(0, 1e-3));
      }

      await player.fadeEnvelope(0.5, Duration.zero, fadeIn: true);
      expect(volumes().single, closeTo(1, 1e-3));
    });

    engineTest('enveloppe : sort dès que la voix est arrêtée', () async {
      final player = await newPlayer();
      await player.playAtVolume(1);
      final watch = Stopwatch()..start();

      final fade = player.fadeEnvelope(
        1,
        const Duration(seconds: 10),
        fadeIn: false,
      );
      await player.stop();
      await fade;

      expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
    });

    engineTest(
      'dispose pendant un fondu : le même fichier rechargé survit',
      () async {
        final path = silentWav('recharge.wav');
        final old = await AudioPlayerService.create(path);
        await old.play();
        // Une voix pas encore mixée s'arrête net : sans ceci, aucun fondu.
        await Future<void>.delayed(afterFade);

        // Vérifie seulement que le son rechargé pendant le fondu joue. Ne
        // prouve pas le passage par la file des chargements : flutter_soloud
        // 5.6 donne une identité distincte au second chargement, le test
        // passe aussi sans elle.
        old.dispose();
        final reloaded = await AudioPlayerService.create(path);
        players.add(reloaded);
        await Future<void>.delayed(afterFade);

        expect(await reloaded.playOverlapping(), isTrue);
        expect(reloaded.duration, greaterThan(Duration.zero));
      },
    );

    engineTest('aperçu éphémère : son dispose épargne le pad', () async {
      final path = silentWav('apercu.wav');
      final pad = await AudioPlayerService.create(path);
      players.add(pad);
      final preview = await AudioPlayerService.createEphemeral(path);
      await pad.play();
      await preview.play();

      preview.dispose();
      await Future<void>.delayed(afterFade);

      expect(pad.isPlaying, isTrue);
      expect(voices(), hasLength(1));
      expect(await pad.playOverlapping(), isTrue);
    });
  });
}

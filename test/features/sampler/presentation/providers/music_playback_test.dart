import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stage_cue/core/audio/audio_player_service.dart';
import 'package:stage_cue/features/sampler/domain/entities/sound.dart';
import 'package:stage_cue/features/sampler/presentation/providers/sampler_provider.dart';

import '../../../../support/voice_harness.dart';

const _fade = Duration(seconds: 2);

/// Trois pads simples (sons 1 à 3) et un multipad (sons 4 et 5).
Future<VoiceBoard> _board() => VoiceBoard.load([
  voicePad(1, [voiceSound(1, SoundType.music, startOffsetMs: 1500)]),
  voicePad(2, [voiceSound(2, SoundType.music)]),
  voicePad(3, [voiceSound(3, SoundType.music)]),
  voicePad(4, [voiceSound(4, SoundType.music), voiceSound(5, SoundType.music)]),
]);

/// Lance le pad [padId] puis met les [queued] en file.
Future<VoiceBoard> _playing(int padId, {List<int> queued = const []}) async {
  final board = await _board();
  await board.notifier.toggleSound(board.pad(padId));
  for (final id in queued) {
    board.notifier.enqueueMusicPad(board.pad(id));
  }
  await settle();
  return board;
}

void main() {
  group('déclenchement', () {
    test('démarre au point d\'entrée et passe à l\'antenne', () async {
      final board = await _playing(1);

      expect(board.player(1).startedAt, const Duration(milliseconds: 1500));
      expect(board.player(1).volume, 1.0);
      expect(board.notifier.state.currentMusicPad?.pad.id, 1);
      verify(() => board.repository.markSoundPlayed(1)).called(1);
    });

    test('point d\'entrée au-delà du fichier : ramené dans la durée', () async {
      final board = await _board();
      board.player(1).duration = const Duration(seconds: 1);

      await board.notifier.toggleSound(board.pad(1));

      expect(board.player(1).startedAt, const Duration(milliseconds: 999));
    });

    test('une autre musique coupe la précédente', () async {
      final board = await _playing(1);

      await board.notifier.toggleSound(board.pad(2));
      await settle();

      expect(board.player(1).isPlaying, isFalse);
      expect(board.player(2).isPlaying, isTrue);
      expect(board.notifier.state.currentMusicPad?.pad.id, 2);
    });

    test('second tap : pause sans avancer la file, puis reprise', () async {
      final board = await _playing(1, queued: [2]);
      board.player(1).position = const Duration(seconds: 42);

      await board.notifier.toggleSound(board.pad(1));
      await settle();

      expect(board.pad(1).isPaused, isTrue);
      expect(board.notifier.state.currentMusicPad?.pad.id, 1);
      expect(board.notifier.state.musicQueuePadIds, [2]);
      expect(board.player(2).starts, 0);

      await board.notifier.toggleSound(board.pad(1));

      expect(board.player(1).startedAt, const Duration(seconds: 42));
      expect(board.pad(1).isPaused, isFalse);
    });

    test('second tap sur un multipad : fondu, sans point de reprise', () async {
      final board = await _playing(4);
      final soundId = board.player(4).isPlaying ? 4 : 5;

      await board.notifier.toggleSound(board.pad(4));
      await settle();

      expect(board.player(soundId).fades.single, (
        level: 1.0,
        duration: const Duration(seconds: 1),
        fadeIn: false,
        curve: FadeCurve.cubic,
      ));
      expect(board.player(soundId).isPlaying, isFalse);
      expect(board.pad(4).isPaused, isFalse);
      expect(board.notifier.state.currentMusicPad, isNull);
    });

    test('démarrage refusé : rien à l\'antenne, erreur signalée', () async {
      final board = await _board();
      board.player(2).canStart = false;

      await board.notifier.toggleSound(board.pad(2));
      await settle();

      expect(board.notifier.state.currentMusicPad, isNull);
      expect(board.notifier.consumeLastMusicPlaybackError(), isNotNull);
      verifyNever(() => board.repository.markSoundPlayed(2));
    });
  });

  group('file d\'attente', () {
    test('fin de piste : la suivante démarre', () async {
      final board = await _playing(1, queued: [2, 3]);

      board.player(1).finish();
      await settle();

      expect(board.notifier.state.currentMusicPad?.pad.id, 2);
      expect(board.player(2).isPlaying, isTrue);
      expect(board.notifier.state.musicQueuePadIds, [3]);
    });

    test('fin de piste, file vide : plus rien à l\'antenne', () async {
      final board = await _playing(1);

      board.player(1).finish();
      await settle();

      expect(board.notifier.state.currentMusicPad, isNull);
    });

    test('suivant : coupe et enchaîne', () async {
      final board = await _playing(1, queued: [2]);

      await board.notifier.skipToNextMusic();
      await settle();

      expect(board.player(1).isPlaying, isFalse);
      expect(board.notifier.state.currentMusicPad?.pad.id, 2);
      expect(board.notifier.state.musicQueuePadIds, isEmpty);
    });

    test('suivant, file vide : arrêt', () async {
      final board = await _playing(1);

      await board.notifier.skipToNextMusic();
      await settle();

      expect(board.player(1).isPlaying, isFalse);
      expect(board.notifier.state.currentMusicPad, isNull);
    });

    test('rejouer depuis le début ne fait pas avancer la file', () async {
      final board = await _playing(1, queued: [2]);

      await board.notifier.restartCurrentMusic();
      await settle();

      expect(board.player(1).starts, 2);
      expect(board.player(2).starts, 0);
      expect(board.notifier.state.musicQueuePadIds, [2]);
    });
  });

  group('volume et repérage', () {
    test('le fader est courbé et suit le mute', () async {
      final board = await _playing(1);

      await board.notifier.setMusicVolume(0.5);
      expect(board.player(1).volume, 0.125);

      await board.notifier.toggleMusicMute();
      expect(board.player(1).volume, 0.0);

      await board.notifier.setMusicVolume(0.5, smooth: true);
      expect(board.player(1).smoothVolumes, [0.125]);
    });

    test('repérage en pause : borné à la durée, sans relance', () async {
      final board = await _playing(1);
      await board.notifier.toggleSound(board.pad(1));

      await board.notifier.seekPausedMusic(const Duration(hours: 1));

      expect(board.pad(1).pausedPlaybackPosition, const Duration(minutes: 3));
      expect(board.player(1).starts, 1);

      await board.notifier.seekPausedMusic(const Duration(seconds: -5));
      expect(board.pad(1).pausedPlaybackPosition, Duration.zero);
    });
  });

  group('fondus', () {
    test('fondu sortant : mémorise la position, file intacte', () async {
      final board = await _playing(1, queued: [2]);
      board.player(1).position = const Duration(seconds: 7);

      await board.notifier.fadeOutCurrentMusic(_fade);
      await settle();

      expect(board.player(1).fades.single.fadeIn, isFalse);
      expect(board.pad(1).pausedPlaybackPosition, const Duration(seconds: 7));
      expect(board.player(1).isPlaying, isFalse);
      expect(board.notifier.state.musicQueuePadIds, [2]);
      expect(board.player(2).starts, 0);
    });

    test('fondu enchaîné : les deux voix se croisent', () async {
      final board = await _playing(1, queued: [2, 3]);
      final gate = Completer<void>();
      board.player(1).fadeGate = gate;

      final crossfade = board.notifier.crossfadeToNextMusic(_fade);
      await settle();

      expect(board.player(1).isPlaying, isTrue);
      expect(board.player(2).isPlaying, isTrue);
      expect(board.notifier.state.currentMusicPad?.pad.id, 1);

      gate.complete();
      await crossfade;
      await settle();

      expect(board.player(1).fades.single.curve, FadeCurve.equalPower);
      expect(board.player(2).fades.single, (
        level: 1.0,
        duration: _fade,
        fadeIn: true,
        curve: FadeCurve.equalPower,
      ));
      expect(board.player(1).isPlaying, isFalse);
      expect(board.notifier.state.currentMusicPad?.pad.id, 2);
      expect(board.notifier.state.musicQueuePadIds, [3]);
    });

    test('fondu enchaîné : la lecture est comptée', () async {
      final board = await _playing(1, queued: [2]);

      await board.notifier.crossfadeToNextMusic(_fade);

      verify(() => board.repository.markSoundPlayed(2)).called(1);
    });

    test('entrée en fondu après une pause : la pause est abandonnée', () async {
      final board = await _playing(1, queued: [2]);
      await board.notifier.toggleSound(board.pad(1));

      await board.notifier.crossfadeToNextMusic(_fade);
      await settle();

      expect(board.notifier.state.currentMusicPad?.pad.id, 2);
      expect(board.player(2).isPlaying, isTrue);
      expect(board.pad(1).isPaused, isFalse);
      verify(() => board.repository.markSoundPlayed(2)).called(1);
    });
  });
}

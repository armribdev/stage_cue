import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stage_cue/core/audio/audio_player_service.dart';
import 'package:stage_cue/features/sampler/domain/entities/sound.dart';
import 'package:stage_cue/features/sampler/presentation/providers/sampler_provider.dart';

import '../../../../support/voice_harness.dart';

/// Deux ambiances (sons 1 et 2) et une musique (son 3).
Future<VoiceBoard> _board() => VoiceBoard.load([
  voicePad(1, [voiceSound(1, SoundType.ambiance, startOffsetMs: 500)]),
  voicePad(2, [voiceSound(2, SoundType.ambiance)]),
  voicePad(3, [voiceSound(3, SoundType.music)]),
]);

Future<VoiceBoard> _playing() async {
  final board = await _board();
  await board.notifier.toggleSound(board.pad(1));
  await settle();
  return board;
}

void main() {
  test('sur un silence : boucle au point d\'entrée et monte', () async {
    final board = await _playing();
    final player = board.player(1);

    expect(player.looping, isTrue);
    expect(player.startedAt, const Duration(milliseconds: 500));
    expect(player.loopStart, const Duration(milliseconds: 500));
    expect(player.fades.single, (
      level: 1.0,
      duration: AmbianceController.fadeInDuration,
      fadeIn: true,
      curve: FadeCurve.cubic,
    ));
    expect(board.notifier.state.currentAmbiancePad?.pad.id, 1);
    verify(() => board.repository.markSoundPlayed(1)).called(1);
  });

  test('une autre ambiance la remplace par un fondu enchaîné', () async {
    final board = await _playing();
    final gate = Completer<void>();
    board.player(1).fadeGate = gate;

    final switching = board.notifier.toggleSound(board.pad(2));
    await settle();

    expect(board.player(1).isPlaying, isTrue);
    expect(board.player(2).isPlaying, isTrue);
    expect(
      board.notifier.ambianceTransition?.kind,
      AmbianceTransitionKind.crossfade,
    );

    gate.complete();
    await switching;
    await settle();

    expect(board.player(1).isPlaying, isFalse);
    expect(board.pad(1).isPlaying, isFalse);
    expect(board.player(2).fades.single.curve, FadeCurve.equalPower);
    expect(board.notifier.state.currentAmbiancePad?.pad.id, 2);
    expect(board.notifier.ambianceTransition, isNull);
    verify(() => board.repository.markSoundPlayed(2)).called(1);
  });

  test('tap sur l\'ambiance à l\'antenne : fondu puis arrêt', () async {
    final board = await _playing();

    await board.notifier.toggleSound(board.pad(1));
    await settle();

    expect(board.player(1).fades.last, (
      level: 1.0,
      duration: AmbianceController.stopFadeDuration,
      fadeIn: false,
      curve: FadeCurve.cubic,
    ));
    expect(board.player(1).isPlaying, isFalse);
    expect(board.notifier.state.currentAmbiancePad, isNull);
  });

  test('arrêt sans fondu', () async {
    final board = await _playing();

    await board.notifier.stopCurrentAmbiance(fade: Duration.zero);
    await settle();

    expect(board.player(1).fades, hasLength(1));
    expect(board.player(1).isPlaying, isFalse);
    expect(board.notifier.state.currentAmbiancePad, isNull);
  });

  test('voix perdue hors transition : l\'antenne est libérée', () async {
    final board = await _playing();

    board.player(1).finish();
    await settle();

    expect(board.notifier.state.currentAmbiancePad, isNull);
    expect(board.pad(1).isPlaying, isFalse);
  });

  test('démarrage refusé : rien à l\'antenne, erreur signalée', () async {
    final board = await _board();
    board.player(2).canStart = false;

    await board.notifier.toggleSound(board.pad(2));
    await settle();

    expect(board.notifier.state.currentAmbiancePad, isNull);
    expect(board.notifier.consumeLastMusicPlaybackError(), isNotNull);
    verifyNever(() => board.repository.markSoundPlayed(2));
  });

  test('le fader ambiance est courbé, indépendant de la musique', () async {
    final board = await _playing();
    await board.notifier.toggleSound(board.pad(3));

    await board.notifier.setAmbianceVolume(0.5);

    expect(board.player(1).volume, 0.125);
    expect(board.player(3).volume, 1.0);
  });

  test('« Tout arrêter » laisse musique et ambiance', () async {
    final board = await _playing();
    await board.notifier.toggleSound(board.pad(3));
    await settle();

    await board.notifier.panicStop();

    expect(board.player(1).isPlaying, isTrue);
    expect(board.player(3).isPlaying, isTrue);
  });
}

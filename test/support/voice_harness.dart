import 'dart:async';

import 'package:mocktail/mocktail.dart';
import 'package:stage_cue/core/audio/audio_player_service.dart';
import 'package:stage_cue/features/sampler/data/repositories/sound_repository.dart';
import 'package:stage_cue/features/sampler/domain/entities/pad.dart';
import 'package:stage_cue/features/sampler/domain/entities/sound.dart';
import 'package:stage_cue/features/sampler/domain/entities/sound_board.dart';
import 'package:stage_cue/features/sampler/domain/usecases/load_sounds_usecase.dart';
import 'package:stage_cue/features/sampler/presentation/models/pad_sound_slot.dart';
import 'package:stage_cue/features/sampler/presentation/providers/sampler_provider.dart';

// ignore: subtype_of_sealed_class
class _MockSoundRepository extends Mock implements SoundRepository {}

class _MockLoadSoundsUseCase extends Mock implements LoadSoundsUseCase {}

/// Fondu demandé à un [FakeVoicePlayer].
typedef FadeCall = ({
  double level,
  Duration duration,
  bool fadeIn,
  FadeCurve curve,
});

/// Lecteur sans moteur natif : suit l'état d'une voix et note les appels.
/// Comme le vrai service, il publie son état sur un flux diffusé asynchrone.
class FakeVoicePlayer implements AudioPlayerService {
  final _states = StreamController<bool>.broadcast();

  @override
  Duration duration = const Duration(minutes: 3);

  @override
  Duration position = Duration.zero;

  /// Faux : [playFromPosition] refuse de démarrer.
  bool canStart = true;

  /// Non nul : les fondus restent en cours jusqu'à sa complétion.
  Completer<void>? fadeGate;

  bool _playing = false;
  double? volume;
  Duration? startedAt;
  bool looping = false;
  Duration? loopStart;
  int starts = 0;
  int stops = 0;
  final List<FadeCall> fades = [];
  final List<double> smoothVolumes = [];

  /// Fin naturelle (ou voix invalidée) : l'arrêt ne vient pas de l'app.
  void finish() {
    _playing = false;
    _states.add(false);
  }

  void _start(double volume, Duration from, bool looping) {
    this.volume = volume;
    startedAt = from;
    this.looping = looping;
    position = from;
    starts++;
    _playing = true;
    _states.add(true);
  }

  @override
  Future<bool> playFromPosition(
    Duration position, {
    double volume = 1.0,
    bool looping = false,
    Duration loopStart = Duration.zero,
  }) async {
    if (!canStart) return false;
    this.loopStart = loopStart;
    _start(volume, position, looping);
    return true;
  }

  @override
  Future<void> playAtVolume(
    double volume, {
    Duration startOffset = Duration.zero,
    bool looping = false,
  }) async => _start(volume, startOffset, looping);

  @override
  Future<void> stop() async {
    stops++;
    _playing = false;
    _states.add(false);
  }

  @override
  Future<void> fadeEnvelope(
    double level,
    Duration duration, {
    required bool fadeIn,
    FadeCurve curve = FadeCurve.cubic,
  }) async {
    fades.add((level: level, duration: duration, fadeIn: fadeIn, curve: curve));
    await fadeGate?.future;
    volume = fadeIn ? level : 0;
  }

  @override
  void setVolume(double volume) => this.volume = volume;

  @override
  void fadeVolumeTo(double to, Duration duration) => smoothVolumes.add(to);

  @override
  bool get isPlaying => _playing;

  @override
  bool get isPaused => false;

  @override
  Stream<bool> get onPlayerStateChanged => _states.stream;

  @override
  String? get lastStartFailure => canStart ? null : 'refus simulé';

  @override
  void setGain(double gain) {}

  @override
  void dispose() => _states.close();

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Laisse passer les événements des flux et les tâches non attendues.
Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 1));

Sound voiceSound(int id, SoundType type, {int startOffsetMs = 0}) => Sound(
  id: id,
  title: 'Son $id',
  filePath: 'absent/son_$id.mp3',
  type: type,
  startOffsetMs: startOffsetMs,
  createdAt: DateTime(2026),
);

Pad voicePad(int id, List<Sound> sounds) => Pad(
  id: id,
  boardId: 1,
  sortOrder: id,
  createdAt: DateTime(2026),
  sounds: sounds,
);

/// Plateau chargé dans un [SamplerNotifier], un [FakeVoicePlayer] par son.
class VoiceBoard {
  VoiceBoard._(this.notifier, this.repository);

  final SamplerNotifier notifier;
  final SoundRepository repository;
  final Map<int, FakeVoicePlayer> _players = {};

  FakeVoicePlayer player(int soundId) => _players[soundId]!;

  PadItem pad(int padId) => notifier.findPadItemById(padId)!;

  static Future<VoiceBoard> load(List<Pad> pads) async {
    final repository = _MockSoundRepository();
    final useCase = _MockLoadSoundsUseCase();
    final sounds = {
      for (final pad in pads)
        for (final sound in pad.sounds) sound.id: sound,
    };
    when(() => repository.getSoundById(any())).thenAnswer(
      (invocation) async => sounds[invocation.positionalArguments[0]],
    );
    when(() => repository.markSoundPlayed(any())).thenAnswer((_) async {});
    when(() => useCase.call(any())).thenAnswer((_) async => pads);

    final notifier = SamplerNotifier(repository, useCase);
    await notifier.selectBoard(
      SoundBoard(id: 1, name: 'A', createdAt: DateTime(2026)),
    );
    // Les fichiers n'existent pas : le préchargement finit sans appeler le
    // moteur audio. On attend qu'il ait fini avant de poser les faux lecteurs.
    bool preloading() => notifier.state.pads.any(
      (item) => item.slots.any(
        (slot) => slot.availability != PadSoundAvailability.missingFile,
      ),
    );
    while (preloading()) {
      await settle();
    }

    final board = VoiceBoard._(notifier, repository);
    for (final item in notifier.state.pads) {
      for (var i = 0; i < item.slots.length; i++) {
        final player = FakeVoicePlayer();
        board._players[item.pad.sounds[i].id] = player;
        item.slots[i] = PadSoundSlot(
          availability: PadSoundAvailability.ready,
          player: player,
        );
      }
      // Slots déjà prêts : ne recharge rien, branche seulement les écouteurs.
      await notifier.refreshPadPlayback(item.pad.id);
    }
    return board;
  }
}

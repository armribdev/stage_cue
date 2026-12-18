import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_soloud/flutter_soloud.dart';

import 'audio_file_validation.dart';
import 'preview_playback.dart';
import 'soloud_file_loader.dart';
import 'audio_load_log.dart';

/// Forme d'un fondu manuel de régie ([AudioPlayerService.fadeEnvelope]).
/// SoLoud ne sait interpoler le volume que linéairement en gain ; ces courbes
/// sont appliquées à la main pour un ressenti régulier.
enum FadeCurve {
  /// Cubique (gain = niveau × position³) — sensation de tiré de fader, cohérent
  /// avec le taper de la régie. Pour un fondu vers/depuis le silence.
  cubic,

  /// Équi-puissance (gain = niveau × sin(position·π/2)) — maintient une loudness
  /// constante au croisement. Pour les deux voix d'un fondu enchaîné (pas de
  /// creux de volume au milieu).
  equalPower,
}

/// Service de gestion des lecteurs audio (basé sur flutter_soloud)
/// Préchargement des sources pour une latence minimale au déclenchement.
///
/// Supporte deux modes de lecture sur une même source préchargée :
/// - mono-voix (`play`, `playFromPosition`, `playAtVolume`) : arrête la voix
///   précédente avant d'en lancer une nouvelle — utilisé par la musique
///   (seek, pause/reprise, fondus) ;
/// - polyphonique (`playOverlapping`) : superpose une nouvelle voix sans couper
///   les précédentes — utilisé par les pads non-musique (bruitages).
///
/// [_handles] contient toutes les voix actives (insertion-ordered).
/// [_currentHandle] est la voix la plus récente : cible des opérations
/// mono-voix (seek, position, fondu). En mode polyphonique il reste unique par
/// commodité mais [isPlaying] reflète l'ensemble des voix.
class AudioPlayerService implements PreviewPlayback {
  final AudioSource _source;
  final Set<SoundHandle> _handles = {};
  SoundHandle? _currentHandle;
  bool _paused = false;

  /// Fondu d'arrêt, de pause et de reprise : assez long pour supprimer le clic
  /// d'une coupure nette, trop court pour s'entendre comme un fondu. Jamais à
  /// l'attaque d'un déclenchement.
  static const _declickFade = Duration(milliseconds: 20);

  /// Arrêts dont le fondu n'est pas terminé : la source ne doit pas être
  /// libérée avant.
  final Set<Future<void>> _fadingStops = {};
  final _stateController = StreamController<bool>.broadcast();
  StreamSubscription? _soundEventsSubscription;

  /// Raison du dernier démarrage de voix raté (`null` si le dernier a réussi).
  ///
  /// Le lecteur ignore à quel pad il appartient : c'est l'appelant qui journalise
  /// l'échec avec son contexte (id, libellé) à partir de cette raison.
  String? lastStartFailure;

  /// Gain du son (décisions 0044 et 0045), multiplié au volume de l'appelant à
  /// chaque démarrage de voix, réglage et fondu : les appelants ne manipulent
  /// que le volume 0–1 (fondus, voie), le gain reste ici, à la frontière de
  /// lecture.
  double _gain = 1.0;

  @override
  void setGain(double gain) {
    _gain = gain < 0 ? 0 : gain;
  }

  /// Volume envoyé au moteur : volume 0–1 de l'appelant × gain du son. Seul
  /// endroit où le gain s'applique, donc jamais deux fois ; le plafond de 1.0
  /// ne vaut que pour le volume de l'appelant, pas pour le produit.
  double _engineVolume(double volume) => volume.clamp(0.0, 1.0) * _gain;

  AudioPlayerService._(this._source) {
    _soundEventsSubscription = _source.soundEvents.listen((event) {
      if (event.event == SoundEventType.handleIsNoMoreValid) {
        final removed = _handles.remove(event.handle);
        if (event.handle == _currentHandle) {
          _currentHandle = _handles.isNotEmpty ? _handles.last : null;
        }
        AudioLoadLog.trace(
          '[AUDIO-EVT] handleIsNoMoreValid handle=${event.handle} '
          'removed=$removed remaining=${_handles.length}',
        );
        // Émettre l'arrêt uniquement quand la dernière voix se termine.
        if (removed && _handles.isEmpty) {
          _paused = false;
          _stateController.add(false);
        }
      }
    });
  }

  /// Crée un service en préchargeant le fichier audio (latence minimale au play)
  static Future<AudioPlayerService> create(String filePath) async {
    final file = File(filePath);
    try {
      final source = await loadAudioSourceFromFile(file);
      return AudioPlayerService._(source);
    } on UnsupportedAudioFormatException {
      rethrow;
    } catch (e) {
      if (e is! StateError) {
        AudioLoadLog.loadMemFailed(path: file.absolute.path, error: e);
      }
      throw StateError(
        'Impossible de charger le fichier audio : ${file.absolute.path} ($e)',
      );
    }
  }

  /// Lecteur éphémère (aperçu UI) : source SoLoud isolée du cache des pads.
  /// À utiliser pour l'éditeur de point d'entrée — évite qu'un [dispose] ne
  /// invalide les sources partagées par clé de chemin avec les pads préchargés.
  static Future<AudioPlayerService> createEphemeral(String filePath) async {
    final file = File(filePath);
    try {
      final source = await loadAudioSourceFromFile(
        file,
        memKeySuffix: '#ephemeral',
      );
      return AudioPlayerService._(source);
    } on UnsupportedAudioFormatException {
      rethrow;
    } catch (e) {
      if (e is! StateError) {
        AudioLoadLog.loadMemFailed(path: file.absolute.path, error: e);
      }
      throw StateError(
        'Impossible de charger le fichier audio : ${file.absolute.path} ($e)',
      );
    }
  }

  /// Joue le son (quasi instantané car préchargé), en mode mono-voix.
  Future<void> play() async {
    await playFromPosition(Duration.zero);
  }

  /// Démarre une voix en pause, applique volume et position, puis rend audible.
  /// Évite un blip à 100 % avant que le volume cible ne soit appliqué.
  ///
  /// [looping] : la voix boucle indéfiniment en repartant de [loopStart]
  /// (point d'entrée du son) — utilisé par la voie ambiance.
  SoundHandle? _startVoice({
    required double volume,
    Duration position = Duration.zero,
    bool looping = false,
    Duration loopStart = Duration.zero,
  }) {
    final handle = SoLoud.instance.play(
      _source,
      paused: true,
      looping: looping,
      loopingStartAt: loopStart,
    );
    if (!SoLoud.instance.getIsValidVoiceHandle(handle)) {
      return null;
    }
    SoLoud.instance.setVolume(handle, _engineVolume(volume));
    if (position > Duration.zero) {
      SoLoud.instance.seek(handle, position);
    }
    SoLoud.instance.setPause(handle, false);
    return handle;
  }

  /// Lance la lecture à [position] (reprise après pause), en mode mono-voix :
  /// coupe la voix précédente avant d'en lancer une nouvelle.
  /// [volume] est appliqué avant que la voix ne devienne audible.
  /// Retourne false si la voix n'a pas pu démarrer.
  @override
  Future<bool> playFromPosition(
    Duration position, {
    double volume = 1.0,
    bool looping = false,
    Duration loopStart = Duration.zero,
  }) async {
    AudioLoadLog.trace(
      '[AUDIO-PLAY] playFromPosition pos=$position handles=${_handles.length}',
    );
    lastStartFailure = null;
    try {
      _stopAllHandles();
      final handle = _startVoice(
        volume: volume,
        position: position,
        looping: looping,
        loopStart: loopStart,
      );
      if (handle == null) {
        _paused = false;
        lastStartFailure = _invalidHandleReason;
        return false;
      }
      _handles.add(handle);
      _currentHandle = handle;
      _paused = false;
      _stateController.add(true);
      return true;
    } catch (e) {
      lastStartFailure = _describeStartFailure(e);
      AudioLoadLog.warn('Lecture impossible : $lastStartFailure');
      return false;
    }
  }

  /// Superpose une nouvelle voix sans couper les précédentes (polyphonie).
  /// Utilisé par les pads non-musique : chaque déclenchement empile un son.
  /// [startOffset] démarre la voix à ce point d'entrée (via pause → seek →
  /// reprise, pour un départ net sans blip audible).
  ///
  /// Retourne `false` si la voix n'a pas démarré ; la raison est alors dans
  /// [lastStartFailure].
  Future<bool> playOverlapping({
    double volume = 1.0,
    Duration startOffset = Duration.zero,
  }) async {
    lastStartFailure = null;
    try {
      final handle = _startVoice(volume: volume, position: startOffset);
      if (handle == null) {
        lastStartFailure = _invalidHandleReason;
        return false;
      }
      _handles.add(handle);
      _currentHandle = handle;
      AudioLoadLog.trace(
        '[AUDIO-PLAY] overlapping new handle=$handle total=${_handles.length}',
      );
      // Ne notifier le passage à « en cours » que sur la première voix : les
      // suivantes ne changent pas l'état booléen du lecteur.
      if (_handles.length == 1) {
        _stateController.add(true);
      }
      return true;
    } catch (e) {
      lastStartFailure = _describeStartFailure(e);
      AudioLoadLog.warn('Lecture superposée impossible : $lastStartFailure');
      return false;
    }
  }

  static const _invalidHandleReason =
      'voix refusée par le moteur (handle invalide)';

  static String _describeStartFailure(Object e) =>
      e is SoLoudNotInitializedException
      ? 'moteur audio non initialisé'
      : 'erreur de lecture — $e';

  @override
  Future<void> pause() async {
    if (!_hasActiveHandle || _paused) return;
    SoLoud.instance.setPause(_currentHandle!, true, fade: _declickFade);
    _paused = true;
    _stateController.add(false);
  }

  @override
  Future<void> resume() async {
    if (!_hasActiveHandle || !_paused) return;
    SoLoud.instance.setPause(_currentHandle!, false, fade: _declickFade);
    _paused = false;
    _stateController.add(true);
  }

  @override
  Future<void> stop() async {
    _stopAllHandles();
    _paused = false;
    _stateController.add(false);
  }

  /// Arrête toutes les voix actives sans émettre d'état (usage interne).
  ///
  /// N'attend pas la fin des fondus : un redéclenchement doit partir tout de
  /// suite, et « Tout arrêter » couper toutes les voix en même temps.
  void _stopAllHandles() {
    // Vider d'abord : le listener soundEvents ne ré-émettra pas d'arrêt.
    final handles = List<SoundHandle>.from(_handles);
    _handles.clear();
    _currentHandle = null;
    _paused = false;
    for (final handle in handles) {
      if (!SoLoud.instance.getIsValidVoiceHandle(handle)) continue;
      late final Future<void> stopping;
      stopping = SoLoud.instance
          .stop(handle, fadeOut: _declickFade)
          .catchError((Object e) {
            AudioLoadLog.warn('Arrêt d\'une voix impossible : $e');
          })
          .whenComplete(() => _fadingStops.remove(stopping));
      _fadingStops.add(stopping);
    }
  }

  /// Définit le volume (0.0 -> 1.0, gain de sonie en plus) sur toutes les voix
  /// actives.
  @override
  void setVolume(double volume) {
    final engineVolume = _engineVolume(volume);
    for (final handle in _handles) {
      if (SoLoud.instance.getIsValidVoiceHandle(handle)) {
        SoLoud.instance.setVolume(handle, engineVolume);
      }
    }
  }

  bool get _hasActiveHandle =>
      _currentHandle != null &&
      SoLoud.instance.getIsValidVoiceHandle(_currentHandle!);

  /// Lance la lecture à un volume initial donné (mode mono-voix).
  /// [startOffset] positionne la voix à ce point d'entrée avant de la rendre
  /// audible (départ net) — utilisé par les fondus enchaînés de la régie.
  Future<void> playAtVolume(
    double volume, {
    Duration startOffset = Duration.zero,
    bool looping = false,
  }) async {
    try {
      _stopAllHandles();
      final handle = _startVoice(
        volume: volume,
        position: startOffset,
        looping: looping,
        loopStart: startOffset,
      );
      if (handle == null) return;
      _handles.add(handle);
      _currentHandle = handle;
      _paused = false;
      _stateController.add(true);
    } catch (e) {
      lastStartFailure = _describeStartFailure(e);
      AudioLoadLog.warn('Erreur lors de la lecture : $lastStartFailure');
    }
  }

  /// Fond le volume vers [to] sur [duration] (SoLoud gère l'interpolation).
  void fadeVolumeTo(double to, Duration duration) {
    if (!_hasActiveHandle) return;
    SoLoud.instance.fadeVolume(_currentHandle!, _engineVolume(to), duration);
  }

  /// Fondu manuel de la voix courante suivant une enveloppe non-linéaire, à la
  /// place du fondu linéaire-en-gain natif de SoLoud (`fadeVolume`, cf.
  /// [fadeVolumeTo]) : SoLoud n'offre pas de courbe. Balaie une position 0→1
  /// (ou 1→0 selon [fadeIn]) et applique [curve] pour obtenir
  /// `gain = level × forme(position)`, piloté par [setVolume] à ~60 fps.
  /// L'appel se termine quand le fondu est fini (≈ [duration]) — remplace le
  /// couple `fadeVolumeTo` + `Future.delayed`. Sort tôt si la voix se termine
  /// en cours de route (plus de handle valide).
  Future<void> fadeEnvelope(
    double level,
    Duration duration, {
    required bool fadeIn,
    FadeCurve curve = FadeCurve.cubic,
  }) async {
    if (!_hasActiveHandle) return;
    final totalMs = duration.inMilliseconds;
    if (totalMs <= 0) {
      setVolume(fadeIn ? level : 0.0);
      return;
    }
    // ~60 fps : automation de volume assez fine pour être inaudible.
    const stepMs = 16;
    final stopwatch = Stopwatch()..start();
    while (true) {
      if (!_hasActiveHandle) return;
      final elapsed = stopwatch.elapsed.inMilliseconds;
      if (elapsed >= totalMs) break;
      final position = fadeIn ? elapsed / totalMs : 1 - elapsed / totalMs;
      setVolume(level * _fadeShape(position, curve));
      await Future<void>.delayed(const Duration(milliseconds: stepMs));
    }
    setVolume(fadeIn ? level : 0.0);
  }

  double _fadeShape(double position, FadeCurve curve) {
    final p = position.clamp(0.0, 1.0);
    switch (curve) {
      case FadeCurve.cubic:
        return p * p * p;
      case FadeCurve.equalPower:
        return math.sin(p * math.pi / 2);
    }
  }

  /// Écoute les changements d'état du lecteur (true = en cours, false = arrêté)
  @override
  Stream<bool> get onPlayerStateChanged => _stateController.stream;

  @override
  Duration get duration {
    try {
      return SoLoud.instance.getLength(_source);
    } catch (e) {
      // `duration` est lu à chaque tap et à chaque rafraîchissement : une fois.
      AudioLoadLog.warnOnce(
        'duration-unavailable',
        'Durée audio indisponible — $e',
      );
      return Duration.zero;
    }
  }

  /// Position actuelle de lecture de la voix courante (0 si aucune active).
  @override
  Duration get position {
    if (!_hasActiveHandle) return Duration.zero;
    return SoLoud.instance.getPosition(_currentHandle!);
  }

  @override
  bool get isPlaying => _handles.isNotEmpty && !_paused;

  @override
  bool get isPaused => _paused && _hasActiveHandle;

  @override
  void dispose() {
    _soundEventsSubscription?.cancel();
    try {
      _stopAllHandles();
      if (_fadingStops.isEmpty) {
        unawaited(SoLoud.instance.disposeSource(_source));
      } else {
        unawaited(_disposeSourceAfterFade(List.of(_fadingStops)));
      }
    } catch (e) {
      AudioLoadLog.warn('Erreur lors du dispose audio : $e');
    }
    _stateController.close();
  }

  /// Libère la source une fois ses voix éteintes, dans la file des chargements :
  /// un même fichier rechargé entre-temps partagerait l'identité de cette
  /// source et serait détruit avec elle. Ne pas remplacer par
  /// `disposeSource(fadeOut:)`, qui laisse passer ce rechargement.
  Future<void> _disposeSourceAfterFade(List<Future<void>> stops) =>
      enqueueSoLoudFileTask(() async {
        try {
          await Future.wait(stops);
          await SoLoud.instance.disposeSource(_source);
        } catch (e) {
          AudioLoadLog.warn('Erreur lors du dispose audio : $e');
        }
      });
}

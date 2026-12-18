import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:path/path.dart' as p;

import 'audio_file_validation.dart';
import 'audio_load_log.dart';

export 'audio_load_log.dart' show isBenignSoLoudLoadSideEffect;

/// File d'attente globale : flutter_soloud est instable sous Windows quand
/// plusieurs [loadMem] partent en parallèle (même fichier ou non).
Future<void>? _loadMemChain;

Future<T> _enqueueLoadMemTask<T>(Future<T> Function() task) {
  _loadMemChain ??= Future<void>.value();
  final run = _loadMemChain!.then((_) => task());
  _loadMemChain = run.then((_) {}, onError: (_) {});
  return run;
}

/// Sérialise une tâche SoLoud qui décode un fichier (ex. extraction de waveform)
/// sur la MÊME file que [loadMem] : deux accès natifs concurrents au moteur
/// (surtout depuis un isolate `compute`) plantent flutter_soloud sous Windows.
Future<T> enqueueSoLoudFileTask<T>(Future<T> Function() task) =>
    _enqueueLoadMemTask(task);

/// Chemin à donner au code natif de SoLoud (`readSamplesFromFile`).
///
/// Dart ouvre sans souci un chemin de 260 caractères ou plus sous Windows (il
/// ajoute lui-même le préfixe `\\?\`), mais le décodeur natif non : le chemin
/// d'un cache profond (bibliothèque + dossiers Drive + titre long) échoue alors
/// avec `NoBackend`, et ni la waveform ni le gain auto ne se calculent. Le
/// préfixe `\\?\` lève la limite ; il exige un chemin absolu, normalisé, en `\`.
/// Hors Windows, le chemin est renvoyé tel quel.
String nativeFilePath(String path) {
  const prefix = r'\\?\';
  if (!Platform.isWindows || path.startsWith(prefix)) return path;
  final full = p.normalize(p.absolute(path));
  return full.startsWith(r'\\')
      ? '${prefix}UNC\\${full.substring(2)}'
      : '$prefix$full';
}

/// Formats décodés par les bibliothèques embarquées, donc partout. AAC/M4A
/// restent exclus : flutter_soloud 5 les confie au décodeur du système, absent
/// de certaines machines (Linux sans FFmpeg, Windows N).
const Set<String> supportedAudioExtensions = {
  '.mp3',
  '.wav',
  '.ogg',
  '.opus',
  '.flac',
};

/// Vrai si [path] porte une extension que le moteur ne sait pas décoder
/// (`.m4a`, `.aac`, `.wma`…). Un chemin sans extension n'est pas jugé : on ne
/// sait rien de lui, mieux vaut ne pas l'accuser à tort.
bool hasUnsupportedAudioExtension(String path) {
  final ext = p.extension(path).toLowerCase();
  return ext.isNotEmpty && !supportedAudioExtensions.contains(ext);
}

/// Charge un fichier audio dans SoLoud via [loadMem].
///
/// Lit les octets côté Dart pour contourner les échecs d'ouverture C++ sur
/// Windows (chemins Unicode, accents, etc.) tout en conservant [LoadMode.memory].
/// Ne propage jamais d'exception SoLoud brute — uniquement [StateError] ou
/// [UnsupportedAudioFormatException] pour les formats non décodables.
///
/// [memKeySuffix] permet d'isoler la source (ex. éditeur de point d'entrée) :
/// sans suffixe, la clé est le chemin absolu — partagée avec les pads préchargés.
Future<AudioSource> loadAudioSourceFromFile(
  File file, {
  String? memKeySuffix,
}) async {
  if (!await file.exists()) {
    throw StateError('Fichier audio introuvable : ${file.path}');
  }

  final path = p.normalize(file.absolute.path);
  final memKey = memKeySuffix != null ? '$path$memKeySuffix' : path;
  final ext = p.extension(path).toLowerCase();
  if (!supportedAudioExtensions.contains(ext)) {
    throw UnsupportedAudioFormatException(ext, path);
  }

  if (isKnownUnloadablePath(path)) {
    throw StateError('Fichier audio déjà signalé illisible : $path');
  }

  final length = await file.length();
  if (length < kMinimumValidAudioFileBytes) {
    markPathUnloadable(path);
    throw StateError(
      'Fichier audio trop petit ou cache tronqué ($length o, '
      'min $kMinimumValidAudioFileBytes o) : $path',
    );
  }

  final Uint8List bytes = await file.readAsBytes();
  if (bytes.length < kMinimumValidAudioFileBytes) {
    markPathUnloadable(path);
    throw StateError('Fichier audio illisible : $path');
  }
  if (!hasPlausibleAudioHeader(bytes)) {
    markPathUnloadable(path);
    throw StateError('Fichier audio invalide (contenu non audio) : $path');
  }

  return _enqueueLoadMemTask(() async {
    try {
      if (!SoLoud.instance.isInitialized) {
        throw StateError('Moteur audio non initialisé : $path');
      }
      return await SoLoud.instance.loadMem(
        memKey,
        bytes,
        mode: LoadMode.memory,
      );
    } on SoLoudCppException catch (e, stack) {
      markPathUnloadable(path);
      AudioLoadLog.loadMemFailed(path: path, error: e, stackTrace: stack);
      throw StateError('Fichier audio illisible ou corrompu : $path ($e)');
    } on StateError {
      rethrow;
    } catch (e, stack) {
      markPathUnloadable(path);
      AudioLoadLog.loadMemFailed(path: path, error: e, stackTrace: stack);
      throw StateError('Fichier audio illisible ou corrompu : $path ($e)');
    }
  });
}

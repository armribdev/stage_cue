import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../features/sampler/domain/entities/board_view.dart';

/// Stratégie réseau de l'application (réglage global dans Paramètres).
///
/// Ne dit rien de l'affichage : masquer les pads injouables relève du Mode
/// Spectacle (`SamplerNotifier.isLiveSessionActive`), pas du réseau
/// ([décision 0037](../../docs/decisions/0037-mode-reseau-binaire-spectacle-masque-les-pads.md)).
enum ConnectivityMode {
  /// Synchronisation Drive et téléchargements à la demande.
  connected,

  /// Travail local : pas de synchro auto ni téléchargement, catalogue complet.
  offline,
}

extension ConnectivityModeUi on ConnectivityMode {
  String get label => switch (this) {
    ConnectivityMode.connected => 'Connecté',
    ConnectivityMode.offline => 'Hors ligne',
  };

  String get description => switch (this) {
    ConnectivityMode.connected =>
      'Synchronisation Drive et téléchargements actifs.',
    ConnectivityMode.offline =>
      'Aucune synchro ni téléchargement : seuls les sons déjà en cache local '
          'sont jouables.',
  };

  String get storageKey => switch (this) {
    ConnectivityMode.connected => 'connected',
    ConnectivityMode.offline => 'offline',
  };

  /// `live_offline` (ancien troisième mode, retiré par la décision 0037) et
  /// toute valeur inconnue retombent sur [ConnectivityMode.offline] : même
  /// réseau coupé qu'avant, sans rien tirer sur Drive à l'insu de l'utilisateur.
  static ConnectivityMode fromStorageKey(String? raw) => switch (raw) {
    'connected' => ConnectivityMode.connected,
    _ => ConnectivityMode.offline,
  };
}

/// Préférences applicatives persistées hors Drift (réglages sampler, etc.).
class AppPreferences extends ChangeNotifier {
  static const _subdir = '.stagecue';
  static const _fileName = 'app_preferences.json';
  static const _keyAutoDownloadPadSounds = 'auto_download_pad_sounds';
  static const _keyAutoDownloadDriveByDefault =
      'auto_download_drive_by_default';
  static const _keyConnectivityMode = 'connectivity_mode';
  static const _keyCueOutputDeviceId = 'cue_output_device_id';
  static const _keyWindowsFullScreen = 'windows_full_screen';
  static const _keyPadHotkeys = 'pad_hotkeys';
  static const _keyBoardView = 'board_view';

  bool _autoDownloadPadSounds = true;
  bool _autoDownloadDriveByDefault = true;
  ConnectivityMode _connectivityMode = ConnectivityMode.offline;
  String? _cueOutputDeviceId;
  bool _isWindowsFullScreen = false;
  // padId → keyId d'avant la v55 : les touches vivent désormais sur le pad, en
  // base (décision 0054). Lu une dernière fois pour être recopié, puis effacé.
  Map<int, int> _legacyPadHotkeys = {};
  // Dernière vue choisie, commune à tous les boards de cet appareil (un goût
  // d'affichage, local-only). Une scène qui n'a pas cette vue affiche la sienne.
  BoardView _boardView = BoardView.grid;
  bool _loaded = false;

  /// Télécharge automatiquement les sons ajoutés à un pad (si Drive connecté).
  bool get autoDownloadPadSounds => _autoDownloadPadSounds;

  /// Active le téléchargement auto sur chaque nouvelle bibliothèque Drive liée.
  bool get autoDownloadDriveByDefault => _autoDownloadDriveByDefault;

  /// Mode réseau choisi par l'utilisateur (Paramètres).
  ConnectivityMode get connectivityMode => _connectivityMode;

  /// Périphérique de sortie de pré-écoute (cue), ou `null` pour « défaut
  /// système ». Utilisé sur Windows pour router les auditions vers un casque
  /// séparé pendant que la sortie « salle » reste sur le device par défaut.
  String? get cueOutputDeviceId => _cueOutputDeviceId;

  /// Plein écran voulu pour la fenêtre Windows. Source de vérité : `SoundboardApp`
  /// l'observe et met la fenêtre en conformité (réglage Paramètres, F11), puis
  /// le rétablit à la réouverture de l'app.
  bool get isWindowsFullScreen => _isWindowsFullScreen;

  /// Touches que ce fichier gardait avant la v55, par id de pad : à recopier en
  /// base (`SoundRepository.importLegacyPadHotkeys`) puis à effacer par
  /// [clearLegacyPadHotkeys]. Vide une fois la reprise faite.
  Map<int, int> get legacyPadHotkeys => Map.unmodifiable(_legacyPadHotkeys);

  /// Dernière vue choisie pour afficher un board.
  BoardView get boardView => _boardView;

  /// Synchro Drive automatique (push débouncé, pull au lancement).
  bool get allowsNetworkSync => _connectivityMode == ConnectivityMode.connected;

  /// Téléchargements à la demande (pads, prefetch, préparation plateau).
  /// Le Mode Spectacle les coupe en plus, voir `SamplerNotifier`.
  bool get allowsSoundDownload =>
      _connectivityMode == ConnectivityMode.connected;

  Future<void> load() async {
    if (_loaded) return;
    final file = await _preferencesFile();
    if (await file.exists()) {
      try {
        final data =
            jsonDecode(await file.readAsString()) as Map<String, dynamic>;
        // Clé absente → défaut activé (true), valeur persistée respectée sinon.
        _autoDownloadPadSounds =
            (data[_keyAutoDownloadPadSounds] as bool?) ?? true;
        _autoDownloadDriveByDefault =
            (data[_keyAutoDownloadDriveByDefault] as bool?) ?? true;
        _connectivityMode = ConnectivityModeUi.fromStorageKey(
          data[_keyConnectivityMode] as String?,
        );
        _cueOutputDeviceId = data[_keyCueOutputDeviceId] as String?;
        _isWindowsFullScreen = (data[_keyWindowsFullScreen] as bool?) ?? false;
        _boardView = BoardView.fromStorageKey(data[_keyBoardView] as String?);
        final hotkeysRaw = data[_keyPadHotkeys] as Map<String, dynamic>?;
        if (hotkeysRaw != null) {
          _legacyPadHotkeys = {
            for (final entry in hotkeysRaw.entries)
              if (int.tryParse(entry.key) case final padId?)
                if (entry.value is int) padId: entry.value as int,
          };
        }
      } catch (_) {
        // Fichier corrompu : valeurs par défaut.
      }
    }
    _loaded = true;
  }

  Future<void> setAutoDownloadPadSounds(bool value) async {
    if (_autoDownloadPadSounds == value) return;
    _autoDownloadPadSounds = value;
    notifyListeners();
    await _save();
  }

  Future<void> setAutoDownloadDriveByDefault(bool value) async {
    if (_autoDownloadDriveByDefault == value) return;
    _autoDownloadDriveByDefault = value;
    notifyListeners();
    await _save();
  }

  Future<void> setConnectivityMode(ConnectivityMode value) async {
    if (_connectivityMode == value) return;
    _connectivityMode = value;
    notifyListeners();
    await _save();
  }

  /// Choisit le device de pré-écoute (`null` = défaut système).
  Future<void> setCueOutputDeviceId(String? value) async {
    if (_cueOutputDeviceId == value) return;
    _cueOutputDeviceId = value;
    notifyListeners();
    await _save();
  }

  /// Choisit le plein écran de la fenêtre Windows (Paramètres, F11).
  Future<void> setWindowsFullScreen(bool value) async {
    if (_isWindowsFullScreen == value) return;
    _isWindowsFullScreen = value;
    notifyListeners();
    await _save();
  }

  /// Choisit la vue d'affichage des boards.
  Future<void> setBoardView(BoardView value) async {
    if (_boardView == value) return;
    _boardView = value;
    notifyListeners();
    await _save();
  }

  /// Efface les touches d'avant la v55, une fois recopiées en base.
  Future<void> clearLegacyPadHotkeys() async {
    if (_legacyPadHotkeys.isEmpty) return;
    _legacyPadHotkeys = {};
    await _save();
  }

  /// Bascule le mode sans persistance (tests unitaires).
  @visibleForTesting
  void debugSetConnectivityMode(ConnectivityMode value) {
    if (_connectivityMode == value) return;
    _connectivityMode = value;
    notifyListeners();
  }

  Future<File> _preferencesFile() async {
    final docs = await getApplicationSupportDirectory();
    final dir = Directory(p.join(docs.path, _subdir));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return File(p.join(dir.path, _fileName));
  }

  Future<void> _save() async {
    final file = await _preferencesFile();
    await file.writeAsString(
      jsonEncode({
        _keyAutoDownloadPadSounds: _autoDownloadPadSounds,
        _keyAutoDownloadDriveByDefault: _autoDownloadDriveByDefault,
        _keyConnectivityMode: _connectivityMode.storageKey,
        _keyCueOutputDeviceId: _cueOutputDeviceId,
        _keyWindowsFullScreen: _isWindowsFullScreen,
        _keyBoardView: _boardView.name,
        // Gardé tant que la reprise en base n'est pas faite : l'effacer ici
        // perdrait les touches si l'app se fermait entre-temps.
        if (_legacyPadHotkeys.isNotEmpty)
          _keyPadHotkeys: {
            for (final entry in _legacyPadHotkeys.entries)
              entry.key.toString(): entry.value,
          },
      }),
    );
  }
}

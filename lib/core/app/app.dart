import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:win32/win32.dart' as win32;
import 'package:window_manager/window_manager.dart';
import '../audio/audio_load_log.dart';
import '../audio/soloud_engine.dart';
import '../logging/app_log.dart';
import '../logging/log_session.dart';
import '../logging/log_sink.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../update/app_update_checker.dart';
import '../update/app_update_info.dart';
import '../update/app_update_installer.dart';
import '../update/update_flow.dart';
import '../update/update_log.dart';
import '../utils/app_snackbar.dart';
import '../utils/app_toast_host.dart';
import '../utils/layout_utils.dart';
import '../../features/sampler/presentation/screens/sampler_screen.dart';
import 'app_services.dart';
import 'audio_engine_unavailable_screen.dart';

class SoundboardApp extends StatefulWidget {
  final AppServices services;

  /// Erreur d'init SoLoud au démarrage — `null` si le moteur est prêt.
  /// Affiche un écran bloquant avec retry tant que non résolu.
  final Object? audioEngineInitError;

  const SoundboardApp({
    super.key,
    required this.services,
    this.audioEngineInitError,
  });

  @override
  State<SoundboardApp> createState() => _SoundboardAppState();
}

class _SoundboardAppState extends State<SoundboardApp>
    with WindowListener, WidgetsBindingObserver {
  static bool get _isWindowsDesktop => !kIsWeb && Platform.isWindows;

  /// Le `context` de ce State est **au-dessus** du `MaterialApp`, donc sans
  /// Navigator : un dialogue ouvert depuis lui lève « Null check operator ».
  /// Le contexte du Navigator, lui, est valide pour `showAppDialog`.
  final _navigatorKey = GlobalKey<NavigatorState>();

  /// Bornes de la fenêtre avant passage en plein écran — `null` hors plein
  /// écran. Sert à restaurer taille/position exactes à la sortie.
  Rect? _boundsBeforeFullScreen;

  /// Style Win32 (`GWL_STYLE`) avant retrait de `WS_THICKFRAME`/
  /// `WS_MAXIMIZEBOX` — à restaurer à la sortie du plein écran.
  int? _windowStyleBeforeFullScreen;

  /// La fenêtre était-elle déjà maximisée avant le passage en plein écran ?
  /// Si non, on la maximise nous-mêmes avant le reste (voir `_enterFullScreen`)
  /// et on la restaure en sortant.
  bool _wasMaximizedBeforeFullScreen = false;

  /// Une transition plein écran est en cours (voir `_applyFullScreenPreference`).
  bool _isApplyingFullScreen = false;

  /// Erreur SoLoud courante — `null` une fois le moteur prêt (démarrage ou retry).
  Object? _audioEngineError;

  bool _isRetryingAudioEngine = false;

  StreamSubscription<void>? _audioOutputFailures;

  /// Évite de journaliser deux fois la même mise en arrière-plan : Windows
  /// enchaîne `hidden` puis `paused`, et `resumed` revient aussi après un simple
  /// alt-tab (`inactive`) sans qu'il y ait eu d'arrière-plan.
  bool _isBackgrounded = false;

  @override
  void initState() {
    super.initState();
    _audioEngineError = widget.audioEngineInitError;
    _audioOutputFailures = audioOutputStartFailures.listen(
      (_) => _onAudioOutputStartFailed(),
    );
    WidgetsBinding.instance.addObserver(this);
    if (_isWindowsDesktop) {
      HardwareKeyboard.instance.addHandler(_handleKeyEvent);
      windowManager.addListener(this);
      // Rouvre l'app dans le dernier état plein écran/fenêtré connu, puis suit
      // le réglage (Paramètres, F11).
      widget.services.appPreferences.addListener(_onPreferencesChanged);
      unawaited(_applyFullScreenPreference());
      // Pas de check update tant que l'audio est mort : on priorise le retry.
      if (_audioEngineError == null) {
        unawaited(_maybeCheckForUpdateOnLaunch());
      } else {
        UpdateLog.info(
          'Vérification de mise à jour reportée : moteur audio HS.',
        );
      }
    }
  }

  /// Affiché aussi en Mode Spectacle : sans ce message, un pad déclenché paraît
  /// jouer alors que rien ne sort.
  void _onAudioOutputStartFailed() {
    AudioLoadLog.outputStartFailed();
    if (!mounted) return;
    AppSnackBar.show(
      context,
      'Aucun son ne sort : le périphérique audio ne démarre pas. '
      'Vérifiez la sortie choisie dans le système.',
      severity: AppToastSeverity.error,
      duration: const Duration(seconds: 10),
    );
  }

  Future<void> _retryAudioEngine() async {
    if (_isRetryingAudioEngine) return;
    setState(() => _isRetryingAudioEngine = true);
    try {
      await initSoLoudEngine();
      if (!mounted) return;
      setState(() {
        _audioEngineError = null;
        _isRetryingAudioEngine = false;
      });
      if (_isWindowsDesktop) {
        unawaited(_maybeCheckForUpdateOnLaunch());
      }
    } catch (e, stack) {
      AudioLoadLog.engineInitFailed(e, stack);
      if (!mounted) return;
      setState(() {
        _audioEngineError = e;
        _isRetryingAudioEngine = false;
      });
    }
  }

  /// Vrai pendant le Mode Spectacle (même signal que la veille Drive : voir
  /// `SyncController.isAutoSyncPaused`). Une mise à jour ferme l'app : elle ne
  /// se propose jamais en pleine représentation (ADR 0053).
  bool get _isLiveMode => widget.services.syncController.isAutoSyncPaused;

  /// Vérifie la dernière release à chaque lancement (un seul appel GitHub). Ne
  /// fait jamais qu'informer — jamais de téléchargement ni d'installation sans
  /// clic explicite sur l'action du toast (voir [runUpdateFlow]).
  Future<void> _maybeCheckForUpdateOnLaunch() async {
    unawaited(AppUpdateInstaller().reportPreviousInstall());

    AppUpdateInfo? update;
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      update = await AppUpdateChecker().checkForUpdate(
        currentVersion: packageInfo.version,
      );
    } catch (e) {
      UpdateLog.checkFailed(e);
      return;
    }

    if (update == null) return;
    if (!mounted) {
      UpdateLog.warn(
        'Version ${update.version} disponible mais l\'app n\'est plus affichée '
        '— notification abandonnée.',
      );
      return;
    }
    final info = update;
    if (_isLiveMode) {
      UpdateLog.skippedInLiveMode(info.version);
      return;
    }
    UpdateLog.info('Notification de la version ${info.version} affichée.');
    AppSnackBar.show(
      context,
      'Version ${info.version} disponible',
      action: AppToastAction(
        label: 'Mettre à jour',
        onPressed: () {
          // Le Mode Spectacle a pu démarrer pendant les 10 s du toast : le
          // clic ne doit pas fermer l'app en pleine représentation.
          if (_isLiveMode) {
            UpdateLog.skippedInLiveMode(info.version);
            if (mounted) {
              AppSnackBar.show(
                context,
                'Mode Spectacle actif — mise à jour à faire après la '
                'représentation.',
              );
            }
            return;
          }
          final navigatorContext = _navigatorKey.currentContext;
          if (navigatorContext == null) {
            UpdateLog.warn(
              'Mise à jour ${info.version} demandée mais aucun Navigator '
              'disponible — dialogue non ouvert.',
            );
            return;
          }
          UpdateLog.info('Mise à jour ${info.version} demandée.');
          unawaited(runUpdateFlow(navigatorContext, info));
        },
      ),
      duration: const Duration(seconds: 10),
    );
  }

  /// Retour au premier plan : c'est le moment le plus probable où Drive a bougé
  /// sans nous (fichiers déposés depuis un navigateur ou un téléphone). On ne
  /// fait que rapporter l'état — l'anti-rebond, le Mode Spectacle et le verrou
  /// de passe sont du ressort d'`AutoSyncCoordinator`.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final coordinator = widget.services.autoSyncCoordinator;
    switch (state) {
      case AppLifecycleState.resumed:
        if (_isBackgrounded) {
          _isBackgrounded = false;
          AppLog.info(
            'App revenue au premier plan — veille Drive réactivée '
            '(sonde immédiate).',
          );
        }
        coordinator.onAppResumed();
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        if (!_isBackgrounded) {
          _isBackgrounded = true;
          // Explique pourquoi la veille Drive ne fait plus rien (ADR 0022) :
          // sans cette ligne, une synchro « qui ne s'est pas faite » pendant un
          // alt-tab prolongé est indiscernable d'une panne.
          AppLog.info(
            'App passée en arrière-plan (${state.name}) — veille Drive muette '
            'jusqu\'au retour au premier plan.',
          );
        }
        // Le process peut être tué à tout moment une fois en arrière-plan.
        unawaited(LogSink.flush());
        coordinator.onAppBackgrounded();
      case AppLifecycleState.inactive:
        // Desktop : la fenêtre a seulement perdu le focus (alt-tab) — souvent
        // pour aller justement déposer des fichiers sur Drive. La veille
        // continue de tourner.
        break;
    }
  }

  /// Fermeture demandée par le système (croix de fenêtre, Alt+F4, arrêt de
  /// session) : vide le journal et pose le marqueur d'arrêt propre.
  @override
  Future<ui.AppExitResponse> didRequestAppExit() async {
    await _shutdownLog('didRequestAppExit');
    return ui.AppExitResponse.exit;
  }

  Future<void> _shutdownLog(String source) async {
    AppLog.info('Fermeture de l\'application ($source).');
    try {
      await LogSink.shutdown();
    } finally {
      LogSession.markCleanExit();
    }
  }

  @override
  void dispose() {
    unawaited(_audioOutputFailures?.cancel());
    WidgetsBinding.instance.removeObserver(this);
    if (_isWindowsDesktop) {
      HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
      windowManager.removeListener(this);
      widget.services.appPreferences.removeListener(_onPreferencesChanged);
      // Filet de sécurité si l'app se ferme pendant le plein écran : la barre
      // des tâches Windows ne doit pas rester masquée après coup.
      if (_boundsBeforeFullScreen != null) {
        _setWindowsTaskbarVisible(true);
      }
    }
    widget.services.dispose();
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.f11) {
      final prefs = widget.services.appPreferences;
      unawaited(prefs.setWindowsFullScreen(!prefs.isWindowsFullScreen));
      return true;
    }
    return false;
  }

  // La barre des tâches doit réapparaître dès que la fenêtre perd le focus
  // (Alt-Tab, touche Windows) — sinon Explorer la restaure lui-même dans un
  // état visuellement cassé (transparente) puisqu'on l'avait masquée à la
  // main. On la re-masque au retour du focus si toujours en plein écran.
  @override
  void onWindowBlur() {
    if (_boundsBeforeFullScreen != null) {
      _setWindowsTaskbarVisible(true);
    }
  }

  @override
  void onWindowFocus() {
    if (_boundsBeforeFullScreen != null) {
      _setWindowsTaskbarVisible(false);
    }
  }

  void _onPreferencesChanged() => unawaited(_applyFullScreenPreference());

  /// Met la fenêtre en conformité avec `isWindowsFullScreen`. Un seul passage à
  /// la fois : si le réglage rebascule pendant une transition, la boucle
  /// rattrape l'état final au lieu d'empiler des transitions concurrentes.
  Future<void> _applyFullScreenPreference() async {
    if (_isApplyingFullScreen) return;
    _isApplyingFullScreen = true;
    final prefs = widget.services.appPreferences;
    var changed = false;
    try {
      while (prefs.isWindowsFullScreen != (_boundsBeforeFullScreen != null)) {
        if (prefs.isWindowsFullScreen) {
          await _enterFullScreen();
        } else {
          await _exitFullScreen();
        }
        changed = true;
      }
    } catch (e) {
      // La fenêtre n'a pas suivi : on aligne le réglage sur l'état réel plutôt
      // que de retenter à chaque lancement.
      AppLog.warn('Bascule plein écran impossible : $e');
      await prefs.setWindowsFullScreen(_boundsBeforeFullScreen != null);
    } finally {
      _isApplyingFullScreen = false;
    }
    if (changed && mounted) setState(() {});
  }

  Future<void> _quitApp() async {
    await windowManager.close();
  }

  // On évite `windowManager.setFullScreen` : sa restauration native sous
  // Windows ne redimensionne pas toujours la vue Flutter enfant quand la
  // fenêtre n'était pas maximisée avant le passage en plein écran (le
  // rattrapage interne du plugin n'est déclenché que dans le cas maximisé →
  // voir windows/window_manager.cpp de la dépendance, ForceChildRefresh
  // appelé uniquement sur SIZE_MAXIMIZED/SIZE_RESTORED). On étend donc la
  // fenêtre nous-mêmes aux bornes du moniteur, ce qui passe toujours par un
  // SetWindowPos explicite avec une vraie taille.
  Future<void> _enterFullScreen() async {
    final hwnd = _mainWindowHandle();
    final bounds = await windowManager.getBounds();
    // Sans passer par l'état maximisé d'abord, la fenêtre garde l'ombre
    // portée / bordure de redimensionnement invisible que DWM dessine autour
    // des fenêtres WS_THICKFRAME en état restauré — visible en plein écran
    // comme un liseré sur les bords. Une fenêtre maximisée n'a pas cette
    // marge (Windows la retire nativement), donc on maximise d'abord.
    _wasMaximizedBeforeFullScreen = await windowManager.isMaximized();
    if (!_wasMaximizedBeforeFullScreen) {
      await windowManager.maximize();
    }
    await windowManager.setTitleBarStyle(
      TitleBarStyle.hidden,
      windowButtonVisibility: false,
    );
    // Tant que la fenêtre garde WS_THICKFRAME/WS_MAXIMIZEBOX, Windows la
    // re-snap silencieusement sur la zone de travail (moniteur moins barre
    // des tâches) dès qu'elle couvre exactement les bornes du moniteur —
    // d'où le trou à la hauteur de la barre. On retire ces styles avant
    // de redimensionner, comme le fait le SetFullScreen natif du plugin.
    if (hwnd != null) {
      final style = win32.GetWindowLongPtr(hwnd, win32.GWL_STYLE).value;
      _windowStyleBeforeFullScreen = style;
      win32.SetWindowLongPtr(
        hwnd,
        win32.GWL_STYLE,
        style & ~(win32.WS_THICKFRAME | win32.WS_MAXIMIZEBOX),
      );
      _forceFrameRefresh(hwnd);
    }
    await windowManager.setBounds(_primaryMonitorBounds());
    _setWindowsTaskbarVisible(false);
    _boundsBeforeFullScreen = bounds;
  }

  Future<void> _exitFullScreen() async {
    final hwnd = _mainWindowHandle();
    final bounds = _boundsBeforeFullScreen!;
    _boundsBeforeFullScreen = null;
    _setWindowsTaskbarVisible(true);
    final style = _windowStyleBeforeFullScreen;
    if (hwnd != null && style != null) {
      win32.SetWindowLongPtr(hwnd, win32.GWL_STYLE, style);
      _forceFrameRefresh(hwnd);
      _windowStyleBeforeFullScreen = null;
    }
    if (!_wasMaximizedBeforeFullScreen) {
      await windowManager.unmaximize();
    }
    await windowManager.setBounds(bounds);
    await windowManager.setTitleBarStyle(TitleBarStyle.normal);
  }

  win32.HWND? _mainWindowHandle() {
    return using((arena) {
      final hwnd = win32.FindWindow(
        arena.pcwstr('FLUTTER_RUNNER_WIN32_WINDOW'),
        null,
      ).value;
      return hwnd.address == 0 ? null : hwnd;
    });
  }

  /// Recalcule la zone non cliente après un changement de style (`GWL_STYLE`)
  /// sans déplacer/redimensionner la fenêtre — requis par Win32 pour que le
  /// nouveau style prenne effet visuellement.
  void _forceFrameRefresh(win32.HWND hwnd) {
    win32.SetWindowPos(
      hwnd,
      null,
      0,
      0,
      0,
      0,
      win32.SWP_NOMOVE |
          win32.SWP_NOSIZE |
          win32.SWP_NOZORDER |
          win32.SWP_FRAMECHANGED,
    );
  }

  // Bornes complètes du moniteur principal (`rcMonitor`, pas `rcWork` —
  // celui-ci exclut la zone de la barre des tâches, ce qui laissait un trou
  // à l'écran une fois la barre masquée). On interroge Win32 directement
  // plutôt que `screen_retriever` : son calcul de `Display.size` soustrait
  // la position de la zone de travail au lieu d'utiliser `rcMonitor` telle
  // quelle, ce qui rognait la hauteur disponible.
  Rect _primaryMonitorBounds() {
    final monitor = win32.MonitorFromWindow(
      win32.GetDesktopWindow(),
      win32.MONITOR_DEFAULTTOPRIMARY,
    );
    final info = calloc<win32.MONITORINFO>();
    try {
      info.ref.cbSize = sizeOf<win32.MONITORINFO>();
      win32.GetMonitorInfo(monitor, info);
      final rect = info.ref.rcMonitor;
      final devicePixelRatio = windowManager.getDevicePixelRatio();
      return Rect.fromLTRB(
        rect.left / devicePixelRatio,
        rect.top / devicePixelRatio,
        rect.right / devicePixelRatio,
        rect.bottom / devicePixelRatio,
      );
    } finally {
      calloc.free(info);
    }
  }

  // `window_manager` n'a pas d'API pour masquer la barre des tâches elle-même
  // (`setSkipTaskbar` ne fait que retirer l'icône de la barre, pas la barre) —
  // appel Win32 direct sur la fenêtre `Shell_TrayWnd` de l'explorateur.
  void _setWindowsTaskbarVisible(bool visible) {
    using((arena) {
      final hwnd = win32.FindWindow(arena.pcwstr('Shell_TrayWnd'), null).value;
      if (hwnd.address != 0) {
        win32.ShowWindow(hwnd, visible ? win32.SW_SHOW : win32.SW_HIDE);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Stage Cue - Soundboard',
      theme: AppTheme.darkTheme,
      builder: (context, child) {
        final theme = Theme.of(context);
        // Échelle typographique réduite sur poste desktop (souris/clavier,
        // distance de lecture normale) — les tailles pensées tactile/mobile
        // paraissent surdimensionnées. Un seul point d'ajustement pour tout
        // l'arbre plutôt qu'un facteur par écran.
        final textTheme = context.prefersDesktopUi
            ? theme.textTheme.apply(
                fontSizeFactor: AppTypography.desktopFontScale,
              )
            : theme.textTheme;
        return Theme(
          data: theme.copyWith(textTheme: textTheme),
          // Hôte des toasts au-dessus du Navigator : visibles sur toutes les
          // routes, modales comprises (voir [AppToastHost]).
          child: AppToastHost(child: child!),
        );
      },
      home: _audioEngineError != null
          ? AudioEngineUnavailableScreen(
              error: _audioEngineError!,
              isRetrying: _isRetryingAudioEngine,
              onRetry: () => unawaited(_retryAudioEngine()),
            )
          : SamplerScreen(
              services: widget.services,
              onQuitApp: _isWindowsDesktop && _boundsBeforeFullScreen != null
                  ? () => unawaited(_quitApp())
                  : null,
            ),
    );
  }
}

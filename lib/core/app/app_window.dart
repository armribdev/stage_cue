import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart' as win32;
import 'package:window_manager/window_manager.dart';

/// La fenêtre native de l'app, **sous Windows uniquement** : ailleurs, le socle
/// natif de `window_manager` n'est pas embarqué (`skip_platforms` dans
/// `pubspec.yaml`) et tout appel lèverait. À l'appelant de tester la plateforme.
///
/// Le plein écran est celui du système, voir
/// docs/decisions/0057-plein-ecran-windows-natif.md.
abstract final class AppWindow {
  static Window? _window;

  /// Faux aussi tant que la fenêtre n'a pas été trouvée.
  static bool get isFullScreen => _find()?.isFullScreen ?? false;

  /// Lève si la fenêtre est introuvable ou n'a pas suivi.
  static void setFullScreen(bool value) {
    final window = _find();
    if (window == null) throw StateError('fenêtre de l\'app introuvable');
    window.isFullScreen = value;
    if (window.isFullScreen != value) {
      throw StateError('la fenêtre a refusé le changement');
    }
  }

  /// Ferme la fenêtre comme sa croix : `didRequestAppExit` est appelé d'abord.
  static Future<void> close() async {
    if (!(_find()?.close() ?? false)) {
      throw StateError('fermeture de la fenêtre impossible');
    }
  }

  /// `WindowManager.getCurrent()` ne voit que la fenêtre active, or celle de
  /// l'app est encore masquée quand le plein écran mémorisé est rétabli au
  /// lancement. On la cherche donc par sa classe, en se limitant à notre
  /// processus : toutes les apps Flutter utilisent la même classe.
  static Window? _find() {
    final known = _window;
    if (known != null) return known;
    return using((arena) {
      final className = arena.pcwstr('FLUTTER_RUNNER_WIN32_WINDOW');
      final processId = arena<Uint32>();
      win32.HWND? previous;
      while (true) {
        final hwnd = win32.FindWindowEx(null, previous, className, null).value;
        if (hwnd.address == 0) return null;
        win32.GetWindowThreadProcessId(hwnd, processId);
        if (processId.value == pid) {
          return _window = Window.createWithNativeWindow(
            Pointer<Void>.fromAddress(hwnd.address),
          );
        }
        previous = hwnd;
      }
    });
  }
}

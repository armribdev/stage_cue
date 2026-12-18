import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stage_cue/core/app/app_window.dart';

/// `flutter test` n'a pas de fenêtre : seul le cas « introuvable » se vérifie
/// ici, y compris quand une autre app Flutter est ouverte sur la machine (même
/// classe de fenêtre, autre processus). Le reste se vérifie à l'écran (ADR 0057).
void main() {
  test('sans fenêtre à nous, ne pilote celle de personne', () async {
    expect(AppWindow.isFullScreen, isFalse);
    expect(() => AppWindow.setFullScreen(true), throwsStateError);
    await expectLater(AppWindow.close(), throwsStateError);
  }, skip: Platform.isWindows ? false : 'AppWindow est propre à Windows');
}

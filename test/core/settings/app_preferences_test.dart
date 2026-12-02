import 'package:flutter_test/flutter_test.dart';
import 'package:stage_cue/core/settings/app_preferences.dart';

// Ce fichier touche le disque via `path_provider`, indisponible sans mock de
// plateforme en `flutter test` : on ne teste ici que ce qui reste en mémoire.
void main() {
  group('AppPreferences.legacyPadHotkeys', () {
    test("aucune touche d'avant la v55 par défaut", () {
      expect(AppPreferences().legacyPadHotkeys, isEmpty);
    });

    test('effacer sans rien à effacer ne touche pas au disque', () async {
      // Vide : `clearLegacyPadHotkeys` rend la main avant `_save()`, donc avant
      // `path_provider`. Un appel qui y passerait lèverait ici.
      await AppPreferences().clearLegacyPadHotkeys();
    });

    test('renvoie une map non modifiable', () {
      expect(
        () => AppPreferences().legacyPadHotkeys[2] = 200,
        throwsUnsupportedError,
      );
    });
  });
}

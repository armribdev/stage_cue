# 0057 — Plein écran Windows : celui de `window_manager` 0.7, plus de montage Win32 maison

**Statut :** acceptée
**Date :** 2026-12-18

## Contexte

[0015](0015-plein-ecran-windows-manuel.md) montait le plein écran à la main parce que `window_manager` 0.5.2 ne redimensionnait pas la vue Flutter en sortant du plein écran depuis une fenêtre non maximisée. La version 0.7 est une réécriture sur un autre socle natif (`cnativeapi`). Le montage manuel n'y survit pas, d'après la lecture de ce socle : `SetBounds` y sort d'abord la fenêtre de l'état maximisé, et le contenu d'une fenêtre maximisée sans barre de titre est calé sur la zone de travail. En revanche, son plein écran couvre le moniteur entier et renvoie lui-même la taille finale à la vue Flutter.

## Décision

Utiliser le plein écran natif (`Window.isFullScreen`), piloté par `AppWindow` (`lib/core/app/app_window.dart`), seul fichier autorisé à importer `window_manager` ; la barre des tâches n'est plus masquée par l'app, Windows la place derrière une fenêtre plein écran active.

Vérifié dans une app de test sous Windows 11 (un seul écran, échelle 100 %) avec ce même `AppWindow` : plein écran au lancement (fenêtre encore masquée), depuis une fenêtre normale et depuis une fenêtre maximisée. La fenêtre couvre le moniteur, la vue Flutter suit, les bornes d'origine reviennent, et la barre des tâches est recouverte dès que la fenêtre est au premier plan.

## Alternatives écartées

- **`package:window_manager/legacy.dart`** (ancienne API) — dépréciée d'emblée et promise à la suppression, et `setBounds` y a le nouveau comportement : le montage manuel serait cassé quand même.
- **Rester en 0.5** — le développement se poursuit sur la nouvelle base ; on garderait un montage fragile sur une version qui ne bouge plus.
- **Retirer `window_manager` et tout faire en Win32** — moins de code natif embarqué, mais il faudrait garder et tester nous-mêmes le montage fragile de 0015.

## Conséquences

- `cnativeapi` compile son C++ sur chaque plateforme visée. `hooks.user_defines.cnativeapi.skip_platforms` (`pubspec.yaml`) l'exclut partout sauf sous Windows : un appel à `AppWindow` ailleurs lève. Ne pas retirer cette liste, et ne pas importer `window_manager` hors d'`app_window.dart` (`test/architecture_test.dart`).
- La fenêtre se cherche par sa classe **et** par processus : toutes les apps Flutter partagent la même classe. `WindowManager.getCurrent()` ne convient pas, il ignore une fenêtre encore masquée au lancement.
- La bascule redimensionne la vue Flutter avant de rendre la main : l'appeler hors d'un `build` (`Timer.run` dans `SoundboardApp`).
- Le plein écran se fait désormais sur l'écran où se trouve la fenêtre, et non plus toujours sur l'écran principal.
- Ne plus masquer `Shell_TrayWnd` : un arrêt brutal laissait l'utilisateur sans barre des tâches.

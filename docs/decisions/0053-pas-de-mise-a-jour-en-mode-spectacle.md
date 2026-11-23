# 0053 — Pas de mise à jour proposée en Mode Spectacle

**Statut :** acceptée (amende 0052)
**Date :** 2026-11-23

## Contexte

Après « Installer », l'app lance l'installeur puis se ferme d'elle-même 2 s plus tard, sans autre confirmation ([0037](0037-mise-a-jour-par-fermeture-de-l-app-sans-appmutex.md), [0052](0052-notification-permanente-pour-la-mise-a-jour.md)). Rien dans `lib/core/update` ne consultait le Mode Spectacle : un clic sur le toast « Mettre à jour » pendant une représentation aurait coupé le son. L'ADR 0052 notait ce risque sans le traiter.

## Décision

Le Mode Spectacle écarte la mise à jour, à deux moments, via `_isLiveMode` (`SoundboardApp`, lu dans `SyncController.isAutoSyncPaused`, le même signal que la veille Drive) :

- **au contrôle de lancement** : une version trouvée n'est pas annoncée (le toast n'apparaît pas) ;
- **au clic sur le toast** : si le Mode Spectacle a démarré pendant ses 10 s, `runUpdateFlow` n'est pas appelé et un message l'explique.

Chaque refus est journalisé (`UpdateLog.skippedInLiveMode`, canal `StageCue.Update`).

## Alternatives écartées

- **Une seconde action « Installer et redémarrer » une fois le fichier téléchargé** (pistée par 0052) — alourdit le flux courant pour un risque qu'une simple garde supprime.
- **Garde dans `runUpdateFlow`** — il n'a pas accès aux services ; elle serait passée en paramètre depuis l'unique appelant, pour le même résultat.
- **Reproposer à la sortie du Mode Spectacle** — le contrôle n'a lieu qu'au lancement : la mise à jour se reproposera au lancement suivant.

## Conséquences

- Au lancement, le Mode Spectacle est presque toujours inactif (il se démarre depuis l'écran) : la garde du contrôle ne joue que sur un réseau lent, celle du clic sur la fenêtre de 10 s du toast.
- Une mise à jour manquée en Mode Spectacle n'est pas reproposée avant le prochain lancement.
- Tout nouveau point d'entrée vers `runUpdateFlow` doit appliquer la même garde.
- Pas de test automatique : `SoundboardApp` n'a pas de test d'intégration.

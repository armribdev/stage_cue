# 0055 — Vue « Libre » : une grille à cellules où chaque pad se pose où l'on veut

**Statut :** acceptée (amende 0054)
**Date :** 2026-12-02

## Contexte

La 0054 annonçait « un troisième type » de vue et notait, parmi ses alternatives
écartées, la table `board_layouts(board_id, kind)` : *à reprendre le jour où une
vue exigera des données propres*. La vue « Libre » est ce cas : une scène choisit
la taille d'une grille (colonnes × lignes) et pose chaque pad sur la cellule de
son choix, sans que la grille classique (rangées, ordre) ni le clavier (touches)
ne s'en mêlent.

## Décision

- Nouvelle valeur `BoardView.free`. La scène porte la **taille** de sa grille
  libre : `sound_boards.free_cols` / `free_rows` (v56, 6 × 4 par défaut, bornées
  à 1–12 par `kFreeGridMin` / `kFreeGridMax`). Chaque pad porte **sa place** :
  `pads.free_col` / `free_row` (nullables, v56), toujours ensemble — `null` = pas
  posé.
- Un pad occupe **une seule cellule** (1 × 1), une cellule n'a qu'un pad : poser
  sur une cellule occupée **échange** les deux, comme sur le clavier (0050).
- Un pad non posé n'apparaît pas dans la grille mais dans la **réserve**, une
  colonne à droite de la grille où ils sont empilés dans l'ordre du board (hors
  Mode Spectacle), d'où on le glisse ; le lâcher hors d'une cellule
  l'y renvoie. Un pad créé reste non posé, il ne prend pas de cellule tout seul.
- Une cellule **grandit avec la fenêtre jusqu'à la taille d'un pad de la grille
  classique** (`itemWidth`, 180 px, même rapport 1,4) et rétrécit avec elle. Tant
  que le pad y fait au moins 112 px de large, il est affiché par **la même carte
  que la grille** (`PadCard` : toutes ses actions, Mode Spectacle compris) ; en
  dessous, par la tuile compacte du clavier (nom, écoute au casque, réglages,
  selon la place — voir 0050).
- **Réduire la grille est refusé** tant qu'un pad posé en sortirait : le refus
  nomme les pads concernés (`FreeGridResizeRefused`), rien n'est déplacé
  silencieusement.
- Taille et places voyagent avec le board dans le snapshot racine
  (`_mergeBoards` / `_importBoardPads`, derrière `_snapColumnExists`) ; un
  snapshot d'avant la v56 se lit « 6 × 4, aucun pad posé ». Toute écriture
  horodate le board. Dupliquer une scène copie taille et places.
- La vue s'affiche sur tous les appareils : elle ne dépend d'aucune touche.

## Alternatives écartées

- **Table `board_layouts`** — la taille est un scalaire du board et la place un
  couple de scalaires du pad : deux colonnes de chaque suffisent, sans table,
  sans déclencheur de cascade (0032) ni section de snapshot. À reprendre si une
  vue doit porter des données en nombre variable.
- **Pads étirables sur plusieurs cellules** — non demandé ; ajoute largeur,
  hauteur et gestion des chevauchements. À reprendre si le besoin vient.
- **Réduction qui renvoie les pads à la réserve** — déplace des pads que
  l'opérateur a calés sans le dire. Le refus coûte un clic de plus, pas un
  plateau défait.
- **Placement automatique d'un nouveau pad sur la première cellule libre** —
  surprend (le pad atterrit où l'on ne regarde pas) et dépend de l'ordre de
  parcours ; la réserve est explicite.

## Conséquences

- Une place libre ne s'écrit que par `SamplerNotifier.setPadFreePlaces` (une
  écriture, un horodatage de board) : un échange modifie deux pads, jamais deux
  écritures avec une collision intermédiaire. La collision (deux pads sur une
  cellule, par synchro d'un appareil en retard) se résout à la lecture : le
  premier pad dans l'ordre du board garde la cellule, l'autre va en réserve.
- Un pad hors de la taille courante (taille réduite par un autre appareil) est
  traité de même : il n'est plus dans la grille, il est dans la réserve.
- Un snapshot sans colonne `layouts` (appareil d'avant la v55) se lit
  `BoardView.legacyViews` — grille et clavier —, **jamais** « toutes les vues » :
  une vue ajoutée plus tard n'a jamais été offerte à ces scènes.
- Un appareil resté sur une version antérieure qui republie un board plus récent
  efface les places libres : même prix que pour les touches (0054).

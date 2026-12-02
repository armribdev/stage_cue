# 0054 — Les vues d'une scène sont une donnée du board ; les touches des pads vivent en base

**Statut :** acceptée (amende 0050)
**Date :** 2026-12-02

## Contexte

La 0050 faisait de la vue (`BoardView` : grille, clavier) une préférence locale
commune à tous les boards, et gardait les touches des pads dans
`app_preferences.json`, par id de pad local. Elle écartait une « vue enregistrée
par board » en précisant : *à reprendre si une vue devient une donnée du board*.
C'est le cas : une scène ne doit plus offrir **forcément** toutes les vues (un
troisième type arrive), on choisit sa vue à la création et on peut en ajouter
ensuite. Or une scène « clavier seul » n'a de sens que si la place de ses pads
sur le clavier voyage avec elle — sur un autre appareil, des pads sans touche
seraient invisibles.

## Décision

- Une scène porte l'ensemble de ses vues : `sound_boards.layouts`, texte de clés
  `BoardView.name` séparées par des virgules (v55, défaut `grid`). On en choisit
  une à la création ; on en ajoute ensuite, on n'en retire pas.
- Chaque vue possède **sa** place des pads. Grille : `pads.row_index` /
  `sort_order`, déjà renseignés pour tout pad. Clavier : `pads.hotkey`
  (`LogicalKeyboardKey.keyId`, nullable, v55), qui sort d'`AppPreferences`.
- Les deux voyagent dans le snapshot racine avec le board (fusion board-par-board
  inchangée : dernier écrivain gagnant, `updated_at`). Un snapshot sans ces
  colonnes se lit « grille et clavier, aucune touche » : avant la v55 toute
  scène offrait les deux vues, c'est ce qu'on lui rend.
- Une touche appartient à la vue clavier : sans elle, la scène ne déclenche aucun
  pad au clavier et les détails d'un pad n'en proposent pas la capture.
- La vue **affichée** reste une préférence locale (`AppPreferences.boardView`),
  retombant sur la première vue de la scène si celle-ci ne l'a pas. Hors poste
  desktop natif, la grille s'affiche toujours (les touches n'y servent à rien) :
  tout pad a une place en grille, donc une scène « clavier seul » reste utilisable.
- Les scènes existantes passent à `grid,keyboard` : rien n'est retiré, et les
  touches déjà posées localement sont recopiées dans `pads.hotkey` au premier
  lancement (`AppPreferences.legacyPadHotkeys`), puis effacées du fichier.

## Alternatives écartées

- **Table `board_layouts(board_id, kind)`** — une ligne par vue n'a d'intérêt que
  si chaque vue porte ses propres données. Tant que la place d'un pad dans une
  vue est une colonne du pad, l'ensemble des vues tient dans une colonne du
  board : pas de nouvelle table, de déclencheur de cascade ni de section de
  snapshot. À reprendre le jour où une vue exigera des données propres.
- **Garder les touches locales, vue en simple drapeau** — une scène clavier seul
  verrait ses pads disparaître sur tout autre appareil, et une réimportation du
  board (`_importBoardPads` recrée les pads) orphelinait les touches.
- **Retirer une vue** — non demandé ; ce serait décider du sort des places qu'elle
  porte (touches posées) sans besoin exprimé.

## Conséquences

- Une nouvelle vue = une valeur de `BoardView`, un widget, une branche du
  `switch` de `_buildSamplerContent`, et sa place des pads **sur le pad** (ou, si
  elle exige davantage, la table que la première alternative ci-dessus décrit).
- Une touche s'écrit par `SamplerNotifier.setPadHotkeys` (une écriture, un
  horodatage de board) : jamais deux écritures qui laisseraient une collision
  intermédiaire (0050).
- Ajouter une vue horodate le board (`updated_at`) : c'est une édition de scène
  que la synchro doit pousser.
- Un appareil resté sur une version antérieure qui republie un board plus récent
  efface ses touches (ses vues redeviennent « grille et clavier ») : le prix d'un
  « dernier écrivain gagne » sans version de format.

/// Façon d'afficher les pads d'une scène. Une scène n'offre que les vues qu'on lui
/// a données (`SoundBoard.views`, décision 0054) ; la place de chaque pad dans
/// une vue est une donnée du pad, jamais de la vue.
enum BoardView {
  /// Grille de pads en rangées (la vue d'origine, éditable par glisser-déposer).
  /// Place d'un pad : `rowIndex` / `sortOrder`.
  grid,

  /// Pads posés sur le clavier, chacun sur la touche qui le déclenche. Place
  /// d'un pad : `hotkey`.
  keyboard,

  /// Grille à cellules d'une taille choisie (`SoundBoard.freeCols` × `freeRows`),
  /// chaque pad posé sur la cellule de son choix (décision 0055). Place d'un
  /// pad : `freeCol` / `freeRow`.
  free;

  /// Les vues que toute scène offrait avant la v55 (décision 0054), avant que
  /// les vues deviennent une donnée du board : ce qu'on rend à une scène dont la
  /// source ne dit rien (snapshot d'un appareil en retard). Ne grandit jamais :
  /// une vue ajoutée plus tard n'a jamais été offerte à ces scènes.
  static const List<BoardView> legacyViews = [grid, keyboard];

  /// `null` ou valeur inconnue : la grille.
  static BoardView fromStorageKey(String? raw) =>
      BoardView.values.asNameMap()[raw] ?? BoardView.grid;

  /// Lit un ensemble de vues stocké (`grid,keyboard`) : dans l'ordre canonique
  /// de l'enum, sans doublon, clés inconnues ignorées (une version plus récente
  /// peut en écrire que celle-ci ne connaît pas). Jamais vide : une scène a au
  /// moins une vue, la grille à défaut.
  static List<BoardView> decodeSet(String? raw) {
    final byName = BoardView.values.asNameMap();
    final known = {
      for (final key in (raw ?? '').split(',')) ?byName[key.trim()],
    };
    if (known.isEmpty) return const [BoardView.grid];
    return [
      for (final view in BoardView.values)
        if (known.contains(view)) view,
    ];
  }

  /// Inverse de [decodeSet] : ordre canonique, donc deux appareils qui
  /// s'accordent sur les vues écrivent la même chaîne.
  static String encodeSet(Iterable<BoardView> views) {
    final set = views.toSet();
    return [
      for (final view in BoardView.values)
        if (set.contains(view)) view.name,
    ].join(',');
  }
}
